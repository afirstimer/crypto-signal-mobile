import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/coin.dart';
import '../providers/trading_provider.dart';
import '../utils/time_utils.dart';
import 'crypto_icon.dart';

class CoinCard extends StatelessWidget {
  final Coin coin;

  const CoinCard({
    super.key,
    required this.coin,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    
    return Consumer<TradingProvider>(
      builder: (context, provider, child) {
        final signalCount = provider.getSignalCountForCoin(coin.symbol);
        final hasSignals = signalCount > 0;
        
        return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              children: [
                // Coin Icon and Name
                CryptoIcon(
                  symbol: coin.symbol,
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        coin.symbol,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        coin.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: hasSignals 
                      ? Colors.blue.withOpacity(0.1)
                      : _getStatusColor(coin.signalStatus).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: hasSignals 
                        ? Colors.blue.withOpacity(0.3)
                        : _getStatusColor(coin.signalStatus).withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    hasSignals 
                      ? '📊 $signalCount signal${signalCount == 1 ? '' : 's'}'
                      : '${coin.signalStatusEmoji} ${coin.signalStatus}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: hasSignals 
                        ? Colors.blue
                        : _getStatusColor(coin.signalStatus),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Price Row
            Row(
              children: [
                Text(
                  'Price: ',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                Text(
                  formatter.format(coin.currentPrice),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  coin.statusEmoji,
                  style: const TextStyle(fontSize: 20),
                ),
              ],
            ),
            
            // Latest Signal (if exists)
            if (coin.latestSignal != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                  ),
                ),
                child: Column(
                  children: [
                    // Signal Header
                    Row(
                      children: [
                        Text(
                          coin.directionEmoji,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          coin.directionText,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: coin.latestSignal!.type == 'BUY' ? Colors.green : Colors.red,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          DateFormat('MMM dd, HH:mm').format(coin.latestSignal!.signalTime),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Entry, TP, SL
                    Row(
                      children: [
                        Expanded(
                          child: _buildPriceInfo(
                            'Entry',
                            formatter.format(coin.latestSignal!.entryPrice),
                            Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        if (coin.latestSignal!.tpPrice != null)
                          Expanded(
                            child: _buildPriceInfo(
                              'TP',
                              formatter.format(coin.latestSignal!.tpPrice!),
                              Colors.green,
                            ),
                          ),
                        if (coin.latestSignal!.slPrice != null)
                          Expanded(
                            child: _buildPriceInfo(
                              'SL',
                              formatter.format(coin.latestSignal!.slPrice!),
                              Colors.red,
                            ),
                          ),
                      ],
                    ),
                    
                    // P&L (if available)
                    if (coin.latestSignal!.pnlPercent != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: coin.isProfitable 
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: coin.isProfitable 
                              ? Colors.green.withOpacity(0.3)
                              : Colors.red.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          '${coin.isProfitable ? '+' : ''}${coin.latestSignal!.pnlPercent!.toStringAsFixed(2)}%',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: coin.isProfitable ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            
            // Last Updated - GMT+7 with relative time
            const SizedBox(height: 8),
            Text(
              'Updated: ${TimeUtils.getRelativeTime(coin.lastUpdated)}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
        );
      },
    );
  }

  Widget _buildPriceInfo(String label, String value, Color color) {
    return Builder(
      builder: (context) => Column(
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Running':
        return Colors.orange;
      case 'Hit TP':
        return Colors.green;
      case 'Hit SL':
        return Colors.red;
      case 'Expired':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}
