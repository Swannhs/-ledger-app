// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ledger_party_type.dart';

class LedgerPartyTypeAdapter extends TypeAdapter<LedgerPartyType> {
  @override
  final int typeId = 3;

  @override
  LedgerPartyType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return LedgerPartyType.customer;
      case 1:
        return LedgerPartyType.supplier;
      default:
        return LedgerPartyType.customer;
    }
  }

  @override
  void write(BinaryWriter writer, LedgerPartyType obj) {
    switch (obj) {
      case LedgerPartyType.customer:
        writer.writeByte(0);
        break;
      case LedgerPartyType.supplier:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LedgerPartyTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
