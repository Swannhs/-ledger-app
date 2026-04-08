import 'package:hive/hive.dart';

part 'customer.g.dart';

@HiveType(typeId: 0)
class Customer extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  String? phone;

  /// Positive  → customer owes us (আমরা পাবো)
  /// Negative  → we owe customer (আমরা দেবো)
  @HiveField(3)
  late double balance;

  @HiveField(4)
  late DateTime createdAt;

  Customer({
    required this.id,
    required this.name,
    this.phone,
    this.balance = 0.0,
    required this.createdAt,
  });
}
