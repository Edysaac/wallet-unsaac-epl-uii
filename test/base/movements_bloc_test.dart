import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

import '../support/test_data.dart';

void main() {
  group('MovementsBloc · regresión H1', () {
    late _ControlledWalletRepository repository;

    tearDown(() => repository.dispose());

    MovementsBloc buildBloc() {
      // Los futures deben pertenecer a la misma zona de errores que el BLoC.
      repository = _ControlledWalletRepository();
      return MovementsBloc(repository: repository);
    }

    blocTest<MovementsBloc, MovementsState>(
      'un fallo al vaciar emite el mensaje estable y conserva los datos',
      build: buildBloc,
      seed: () => MovementsReady(repository.summary),
      act: (bloc) => bloc.add(const MovementsCleared()),
      expect: () => [const MovementsFailure(MovementsBloc.clearFailureMessage)],
      verify: (_) {
        expect(repository.clearCalls, 1);
        expect(repository.summary.movements, [foodNovember]);
      },
    );

    blocTest<MovementsBloc, MovementsState>(
      'cerrar durante una actualización no emite ni filtra el fallo tardío',
      build: buildBloc,
      seed: () => MovementsReady(repository.summary),
      act: (bloc) async {
        bloc.add(MovementUpdated(foodNovember.copyWith(amount: 150)));
        await repository.updateStarted.future;
        await bloc.close();
        repository.updateResult.completeError(Exception('Escritura fallida'));
        await repository.updateFinished.future;
      },
      expect: () => <MovementsState>[],
      errors: () => <Object>[],
      verify: (bloc) {
        expect(bloc.isClosed, isTrue);
        expect(repository.updateCalls, 1);
        expect(repository.summary.movements.single.amount, foodNovember.amount);
      },
    );

    blocTest<MovementsBloc, MovementsState>(
      'un inicio repetido no duplica una lectura que sigue activa',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const MovementsStarted());
        await repository.readStarted.future;
        final ready = bloc.stream.firstWhere(
          (state) => state is MovementsReady,
        );
        repository.readController.add(repository.summary);
        await ready;
        bloc.add(const MovementsStarted());
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [
        const MovementsLoading(),
        MovementsReady(repository.summary),
      ],
      verify: (_) => expect(repository.readCalls, 1),
    );

    blocTest<MovementsBloc, MovementsState>(
      'reintentar tras un fallo de escritura recupera la lectura aún activa',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const MovementsStarted());
        await repository.readStarted.future;
        final ready = bloc.stream.firstWhere(
          (state) => state is MovementsReady,
        );
        repository.readController.add(repository.summary);
        await ready;
        final failure = bloc.stream.firstWhere(
          (state) => state is MovementsFailure,
        );
        bloc.add(const MovementsCleared());
        await failure;
        bloc.add(const MovementsStarted());
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [
        const MovementsLoading(),
        MovementsReady(repository.summary),
        const MovementsFailure(MovementsBloc.clearFailureMessage),
        MovementsReady(repository.summary),
      ],
      verify: (_) => expect(repository.readCalls, 1),
    );

    blocTest<MovementsBloc, MovementsState>(
      'cancela un stream que falla aunque siga abierto antes de reintentar',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const MovementsStarted());
        await repository.readStarted.future;
        final failed = bloc.stream.firstWhere(
          (state) => state is MovementsFailure,
        );
        repository.readController.addError(Exception('Lectura fallida'));
        await failed;
        await repository.readCancelled.future;
        expect(repository.readController.hasListener, isFalse);
        repository.readController.add(const WalletSummary(movements: []));
        final ready = bloc.stream.firstWhere(
          (state) => state is MovementsReady,
        );
        bloc.add(const MovementsStarted());
        await ready;
      },
      expect: () => [
        const MovementsLoading(),
        const MovementsFailure(MovementsBloc.loadFailureMessage),
        const MovementsLoading(),
        MovementsReady(repository.summary),
      ],
      verify: (_) => expect(repository.readCalls, 2),
    );
  });
}

class _ControlledWalletRepository implements WalletRepository {
  _ControlledWalletRepository() {
    readController = StreamController<WalletSummary>.broadcast(
      onListen: readStarted.complete,
      onCancel: readCancelled.complete,
    );
  }

  final summary = WalletSummary(movements: [foodNovember]);
  final updateStarted = Completer<void>();
  final updateResult = Completer<void>();
  final updateFinished = Completer<void>();
  final readStarted = Completer<void>();
  final readCancelled = Completer<void>();
  late final StreamController<WalletSummary> readController;
  int clearCalls = 0;
  int updateCalls = 0;
  int readCalls = 0;

  @override
  Stream<WalletSummary> watchSummary() {
    readCalls += 1;
    return readCalls == 1
        ? readController.stream
        : Stream<WalletSummary>.value(summary);
  }

  @override
  Future<void> clearMovements() async {
    clearCalls += 1;
    throw Exception('No se pudo persistir la limpieza');
  }

  @override
  Future<void> updateMovement(Movement movement) async {
    updateCalls += 1;
    updateStarted.complete();
    try {
      await updateResult.future;
    } finally {
      updateFinished.complete();
    }
  }

  @override
  Future<void> addMovement(Movement movement) =>
      throw UnsupportedError('Alta no prevista en este doble');

  @override
  Future<void> removeMovement(String movementId) =>
      throw UnsupportedError('Baja no prevista en este doble');

  Future<void> dispose() => readController.close();
}
