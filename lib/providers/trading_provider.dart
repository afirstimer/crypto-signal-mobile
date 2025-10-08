import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/signal.dart';
import '../models/bot_status.dart';
import '../models/report.dart';
import '../models/coin.dart';
import '../services/api_service.dart';
import '../services/notification_service.dart';
import '../services/signal_storage_service.dart';

class TradingProvider with ChangeNotifier {
  BotStatus? _botStatus;
  List<Signal> _signals = [];
  List<Coin> _watchlistCoins = [];
  Report? _dailyReport;
  Report? _weeklyReport;
  double _currentPrice = 0.0;
  bool _isLoading = false;
  String? _error;
  String? _fcmToken;
  bool _notificationsEnabled = true;

  // Getters
  BotStatus? get botStatus => _botStatus;
  List<Signal> get signals => _signals;
  List<Coin> get watchlistCoins => _watchlistCoins;
  Report? get dailyReport => _dailyReport;
  Report? get weeklyReport => _weeklyReport;
  double get currentPrice => _currentPrice;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get fcmToken => _fcmToken;
  bool get notificationsEnabled => _notificationsEnabled;

  // Error handling
  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  // Loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Initialize services
  Future<void> initialize() async {
    try {
      print('🔄 PROVIDER: Starting initialization...');
      
      // Initialize notification service
      print('🔄 PROVIDER: Initializing notification service...');
      await NotificationService().initialize();
      
      // Get FCM token
      print('🔄 PROVIDER: Getting FCM token...');
      _fcmToken = await NotificationService().getFCMToken();
      print('🔄 PROVIDER: FCM token: $_fcmToken');
      
      // Load stored signals
      print('🔄 PROVIDER: Loading stored signals...');
      await _loadStoredSignals();
      
      print('🔄 PROVIDER: Initialization complete');
      notifyListeners();
    } catch (e) {
      print('❌ PROVIDER: Initialization error: $e');
      _setError('Failed to initialize services: $e');
    }
  }

