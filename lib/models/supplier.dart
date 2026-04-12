import 'package:hive/hive.dart';

part 'supplier.g.dart';

@HiveType(typeId: 2)
class Supplier extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  String? phone;

  /// Positive -> supplier owes us.
  /// Negative -> we owe supplier.
  @HiveField(3)
  late double balance;

  @HiveField(4)
  late DateTime createdAt;

  Supplier({
    required this.id,
    required this.name,
    this.phone,
    this.balance = 0.0,
    required this.createdAt,
  });
}
