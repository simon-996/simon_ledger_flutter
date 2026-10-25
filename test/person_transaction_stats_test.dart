import 'package:flutter_test/flutter_test.dart';
import 'package:simon_ledger_flutter/core/models/person_transaction_stats.dart';
import 'package:simon_ledger_flutter/core/models/transaction_record.dart';

void main() {
  group('calculatePersonTransactionStats', () {
    test('splits cents deterministically and conserves personal advances', () {
      final stats = calculatePersonTransactionStats([
        _transaction(amount: 100, people: ['c', 'b', 'a'], payer: 'a'),
      ]);
      expect(stats.personBalances, {'a': 66.66, 'b': -33.33, 'c': -33.33});
      expect(
        stats.personBalances.values.fold<double>(0, (sum, v) => sum + v),
        closeTo(0, 1e-10),
      );
      final tiny = calculatePersonTransactionStats([
        _transaction(amount: 0.01, people: ['c', 'b', 'a'], payer: 'd'),
      ]);
      expect(tiny.personBalances, {'d': 0.01, 'a': -0.01, 'b': 0, 'c': 0});
      expect(tiny.settlements.single.amount, 0.01);
      expect(tiny.settlements.single.fromPersonUuid, 'a');
    });

    test(
      'allocates remainder cents by canonical identity while retaining local output keys',
      () {
        final remoteByLocal = {'local-a': 'remote-z', 'local-b': 'remote-a'};
        final stats = calculatePersonTransactionStats([
          _transaction(
            amount: 0.01,
            people: ['local-a', 'local-b'],
            payer: 'local-payer',
          ),
        ], canonicalPersonUuidOf: (uuid) => remoteByLocal[uuid] ?? uuid);
        expect(stats.personBalances, {
          'local-payer': 0.01,
          'local-b': -0.01,
          'local-a': 0,
        });
        expect(stats.settlements.single.fromPersonUuid, 'local-b');
        expect(stats.settlements.single.toPersonUuid, 'local-payer');
        expect(stats.settlements.single.amount, 0.01);
      },
    );

    test('breaks equal canonical identity ties by local UUID', () {
      final stats = calculatePersonTransactionStats([
        _transaction(amount: 0.01, people: ['local-b', 'local-a']),
      ], canonicalPersonUuidOf: (_) => 'same-remote-key');
      expect(stats.personBalances, {'local-a': -0.01, 'local-b': 0});
    });

    test('keeps shared pool expenses compatible with existing behavior', () {
      final stats = calculatePersonTransactionStats([
        _transaction(amount: 100, people: ['a', 'b']),
      ]);

      expect(stats.personBalances['a'], -50);
      expect(stats.personBalances['b'], -50);
      expect(stats.settlements, isEmpty);
    });

    test('calculates payer settlement for paid-by-person expenses', () {
      final stats = calculatePersonTransactionStats([
        _transaction(amount: 300, people: ['a', 'b', 'c'], payer: 'a'),
      ]);

      expect(stats.personBalances['a'], 200);
      expect(stats.personBalances['b'], -100);
      expect(stats.personBalances['c'], -100);
      expect(stats.settlements, hasLength(2));
      expect(stats.settlements.map((item) => item.fromPersonUuid), ['b', 'c']);
      expect(stats.settlements.map((item) => item.toPersonUuid), ['a', 'a']);
      expect(stats.settlements.map((item) => item.amount), [100, 100]);
    });

    test('allows payer to be outside the people who used the expense', () {
      final stats = calculatePersonTransactionStats([
        _transaction(amount: 300, people: ['b', 'c'], payer: 'a'),
      ]);

      expect(stats.personBalances['a'], 300);
      expect(stats.personBalances['b'], -150);
      expect(stats.personBalances['c'], -150);
      expect(stats.settlements.map((item) => item.fromPersonUuid), ['b', 'c']);
    });

    test('nets opposite settlements between two people', () {
      final stats = calculatePersonTransactionStats([
        _transaction(amount: 100, people: ['b'], payer: 'a'),
        _transaction(amount: 70, people: ['a'], payer: 'b'),
      ]);

      expect(stats.settlements, hasLength(1));
      expect(stats.settlements.single.fromPersonUuid, 'b');
      expect(stats.settlements.single.toPersonUuid, 'a');
      expect(stats.settlements.single.amount, 30);
    });
  });
}

TransactionRecord _transaction({
  required double amount,
  required List<String> people,
  String? payer,
}) {
  return TransactionRecord()
    ..uuid = DateTime.now().microsecondsSinceEpoch.toString()
    ..ledgerUuid = 'ledger-1'
    ..type = 0
    ..payerPersonUuid = payer
    ..amount = amount
    ..currencyCode = 'CNY'
    ..category = '餐饮'
    ..personUuids = people
    ..note = ''
    ..createdAt = DateTime(2026, 5, 23);
}
