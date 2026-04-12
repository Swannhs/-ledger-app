import 'package:hive/hive.dart';

part 'ledger_party_type.g.dart';

@HiveType(typeId: 3)
enum LedgerPartyType {
  @HiveField(0)
  customer,
  @HiveField(1)
  supplier,
}
