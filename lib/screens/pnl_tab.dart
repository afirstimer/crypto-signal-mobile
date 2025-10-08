import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/trading_provider.dart';
import '../services/api_service.dart';

class PnLTab extends StatefulWidget {
  const PnLTab({super.key});

  @override
  State<PnLTab> createState() => _PnLTabState();
}

class _PnLTabState extends State<PnLTab> {
  String _selectedTimeRange = 'Week';
  Map<String, dynamic>? _pnlData;
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPnLData();
    });
  }

  Future<void> _loadPnLData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      Map<String, dynamic>? data;
      final now = DateTime.now();
      
      switch (_selectedTimeRange) {
        case 'Day':
          final dateStr = DateFormat('yyyy-MM-dd').format(now);
          data = await ApiService.getDailyPnLReport(dateStr);
          break;
        case 'Week':
          final weekStart = now.subtract(Duration(days: now.weekday - 1));
          final weekStartStr = DateFormat('yyyy-MM-dd').format(weekStart);
          data = await ApiService.getWeeklyPnLReport(weekStartStr);
          break;
        case 'Month':
          final monthYear = DateFormat('yyyy-MM').format(now);
          data = await ApiService.getMonthlyPnLReport(monthYear);
          break;
      }

      setState(() {
        _pnlData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _onTimeRangeChanged(String newRange) {
    setState(() {
      _selectedTimeRange = newRange;
    });
    _loadPnLData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PnL Summary'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        automaticallyImplyLeading: false, // Remove back button since it's a tab
        actions: [
          PopupMenuButton<String>(
            onSelected: _onTimeRangeChanged,
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'Day', child: Text('Day')),
              const PopupMenuItem(value: 'Week', child: Text('Week')),
              const PopupMenuItem(value: 'Month', child: Text('Month')),
            ],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_selectedTimeRange),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 64, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text('Error loading PnL data', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(_error!, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadPnLData,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_pnlData == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.analytics, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('No PnL data available', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Generate some signals to see PnL reports', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadPnLData,
              child: const Text('Refresh'),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Statistics Section
          _buildStatisticsCard(),
          
          const SizedBox(height: 16),
          
          // Performance Section
          _buildPerformanceCard(),
          
          const SizedBox(height: 16),
          
          // Best/Worst Coins Section
          _buildCoinsCard(),
        ],
      ),
    );
  }

  Widget _buildStatisticsCard() {
    final totalSignals = _pnlData!['total_signals'] ?? 0;
    final wins = _pnlData!['wins'] ?? 0;
    final losses = _pnlData!['losses'] ?? 0;
    final expired = _pnlData!['expired'] ?? 0;
    final winRate = _pnlData!['win_rate'] ?? 0.0;
    final totalPnlPercent = _pnlData!['total_pnl_percent'] ?? 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Statistics',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Total Signals',
                    totalSignals.toString(),
                    Icons.trending_up,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Win Rate',
                    '${winRate.toStringAsFixed(1)}%',
                    Icons.flag,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Wins',
                    wins.toString(),
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Losses',
                    losses.toString(),
                    Icons.cancel,
                    Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Net P&L',
                    '${totalPnlPercent >= 0 ? '+' : ''}${totalPnlPercent.toStringAsFixed(2)}%',
                    Icons.analytics,
                    totalPnlPercent >= 0 ? Colors.green : Colors.red,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Avg P&L',
                    '${(totalPnlPercent / (wins + losses)).toStringAsFixed(2)}%',
                    Icons.trending_flat,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceCard() {
    final totalPnlPercent = _pnlData!['total_pnl_percent'] ?? 0.0;
    final totalPnlAmount = _pnlData!['total_pnl_amount'] ?? 0.0;
    final isPositive = totalPnlPercent >= 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Performance',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Total PnL %',
                    '${totalPnlPercent.toStringAsFixed(2)}%',
                    isPositive ? Icons.trending_up : Icons.trending_down,
                    isPositive ? Colors.green : Colors.red,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Total PnL \$',
                    '\$${totalPnlAmount.toStringAsFixed(2)}',
                    isPositive ? Icons.attach_money : Icons.money_off,
                    isPositive ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCoinsCard() {
    final bestCoin = _pnlData!['best_coin'];
    final worstCoin = _pnlData!['worst_coin'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Top Performers',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Best Coin',
                    bestCoin ?? 'N/A',
                    Icons.star,
                    Colors.green,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Worst Coin',
                    worstCoin ?? 'N/A',
                    Icons.warning,
                    Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartsCard(Map<String, dynamic> summary) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Performance Charts',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            
            // Wins vs Losses Chart Placeholder
            Text(
              'Wins vs Losses',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.bar_chart,
                      size: 48,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Chart Placeholder',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                    Text(
                      'Wins: ${summary['tpCount']} | Losses: ${summary['slCount']}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Equity Curve Chart Placeholder
            Text(
              'Equity Curve',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.trending_up,
                      size: 48,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Chart Placeholder',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                    Text(
                      'Net P&L: ${summary['totalPnl'].toStringAsFixed(2)}%',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickSummaryCard(List<dynamic> coins) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Summary',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            
            // Best and Worst Coins
            Row(
              children: [
                Expanded(
                  child: _buildCoinSummary(
                    'Best This Week',
                    'BTC',
                    '70%',
                    Colors.green,
                    Icons.trending_up,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildCoinSummary(
                    'Worst This Week',
                    'ETH',
                    '40%',
                    Colors.red,
                    Icons.trending_down,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Recent Performance
            Text(
              'Recent Performance',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _buildPerformanceIndicator('Today', '+2.5%', Colors.green),
            _buildPerformanceIndicator('This Week', '+8.3%', Colors.green),
            _buildPerformanceIndicator('This Month', '+15.7%', Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, [Color? color]) {
    return Container(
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
          Icon(
            icon,
            color: color ?? Theme.of(context).colorScheme.primary,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCoinSummary(String title, String coin, String performance, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            coin,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            performance,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceIndicator(String period, String performance, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(period),
          Text(
            performance,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

}
