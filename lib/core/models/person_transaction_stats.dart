import 'transaction_record.dart';
import 'money.dart';

class PersonTransactionStats {
  PersonTransactionStats({
    required this.personBalances,
    required this.settlements,
  });

  final Map<String, double> personBalances;
  final List<PersonSettlement> settlements;
}

class PersonSettlement {
  const PersonSettlement({
    required this.fromPersonUuid,
    required this.toPersonUuid,
    required this.amount,
  });

  final String fromPersonUuid;
  final String toPersonUuid;
  final double amount;
}

Map<String, int> splitMoneyMinorUnits(
  double amount,
  Iterable<String> personUuids, {
  String Function(String uuid)? canonicalPersonUuidOf,
}) {
  final cents = moneyMinorUnits(amount);
  final people = personUuids.toSet().toList()
    ..sort((left, right) {
      final order = (canonicalPersonUuidOf?.call(left) ?? left).compareTo(
        canonicalPersonUuidOf?.call(right) ?? right,
      );
      return order == 0 ? left.compareTo(right) : order;
    });
  return {
    for (var index = 0; index < people.length; index++)
      people[index]:
          cents ~/ people.length + (index < cents % people.length ? 1 : 0),
  };
}

PersonTransactionStats calculatePersonTransactionStats(
  Iterable<TransactionRecord> transactions, {
  double Function(TransactionRecord transaction)? amountOf,
  String Function(String uuid)? canonicalPersonUuidOf,
}) {
  String canonical(String uuid) => canonicalPersonUuidOf?.call(uuid) ?? uuid;

  final personBalances = <String, int>{};
  final netSettlementMap = <String, int>{};

  for (final transaction in transactions) {
    if (transaction.personUuids.isEmpty) continue;

    final amount = amountOf?.call(transaction) ?? transaction.amount;
    final cents = moneyMinorUnits(amount);
    final rawShares = splitMoneyMinorUnits(
      amount,
      transaction.personUuids,
      canonicalPersonUuidOf: canonicalPersonUuidOf,
    );
    final shares = <String, int>{};
    for (final entry in rawShares.entries) {
      final personUuid = canonical(entry.key);
      shares[personUuid] = (shares[personUuid] ?? 0) + entry.value;
    }
    final people = shares.keys;

    if (transaction.type == 1) {
      for (final personUuid in people) {
        personBalances[personUuid] =
            (personBalances[personUuid] ?? 0) + shares[personUuid]!;
      }
      continue;
    }

    final rawPayerPersonUuid = transaction.payerPersonUuid;
    final payerPersonUuid =
        rawPayerPersonUuid == null || rawPayerPersonUuid.isEmpty
        ? null
        : canonical(rawPayerPersonUuid);
    if (payerPersonUuid == null) {
      for (final personUuid in people) {
        personBalances[personUuid] =
            (personBalances[personUuid] ?? 0) - shares[personUuid]!;
      }
      continue;
    }

    personBalances[payerPersonUuid] =
        (personBalances[payerPersonUuid] ?? 0) + cents;
    for (final personUuid in people) {
      personBalances[personUuid] =
          (personBalances[personUuid] ?? 0) - shares[personUuid]!;
      if (personUuid == payerPersonUuid) continue;
      _addNetSettlement(
        netSettlementMap,
        fromPersonUuid: personUuid,
        toPersonUuid: payerPersonUuid,
        amount: shares[personUuid]!,
      );
    }
  }

  final settlements =
      netSettlementMap.entries.where((entry) => entry.value > 0).map((entry) {
        final parts = entry.key.split('->');
        return PersonSettlement(
          fromPersonUuid: parts[0],
          toPersonUuid: parts[1],
          amount: entry.value / 100,
        );
      }).toList()..sort((left, right) => right.amount.compareTo(left.amount));

  return PersonTransactionStats(
    personBalances: personBalances.map(
      (key, value) => MapEntry(key, value / 100),
    ),
    settlements: settlements,
  );
}

void _addNetSettlement(
  Map<String, int> settlementMap, {
  required String fromPersonUuid,
  required String toPersonUuid,
  required int amount,
}) {
  final key = '$fromPersonUuid->$toPersonUuid';
  final reverseKey = '$toPersonUuid->$fromPersonUuid';
  final reverseAmount = settlementMap[reverseKey] ?? 0;

  if (reverseAmount >= amount) {
    final nextReverseAmount = reverseAmount - amount;
    if (nextReverseAmount <= 0) {
      settlementMap.remove(reverseKey);
    } else {
      settlementMap[reverseKey] = nextReverseAmount;
    }
    return;
  }

  settlementMap.remove(reverseKey);
  settlementMap[key] = (settlementMap[key] ?? 0) + amount - reverseAmount;
}
