import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/signal.dart';

class SignalListTile extends StatelessWidget {
  final Signal signal;

  const SignalListTile({
    super.key,
    required this.signal,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  signal.statusEmoji,
                  style: const TextStyle(fontSize: 20),
                ),
                const SizedBox(width: 8),
                Text(
                  signal.typeDisplay,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: signal.type == 'BUY' ? Colors.green : Colors.red,
                  ),
                ),
                const Spacer(),
                Text(
                  signal.status,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.attach_money,
                  size: 16,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(width: 4),
                Text(
                  'Entry: ${formatter.format(signal.entryPrice)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (signal.exitPrice != null) ...[
                  const SizedBox(width: 16),
                  Text(
                    'Exit: ${formatter.format(signal.exitPrice!)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ],
            ),
            if (signal.tpPrice != null || signal.slPrice != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  if (signal.tpPrice != null) ...[
                    Icon(
                      Icons.trending_up,
                      size: 16,
                      color: Colors.green,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'TP: ${formatter.format(signal.tpPrice!)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                  if (signal.slPrice != null) ...[
                    Icon(
                      Icons.trending_down,
                      size: 16,
                      color: Colors.red,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'SL: ${formatter.format(signal.slPrice!)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.red,
                      ),
                    ),
                  ],
                ],
              ),
            ],
            if (signal.pnlPercent != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: signal.isProfit 
                    ? Colors.green.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: signal.isProfit 
                      ? Colors.green.withOpacity(0.3)
                      : Colors.red.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  '${signal.isProfit ? '+' : ''}${signal.pnlPercent!.toStringAsFixed(2)}%',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: signal.isProfit ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 14,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM dd, HH:mm').format(signal.signalTime),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                if (signal.exitTime != null) ...[
                  const SizedBox(width: 16),
                  Text(
                    'Closed: ${DateFormat('MMM dd, HH:mm').format(signal.exitTime!)}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

