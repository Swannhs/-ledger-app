import 'package:hive/hive.dart';

part 'ledger_transaction.g.dart';

@HiveType(typeId: 1)
class LedgerTransaction extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String customerId;

  @HiveField(2)
  late double amount;

  /// true  → we GAVE to customer  (দিলাম) — balance increases (customer owes more)
  /// false → we RECEIVED from customer (পেলাম) — balance decreases
  @HiveField(3)
  late bool isGiven;

  @HiveField(4)
  late DateTime date;

  @HiveField(5)
  String? note;

  LedgerTransaction({
    required this.id,
    required this.customerId,
    required this.amount,
    required this.isGiven,
    required this.date,
    this.note,
  });
}
