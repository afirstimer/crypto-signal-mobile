import 'package:json_annotation/json_annotation.dart';
import 'signal.dart';

part 'coin.g.dart';

@JsonSerializable()
class Coin {
  final String symbol;
  final String name;
  final double currentPrice;
  @JsonKey(includeFromJson: false, includeToJson: false)
  final Signal? latestSignal;
  final String status; // 'WATCHING', 'ACTIVE', 'INACTIVE'
  final DateTime lastUpdated;

  Coin({
    required this.symbol,
    required this.name,
    required this.currentPrice,
    this.latestSignal,
    required this.status,
    required this.lastUpdated,
  });

  factory Coin.fromJson(Map<String, dynamic> json) => _$CoinFromJson(json);
  Map<String, dynamic> toJson() => _$CoinToJson(this);

  String get statusEmoji {
    switch (status) {
      case 'WATCHING':
        return '👀';
      case 'ACTIVE':
        return '🟢';
      case 'INACTIVE':
        return '⚪';
      default:
        return '❓';
    }
  }

  String get signalStatus {
    if (latestSignal == null) return 'No Signal';
    
    switch (latestSignal!.status) {
      case 'OPEN':
        return 'Running';
      case 'HIT_TP':
        return 'Hit TP';
      case 'SL_HIT':
        return 'Hit SL';
      case 'CLOSED':
        return 'Expired';
      default:
        return 'Unknown';
    }
  }

  String get signalStatusEmoji {
    if (latestSignal == null) return '⚪';
    
    switch (latestSignal!.status) {
      case 'OPEN':
        return '🟡';
      case 'HIT_TP':
        return '✅';
      case 'SL_HIT':
        return '❌';
      case 'CLOSED':
        return '⚪';
      default:
        return '❓';
    }
  }

  String get directionEmoji {
    if (latestSignal == null) return '';
    return latestSignal!.type == 'BUY' ? '🟢' : '🔴';
  }

  String get directionText {
    if (latestSignal == null) return '';
    return latestSignal!.type == 'BUY' ? 'Long' : 'Short';
  }

  bool get hasOpenSignal {
    return latestSignal != null && latestSignal!.status == 'OPEN';
  }

  bool get isProfitable {
    if (latestSignal?.pnlPercent == null) return false;
    return latestSignal!.pnlPercent! > 0;
  }
}
