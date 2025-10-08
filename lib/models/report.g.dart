// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Report _$ReportFromJson(Map<String, dynamic> json) => Report(
  id: (json['id'] as num).toInt(),
  reportDate: DateTime.parse(json['reportDate'] as String),
  totalSignals: (json['totalSignals'] as num).toInt(),
  tpCount: (json['tpCount'] as num).toInt(),
  slCount: (json['slCount'] as num).toInt(),
  netPnlPercent: (json['netPnlPercent'] as num).toDouble(),
  closedSignals: (json['closedSignals'] as num).toInt(),
  openSignals: (json['openSignals'] as num).toInt(),
);

Map<String, dynamic> _$ReportToJson(Report instance) => <String, dynamic>{
  'id': instance.id,
  'reportDate': instance.reportDate.toIso8601String(),
  'totalSignals': instance.totalSignals,
  'tpCount': instance.tpCount,
  'slCount': instance.slCount,
  'netPnlPercent': instance.netPnlPercent,
  'closedSignals': instance.closedSignals,
  'openSignals': instance.openSignals,
};
