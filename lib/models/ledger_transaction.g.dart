// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ledger_transaction.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LedgerTransactionAdapter extends TypeAdapter<LedgerTransaction> {
  @override
  final int typeId = 1;

  @override
  LedgerTransaction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LedgerTransaction(
      id: fields[0] as String,
      customerId: fields[1] as String,
      amount: fields[2] as double,
      isGiven: fields[3] as bool,
      date: fields[4] as DateTime,
      note: fields[5] as String?,
      partyType: fields[6] as LedgerPartyType? ?? LedgerPartyType.customer,
    );
  }

  @override
  void write(BinaryWriter writer, LedgerTransaction obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.customerId)
      ..writeByte(2)
      ..write(obj.amount)
      ..writeByte(3)
      ..write(obj.isGiven)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.note)
      ..writeByte(6)
      ..write(obj.partyType);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LedgerTransactionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
