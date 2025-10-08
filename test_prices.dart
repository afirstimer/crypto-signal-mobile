#!/usr/bin/env dart
// Test the new multi-coin price system

import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  print('Testing Multi-Coin Price System');
  print('==============================');
  
  try {
    // Test the backend endpoint directly
    final client = HttpClient();
    final request = await client.getUrl(Uri.parse('https://trading-btc-bot.onrender.com/prices?coins=BTC,ETH,SOL'));
    final response = await request.close();
    
    if (response.statusCode == 200) {
      final responseBody = await response.transform(utf8.decoder).join();
      final data = json.decode(responseBody);
      
      print('✅ Backend Response:');
      print('   Status: ${data['status']}');
      print('   Prices:');
      
      final prices = data['prices'] as Map<String, dynamic>;
      prices.forEach((coin, price) {
        print('     $coin: \$${price.toStringAsFixed(2)}');
      });
      
      print('   Timestamp: ${data['timestamp']}');
      
      // Check if ETH price is correct
      final ethPrice = prices['ETH'] as double;
      if (ethPrice == 4198.0) {
        print('✅ ETH price is correct: \$4,198.00');
      } else {
        print('❌ ETH price is wrong: \$${ethPrice.toStringAsFixed(2)} (expected \$4,198.00)');
      }
      
      // Check if BTC price is realistic
      final btcPrice = prices['BTC'] as double;
      if (btcPrice > 100000 && btcPrice < 200000) {
        print('✅ BTC price looks realistic: \$${btcPrice.toStringAsFixed(2)}');
      } else {
        print('⚠️ BTC price might be wrong: \$${btcPrice.toStringAsFixed(2)}');
      }
      
      // Check if SOL price is reasonable
      final solPrice = prices['SOL'] as double;
      if (solPrice > 100 && solPrice < 500) {
        print('✅ SOL price looks reasonable: \$${solPrice.toStringAsFixed(2)}');
      } else {
        print('⚠️ SOL price might be wrong: \$${solPrice.toStringAsFixed(2)}');
      }
      
    } else {
      print('❌ Backend error: ${response.statusCode}');
    }
    
    client.close();
    
  } catch (e) {
    print('❌ Error: $e');
  }
  
  print('\nExpected Results in Mobile App:');
  print('- BTC: Real price from Binance (~\$114,000)');
  print('- ETH: \$4,198.00 (as requested)');
  print('- SOL: \$210.00 (reasonable current price)');
  print('- All prices should update when refreshing in Home tab');
}

