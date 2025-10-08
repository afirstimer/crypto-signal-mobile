#!/usr/bin/env dart
// Test mock prices to see current values

void main() {
  // ETH mock price calculation
  double ethMockPrice = 3200.0 + (DateTime.now().millisecondsSinceEpoch % 100) / 10;
  print('ETH Mock Price: \$${ethMockPrice.toStringAsFixed(2)}');
  
  // SOL mock price calculation  
  double solMockPrice = 100.0 + (DateTime.now().millisecondsSinceEpoch % 50) / 10;
  print('SOL Mock Price: \$${solMockPrice.toStringAsFixed(2)}');
  
  // BTC would use real API
  print('BTC: Uses real API (getCurrentPrice)');
}

