import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/signal.dart';
import '../models/bot_status.dart';
import '../models/report.dart';

class ApiService {
  static const String baseUrl = 'https://trading-btc-bot.onrender.com'; // Replace with actual URL
  static const Duration timeout = Duration(seconds: 10);
  static bool _isBackendAvailable = true;

  // Headers
  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Check if backend is available
  static bool get isBackendAvailable => _isBackendAvailable;

  // Test backend connection and log response
  static Future<void> testBackendConnection() async {
    try {
      print('🧪 API: Testing backend connection to $baseUrl');
      
      // Test status endpoint
      print('🔍 API: Testing /status endpoint...');
      final statusResponse = await http
          .get(Uri.parse('$baseUrl/status'), headers: _headers)
          .timeout(timeout);
      print('📡 API: /status - Code: ${statusResponse.statusCode}, Body: ${statusResponse.body}');
      
      // Test signals endpoint
      print('🔍 API: Testing /signals endpoint...');
      final signalsResponse = await http
          .get(Uri.parse('$baseUrl/signals?limit=5'), headers: _headers)
          .timeout(timeout);
      print('📡 API: /signals - Code: ${signalsResponse.statusCode}, Body: ${signalsResponse.body}');
      
      // Test price endpoint
      print('🔍 API: Testing /price-check endpoint...');
      final priceResponse = await http
          .get(Uri.parse('$baseUrl/price-check'), headers: _headers)
          .timeout(timeout);
      print('📡 API: /price-check - Code: ${priceResponse.statusCode}, Body: ${priceResponse.body}');
      
    } catch (e) {
      print('❌ API: Backend connection test failed: $e');
    }
  }

  // Bot Status
  static Future<BotStatus> getBotStatus() async {
    try {
      print('🔍 API: Fetching bot status from $baseUrl/status');
      final response = await http
          .get(
            Uri.parse('$baseUrl/status'),
            headers: _headers,
          )
          .timeout(timeout);

      print('📡 API: Status response code: ${response.statusCode}');
      print('📡 API: Response body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final data = json.decode(response.body);
          print('✅ API: Successfully parsed JSON: $data');
          
          // Handle your backend's response format: {"status": "success", "data": {...}}
          if (data['status'] == 'success' && data['data'] != null) {
            final backendData = data['data'];
            print('📊 API: Backend data: $backendData');
            
            // Convert your backend format to app format
            final botStatusData = {
              'status': 'RUNNING', // Your backend doesn't have this field, so we assume RUNNING
              'currentPosition': backendData['current_position'] ?? 'NONE',
              'lastSignalId': backendData['open_signal']?['id'],
              'currentPrice': backendData['current_price']?.toDouble(),
              'lastUpdate': backendData['timestamp'],
              'errorMessage': null,
            };
            
            print('🔄 API: Converted to app format: $botStatusData');
            _isBackendAvailable = true;
            return BotStatus.fromJson(botStatusData);
          } else {
            print('❌ API: Unexpected backend response format');
            _isBackendAvailable = false;
            return _getMockBotStatus();
          }
        } catch (jsonError) {
          print('❌ API: JSON parsing error: $jsonError');
          print('❌ API: Raw response body: ${response.body}');
          _isBackendAvailable = false;
          return _getMockBotStatus();
        }
      } else if (response.statusCode == 404) {
        print('⚠️ API: 404 - Endpoint not found');
        _isBackendAvailable = false;
        return _getMockBotStatus();
      } else if (response.statusCode == 500) {
        print('⚠️ API: 500 - Server error');
        _isBackendAvailable = false;
        return _getMockBotStatus();
      } else {
        print('❌ API: Unexpected status code: ${response.statusCode}');
        throw Exception('Failed to get bot status: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ API: Exception in getBotStatus: $e');
      _isBackendAvailable = false;
      return _getMockBotStatus();
    }
  }

  // Mock data for when backend is not available
  static BotStatus _getMockBotStatus() {
    return BotStatus(
      status: 'STOPPED',
      currentPosition: 'NONE',
      lastSignalId: null,
      currentPrice: null,
      lastUpdate: DateTime.now(),
      errorMessage: 'Backend not available',
    );
  }

