// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signal.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Signal _$SignalFromJson(Map<String, dynamic> json) => Signal(
  id: (json['id'] as num).toInt(),
  signalTime: DateTime.parse(json['signalTime'] as String),
  type: json['type'] as String,
  entryPrice: (json['entryPrice'] as num).toDouble(),
  tpPrice: (json['tpPrice'] as num?)?.toDouble(),
  slPrice: (json['slPrice'] as num?)?.toDouble(),
  status: json['status'] as String,
  exitPrice: (json['exitPrice'] as num?)?.toDouble(),
  exitTime: json['exitTime'] == null
      ? null
      : DateTime.parse(json['exitTime'] as String),
  pnlPercent: (json['pnlPercent'] as num?)?.toDouble(),
);

Map<String, dynamic> _$SignalToJson(Signal instance) => <String, dynamic>{
  'id': instance.id,
  'signalTime': instance.signalTime.toIso8601String(),
  'type': instance.type,
  'entryPrice': instance.entryPrice,
  'tpPrice': instance.tpPrice,
  'slPrice': instance.slPrice,
  'status': instance.status,
  'exitPrice': instance.exitPrice,
  'exitTime': instance.exitTime?.toIso8601String(),
  'pnlPercent': instance.pnlPercent,
};
