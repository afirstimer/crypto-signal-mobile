import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import '../providers/trading_provider.dart';
import '../widgets/coin_card.dart';
import '../widgets/enhanced_coin_card.dart';
import '../widgets/notification_bell.dart';
import '../widgets/crypto_icon.dart';
import '../services/api_service.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final RefreshController _refreshController = RefreshController(initialRefresh: false);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TradingProvider>().refreshAll();
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  void _onRefresh() async {
    await context.read<TradingProvider>().refreshAll();
    _refreshController.refreshCompleted();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Watchlist'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        automaticallyImplyLeading: false, // Remove back button since it's a tab
        actions: [
          const NotificationBell(),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _refreshPrices();
            },
            tooltip: 'Refresh Prices',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              _showAddCoinDialog();
            },
            tooltip: 'Add Coin',
          ),
        ],
      ),
      body: Consumer<TradingProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.watchlistCoins.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    provider.error!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.refreshAll(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          // Show backend unavailable message
          if (!ApiService.isBackendAvailable) {
            return _buildBackendUnavailableState();
          }

          return SmartRefresher(
            controller: _refreshController,
            onRefresh: _onRefresh,
            child: provider.watchlistCoins.isEmpty
                ? _buildEmptyState()
                : Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: provider.watchlistCoins.length,
                          itemBuilder: (context, index) {
                            final coin = provider.watchlistCoins[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: EnhancedCoinCard(coin: coin),
                            );
                          },
                        ),
                      ),
                      // Run Strategy Button
                      Container(
                        padding: const EdgeInsets.all(16),
                        child: ElevatedButton.icon(
                          onPressed: () => _executeStrategy(),
                          icon: const Icon(Icons.psychology),
                          label: const Text('Smart Signals'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green[600],
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 48),
                            elevation: 4,
                            shadowColor: Colors.green.withOpacity(0.3),
                          ),
                        ),
                      ),
                    ],
                  ),
          );
        },
      ),
      floatingActionButton: Consumer<TradingProvider>(
        builder: (context, provider, child) {
          // Count recent signals
          final now = DateTime.now();
          final yesterday = now.subtract(const Duration(hours: 24));
          final recentSignals = provider.signals.where((signal) {
            final signalTime = signal.signalTime;
            return signalTime.isAfter(yesterday);
          }).length;
          
          return FloatingActionButton.extended(
            onPressed: () {
              // Show notifications modal
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                builder: (context) => DraggableScrollableSheet(
                  initialChildSize: 0.6,
                  minChildSize: 0.3,
                  maxChildSize: 0.9,
                  builder: (context, scrollController) => Container(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Handle bar
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Recent Signals',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '$recentSignals signals',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        // Signals list
                        Expanded(
                          child: recentSignals == 0
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.notifications_none,
                                        size: 64,
                                        color: Colors.grey[400],
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No recent signals',
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : ListView.builder(
                                  controller: scrollController,
                                  itemCount: provider.signals.length,
                                  itemBuilder: (context, index) {
                                    final signal = provider.signals[index];
                                    return _buildSignalItem(context, signal);
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
            icon: const Icon(Icons.notifications),
            label: Text('$recentSignals'),
            backgroundColor: recentSignals > 0 ? Colors.orange : Colors.blue,
          );
        },
      ),
    );
  }

  Widget _buildBackendUnavailableState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'Backend Not Available',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'The trading bot backend is not running. The app is showing demo data.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceVariant,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    'To connect to your backend:',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '1. Deploy your trading bot to a cloud service\n2. Update the API URL in the code\n3. Restart the app',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.read<TradingProvider>().refreshAll(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry Connection'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.trending_up,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No Coins in Watchlist',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add coins to start monitoring their trading signals',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _showAddCoinDialog(),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Coin'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _executeStrategy(),
                  icon: const Icon(Icons.psychology),
                  label: const Text('Smart Signals'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shadowColor: Colors.green.withOpacity(0.3),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddCoinDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Coin to Watchlist'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Select a coin to add to your watchlist:'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                _buildCoinChip('BTC', 'Bitcoin'),
                _buildCoinChip('ETH', 'Ethereum'),
                _buildCoinChip('ADA', 'Cardano'),
                _buildCoinChip('SOL', 'Solana'),
                _buildCoinChip('DOT', 'Polkadot'),
                _buildCoinChip('MATIC', 'Polygon'),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  Widget _buildCoinChip(String symbol, String name) {
    return ActionChip(
      avatar: CryptoIcon(
        symbol: symbol,
        size: 20,
      ),
      label: Text(symbol),
      onPressed: () {
        context.read<TradingProvider>().addCoinToWatchlist(symbol, name);
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$symbol added to watchlist'),
            backgroundColor: Colors.green,
          ),
        );
      },
    );
  }

  Future<void> _refreshPrices() async {
    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text('Refreshing prices...'),
            ],
          ),
        ),
      );

      // Refresh prices for all watchlist coins
      await context.read<TradingProvider>().refreshAll();
      
      // Close loading dialog
      if (mounted) Navigator.of(context).pop();
      
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Prices refreshed successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
      
    } catch (e) {
      // Close loading dialog
      if (mounted) Navigator.of(context).pop();
      
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to refresh prices: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _executeStrategy() async {
    try {
      // Get watchlist coins
      final provider = context.read<TradingProvider>();
      final watchlistCoins = provider.watchlistCoins.map((coin) => coin.symbol).toList();
      
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 16),
              Text('Analyzing market data for ${watchlistCoins.join(', ')}...'),
            ],
          ),
        ),
      );

      // Execute strategy for watchlist coins
      await ApiService.runStrategy(watchlistCoins: watchlistCoins);
      
      // Close loading dialog
      if (mounted) Navigator.of(context).pop();
      
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Smart analysis completed for ${watchlistCoins.join(', ')}!'),
          backgroundColor: Colors.green,
        ),
        );
      }
      
      // Trigger notification and refresh data
      await context.read<TradingProvider>().handleStrategyExecutionNotification();
      
    } catch (e) {
      // Close loading dialog
      if (mounted) Navigator.of(context).pop();
      
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to execute smart analysis: $e'),
          backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  Widget _buildSignalItem(BuildContext context, signal) {
    final isLong = signal.type == 'LONG';
    final signalTime = DateTime.parse(signal.signalTime);
    final timeAgo = _getTimeAgo(signalTime);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isLong ? Colors.green[50] : Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isLong ? Colors.green[200]! : Colors.red[200]!,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Signal type icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isLong ? Colors.green[100] : Colors.red[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isLong ? Icons.trending_up : Icons.trending_down,
              color: isLong ? Colors.green[700] : Colors.red[700],
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          
          // Signal details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      signal.symbol,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isLong ? Colors.green[600] : Colors.red[600],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        signal.type,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Entry: \$${signal.entryPrice.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  timeAgo,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),
          
          // Status indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getStatusColor(signal.status),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _getStatusText(signal.status),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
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
  
  Color _getStatusColor(String status) {
    switch (status) {
      case 'OPEN':
        return Colors.blue;
      case 'HIT_TP':
        return Colors.green;
      case 'HIT_SL':
        return Colors.red;
      case 'CLOSED':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
  
  String _getStatusText(String status) {
    switch (status) {
      case 'OPEN':
        return 'Running';
      case 'HIT_TP':
        return 'Done';
      case 'HIT_SL':
        return 'Fail';
      case 'CLOSED':
        return 'Expired';
      default:
        return status;
    }
  }
}
