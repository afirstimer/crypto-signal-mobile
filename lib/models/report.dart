import 'package:json_annotation/json_annotation.dart';

part 'report.g.dart';

@JsonSerializable()
class Report {
  final int id;
  final DateTime reportDate;
  final int totalSignals;
  final int tpCount;
  final int slCount;
  final double netPnlPercent;
  final int closedSignals;
  final int openSignals;

  Report({
    required this.id,
    required this.reportDate,
    required this.totalSignals,
    required this.tpCount,
    required this.slCount,
    required this.netPnlPercent,
    required this.closedSignals,
    required this.openSignals,
  });

  factory Report.fromJson(Map<String, dynamic> json) => _$ReportFromJson(json);
  Map<String, dynamic> toJson() => _$ReportToJson(this);

  double get winRate {
    if (totalSignals == 0) return 0.0;
    return (tpCount / totalSignals) * 100;
  }

  String get netPnlDisplay {
    final sign = netPnlPercent >= 0 ? '+' : '';
    return '$sign${netPnlPercent.toStringAsFixed(2)}%';
  }

  bool get isProfit => netPnlPercent > 0;
}