  // Refresh all data
  Future<void> refreshAll() async {
    print('🔄 PROVIDER: Starting refresh all data...');
    _setLoading(true);
    _clearError();

    try {
      // First, test the backend connection and log responses
      print('🔄 PROVIDER: Testing backend connection...');
      await ApiService.testBackendConnection();
      
      print('🔄 PROVIDER: Loading data in parallel...');
      await Future.wait([
        _loadBotStatus(),
        _loadCurrentPrice(),
        _loadRecentSignals(),
        _loadDailyReport(),
        _loadWatchlistCoins(),
        _loadStoredSignals(),
      ]);
      
      // Update prices for all watchlist coins
      print('🔄 PROVIDER: Updating coin prices...');
      await _updateAllCoinPrices();
    } catch (e) {
      _setError('Failed to refresh data: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Load bot status
  Future<void> _loadBotStatus() async {
    try {
      _botStatus = await ApiService.getBotStatus();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load bot status: $e');
    }
  }

  // Load current price
  Future<void> _loadCurrentPrice() async {
    try {
      _currentPrice = await ApiService.getCurrentPrice();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load current price: $e');
    }
  }

  // Load recent signals
  Future<void> _loadRecentSignals() async {
    try {
      print('🔄 PROVIDER: Loading recent signals from API...');
      _signals = await ApiService.getRecentSignals();
      print('🔄 PROVIDER: Loaded ${_signals.length} signals');
      if (_signals.isNotEmpty) {
        print('🔄 PROVIDER: First signal: id=${_signals[0].id}, type=${_signals[0].type}, status=${_signals[0].status}');
      }
      
      // Update watchlist coins with signal information
      _updateWatchlistWithSignals();
      
      notifyListeners();
    } catch (e) {
      print('❌ PROVIDER: Error loading signals: $e');
      _setError('Failed to load signals: $e');
    }
  }

  // Load daily report
  Future<void> _loadDailyReport() async {
    try {
      _dailyReport = await ApiService.getDailyReport();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load daily report: $e');
    }
  }

  // Load weekly report
  Future<void> loadWeeklyReport() async {
    try {
      _weeklyReport = await ApiService.getWeeklyReport();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load weekly report: $e');
    }
  }

  // Test telegram connection
  Future<bool> testTelegramConnection() async {
    try {
      return await ApiService.testTelegramConnection();
    } catch (e) {
      _setError('Failed to test telegram connection: $e');
      return false;
    }
  }

  // Send status update
  Future<bool> sendStatusUpdate() async {
    try {
      return await ApiService.sendStatusUpdate();
    } catch (e) {
      _setError('Failed to send status update: $e');
      return false;
    }
  }

  // Run strategy manually for watchlist coins
  Future<bool> runStrategy() async {
    try {
      // Get watchlist coins
      final watchlistCoins = _watchlistCoins.map((coin) => coin.symbol).toList();
      
      final result = await ApiService.runStrategy(watchlistCoins: watchlistCoins);
      if (result['status'] == 'success') {
        // Refresh data after running strategy
        await refreshAll();
        return true;
      }
      return false;
    } catch (e) {
      _setError('Failed to run strategy: $e');
      return false;
    }
  }

  // Delete signal from database
  Future<bool> deleteSignal(int signalId) async {
    try {
      final success = await ApiService.deleteSignal(signalId);
      if (success) {
        // Refresh data after deleting signal
        await refreshAll();
      }
      return success;
    } catch (e) {
      _setError('Failed to delete signal: $e');
      return false;
    }
  }

  // Check targets
  Future<bool> checkTargets() async {
    try {
      final success = await ApiService.checkTargets();
      if (success) {
        // Refresh data after checking targets
        await refreshAll();
      }
      return success;
    } catch (e) {
      _setError('Failed to check targets: $e');
      return false;
    }
  }

  // Get open signals only
  List<Signal> get openSignals {
    return _signals.where((signal) => signal.status == 'OPEN').toList();
  }

  // Get closed signals only
  List<Signal> get closedSignals {
    return _signals.where((signal) => signal.status == 'CLOSED' || 
                                   signal.status == 'HIT_TP' || 
                                   signal.status == 'SL_HIT').toList();
  }

  // Get recent signals (last 10)
  List<Signal> get recentSignals {
    return _signals.take(10).toList();
  }

  // Get profit/loss summary
  Map<String, dynamic> get pnlSummary {
    final closed = closedSignals;
    final totalSignals = closed.length;
    final tpCount = closed.where((s) => s.status == 'HIT_TP').length;
    final slCount = closed.where((s) => s.status == 'SL_HIT').length;
    final totalPnl = closed.fold(0.0, (sum, signal) => sum + (signal.pnlPercent ?? 0.0));
    
    return {
      'totalSignals': totalSignals,
      'tpCount': tpCount,
      'slCount': slCount,
      'winRate': totalSignals > 0 ? (tpCount / totalSignals) * 100 : 0.0,
      'totalPnl': totalPnl,
      'avgPnl': totalSignals > 0 ? totalPnl / totalSignals : 0.0,
    };
  }

  // Watchlist management
  Future<void> _loadWatchlistCoins() async {
    try {
      // Try to load from database first
      print('🔄 PROVIDER: Loading watchlist from database...');
      final dbWatchlist = await ApiService.getWatchlist();
      
      if (dbWatchlist.isNotEmpty) {
        // Load from database
        _watchlistCoins = dbWatchlist.map((data) {
          return Coin(
            symbol: data['symbol'] ?? '',
            name: data['name'] ?? data['symbol'] ?? '',
            currentPrice: (data['currentPrice'] ?? 0.0).toDouble(),
            status: data['status'] ?? 'WATCHING',
            lastUpdated: DateTime.now(),
          );
        }).toList();
        print('✅ PROVIDER: Loaded ${_watchlistCoins.length} coins from database: ${_watchlistCoins.map((c) => c.symbol).join(', ')}');
      } else {
        // Fallback to local storage
        print('⚠️ PROVIDER: No database watchlist, trying local storage...');
        final prefs = await SharedPreferences.getInstance();
        final coinsJson = prefs.getStringList('watchlist_coins') ?? [];
        
        if (coinsJson.isEmpty) {
          // Initialize with default coins if no saved data
          _watchlistCoins = _createDefaultWatchlistCoins();
          _saveWatchlistCoins(); // Save default coins locally
        } else {
          // Load from local storage
          _watchlistCoins = coinsJson.map((json) {
            final data = jsonDecode(json);
            return Coin(
              symbol: data['symbol'],
              name: data['name'],
              currentPrice: (data['currentPrice'] ?? 0.0).toDouble(),
              status: data['status'] ?? 'WATCHING',
              lastUpdated: DateTime.parse(data['lastUpdated']),
            );
          }).toList();
        }
        print('✅ PROVIDER: Loaded ${_watchlistCoins.length} coins from local storage: ${_watchlistCoins.map((c) => c.symbol).join(', ')}');
      }
      notifyListeners();
    } catch (e) {
      print('❌ PROVIDER: Error loading watchlist coins: $e');
      _setError('Failed to load watchlist: $e');
    }
  }

  List<Coin> _createDefaultWatchlistCoins() {
    // Default watchlist with BTC, ETH, SOL
    final defaultCoins = [
      Coin(
        symbol: 'BTC',
        name: 'Bitcoin',
        currentPrice: 0.0, // Will be updated with real price
        status: 'No Signal',
        lastUpdated: DateTime.now(),
      ),
      Coin(
        symbol: 'ETH',
        name: 'Ethereum',
        currentPrice: 0.0, // Will be updated with real price
        status: 'No Signal',
        lastUpdated: DateTime.now(),
      ),
      Coin(
        symbol: 'SOL',
        name: 'Solana',
        currentPrice: 0.0, // Will be updated with real price
        status: 'No Signal',
        lastUpdated: DateTime.now(),
      ),
    ];
    print('🔧 PROVIDER: Created default watchlist with ${defaultCoins.length} coins: ${defaultCoins.map((c) => c.symbol).join(', ')}');
    return defaultCoins;
  }

  // Save watchlist coins to storage
  Future<void> _saveWatchlistCoins() async {
    try {
      // Save to database first
      print('💾 PROVIDER: Saving watchlist to database...');
      final watchlistData = _watchlistCoins.map((coin) => {
        'symbol': coin.symbol,
        'name': coin.name,
        'currentPrice': coin.currentPrice,
        'status': coin.status,
      }).toList();
      
      final dbSaved = await ApiService.saveWatchlist(watchlistData);
      if (dbSaved) {
        print('✅ PROVIDER: Watchlist saved to database');
      } else {
        print('⚠️ PROVIDER: Failed to save to database, using local storage only');
      }
      
      // Also save to local storage as backup
      final prefs = await SharedPreferences.getInstance();
      final coinsJson = _watchlistCoins.map((coin) => jsonEncode({
        'symbol': coin.symbol,
        'name': coin.name,
        'currentPrice': coin.currentPrice,
        'status': coin.status,
        'lastUpdated': coin.lastUpdated.toIso8601String(),
      })).toList();
      
      await prefs.setStringList('watchlist_coins', coinsJson);
      print('✅ PROVIDER: Watchlist saved to local storage');
    } catch (e) {
      print('❌ PROVIDER: Error saving watchlist: $e');
    }
  }

  // Update prices for all watchlist coins
  Future<void> _updateAllCoinPrices() async {
    try {
      // Get all coin symbols
      final coinSymbols = _watchlistCoins.map((coin) => coin.symbol).toList();
      
      // Get prices for all coins at once
      final coinPrices = await ApiService.getCurrentPrices(coinSymbols);
      
      // Update each coin's price
      for (final coin in _watchlistCoins) {
        final price = coinPrices[coin.symbol] ?? 0.0;
        updateCoinPrice(coin.symbol, price);
        print('💰 PROVIDER: Updated ${coin.symbol} price to $price');
      }
      
      // Check signal targets with current prices
      if (coinPrices.isNotEmpty) {
        try {
          print('🎯 PROVIDER: Checking signal targets...');
          final result = await ApiService.checkSignalTargets(coinPrices);
          if (result['status'] == 'success') {
            final updatedSignals = result['updated_signals'] as List;
            if (updatedSignals.isNotEmpty) {
              print('✅ PROVIDER: ${updatedSignals.length} signals updated (TP/SL hits)');
              // Refresh signals to get updated statuses
              await _loadRecentSignals();
            }
          }
        } catch (e) {
          print('❌ PROVIDER: Error checking signal targets: $e');
        }
      }
    } catch (e) {
      print('❌ PROVIDER: Error updating coin prices: $e');
    }
  }

  void addCoinToWatchlist(String symbol, String name) {
    final now = DateTime.now();
    final newCoin = Coin(
      symbol: symbol,
      name: name,
      currentPrice: 0.0, // This would be fetched from API
      status: 'WATCHING',
      lastUpdated: now,
    );
    
    _watchlistCoins.add(newCoin);
    _saveWatchlistCoins(); // Save to storage
    notifyListeners();
  }

  void removeCoinFromWatchlist(String symbol) {
    _watchlistCoins.removeWhere((coin) => coin.symbol == symbol);
    _saveWatchlistCoins(); // Save to storage
    notifyListeners();
  }

  void updateCoinPrice(String symbol, double price) {
    final index = _watchlistCoins.indexWhere((coin) => coin.symbol == symbol);
    if (index != -1) {
      final coin = _watchlistCoins[index];
      _watchlistCoins[index] = Coin(
        symbol: coin.symbol,
        name: coin.name,
        currentPrice: price,
        latestSignal: coin.latestSignal,
        status: coin.status,
        lastUpdated: DateTime.now(),
      );
      _saveWatchlistCoins(); // Save to storage
      notifyListeners();
    }
  }

  // Signal Storage Methods
  Future<void> _loadStoredSignals() async {
    try {
      final storedSignals = await SignalStorageService().getStoredSignals();
      // Merge with API signals, avoiding duplicates
      final existingIds = _signals.map((s) => s.id).toSet();
      final newSignals = storedSignals.where((s) => !existingIds.contains(s.id)).toList();
      _signals.addAll(newSignals);
      _signals.sort((a, b) => b.signalTime.compareTo(a.signalTime));
      notifyListeners();
    } catch (e) {
      _setError('Failed to load stored signals: $e');
    }
  }

  Future<void> storeSignal(Signal signal) async {
    try {
      await SignalStorageService().storeSignal(signal);
      // Add to current signals if not already present
      if (!_signals.any((s) => s.id == signal.id)) {
        _signals.insert(0, signal);
        _signals.sort((a, b) => b.signalTime.compareTo(a.signalTime));
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to store signal: $e');
    }
  }

  Future<void> updateStoredSignal(Signal signal) async {
    try {
      await SignalStorageService().updateSignal(signal);
      // Update in current signals
      final index = _signals.indexWhere((s) => s.id == signal.id);
      if (index != -1) {
        _signals[index] = signal;
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to update signal: $e');
    }
  }

  Future<List<Signal>> getStoredSignals() async {
    return await SignalStorageService().getStoredSignals();
  }

  Future<Map<String, dynamic>> getStoredSignalStatistics() async {
    return await SignalStorageService().getSignalStatistics();
  }

  // Notification Methods
  Future<void> toggleNotifications(bool enabled) async {
    _notificationsEnabled = enabled;
    if (enabled) {
      await NotificationService().subscribeToTopics();
    } else {
      await NotificationService().unsubscribeFromTopics();
    }
    notifyListeners();
  }

  Future<void> showTestNotification() async {
    if (_notificationsEnabled) {
      await NotificationService().showCustomNotification(
        title: 'Test Trading Alert',
        body: 'This is a test notification from your trading bot',
        data: {'test': 'true'},
      );
    }
  }

  // Handle strategy execution notification
  Future<void> handleStrategyExecutionNotification() async {
    try {
      // Show local notification when strategy is executed
      await NotificationService().showCustomNotification(
        title: 'Strategy Executed',
        body: 'Trading strategy has been executed successfully',
        data: {'type': 'strategy_executed'},
      );
      
      // Refresh data to get latest signals
      await refreshAll();
    } catch (e) {
      print('Error handling strategy execution notification: $e');
    }
  }

  Future<void> refreshFCMToken() async {
    _fcmToken = await NotificationService().getFCMToken();
    notifyListeners();
  }

  // Handle incoming notification data
  Future<void> handleNotificationData(Map<String, dynamic> data) async {
    try {
      final signalId = data['signal_id'];
      if (signalId != null) {
        // Try to fetch signal from API or storage
        final signal = await SignalStorageService().getSignalById(int.parse(signalId));
        if (signal != null) {
          // Update watchlist with new signal
          await _updateWatchlistWithSignal(signal);
        }
      }
    } catch (e) {
      print('Error handling notification data: $e');
    }
  }

  Future<void> _updateWatchlistWithSignal(Signal signal) async {
    // Find the coin that matches this signal and update its latest signal
    for (int i = 0; i < _watchlistCoins.length; i++) {
      final coin = _watchlistCoins[i];
      // This is a simplified matching - you might want to improve this logic
      if (coin.symbol == 'BTC' && signal.type == 'BUY') {
        _watchlistCoins[i] = Coin(
          symbol: coin.symbol,
          name: coin.name,
          currentPrice: coin.currentPrice,
          latestSignal: signal,
          status: coin.status,
          lastUpdated: DateTime.now(),
        );
        break;
      }
    }
    notifyListeners();
  }

  // Count signals for each coin
  int getSignalCountForCoin(String symbol) {
    return _signals.where((signal) => signal.symbol == symbol).length;
  }

  // Get latest signal for a coin
  Signal? getLatestSignalForCoin(String symbol) {
    final coinSignals = _signals.where((signal) => signal.symbol == symbol).toList();
    if (coinSignals.isEmpty) return null;
    
    // Sort by signal time (newest first) and return the latest
    coinSignals.sort((a, b) => b.signalTime.compareTo(a.signalTime));
    return coinSignals.first;
  }

  // Update watchlist coins with signal information
  void _updateWatchlistWithSignals() {
    _watchlistCoins = _watchlistCoins.map((coin) {
      final latestSignal = getLatestSignalForCoin(coin.symbol);
      return Coin(
        symbol: coin.symbol,
        name: coin.name,
        currentPrice: coin.currentPrice,
        latestSignal: latestSignal,
        status: coin.status,
        lastUpdated: coin.lastUpdated,
      );
    }).toList();
  }
}
