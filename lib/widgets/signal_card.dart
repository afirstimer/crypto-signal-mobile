import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/signal.dart';
import '../utils/time_utils.dart';
import 'crypto_icon.dart';

class SignalCard extends StatefulWidget {
  final Signal signal;
  final VoidCallback? onDelete;
  final bool isClosedPanel;

  const SignalCard({
    super.key,
    required this.signal,
    this.onDelete,
    this.isClosedPanel = false,
  });

  @override
  State<SignalCard> createState() => _SignalCardState();
}

class _SignalCardState extends State<SignalCard> {
  String? _manualStatus;
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final currentStatus = _manualStatus ?? widget.signal.status;
    final isDoneOrFail = currentStatus == 'Done' || currentStatus == 'Fail' || 
                        currentStatus == 'HIT_TP' || currentStatus == 'HIT_SL';
    
    // Auto-collapse Done/Fail signals only if not in closed panel
    if (isDoneOrFail && _isExpanded && !widget.isClosedPanel) {
      _isExpanded = false;
    }
    
    // In closed panel, show expanded by default
    if (widget.isClosedPanel && !_isExpanded) {
      _isExpanded = true;
    }
    
    return Card(
      elevation: widget.isClosedPanel ? 1 : 2,
      color: widget.isClosedPanel ? Colors.grey[50] : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row (Clickable for Done/Fail signals)
            GestureDetector(
              onTap: isDoneOrFail ? () {
                setState(() {
                  _isExpanded = !_isExpanded;
                });
              } : null,
              child: Row(
                children: [
                  // Coin Icon
                  CryptoIcon(
                    symbol: widget.signal.symbol,
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  // Coin Name and Direction
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Coin Name
                        Text(
                          _getCoinName(widget.signal.symbol),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                            decoration: isDoneOrFail ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        const SizedBox(height: 2),
                        // Direction
                        Text(
                          widget.signal.typeDisplay,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: widget.signal.type == 'BUY' ? Colors.green : Colors.red,
                            decoration: isDoneOrFail ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Time - Human readable relative time
                  Text(
                    TimeUtils.getRelativeTime(widget.signal.signalTime),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                      decoration: isDoneOrFail ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Expand/Collapse button for Done/Fail signals
                  if (isDoneOrFail)
                    Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Theme.of(context).colorScheme.outline,
                    )
                  else if (widget.onDelete != null)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, size: 20),
                      color: Colors.red,
                      onPressed: () => _showDeleteDialog(),
                      tooltip: 'Delete Signal',
                    ),
                ],
              ),
            ),
            
            // Expanded content (only show if expanded or not Done/Fail)
            if (_isExpanded || !isDoneOrFail) ...[
              const SizedBox(height: 12),
              
              // Price Information - Entry, TP, SL
              Row(
                children: [
                  Expanded(
                    child: _buildPriceInfo(
                      'Entry',
                      formatter.format(widget.signal.entryPrice),
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildPriceInfo(
                      'TP',
                      widget.signal.tpPrice != null ? formatter.format(widget.signal.tpPrice!) : 'N/A',
                      Colors.green,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildPriceInfo(
                      'SL',
                      widget.signal.slPrice != null ? formatter.format(widget.signal.slPrice!) : 'N/A',
                      Colors.red,
                    ),
                  ),
                ],
              ),
              
              if (widget.signal.exitPrice != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildPriceInfo(
                      'Exit',
                      formatter.format(widget.signal.exitPrice!),
                      Colors.orange,
                    ),
                  ],
                ),
              ],
              
              const SizedBox(height: 12),
              
              // Status and P&L Row
              Row(
                children: [
                  // Status Badge with emoji indicators
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Status emoji
                        Text(
                          _getStatusEmoji(currentStatus),
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(width: 4),
                        // Status text
                        Text(
                          _getStatusDisplayText(currentStatus),
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: _getStatusColor(currentStatus),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const Spacer(),
                  
                  // P&L (if available)
                  if (widget.signal.pnlPercent != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: widget.signal.isProfit 
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: widget.signal.isProfit 
                            ? Colors.green.withOpacity(0.3)
                            : Colors.red.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        '${widget.signal.isProfit ? '+' : ''}${widget.signal.pnlPercent!.toStringAsFixed(2)}%',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: widget.signal.isProfit ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
              
              // Manual Status Checkboxes (only for Running signals)
              if (!isDoneOrFail) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Manual Status:',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildStatusCheckbox('Running', '⏳'),
                          const SizedBox(width: 16),
                          _buildStatusCheckbox('Done', '✅'),
                          const SizedBox(width: 16),
                          _buildStatusCheckbox('Fail', '❌'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              
              // Date - GMT+7 formatted date
              const SizedBox(height: 8),
              Text(
                TimeUtils.getFormattedDate(widget.signal.signalTime),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.outline,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPriceInfo(String label, String value, Color color) {
    return Builder(
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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

  Widget _buildStatusCheckbox(String status, String emoji) {
    final isSelected = _manualStatus == status;
    return GestureDetector(
      onTap: () {
        setState(() {
          _manualStatus = isSelected ? null : status;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected 
            ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
            : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected 
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outline.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(width: 4),
            Text(
              status,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: isSelected 
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.outline,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getCoinName(String symbol) {
    switch (symbol) {
      case 'BTC':
        return 'Bitcoin';
      case 'ETH':
        return 'Ethereum';
      case 'SOL':
        return 'Solana';
      case 'ADA':
        return 'Cardano';
      case 'DOT':
        return 'Polkadot';
      case 'MATIC':
        return 'Polygon';
      default:
        return symbol;
    }
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Signal'),
        content: Text('Are you sure you want to delete this ${widget.signal.symbol} ${widget.signal.typeDisplay} signal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              widget.onDelete?.call();
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Running':
        return Colors.orange;
      case 'Done':
        return Colors.green;
      case 'Fail':
        return Colors.red;
      case 'Expired':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'Running':
        return 'Running';
      case 'Done':
        return 'Done';
      case 'Fail':
        return 'Fail';
      case 'Expired':
        return 'Expired';
      default:
        return 'Unknown';
    }
  }

  String _getStatusEmoji(String status) {
    switch (status) {
      case 'HIT_TP':
      case 'HIT_TP':
        return '🎉'; // Green celebration for TP hits
      case 'HIT_SL':
      case 'SL_HIT':
        return '😞'; // Red sad face for SL hits
      case 'EXPIRED':
        return '⏰'; // Orange clock for expired
      case 'OPEN':
      case 'Running':
        return '⏳'; // Blue hourglass for running
      case 'Done':
        return '✅'; // Green check for done
      case 'Fail':
        return '❌'; // Red X for fail
      default:
        return '❓'; // Question mark for unknown
    }
  }

  String _getStatusDisplayText(String status) {
    switch (status) {
      case 'HIT_TP':
      case 'HIT_TP':
        return 'TP HIT'; // Clear TP indicator
      case 'HIT_SL':
      case 'SL_HIT':
        return 'SL HIT'; // Clear SL indicator
      case 'EXPIRED':
        return 'EXPIRED';
      case 'OPEN':
      case 'Running':
        return 'RUNNING';
      case 'Done':
        return 'DONE';
      case 'Fail':
        return 'FAIL';
      default:
        return 'UNKNOWN';
    }
  }
}
