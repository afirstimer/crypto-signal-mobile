import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/trading_provider.dart';
import '../models/coin.dart';
import '../models/signal.dart';
import 'crypto_icon.dart';

class EnhancedCoinCard extends StatelessWidget {
  final Coin coin;
  final VoidCallback? onTap;
  
  const EnhancedCoinCard({
    super.key,
    required this.coin,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<TradingProvider>(
      builder: (context, provider, child) {
        // Get latest signal for this coin
        final latestSignal = _getLatestSignal(provider.signals, coin.symbol);
        final hasNewSignal = _hasNewSignal(latestSignal);
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: hasNewSignal 
                ? Border.all(
                    color: _getSignalColor(latestSignal),
                    width: 2,
                  )
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with coin info and signal indicator
                    Row(
                      children: [
                        // Coin icon
                        CryptoIcon(symbol: coin.symbol, size: 32),
                        const SizedBox(width: 12),
                        
                        // Coin name and symbol
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                coin.name,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                coin.symbol,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        // Signal indicator
                        if (latestSignal != null) _buildSignalIndicator(context, latestSignal),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Price and change
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '\$${coin.currentPrice.toStringAsFixed(2)}',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        
                        // Latest signal preview
                        if (latestSignal != null) _buildSignalPreview(context, latestSignal),
                      ],
                    ),
                    
                    // Signal details if available
                    if (latestSignal != null) ...[
                      const SizedBox(height: 12),
                      _buildSignalDetails(context, latestSignal),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildSignalIndicator(BuildContext context, Signal signal) {
    // Handle both LONG/SHORT and BUY/SELL signal types
    final isLong = signal.type == 'LONG' || signal.type == 'BUY';
    final isNew = _hasNewSignal(signal);
    
    // Ensure proper color mapping: LONG/BUY = Green, SHORT/SELL = Red
    final backgroundColor = isLong ? Colors.green[100] : Colors.red[100];
    final borderColor = isLong ? Colors.green[300]! : Colors.red[300]!;
    final textColor = isLong ? Colors.green[700] : Colors.red[700];
    final iconColor = isLong ? Colors.green[700] : Colors.red[700];
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLong ? Icons.trending_up : Icons.trending_down,
            color: iconColor,
            size: 16,
          ),
          const SizedBox(width: 4),
          Text(
            signal.type,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (isNew) ...[
            const SizedBox(width: 4),
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: Colors.orange,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildSignalPreview(BuildContext context, Signal signal) {
    final signalTime = signal.signalTime;
    final timeAgo = _getTimeAgo(signalTime);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'Latest Signal',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          timeAgo,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[500],
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
  
  Widget _buildSignalDetails(BuildContext context, Signal signal) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildDetailItem('Entry', '\$${signal.entryPrice.toStringAsFixed(2)}'),
              _buildDetailItem('TP', '\$${signal.tpPrice?.toStringAsFixed(2) ?? 'N/A'}'),
              _buildDetailItem('SL', '\$${signal.slPrice?.toStringAsFixed(2) ?? 'N/A'}'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatusChip(context, signal.status),
              if (signal.pnlPercent != null)
                Text(
                  'P&L: ${signal.pnlPercent!.toStringAsFixed(2)}%',
                  style: TextStyle(
                    color: signal.pnlPercent! >= 0 ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildDetailItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
  
  Widget _buildStatusChip(BuildContext context, String status) {
    Color color;
    String text;
    
    switch (status) {
      case 'OPEN':
        color = Colors.blue;
        text = 'Running';
        break;
      case 'HIT_TP':
        color = Colors.green;
        text = 'Done';
        break;
      case 'HIT_SL':
        color = Colors.red;
        text = 'Fail';
        break;
      case 'CLOSED':
        color = Colors.grey;
        text = 'Expired';
        break;
      default:
        color = Colors.grey;
        text = status;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
  
  Signal? _getLatestSignal(List<Signal> signals, String symbol) {
    final coinSignals = signals.where((s) => s.symbol == symbol).toList();
    if (coinSignals.isEmpty) return null;
    
    coinSignals.sort((a, b) => 
        b.signalTime.compareTo(a.signalTime));
    
    return coinSignals.first;
  }
  
  bool _hasNewSignal(Signal? signal) {
    if (signal == null) return false;
    
    final signalTime = signal.signalTime;
    final now = DateTime.now();
    final difference = now.difference(signalTime);
    
    // Consider signal "new" if it's from the last 2 hours
    return difference.inHours < 2;
  }
  
  Color _getSignalColor(Signal? signal) {
    if (signal == null) return Colors.transparent;
    
    final isLong = signal.type == 'LONG';
    return isLong ? Colors.green : Colors.red;
  }
  
  String _getTimeAgo(DateTime signalTime) {
    final now = DateTime.now();
    final difference = now.difference(signalTime);
    
    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${difference.inDays}d ago';
    }
  }
}
