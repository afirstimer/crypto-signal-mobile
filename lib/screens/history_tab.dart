import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import '../providers/trading_provider.dart';
import '../widgets/signal_card.dart';
import '../widgets/crypto_icon.dart';
import '../utils/time_utils.dart';
import '../models/signal.dart';

class HistoryTab extends StatefulWidget {
  const HistoryTab({super.key});

  @override
  State<HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<HistoryTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  
  String _selectedTimeFilter = 'Today';
  Set<String> _selectedStatusFilters = {'Running', 'Done', 'Fail', 'Expired'};
  Set<String> _selectedCoinFilters = {'BTC', 'ETH', 'SOL'};
  Map<String, bool> _expandedDates = {};

  // Panel expansion states
  bool _isActivePanelExpanded = true;  // Active panel expanded by default
  bool _isClosedPanelExpanded = false; // Closed panel collapsed by default
  bool _isFilterPanelExpanded = false; // Filter panel collapsed by default

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TradingProvider>().refreshAll();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  void _onRefresh() async {
    try {
      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Refreshing signals from Supabase...'),
            duration: Duration(seconds: 2),
          ),
        );
      }
      
      // Refresh all data from Supabase
      await context.read<TradingProvider>().refreshAll();
      
      // Complete the refresh
      _refreshController.refreshCompleted();
      
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Signals refreshed successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      // Handle error
      _refreshController.refreshFailed();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to refresh: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  List<Signal> _getFilteredSignals() {
    final provider = context.read<TradingProvider>();
    List<Signal> signals = provider.signals;

    // Filter by direction
    if (_tabController.index == 0) {
      signals = signals.where((s) => s.type == 'BUY').toList();
    } else {
      signals = signals.where((s) => s.type == 'SELL').toList();
    }

    // Filter by status
    signals = signals.where((signal) {
      String status = _getSignalStatus(signal);
      return _selectedStatusFilters.contains(status);
    }).toList();

    // Filter by coin
    signals = signals.where((signal) {
      return _selectedCoinFilters.contains(signal.symbol);
    }).toList();

    // Filter by time
    if (_selectedTimeFilter != 'All') {
    final now = DateTime.now();
    signals = signals.where((signal) {
      final signalDate = DateTime(signal.signalTime.year, signal.signalTime.month, signal.signalTime.day);
      final today = DateTime(now.year, now.month, now.day);
      final yesterday = today.subtract(const Duration(days: 1));
      
      switch (_selectedTimeFilter) {
        case 'Today':
          return signalDate.isAtSameMomentAs(today);
        case 'Yesterday':
          return signalDate.isAtSameMomentAs(yesterday);
        case 'Week':
          return now.difference(signal.signalTime).inDays <= 7;
        case 'Month':
          return now.difference(signal.signalTime).inDays <= 30;
        default:
          return true;
      }
    }).toList();
    }
    
    // Sort by newest first
    signals.sort((a, b) => b.signalTime.compareTo(a.signalTime));

    return signals;
  }

  String _getSignalStatus(Signal signal) {
    // Handle both old and new status formats
    switch (signal.status.toUpperCase()) {
      case 'OPEN':
      case 'RUNNING':
        return 'Running';
      case 'HIT_TP':
      case 'TP_HIT':
      case 'DONE':
        return 'Done';
      case 'SL_HIT':
      case 'HIT_SL':
      case 'FAIL':
        return 'Fail';
      case 'CLOSED':
      case 'EXPIRED':
        return 'Expired';
      default:
        // If status is unknown, check if it's a completed signal
        if (signal.status.toLowerCase().contains('done') || 
            signal.status.toLowerCase().contains('hit') ||
            signal.status.toLowerCase().contains('fail')) {
          return 'Done'; // Default to Done for completed signals
        }
        return 'Running'; // Default to Running for unknown statuses
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        automaticallyImplyLeading: false, // Remove back button since it's a tab
        bottom: TabBar(
          controller: _tabController,
          onTap: (index) => setState(() {}),
          tabs: const [
            Tab(text: 'Long'),
            Tab(text: 'Short'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _onRefresh,
            tooltip: 'Refresh signals from Supabase',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // Filter is now inline, no dialog needed
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Use the filter panel below to adjust filters'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            tooltip: 'Filter signals',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onRefresh,
        tooltip: 'Refresh signals from Supabase',
        child: const Icon(Icons.refresh),
      ),
      body: Column(
        children: [
          // Modern Filter Bar
          _buildModernFilterBar(),
          // Summary Bar
          _buildSummaryBar(),
          // Signals List
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSignalsList(),
                _buildSignalsList(),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildSummaryBar() {
    return Consumer<TradingProvider>(
      builder: (context, provider, child) {
        final filteredSignals = _getFilteredSignals();
        final totalSignals = filteredSignals.length;
        final winCount = filteredSignals.where((s) => _getSignalStatus(s) == 'Done' && s.pnlPercent != null && s.pnlPercent! > 0).length;
        final lossCount = filteredSignals.where((s) => _getSignalStatus(s) == 'Done' && s.pnlPercent != null && s.pnlPercent! <= 0).length;
        final runningCount = filteredSignals.where((s) => _getSignalStatus(s) == 'Running').length;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              if (provider.isLoading) ...[
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 8),
                Text(
                  'Refreshing signals...',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ] else ...[
                Icon(
                  Icons.analytics,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  '${_selectedTimeFilter} Summary: ',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '$totalSignals signals',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(width: 8),
                if (winCount > 0) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$winCount Win',
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                if (lossCount > 0) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$lossCount Loss',
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                if (runningCount > 0) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '$runningCount Running',
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildSignalsList() {
    return Consumer<TradingProvider>(
      builder: (context, provider, child) {
        final filteredSignals = _getFilteredSignals();

        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (filteredSignals.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.history,
                  size: 64,
                  color: Theme.of(context).colorScheme.outline,
                ),
                const SizedBox(height: 16),
                Text(
                  'No Signals Found',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Try adjusting your filters or check back later',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.outline,
                  ),
                ),
              ],
            ),
          );
        }

        return SmartRefresher(
          controller: _refreshController,
          onRefresh: _onRefresh,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _buildTwoPanelLayout(filteredSignals),
          ),
        );
      },
    );
  }

  Widget _buildTwoPanelLayout(List<Signal> signals) {
    // Separate signals into active and closed
    final activeSignals = signals.where((signal) {
      final status = _getSignalStatus(signal);
      print('🔍 Signal ${signal.id} (${signal.symbol}): DB status="${signal.status}" -> Display status="$status"');
      return status == 'Running';
    }).toList();
    
    final closedSignals = signals.where((signal) {
      final status = _getSignalStatus(signal);
      return status == 'Done' || status == 'Fail' || status == 'Expired';
    }).toList();
    
    print('📊 Panel counts: Active=${activeSignals.length}, Closed=${closedSignals.length}');
    
    return Column(
      children: [
        // Active Signals Panel
        _buildSignalPanel(
          title: 'Active Signals',
          icon: Icons.play_circle_outline,
          color: Colors.blue,
          signals: activeSignals,
          isExpanded: _isActivePanelExpanded,
          onToggle: () => setState(() => _isActivePanelExpanded = !_isActivePanelExpanded),
          isEmptyMessage: 'No active signals',
          isEmptySubtitle: 'Running signals will appear here',
        ),
        
        const SizedBox(height: 16),
        
        // Closed Signals Panel
        _buildSignalPanel(
          title: 'Closed Signals',
          icon: Icons.check_circle_outline,
          color: Colors.grey,
          signals: closedSignals,
          isExpanded: _isClosedPanelExpanded,
          onToggle: () => setState(() => _isClosedPanelExpanded = !_isClosedPanelExpanded),
          isEmptyMessage: 'No closed signals',
          isEmptySubtitle: 'Completed signals will appear here',
          isClosedPanel: true,
        ),
      ],
    );
  }
  
  Widget _buildSignalPanel({
    required String title,
    required IconData icon,
    required Color color,
    required List<Signal> signals,
    required bool isExpanded,
    required VoidCallback onToggle,
    required String isEmptyMessage,
    required String isEmptySubtitle,
    bool isClosedPanel = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
          child: Column(
            children: [
          // Panel Header
          InkWell(
            onTap: onToggle,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                children: [
                  Icon(icon, color: color, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                            color: color,
                  ),
                ),
                    Text(
                          '${signals.length} signals${!isExpanded ? ' (tap to expand)' : ''}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: color.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Performance summary for closed signals
                  if (isClosedPanel && signals.isNotEmpty) _buildPerformanceSummary(signals),
                    const SizedBox(width: 8),
                    Icon(
                      isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: color,
                    ),
                  ],
                ),
            ),
          ),
          
          // Panel Content
          if (isExpanded) ...[
            if (signals.isEmpty)
              _buildEmptyState(isEmptyMessage, isEmptySubtitle, icon, color)
            else
              _buildSignalsInPanel(signals, isClosedPanel),
          ],
        ],
      ),
    );
  }
  
  Widget _buildPerformanceSummary(List<Signal> signals) {
    final doneCount = signals.where((s) => _getSignalStatus(s) == 'Done').length;
    final failCount = signals.where((s) => _getSignalStatus(s) == 'Fail').length;
    final totalCount = signals.length;
    final winRate = totalCount > 0 ? (doneCount / totalCount * 100).round() : 0;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '$winRate%',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: Colors.green,
            ),
          ),
          Text(
            'Win Rate',
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildEmptyState(String message, String subtitle, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            icon,
            size: 48,
            color: color.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: color.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSignalsInPanel(List<Signal> signals, bool isClosedPanel) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.6, // Limit height
      ),
      child: ListView.builder(
        shrinkWrap: true,
        physics: const ClampingScrollPhysics(),
        itemCount: signals.length,
        itemBuilder: (context, index) {
          final signal = signals[index];
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SignalCard(
              signal: signal,
              onDelete: () => _deleteSignal(signal.id),
              isClosedPanel: isClosedPanel,
            ),
          );
        },
      ),
    );
  }

  Widget _buildGroupedSignalsList(List<Signal> signals) {
    // Show all signals in a simple list, sorted by newest first
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: signals.length,
      itemBuilder: (context, index) {
        final signal = signals[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: SignalCard(
            signal: signal,
            onDelete: () => _deleteSignal(signal.id),
          ),
        );
      },
    );
  }

  Future<void> _deleteSignal(int signalId) async {
    try {
      final success = await context.read<TradingProvider>().deleteSignal(signalId);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Signal deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to delete signal'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting signal: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _formatDateKey(DateTime date) {
    // Convert to GMT+7 for date grouping
    final gmt7Date = TimeUtils.toGMT7(date);
    return '${gmt7Date.year}-${gmt7Date.month.toString().padLeft(2, '0')}-${gmt7Date.day.toString().padLeft(2, '0')}';
  }

  String _formatDateHeader(String dateKey) {
    final date = DateTime.parse(dateKey);
    final now = DateTime.now();
    final gmt7Now = TimeUtils.toGMT7(now);
    final today = DateTime(gmt7Now.year, gmt7Now.month, gmt7Now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final signalDate = DateTime(date.year, date.month, date.day);

    if (signalDate.isAtSameMomentAs(today)) {
      return 'Today';
    } else if (signalDate.isAtSameMomentAs(yesterday)) {
      return 'Yesterday';
    } else {
      return TimeUtils.getFormattedDate(DateTime.parse(dateKey));
    }
  }

  Widget _buildModernFilterBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Filter Header (Clickable to toggle)
          InkWell(
            onTap: () => setState(() => _isFilterPanelExpanded = !_isFilterPanelExpanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.filter_alt,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Filters',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${_getActiveFilterCount()}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      if (_isFilterPanelExpanded)
                        TextButton(
                          onPressed: _clearAllFilters,
                          child: Text(
                            'Clear All',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const SizedBox(width: 8),
                      Icon(
                        _isFilterPanelExpanded ? Icons.expand_less : Icons.expand_more,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Filter Content (Collapsible)
          if (_isFilterPanelExpanded) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
                  // Time Filter - Single Row
                  _buildFilterSection(
                    'Time',
                    Icons.schedule,
                    _buildTimeFilter(),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Status Filter - Wrap
                  _buildFilterSection(
                    'Status',
                    Icons.flag,
                    _buildStatusFilter(),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Coin Filter - Wrap
                  _buildFilterSection(
                    'Coins',
                    Icons.monetization_on,
                    _buildCoinFilter(),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
  
  Widget _buildFilterSection(String title, IconData icon, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
          ),
        ],
      ),
        const SizedBox(height: 8),
        content,
      ],
    );
  }
  
  Widget _buildTimeFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          'Today',
          'Yesterday', 
          'Week',
          'Month',
          'All'
        ].map((time) {
          final isSelected = _selectedTimeFilter == time;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(time),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedTimeFilter = time;
                });
              },
              selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              checkmarkColor: Theme.of(context).colorScheme.primary,
            ),
          );
        }).toList(),
      ),
    );
  }
  
  Widget _buildStatusFilter() {
    final statusOptions = {
      'Running': Colors.blue,
      'Done': Colors.green,
      'Fail': Colors.red,
      'Expired': Colors.grey,
    };
    
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: statusOptions.entries.map((entry) {
        final status = entry.key;
        final color = entry.value;
        final isSelected = _selectedStatusFilters.contains(status);
        
        return FilterChip(
          label: Text(status),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _selectedStatusFilters.add(status);
              } else {
                _selectedStatusFilters.remove(status);
              }
            });
          },
          selectedColor: color.withOpacity(0.2),
          checkmarkColor: color,
          avatar: isSelected ? Icon(
            Icons.check,
            size: 16,
            color: color,
          ) : null,
        );
      }).toList(),
    );
  }
  
  Widget _buildCoinFilter() {
    final coinOptions = {
      'BTC': Colors.orange,
      'ETH': Colors.blue,
      'SOL': Colors.purple,
    };
    
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: coinOptions.entries.map((entry) {
        final coin = entry.key;
        final color = entry.value;
        final isSelected = _selectedCoinFilters.contains(coin);
        
        return FilterChip(
          avatar: CryptoIcon(
            symbol: coin,
            size: 16,
          ),
          label: Text(coin),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _selectedCoinFilters.add(coin);
              } else {
                _selectedCoinFilters.remove(coin);
              }
            });
          },
          selectedColor: color.withOpacity(0.2),
          checkmarkColor: color,
        );
      }).toList(),
    );
  }
  
  void _clearAllFilters() {
    setState(() {
      _selectedTimeFilter = 'All';
      _selectedStatusFilters = {'Running', 'Done', 'Fail', 'Expired'};
      _selectedCoinFilters = {'BTC', 'ETH', 'SOL'};
    });
  }
  
  int _getActiveFilterCount() {
    int count = 0;
    
    // Count non-default time filter
    if (_selectedTimeFilter != 'All') count++;
    
    // Count non-default status filters
    if (_selectedStatusFilters.length != 4) count++;
    
    // Count non-default coin filters
    if (_selectedCoinFilters.length != 3) count++;
    
    return count;
  }
}

