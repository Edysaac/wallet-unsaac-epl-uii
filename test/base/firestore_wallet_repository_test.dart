import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:wallet_unsaac/features/wallet/data/mappers/movement_mapper.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/firestore_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/entities/movement.dart';

import '../support/test_data.dart';

void main() {
  group('FirestoreWalletRepository · regresión H3', () {
    test('actualizar un documento inexistente falla sin crearlo', () async {
      final firestore = FakeFirebaseFirestore();
      final repository = FirestoreWalletRepository(
        firestore: firestore,
        uidProvider: () => 'user-1',
      );

      await expectLater(
        repository.updateMovement(foodNovember.copyWith(id: 'inexistente')),
        throwsA(
          isA<FirebaseException>().having(
            (error) => error.code,
            'code',
            'not-found',
          ),
        ),
      );
      final documents = await firestore
          .collection('users')
          .doc('user-1')
          .collection('transactions')
          .get();
      expect(documents.docs, isEmpty);
    });

    test('vaciar una colección vacía no crea ni confirma un lote', () async {
      final firestore = _MockFirestore();
      final fake = FakeFirebaseFirestore();
      when(
        () => firestore.collection('users'),
      ).thenReturn(fake.collection('users'));
      final repository = FirestoreWalletRepository(
        firestore: firestore,
        uidProvider: () => 'user-1',
      );

      await repository.clearMovements();

      verifyNever(() => firestore.batch());
    });

    test('el mapper conserva fecha precisa, monto, tipo e id documental', () {
      final original = incomeNovember.copyWith(
        id: 'id-del-documento',
        amount: 125.75,
        type: MovementType.income,
        date: DateTime(2026, 11, 2, 23, 59, 58, 123, 456),
      );

      final data = MovementMapper.toFirestore(original);
      final restored = MovementMapper.fromFirestore(original.id, data);

      expect(data.containsKey('id'), isFalse);
      expect(data['date'], isA<Timestamp>());
      expect(restored, original);
    });
  });
}

class _MockFirestore extends Mock implements FirebaseFirestore {}