  // Current Price
  static Future<double> getCurrentPrice() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/price-check'),
            headers: _headers,
          )
          .timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ API: Price response: $data');
        
        // Handle your backend's response format
        if (data['status'] == 'success') {
          final price = data['ticker_price']?.toDouble() ?? data['current_price']?.toDouble() ?? 0.0;
          print('💰 API: Extracted price: $price');
          return price;
        } else {
          print('❌ API: Backend returned error status');
          return _getMockPrice();
        }
      } else if (response.statusCode == 404 || response.statusCode == 500) {
        return _getMockPrice();
      } else {
        throw Exception('Failed to get current price: ${response.statusCode}');
      }
    } catch (e) {
      return _getMockPrice();
    }
  }

  // Get current prices for multiple coins
  static Future<Map<String, double>> getCurrentPrices(List<String> coins) async {
    try {
      final coinsParam = coins.join(',');
      final response = await http
          .get(
            Uri.parse('$baseUrl/prices?coins=$coinsParam'),
            headers: _headers,
          )
          .timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ API: Multi-price response: $data');
        
        if (data['status'] == 'success') {
          final prices = <String, double>{};
          final pricesData = data['prices'] as Map<String, dynamic>;
          
          for (final coin in coins) {
            prices[coin] = (pricesData[coin] ?? 0.0).toDouble();
          }
          
          print('💰 API: Extracted prices: $prices');
          return prices;
        } else {
          print('❌ API: Backend returned error status');
          return _getMockPrices(coins);
        }
      } else {
        print('❌ API: Multi-price check failed with status: ${response.statusCode}');
        return _getMockPrices(coins);
      }
    } catch (e) {
      print('❌ API: Multi-price check error: $e');
      return _getMockPrices(coins);
    }
  }

  // Mock price for when backend is not available
  static double _getMockPrice() {
    // Return a realistic BTC price for demo purposes
    return 45000.0 + (DateTime.now().millisecondsSinceEpoch % 10000) / 100;
  }

  // Mock prices for multiple coins
  static Map<String, double> _getMockPrices(List<String> coins) {
    final prices = <String, double>{};
    for (final coin in coins) {
      switch (coin) {
        case 'BTC':
          prices[coin] = 45000.0 + (DateTime.now().millisecondsSinceEpoch % 10000) / 100;
          break;
        case 'ETH':
          prices[coin] = 3200.0 + (DateTime.now().millisecondsSinceEpoch % 100) / 10;
          break;
        case 'SOL':
          prices[coin] = 100.0 + (DateTime.now().millisecondsSinceEpoch % 50) / 10;
          break;
        default:
          prices[coin] = 100.0 + (DateTime.now().millisecondsSinceEpoch % 100) / 10;
      }
    }
    return prices;
  }

  // Get Recent Signals
  static Future<List<Signal>> getRecentSignals({int limit = 20}) async {
    try {
      print('🔍 API: Fetching signals from $baseUrl/signals?limit=$limit');
      final response = await http
          .get(
            Uri.parse('$baseUrl/signals?limit=$limit'),
            headers: _headers,
          )
          .timeout(timeout);

      print('📡 API: Signals response code: ${response.statusCode}');
      print('📡 API: Signals response body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final data = json.decode(response.body);
          print('✅ API: Successfully parsed signals JSON');
          print('📊 API: JSON structure: status=${data['status']}, signals count=${data['signals']?.length ?? 0}');
          
          final List<dynamic> signalsJson = data['signals'] ?? [];
          print('📊 API: Found ${signalsJson.length} signals');
          
          if (signalsJson.isNotEmpty) {
            print('📊 API: First signal sample: ${signalsJson[0]}');
          }
          
          final List<Signal> signals = [];
          for (var json in signalsJson) {
            try {
              print('📊 API: Parsing signal: $json');
              final signal = Signal.fromJson(json);
              print('📊 API: Parsed signal successfully: id=${signal.id}, type=${signal.type}, status=${signal.status}');
              signals.add(signal);
            } catch (e) {
              print('❌ API: Error parsing individual signal: $e');
              print('❌ API: Problematic signal JSON: $json');
              print('⚠️ API: Skipping this signal and continuing...');
              // Continue with other signals instead of failing completely
            }
          }
          
          print('✅ API: Successfully parsed ${signals.length} signals from Supabase');
          return signals;
        } catch (jsonError) {
          print('❌ API: Signals JSON parsing error: $jsonError');
          print('❌ API: Raw signals response body: ${response.body}');
          print('⚠️ API: Returning empty list due to parsing error');
          return [];
        }
      } else if (response.statusCode == 404) {
        print('⚠️ API: Signals endpoint not found (404) - returning empty list');
        return [];
      } else if (response.statusCode == 500) {
        print('⚠️ API: Signals endpoint server error (500) - returning empty list');
        return [];
      } else {
        print('❌ API: Unexpected signals status code: ${response.statusCode}');
        throw Exception('Failed to get signals: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ API: Exception in getRecentSignals: $e');
      return [];
    }
  }

  // Mock signals for when backend is not available
  static List<Signal> _getMockSignals(int limit) {
    final List<Signal> mockSignals = [];
    final now = DateTime.now();
    
    for (int i = 0; i < limit && i < 5; i++) {
      final signalTime = now.subtract(Duration(hours: i * 2));
      mockSignals.add(Signal(
        id: i + 1,
        signalTime: signalTime,
        symbol: i % 2 == 0 ? 'BTC' : 'ETH',
        type: i % 3 == 0 ? 'BUY' : 'SELL',
        entryPrice: 45000.0 + (i * 1000),
        tpPrice: 46000.0 + (i * 1000),
        slPrice: 44000.0 + (i * 1000),
        status: i % 4 == 0 ? 'OPEN' : 'CLOSED',
        exitPrice: i % 4 == 0 ? null : 45500.0 + (i * 1000),
        exitTime: i % 4 == 0 ? null : signalTime.add(Duration(hours: 1)),
        pnlPercent: i % 4 == 0 ? null : (i % 2 == 0 ? 2.5 : -1.2),
      ));
    }
    
    return mockSignals;
  }

  // Mock report for when backend is not available or has errors
  static Report _getMockReport() {
    return Report(
      id: 1,
      reportDate: DateTime.now(),
      totalSignals: 15,
      tpCount: 8,
      slCount: 4,
      netPnlPercent: 12.5,
      closedSignals: 12,
      openSignals: 3,
    );
  }

  // Get Daily Report
  static Future<Report?> getDailyReport() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/daily-report'),
            headers: _headers,
          )
          .timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['report'] != null) {
          return Report.fromJson(data['report']);
        }
        return null;
      } else if (response.statusCode == 500) {
        // Server error - return mock data instead of throwing
        return _getMockReport();
      } else {
        throw Exception('Failed to get daily report: ${response.statusCode}');
      }
    } catch (e) {
      // Return mock data instead of throwing error
      return _getMockReport();
    }
  }

  // Get Weekly Report
  static Future<Report?> getWeeklyReport() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/weekly-report'),
            headers: _headers,
          )
          .timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['report'] != null) {
          return Report.fromJson(data['report']);
        }
        return null;
      } else if (response.statusCode == 500) {
        // Server error - return mock data instead of throwing
        return _getMockReport();
      } else {
        throw Exception('Failed to get weekly report: ${response.statusCode}');
      }
    } catch (e) {
      // Return mock data instead of throwing error
      return _getMockReport();
    }
  }

  // Get Daily PnL Report
  static Future<Map<String, dynamic>?> getDailyPnLReport(String date) async {
    try {
      print('📊 API: Fetching daily PnL report for $date...');
      
      final response = await http
          .get(
            Uri.parse('$baseUrl/pnl/daily/$date'),
            headers: _headers,
          )
          .timeout(timeout);

      print('📡 API: Daily PnL response code: ${response.statusCode}');
      print('📡 API: Daily PnL response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success' && data['data'] != null) {
          print('✅ API: Daily PnL report fetched successfully');
          return data['data'];
        }
        return null;
      } else {
        print('❌ API: Daily PnL report failed: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ API: Exception in getDailyPnLReport: $e');
      return null;
    }
  }

  // Get Weekly PnL Report
  static Future<Map<String, dynamic>?> getWeeklyPnLReport(String weekStart) async {
    try {
      print('📊 API: Fetching weekly PnL report for $weekStart...');
      
      final response = await http
          .get(
            Uri.parse('$baseUrl/pnl/weekly/$weekStart'),
            headers: _headers,
          )
          .timeout(timeout);

      print('📡 API: Weekly PnL response code: ${response.statusCode}');
      print('📡 API: Weekly PnL response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success' && data['data'] != null) {
          print('✅ API: Weekly PnL report fetched successfully');
          return data['data'];
        }
        return null;
      } else {
        print('❌ API: Weekly PnL report failed: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ API: Exception in getWeeklyPnLReport: $e');
      return null;
    }
  }

  // Get Monthly PnL Report
  static Future<Map<String, dynamic>?> getMonthlyPnLReport(String monthYear) async {
    try {
      print('📊 API: Fetching monthly PnL report for $monthYear...');
      
      final response = await http
          .get(
            Uri.parse('$baseUrl/pnl/monthly/$monthYear'),
            headers: _headers,
          )
          .timeout(timeout);

      print('📡 API: Monthly PnL response code: ${response.statusCode}');
      print('📡 API: Monthly PnL response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success' && data['data'] != null) {
          print('✅ API: Monthly PnL report fetched successfully');
          return data['data'];
        }
        return null;
      } else {
        print('❌ API: Monthly PnL report failed: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ API: Exception in getMonthlyPnLReport: $e');
      return null;
    }
  }

  // Test Telegram Connection
  static Future<bool> testTelegramConnection() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/test-telegram'),
            headers: _headers,
          )
          .timeout(timeout);

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Send Status Update
  static Future<bool> sendStatusUpdate() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/send-status'),
            headers: _headers,
          )
          .timeout(timeout);

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }


  // Check Targets
  static Future<bool> checkTargets() async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/check-targets'),
            headers: _headers,
          )
          .timeout(timeout);

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Execute smart trading strategy for watchlist coins
  static Future<Map<String, dynamic>> runStrategy({List<String>? watchlistCoins}) async {
    print('🧠 API: Executing SMART trading strategy for watchlist coins...');
    
    try {
      // Build URL with watchlist coins as query parameters for SMART strategy
      String url = '$baseUrl/run-strategy-smart';
      if (watchlistCoins != null && watchlistCoins.isNotEmpty) {
        final coinsParam = watchlistCoins.join(',');
        url += '?coins=$coinsParam';
      }
      
      print('🔗 API: Calling smart strategy endpoint: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      ).timeout(timeout);
      
      print('📡 API: Smart strategy response code: ${response.statusCode}');
      print('📡 API: Smart strategy response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ API: Smart strategy executed successfully');
        print('📊 API: Generated ${data['data']?['signals_generated'] ?? 0} signals');
        print('📈 API: Rate limit status: ${data['data']?['rate_limit_status']}');
        return data;
      } else {
        print('❌ API: Smart strategy execution failed: ${response.statusCode}');
        throw Exception('Failed to execute smart strategy: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ API: Smart strategy execution error: $e');
      throw Exception('Failed to execute smart strategy: $e');
    }
  }

  // Delete signal from database
  static Future<bool> deleteSignal(int signalId) async {
    print('🗑️ API: Deleting signal $signalId...');
    
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/signals/$signalId'),
        headers: _headers,
      ).timeout(timeout);
      
      print('📡 API: Delete signal response code: ${response.statusCode}');
      print('📡 API: Delete signal response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          print('✅ API: Signal deleted successfully');
          return true;
        }
      }
      print('❌ API: Signal deletion failed: ${response.statusCode}');
      return false;
    } catch (e) {
      print('❌ API: Signal deletion error: $e');
      return false;
    }
  }

  // Check signal targets with current prices
  static Future<Map<String, dynamic>> checkSignalTargets(Map<String, double> coinPrices) async {
    print('🎯 API: Checking signal targets for prices: $coinPrices');
    
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/check-signal-targets'),
        headers: _headers,
        body: json.encode({'coin_prices': coinPrices}),
      ).timeout(timeout);
      
      print('📡 API: Check targets response code: ${response.statusCode}');
      print('📡 API: Check targets response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ API: Signal targets checked successfully');
        return data;
      } else {
        print('❌ API: Check targets failed: ${response.statusCode}');
        throw Exception('Failed to check targets: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ API: Check targets error: $e');
      throw Exception('Failed to check targets: $e');
    }
  }

  // Get watchlist from database
  static Future<List<Map<String, dynamic>>> getWatchlist() async {
    try {
      print('📋 API: Fetching watchlist from database...');
      
      final response = await http.get(
        Uri.parse('$baseUrl/watchlist'),
        headers: _headers,
      ).timeout(timeout);
      
      print('📡 API: Watchlist response code: ${response.statusCode}');
      print('📡 API: Watchlist response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          print('✅ API: Watchlist fetched successfully');
          return List<Map<String, dynamic>>.from(data['watchlist'] ?? []);
        } else {
          print('❌ API: Watchlist fetch failed: ${data['message']}');
          return [];
        }
      } else {
        print('❌ API: Watchlist fetch failed: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ API: Exception in getWatchlist: $e');
      return [];
    }
  }

  // Save watchlist to database
  static Future<bool> saveWatchlist(List<Map<String, dynamic>> watchlist) async {
    try {
      print('💾 API: Saving watchlist to database...');
      
      final response = await http.post(
        Uri.parse('$baseUrl/watchlist'),
        headers: _headers,
        body: json.encode({'watchlist': watchlist}),
      ).timeout(timeout);
      
      print('📡 API: Save watchlist response code: ${response.statusCode}');
      print('📡 API: Save watchlist response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          print('✅ API: Watchlist saved successfully');
          return true;
        } else {
          print('❌ API: Watchlist save failed: ${data['message']}');
          return false;
        }
      } else {
        print('❌ API: Watchlist save failed: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ API: Exception in saveWatchlist: $e');
      return false;
    }
  }
}

