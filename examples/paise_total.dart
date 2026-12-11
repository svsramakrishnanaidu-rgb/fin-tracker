import '../lib/utils/formatters.dart';

void main(List<String> args) {
  final entries = args.isEmpty ? ['125.50', '49.25'] : args;
  var totalPaise = 0;
  for (final entry in entries) {
    final paise = parseAmountToMinor(entry);
    if (paise == null) {
      throw FormatException('Expected a positive rupee amount', entry);
    }
    totalPaise += paise;
  }
  print('$totalPaise paise = ${formatCurrency(totalPaise)}');
}
