class Signal {
  final int id;
  final DateTime signalTime;
  final String symbol; // 'BTC', 'ETH', 'SOL', etc.
  final String type; // 'BUY' or 'SELL'
  final double entryPrice;
  final double? tpPrice;
  final double? slPrice;
  final String status; // 'Running', 'Done', 'Fail', 'Expired'
  final double? exitPrice;
  final DateTime? exitTime;
  final double? pnlPercent;

  Signal({
    required this.id,
    required this.signalTime,
    required this.symbol,
    required this.type,
    required this.entryPrice,
    this.tpPrice,
    this.slPrice,
    required this.status,
    this.exitPrice,
    this.exitTime,
    this.pnlPercent,
  });

  factory Signal.fromJson(Map<String, dynamic> json) {
    print('🔍 SIGNAL: Starting to parse signal: $json');
    // Simple parsing - ignore datetime issues and use current time
    DateTime signalTime;
    DateTime? exitTime;
    
    try {
      String dateStr = json['signalTime']?.toString() ?? '';
      print('🔍 SIGNAL: Original signalTime: $dateStr');
      if (dateStr.contains('+00:00Z')) {
        dateStr = dateStr.replaceAll('+00:00Z', '');
        print('🔧 SIGNAL: Fixed signalTime: $dateStr');
      } else if (dateStr.endsWith('Z')) {
        dateStr = dateStr.substring(0, dateStr.length - 1);
        print('🔧 SIGNAL: Removed Z from signalTime: $dateStr');
      }
      signalTime = DateTime.parse(dateStr);
      print('✅ SIGNAL: Successfully parsed signalTime');
    } catch (e) {
      print('⚠️ SIGNAL: Using current time for signalTime due to parsing error: $e');
      signalTime = DateTime.now();
    }
    
    if (json['exitTime'] != null) {
      try {
        String dateStr = json['exitTime'].toString();
        if (dateStr.contains('+00:00Z')) {
          dateStr = dateStr.replaceAll('+00:00Z', '');
        } else if (dateStr.endsWith('Z')) {
          dateStr = dateStr.substring(0, dateStr.length - 1);
        }
        exitTime = DateTime.parse(dateStr);
      } catch (e) {
        print('⚠️ SIGNAL: Using null for exitTime due to parsing error');
        exitTime = null;
      }
    }
    
    return Signal(
      id: json['id'] ?? 0,
      signalTime: signalTime,
      symbol: json['symbol'] ?? 'BTC',
      type: json['type'] ?? 'UNKNOWN',
      entryPrice: (json['entryPrice'] ?? 0.0).toDouble(),
      tpPrice: json['tpPrice']?.toDouble(),
      slPrice: json['slPrice']?.toDouble(),
      status: json['status'] ?? 'UNKNOWN',
      exitPrice: json['exitPrice']?.toDouble(),
      exitTime: exitTime,
      pnlPercent: json['pnlPercent']?.toDouble(),
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'signalTime': signalTime.toIso8601String(),
      'symbol': symbol,
      'type': type,
      'entryPrice': entryPrice,
      'tpPrice': tpPrice,
      'slPrice': slPrice,
      'status': status,
      'exitPrice': exitPrice,
      'exitTime': exitTime?.toIso8601String(),
      'pnlPercent': pnlPercent,
    };
  }

  String get statusEmoji {
    switch (status) {
      case 'Running':
        return type == 'BUY' ? '●' : '●';
      case 'Done':
        return '●';
      case 'Fail':
        return '●';
      case 'Expired':
        return '●';
      default:
        return '●';
    }
  }

  String get typeDisplay {
    return type == 'BUY' ? 'LONG' : 'SHORT';
  }

  bool get isProfit {
    if (pnlPercent == null) return false;
    return pnlPercent! > 0;
  }
}

