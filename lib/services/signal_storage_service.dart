import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/signal.dart';

class SignalStorageService {
  static final SignalStorageService _instance = SignalStorageService._internal();
  factory SignalStorageService() => _instance;
  SignalStorageService._internal();

  static const String _signalsKey = 'stored_signals';

  Future<void> storeSignal(Signal signal) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final signalsJson = prefs.getStringList(_signalsKey) ?? [];
      
      // Add new signal to the beginning of the list
      signalsJson.insert(0, jsonEncode(signal.toJson()));
      
      // Limit the number of stored signals (keep last 100)
      const maxSignals = 100;
      if (signalsJson.length > maxSignals) {
        signalsJson.removeRange(maxSignals, signalsJson.length);
      }
      
      await prefs.setStringList(_signalsKey, signalsJson);
      print('Signal stored successfully: ${signal.id}');
    } catch (e) {
      print('Error storing signal: $e');
    }
  }

  Future<List<Signal>> getStoredSignals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final signalsJson = prefs.getStringList(_signalsKey) ?? [];
      
      return signalsJson.map((jsonString) {
        final json = jsonDecode(jsonString);
        return Signal.fromJson(json);
      }).toList();
    } catch (e) {
      print('Error retrieving stored signals: $e');
      return [];
    }
  }

  Future<List<Signal>> getSignalsByStatus(String status) async {
    final allSignals = await getStoredSignals();
    return allSignals.where((signal) => signal.status == status).toList();
  }

  Future<List<Signal>> getSignalsByType(String type) async {
    final allSignals = await getStoredSignals();
    return allSignals.where((signal) => signal.type == type).toList();
  }

  Future<List<Signal>> getSignalsByTimeRange(DateTime start, DateTime end) async {
    final allSignals = await getStoredSignals();
    return allSignals.where((signal) {
      return signal.signalTime.isAfter(start) && signal.signalTime.isBefore(end);
    }).toList();
  }

  Future<Signal?> getSignalById(int id) async {
    final allSignals = await getStoredSignals();
    try {
      return allSignals.firstWhere((signal) => signal.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> updateSignal(Signal updatedSignal) async {
    try {
      final allSignals = await getStoredSignals();
      final index = allSignals.indexWhere((signal) => signal.id == updatedSignal.id);
      
      if (index != -1) {
        allSignals[index] = updatedSignal;
        await _saveSignals(allSignals);
        print('Signal updated successfully: ${updatedSignal.id}');
      }
    } catch (e) {
      print('Error updating signal: $e');
    }
  }

  Future<void> deleteSignal(int signalId) async {
    try {
      final allSignals = await getStoredSignals();
      allSignals.removeWhere((signal) => signal.id == signalId);
      await _saveSignals(allSignals);
      print('Signal deleted successfully: $signalId');
    } catch (e) {
      print('Error deleting signal: $e');
    }
  }

  Future<void> clearAllSignals() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_signalsKey);
      print('All signals cleared');
    } catch (e) {
      print('Error clearing signals: $e');
    }
  }

  Future<Map<String, dynamic>> getSignalStatistics() async {
    final allSignals = await getStoredSignals();
    
    if (allSignals.isEmpty) {
      return {
        'totalSignals': 0,
        'openSignals': 0,
        'closedSignals': 0,
        'tpCount': 0,
        'slCount': 0,
        'winRate': 0.0,
        'totalPnl': 0.0,
        'avgPnl': 0.0,
      };
    }

    final openSignals = allSignals.where((s) => s.status == 'OPEN').length;
    final closedSignals = allSignals.where((s) => s.status != 'OPEN').length;
    final tpCount = allSignals.where((s) => s.status == 'HIT_TP').length;
    final slCount = allSignals.where((s) => s.status == 'SL_HIT').length;
    
    final closedWithPnl = allSignals.where((s) => s.pnlPercent != null).toList();
    final totalPnl = closedWithPnl.fold(0.0, (sum, signal) => sum + (signal.pnlPercent ?? 0.0));
    final avgPnl = closedWithPnl.isNotEmpty ? totalPnl / closedWithPnl.length : 0.0;
    final winRate = closedSignals > 0 ? (tpCount / closedSignals) * 100 : 0.0;

    return {
      'totalSignals': allSignals.length,
      'openSignals': openSignals,
      'closedSignals': closedSignals,
      'tpCount': tpCount,
      'slCount': slCount,
      'winRate': winRate,
      'totalPnl': totalPnl,
      'avgPnl': avgPnl,
    };
  }

  Future<List<Signal>> getRecentSignals({int limit = 20}) async {
    final allSignals = await getStoredSignals();
    allSignals.sort((a, b) => b.signalTime.compareTo(a.signalTime));
    return allSignals.take(limit).toList();
  }

  Future<List<Signal>> searchSignals(String query) async {
    final allSignals = await getStoredSignals();
    return allSignals.where((signal) {
      return signal.type.toLowerCase().contains(query.toLowerCase()) ||
             signal.status.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  Future<void> _saveSignals(List<Signal> signals) async {
    final prefs = await SharedPreferences.getInstance();
    final signalsJson = signals.map((signal) => jsonEncode(signal.toJson())).toList();
    await prefs.setStringList(_signalsKey, signalsJson);
  }

  Future<int> getSignalCount() async {
    final allSignals = await getStoredSignals();
    return allSignals.length;
  }

  Future<bool> hasSignal(int signalId) async {
    final signal = await getSignalById(signalId);
    return signal != null;
  }
}
