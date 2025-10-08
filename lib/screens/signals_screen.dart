import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import '../providers/trading_provider.dart';
import '../widgets/signal_list_tile.dart';
import '../models/signal.dart';

class SignalsScreen extends StatefulWidget {
  const SignalsScreen({super.key});

  @override
  State<SignalsScreen> createState() => _SignalsScreenState();
}

class _SignalsScreenState extends State<SignalsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final RefreshController _refreshController = RefreshController(initialRefresh: false);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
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
    await context.read<TradingProvider>().refreshAll();
    _refreshController.refreshCompleted();
  }

  Widget _buildSignalsList(List<Signal> signals) {
    if (signals.isEmpty) {
      return Center(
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
              'No signals found',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Signals will appear here when the bot detects trading opportunities',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: signals.length,
      itemBuilder: (context, index) {
        final signal = signals[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SignalListTile(signal: signal),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trading Signals'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'All', icon: Icon(Icons.list)),
            Tab(text: 'Open', icon: Icon(Icons.trending_up)),
            Tab(text: 'Closed', icon: Icon(Icons.check_circle)),
          ],
        ),
      ),
      body: Consumer<TradingProvider>(
        builder: (context, provider, child) {
          return TabBarView(
            controller: _tabController,
            children: [
              // All Signals
              SmartRefresher(
                controller: _refreshController,
                onRefresh: _onRefresh,
                child: _buildSignalsList(provider.signals),
              ),
              // Open Signals
              SmartRefresher(
                controller: _refreshController,
                onRefresh: _onRefresh,
                child: _buildSignalsList(provider.openSignals),
              ),
              // Closed Signals
              SmartRefresher(
                controller: _refreshController,
                onRefresh: _onRefresh,
                child: _buildSignalsList(provider.closedSignals),
              ),
            ],
          );
        },
      ),
    );
  }
}

