#!/usr/bin/env python3
"""
Simple test script to trigger notifications for Flutter app testing
"""

import requests
import json
import time

# Backend URL
BASE_URL = "https://trading-btc-bot.onrender.com"

def test_notifications():
    """Test the notification flow"""
    print("Testing Flutter App Notifications")
    print("=" * 50)
    
    # Test 1: Generate fresh signals
    print("\n1. Generating fresh signals...")
    try:
        response = requests.get(f"{BASE_URL}/run-strategy?coins=BTC,ETH,SOL,ADA")
        data = response.json()
        
        print(f"   Status: {data['status']}")
        print(f"   Signals Generated: {data['data']['signals_generated']}")
        print(f"   FCM Sent: {data.get('fcm_notification_sent', 'N/A')}")
        print(f"   Database Saved: {data.get('database_saved', 'N/A')}")
        print(f"   Telegram Sent: {data.get('telegram_notification_sent', 'N/A')}")
        
        # Show generated signals
        print(f"\n   Generated Signals:")
        for signal in data['data']['signals']:
            print(f"     - {signal['type']} {signal['symbol']} at ${signal['price']}")
            
    except Exception as e:
        print(f"   Error: {e}")
        return
    
    # Test 2: Check signals in database
    print("\n2. Checking signals in database...")
    try:
        response = requests.get(f"{BASE_URL}/signals")
        data = response.json()
        
        print(f"   Total Signals: {len(data['signals'])}")
        if data['signals']:
            print(f"   Latest Signal: {data['signals'][0]['type']} - Status: {data['signals'][0]['status']}")
            
    except Exception as e:
        print(f"   Error: {e}")
    
    # Test 3: Instructions for Flutter app
    print("\n3. Flutter App Testing Instructions:")
    print("   Open your Flutter app")
    print("   Go to Home tab")
    print("   Add some coins (BTC, ETH, SOL, ADA)")
    print("   Tap 'Run Strategy' button")
    print("   Check if you receive notifications")
    print("   Check History tab for new signals")
    print("   Check Settings tab for FCM token")
    
    print("\nExpected Results:")
    print("   FCM notifications should appear in system tray")
    print("   History tab should show new signals")
    print("   Signals should have proper status icons")
    print("   Watchlist should show your added coins")

if __name__ == "__main__":
    test_notifications()
