import 'ledger.dart';
import 'transaction_record.dart';

({BigInt numerator, BigInt denominator}) _decimalRatio(double value) {
  if (!value.isFinite) throw const FormatException('请输入有效金额');
  final parts = value.abs().toString().toLowerCase().split('e');
  final decimal = parts.first.split('.');
  final fraction = decimal.length == 2 ? decimal.last : '';
  var numerator = BigInt.parse('${decimal.first}$fraction');
  var denominator = BigInt.one;
  final shift =
      (parts.length == 2 ? int.parse(parts.last) : 0) - fraction.length;
  if (shift >= 0) {
    numerator *= BigInt.from(10).pow(shift);
  } else {
    denominator = BigInt.from(10).pow(-shift);
  }
  return (
    numerator: value < 0 ? -numerator : numerator,
    denominator: denominator,
  );
}

int _roundedMinorUnits(BigInt numerator, BigInt denominator) {
  final scaled = numerator.abs() * BigInt.from(100);
  final remainder = scaled.remainder(denominator);
  final units =
      scaled ~/ denominator +
      (remainder * BigInt.two >= denominator ? BigInt.one : BigInt.zero);
  // Values beyond this range cannot be safely represented by Flutter Web's int.
  if (units > BigInt.from(9007199254740991)) {
    throw const FormatException('金额超出精确计算范围，请拆分记录');
  }
  return (numerator.isNegative ? -units : units).toInt();
}

/// HALF_UP using decimal operands, before any binary multiplication/division.
int moneyMinorUnits(double value) {
  final decimal = _decimalRatio(value);
  return _roundedMinorUnits(decimal.numerator, decimal.denominator);
}

double roundMoney(double value) => moneyMinorUnits(value) / 100;

String? transactionAmountError(double? amount) {
  if (amount == null || !amount.isFinite || amount <= 0) {
    return '请输入大于 0 的有效金额';
  }
  try {
    final cents = moneyMinorUnits(amount);
    if (cents == 0) return '金额至少为 0.01';
    if (cents / 100 != amount) return '金额最多保留两位小数';
  } on FormatException catch (error) {
    return error.message;
  }
  return null;
}

List<String> missingCurrencyRates(
  Iterable<TransactionRecord> transactions,
  Ledger ledger,
) {
  final missing = <String>{};
  for (final transaction in transactions) {
    final code = transaction.currencyCode.trim().toUpperCase();
    if (ledger.rateToCny(code) == null) missing.add(code);
  }
  final result = missing.toList()..sort();
  return result;
}

List<String> supportedCurrenciesForLedger(Ledger ledger) {
  final base = ledger.baseCurrencyCode.trim().toUpperCase();
  if (base.isEmpty || base == 'CNY') {
    return const ['CNY'];
  }
  return ['CNY', base];
}

double convertCurrencyAmount(
  double amount,
  String source,
  String target,
  Ledger ledger,
) {
  final from = source.trim().toUpperCase();
  final to = target.trim().toUpperCase();
  if (from == to) return roundMoney(amount);
  final sourceRate = ledger.rateToCny(from);
  final targetRate = ledger.rateToCny(to);
  if (sourceRate == null) throw FormatException('请在账本设置中补充 $from 汇率');
  if (targetRate == null) throw FormatException('请在账本设置中补充 $to 汇率');
  final value = _decimalRatio(amount);
  final fromRate = _decimalRatio(sourceRate);
  final toRate = _decimalRatio(targetRate);
  return _roundedMinorUnits(
        value.numerator * fromRate.numerator * toRate.denominator,
        value.denominator * fromRate.denominator * toRate.numerator,
      ) /
      100;
}

double transactionAmountInCny(TransactionRecord transaction, Ledger ledger) {
  return convertCurrencyAmount(
    transaction.amount,
    transaction.currencyCode,
    'CNY',
    ledger,
  );
}

double cnyToDisplayAmount(
  double amountInCny,
  String displayCurrency,
  Ledger ledger,
) {
  return convertCurrencyAmount(amountInCny, 'CNY', displayCurrency, ledger);
}

double transactionAmountForDisplay(
  TransactionRecord transaction,
  Ledger ledger,
  String displayCurrency,
) {
  return convertCurrencyAmount(
    transaction.amount,
    transaction.currencyCode,
    displayCurrency,
    ledger,
  );
}

String formatMoney(String currencyCode, double amount, {bool signed = false}) {
  if (!amount.isFinite) return '${currencyCode.trim().toUpperCase()} —';
  final prefix = signed && amount > 0 ? '+' : '';
  return '$prefix${currencyCode.trim().toUpperCase()} ${amount.toStringAsFixed(2)}';
}

String formatTransactionPrimaryAmount(TransactionRecord transaction) {
  final sign = transaction.type == 0 ? '-' : '+';
  return '$sign ${formatMoney(transaction.currencyCode, transaction.amount)}';
}

String? formatTransactionConvertedAmount(
  TransactionRecord transaction,
  Ledger ledger,
) {
  if (transaction.currencyCode.trim().toUpperCase() == 'CNY') {
    return null;
  }
  try {
    final amountInCny = transactionAmountInCny(transaction, ledger);
    return '≈ ${formatMoney('CNY', amountInCny)}';
  } on FormatException catch (error) {
    return error.message;
  }
}
