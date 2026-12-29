import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/auth_error_mapper.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/demo_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/entities/app_user.dart';
import 'package:wallet_unsaac/features/auth/domain/errors/auth_exception.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth_state.dart';

void main() {
  group('AuthBloc', () {
    late DemoAuthRepository repository;

    setUp(() {
      repository = DemoAuthRepository(latency: Duration.zero);
    });

    tearDown(() => repository.dispose());

    blocTest<AuthBloc, AuthState>(
      'emite carga y sesión autenticada al iniciar sesión',
      build: () => AuthBloc(repository: repository),
      act: (bloc) => bloc.add(
        const AuthSignInRequested(
          email: DemoAuthRepository.demoEmail,
          password: DemoAuthRepository.demoPassword,
        ),
      ),
      expect: () => [const AuthLoading(), isA<AuthAuthenticated>()],
    );

    blocTest<AuthBloc, AuthState>(
      'emite carga y fallo cuando las credenciales son inválidas',
      build: () => AuthBloc(repository: repository),
      act: (bloc) => bloc.add(
        const AuthSignInRequested(
          email: DemoAuthRepository.demoEmail,
          password: 'incorrecta',
        ),
      ),
      expect: () => [const AuthLoading(), isA<AuthFailure>()],
    );

    blocTest<AuthBloc, AuthState>(
      'emite carga y sesión no autenticada al cerrar sesión',
      setUp: () async {
        await repository.signIn(
          email: DemoAuthRepository.demoEmail,
          password: DemoAuthRepository.demoPassword,
        );
      },
      build: () => AuthBloc(repository: repository),
      act: (bloc) => bloc.add(const AuthSignOutRequested()),
      expect: () => [const AuthLoading(), const AuthUnauthenticated()],
    );
  });

  group('AuthBloc · stream de sesión', () {
    late _MockAuthRepository repository;
    late StreamController<AppUser?> controller;
    int listens = 0;
    int cancellations = 0;

    AuthBloc buildBloc() {
      listens = 0;
      cancellations = 0;
      controller = StreamController<AppUser?>.broadcast(
        onListen: () => listens += 1,
        onCancel: () => cancellations += 1,
      );
      repository = _MockAuthRepository();
      when(
        () => repository.authStateChanges(),
      ).thenAnswer((_) => controller.stream);
      return AuthBloc(repository: repository);
    }

    tearDown(() => controller.close());

    blocTest<AuthBloc, AuthState>(
      'traduce un error del stream y sigue escuchando hasta el cierre',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const AuthStarted());
        await bloc.stream.firstWhere((state) => state is AuthLoading);
        final failure = bloc.stream.firstWhere((state) => state is AuthFailure);
        controller.addError(
          const AuthException('network-request-failed', 'Detalle interno'),
        );
        await failure;
        final unauthenticated = bloc.stream.firstWhere(
          (state) => state is AuthUnauthenticated,
        );
        controller.add(null);
        await unauthenticated;
      },
      expect: () => [
        const AuthLoading(),
        const AuthFailure(AuthErrorMessages.network),
        const AuthUnauthenticated(),
      ],
      errors: () => <Object>[],
      verify: (_) {
        expect(listens, 1);
        expect(cancellations, 1);
        expect(controller.hasListener, isFalse);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'dos inicios no duplican la suscripción ni reinician la sesión',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const AuthStarted());
        await bloc.stream.firstWhere((state) => state is AuthLoading);
        bloc.add(const AuthStarted());
        final unauthenticated = bloc.stream.firstWhere(
          (state) => state is AuthUnauthenticated,
        );
        controller.add(null);
        await unauthenticated;
      },
      expect: () => [const AuthLoading(), const AuthUnauthenticated()],
      verify: (_) {
        verify(() => repository.authStateChanges()).called(1);
        expect(listens, 1);
        expect(cancellations, 1);
        expect(controller.hasListener, isFalse);
      },
    );
  });
}

class _MockAuthRepository extends Mock implements AuthRepository {}
