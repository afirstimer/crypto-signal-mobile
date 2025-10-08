#!/usr/bin/env python3
"""
Debug test for Flutter app - check data flow
"""

import requests
import json

def test_data_flow():
    print("=== FLUTTER APP DEBUG TEST ===")
    print()
    
    # Test 1: Check backend signals
    print("1. Testing backend signals endpoint...")
    try:
        response = requests.get("https://trading-btc-bot.onrender.com/signals")
        data = response.json()
        
        print(f"   Status Code: {response.status_code}")
        print(f"   Response Status: {data['status']}")
        print(f"   Signals Count: {len(data['signals'])}")
        
        if data['signals']:
            signal = data['signals'][0]
            print(f"   Latest Signal:")
            print(f"     ID: {signal['id']}")
            print(f"     Type: {signal['type']}")
            print(f"     Status: {signal['status']}")
            print(f"     Entry Price: {signal['entryPrice']}")
            print(f"     Signal Time: {signal['signalTime']}")
        
        print("   Backend is working correctly")
        
    except Exception as e:
        print(f"   Backend error: {e}")
        return
    
    print()
    
    # Test 2: Generate fresh signals
    print("2. Generating fresh signals...")
    try:
        response = requests.get("https://trading-btc-bot.onrender.com/run-strategy?coins=BTC,ETH,SOL")
        data = response.json()
        
        print(f"   Status: {data['status']}")
        print(f"   FCM Sent: {data.get('fcm_notification_sent', 'N/A')}")
        print(f"   Signals Generated: {data['data']['signals_generated']}")
        print(f"   Database Saved: {data.get('database_saved', 'N/A')}")
        
        print("   Fresh signals generated")
        
    except Exception as e:
        print(f"   Signal generation error: {e}")
    
    print()
    
    # Test 3: Instructions for Flutter app
    print("3. Flutter App Testing Instructions:")
    print("   Open the Flutter app on your phone")
    print("   Go to History tab - should show real data from Supabase")
    print("   Check if signals show 'Running' status with proper icons")
    print("   Go to Settings tab - check FCM token and subscription")
    print("   Go to Home tab - add coins and tap 'Run Strategy'")
    print("   Check notification tray for FCM notifications")
    
    print()
    print("4. Expected Results:")
    print("   History shows real Supabase data (not mock)")
    print("   Status icons work (green for Running BUY, red for Running SELL)")
    print("   FCM token shows in Settings")
    print("   Notifications appear in system tray")
    print("   Watchlist works (add/remove coins)")

if __name__ == "__main__":
    test_data_flow()
