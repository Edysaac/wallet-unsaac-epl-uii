import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/wallet_summary.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

/// Bloc que gobierna el resumen de movimientos de Wallet UNSAAC.
///
/// Recibe intenciones ([MovementsEvent]), consulta el repositorio y emite
/// estados ([MovementsState]). No conoce widgets, `BuildContext` ni Firebase:
/// esa separación permite probarlo con `blocTest` en milisegundos.
///
/// El flujo es reactivo: `MovementsStarted` se suscribe a
/// `repository.watchSummary()`; las escrituras (`MovementAdded`,
/// `MovementUpdated`, `MovementRemoved`, `MovementsCleared`) llaman al
/// repositorio y el stream emite el nuevo resumen. El bloc no debe volver a
/// emitir `MovementsReady` por su cuenta después de una escritura.
class MovementsBloc extends Bloc<MovementsEvent, MovementsState> {
  MovementsBloc({required WalletRepository repository})
    : _repository = repository,
      super(const MovementsInitial()) {
    on<MovementsStarted>(_onStarted);
    on<MovementAdded>(_onAdded);
    on<MovementUpdated>(_onUpdated);
    on<MovementRemoved>(_onRemoved);
    on<MovementsCleared>(_onCleared);
  }

  final WalletRepository _repository;
  bool _isListening = false;
  WalletSummary? _latestSummary;

  /// Mensajes estables que la interfaz puede mostrar tal cual. Al vivir en el
  /// bloc, las pruebas verifican el texto sin duplicarlo.
  static const String loadFailureMessage =
      'No se pudieron cargar los movimientos.';
  static const String addFailureMessage = 'No se pudo registrar el movimiento.';
  static const String updateFailureMessage =
      'No se pudo actualizar el movimiento.';
  static const String removeFailureMessage =
      'No se pudo eliminar el movimiento.';
  static const String clearFailureMessage = 'No se pudo vaciar el historial.';

  /// Inicia la escucha del resumen con `emit.forEach`.
  ///
  /// El handler permanece activo mientras el stream esté vivo, por lo que
  /// puede emitir [MovementsReady] en cada cambio. Los demás eventos se
  /// procesan de forma concurrente (comportamiento por defecto de `Bloc`), de
  /// modo que un alta o una baja no quedan bloqueadas por la escucha.
  ///
  /// Al omitir `onError`, `emit.forEach` cancela la escucha si el stream falla.
  /// El fallo se traduce fuera de la escucha y un nuevo `MovementsStarted`
  /// permite reintentar sin conservar la suscripción fallida.
  Future<void> _onStarted(
    MovementsStarted event,
    Emitter<MovementsState> emit,
  ) async {
    // El stream ya entrega cada cambio; no se necesita otra escucha paralela.
    if (_isListening) {
      final summary = _latestSummary;
      if (state is MovementsFailure && summary != null) {
        emit(MovementsReady(summary));
      }
      return;
    }
    _isListening = true;
    emit(const MovementsLoading());
    try {
      await emit.forEach<WalletSummary>(
        _repository.watchSummary(),
        onData: (summary) {
          _latestSummary = summary;
          return MovementsReady(summary);
        },
      );
      if (emit.isDone) return;
    } on Exception {
      if (emit.isDone) return;
      emit(const MovementsFailure(loadFailureMessage));
    } finally {
      _isListening = false;
    }
  }

  Future<void> _onAdded(MovementAdded event, Emitter<MovementsState> emit) =>
      _write(
        () => _repository.addMovement(event.movement),
        addFailureMessage,
        emit,
      );

  Future<void> _onUpdated(
    MovementUpdated event,
    Emitter<MovementsState> emit,
  ) => _write(
    () => _repository.updateMovement(event.movement),
    updateFailureMessage,
    emit,
  );

  Future<void> _onRemoved(
    MovementRemoved event,
    Emitter<MovementsState> emit,
  ) => _write(
    () => _repository.removeMovement(event.movementId),
    removeFailureMessage,
    emit,
  );

  Future<void> _onCleared(
    MovementsCleared event,
    Emitter<MovementsState> emit,
  ) => _write(_repository.clearMovements, clearFailureMessage, emit);

  /// Las escrituras solo emiten fallos; el stream confirma los éxitos.
  Future<void> _write(
    Future<void> Function() operation,
    String failureMessage,
    Emitter<MovementsState> emit,
  ) async {
    try {
      await operation();
      if (emit.isDone) return;
    } on Exception {
      if (emit.isDone) return;
      emit(MovementsFailure(failureMessage));
    }
  }
}
