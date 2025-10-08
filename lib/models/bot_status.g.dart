// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bot_status.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BotStatus _$BotStatusFromJson(Map<String, dynamic> json) => BotStatus(
  status: json['status'] as String,
  currentPosition: json['currentPosition'] as String,
  lastSignalId: (json['lastSignalId'] as num?)?.toInt(),
  currentPrice: (json['currentPrice'] as num?)?.toDouble(),
  lastUpdate: json['lastUpdate'] == null
      ? null
      : DateTime.parse(json['lastUpdate'] as String),
  errorMessage: json['errorMessage'] as String?,
);

Map<String, dynamic> _$BotStatusToJson(BotStatus instance) => <String, dynamic>{
  'status': instance.status,
  'currentPosition': instance.currentPosition,
  'lastSignalId': instance.lastSignalId,
  'currentPrice': instance.currentPrice,
  'lastUpdate': instance.lastUpdate?.toIso8601String(),
  'errorMessage': instance.errorMessage,
};
