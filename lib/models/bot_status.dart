import 'package:json_annotation/json_annotation.dart';

part 'bot_status.g.dart';

@JsonSerializable()
class BotStatus {
  final String status; // 'RUNNING', 'STOPPED', 'ERROR'
  final String currentPosition; // 'NONE', 'LONG', 'SHORT'
  final int? lastSignalId;
  final double? currentPrice;
  final DateTime? lastUpdate;
  final String? errorMessage;

  BotStatus({
    required this.status,
    required this.currentPosition,
    this.lastSignalId,
    this.currentPrice,
    this.lastUpdate,
    this.errorMessage,
  });

  factory BotStatus.fromJson(Map<String, dynamic> json) => _$BotStatusFromJson(json);
  Map<String, dynamic> toJson() => _$BotStatusToJson(this);

  String get statusEmoji {
    switch (status) {
      case 'RUNNING':
        return '🟢';
      case 'STOPPED':
        return '🔴';
      case 'ERROR':
        return '❌';
      default:
        return '❓';
    }
  }

  String get positionEmoji {
    switch (currentPosition) {
      case 'LONG':
        return '📈';
      case 'SHORT':
        return '📉';
      case 'NONE':
        return '⚪';
      default:
        return '❓';
    }
  }

  bool get isRunning => status == 'RUNNING';
  bool get hasError => status == 'ERROR';
}

