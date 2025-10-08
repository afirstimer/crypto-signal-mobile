#!/usr/bin/env python3
"""
Trading Bot Mobile App - Notification Testing Script

This script helps you test FCM notifications for your trading bot mobile app.
Make sure to replace the placeholders with your actual values.
"""

import requests
import json
import time
from datetime import datetime

# Configuration - REPLACE THESE WITH YOUR ACTUAL VALUES
FCM_SERVER_KEY = "YOUR_FCM_SERVER_KEY"  # Get from Firebase Console > Project Settings > Cloud Messaging
FCM_TOKEN = "YOUR_FCM_TOKEN"  # Get from the app's Notification Settings
TOPIC_NAME = "btc_signals"  # or "eth_signals", "trading_alerts"

# Test signals data
TEST_SIGNALS = [
    {
        "id": 1001,
        "coin": "BTC",
        "direction": "Long",
        "entry": 50000,
        "tp": 51000,
        "sl": 49000,
        "status": "OPEN"
    },
    {
        "id": 1002,
        "coin": "BTC", 
        "direction": "Short",
        "entry": 52000,
        "tp": 51000,
        "sl": 53000,
        "status": "OPEN"
    },
    {
        "id": 1003,
        "coin": "ETH",
        "direction": "Long", 
        "entry": 3200,
        "tp": 3300,
        "sl": 3100,
        "status": "OPEN"
    }
]

def send_fcm_notification(token, title, body, data=None):
    """Send FCM notification to a specific device token"""
    url = "https://fcm.googleapis.com/fcm/send"
    
    headers = {
        "Authorization": f"key={FCM_SERVER_KEY}",
        "Content-Type": "application/json"
    }
    
    payload = {
        "to": token,
        "notification": {
            "title": title,
            "body": body
        }
    }
    
    if data:
        payload["data"] = data
    
    try:
        response = requests.post(url, headers=headers, data=json.dumps(payload))
        response.raise_for_status()
        return response.json()
    except requests.exceptions.RequestException as e:
        print(f"Error sending notification: {e}")
        return None

def send_topic_notification(topic, title, body, data=None):
    """Send FCM notification to a topic"""
    url = "https://fcm.googleapis.com/fcm/send"
    
    headers = {
        "Authorization": f"key={FCM_SERVER_KEY}",
        "Content-Type": "application/json"
    }
    
    payload = {
        "to": f"/topics/{topic}",
        "notification": {
            "title": title,
            "body": body
        }
    }
    
    if data:
        payload["data"] = data
    
    try:
        response = requests.post(url, headers=headers, data=json.dumps(payload))
        response.raise_for_status()
        return response.json()
    except requests.exceptions.RequestException as e:
        print(f"Error sending topic notification: {e}")
        return None

def test_single_notification():
    """Test sending a single notification"""
    print("🧪 Testing single notification...")
    
    title = "Test Trading Signal"
    body = "This is a test notification from your trading bot"
    data = {"signal_id": "999", "test": "true"}
    
    result = send_fcm_notification(FCM_TOKEN, title, body, data)
    
    if result:
        print("✅ Single notification sent successfully!")
        print(f"Response: {result}")
    else:
        print("❌ Failed to send single notification")
    
    return result

def test_trading_signal(signal):
    """Test sending a trading signal notification"""
    print(f"📊 Testing trading signal: {signal['coin']} {signal['direction']}")
    
    title = f"{signal['coin']} {signal['direction']} Signal"
    body = f"Entry: {signal['entry']:,} | TP: {signal['tp']:,} | SL: {signal['sl']:,}"
    
    data = {
        "signal_id": str(signal['id']),
        "coin": signal['coin'],
        "direction": signal['direction'],
        "entry_price": str(signal['entry']),
        "tp_price": str(signal['tp']),
        "sl_price": str(signal['sl']),
        "status": signal['status']
    }
    
    result = send_fcm_notification(FCM_TOKEN, title, body, data)
    
    if result:
        print(f"✅ {signal['coin']} signal sent successfully!")
    else:
        print(f"❌ Failed to send {signal['coin']} signal")
    
    return result

def test_topic_notification():
    """Test sending a topic notification"""
    print(f"📢 Testing topic notification to '{TOPIC_NAME}'...")
    
    title = "BTC Market Alert"
    body = "BTC price is approaching support level. Watch for signals!"
    data = {"alert_type": "market_update", "coin": "BTC"}
    
    result = send_topic_notification(TOPIC_NAME, title, body, data)
    
    if result:
        print("✅ Topic notification sent successfully!")
        print(f"Response: {result}")
    else:
        print("❌ Failed to send topic notification")
    
    return result

def test_signal_sequence():
    """Test sending a sequence of trading signals"""
    print("🔄 Testing signal sequence...")
    
    for i, signal in enumerate(TEST_SIGNALS):
        print(f"\n--- Signal {i+1}/{len(TEST_SIGNALS)} ---")
        result = test_trading_signal(signal)
        
        if result:
            print(f"✅ Signal {i+1} sent successfully")
        else:
            print(f"❌ Signal {i+1} failed")
        
        # Wait 2 seconds between signals
        if i < len(TEST_SIGNALS) - 1:
            print("⏳ Waiting 2 seconds before next signal...")
            time.sleep(2)
    
    print("\n🎯 Signal sequence test completed!")

def test_notification_permissions():
    """Test if FCM server key and token are configured"""
    print("🔐 Testing notification permissions...")
    
    if FCM_SERVER_KEY == "YOUR_FCM_SERVER_KEY":
        print("❌ FCM Server Key not configured!")
        print("   Get it from: Firebase Console > Project Settings > Cloud Messaging")
        return False
    
    if FCM_TOKEN == "YOUR_FCM_TOKEN":
        print("❌ FCM Token not configured!")
        print("   Get it from: App > Settings > Notification Settings")
        return False
    
    print("✅ Configuration looks good!")
    return True

def main():
    """Main testing function"""
    print("🚀 Trading Bot Mobile App - Notification Testing")
    print("=" * 50)
    
    # Check configuration
    if not test_notification_permissions():
        print("\n❌ Please configure your FCM credentials first!")
        print("\nTo get your credentials:")
        print("1. FCM Server Key: Firebase Console > Project Settings > Cloud Messaging")
        print("2. FCM Token: Open app > Settings > Notification Settings")
        return
    
    print(f"\n📱 Testing with:")
    print(f"   Server Key: {FCM_SERVER_KEY[:20]}...")
    print(f"   Device Token: {FCM_TOKEN[:20]}...")
    print(f"   Topic: {TOPIC_NAME}")
    
    # Run tests
    print("\n" + "=" * 50)
    print("🧪 Starting notification tests...")
    
    # Test 1: Single notification
    test_single_notification()
    time.sleep(3)
    
    # Test 2: Topic notification
    test_topic_notification()
    time.sleep(3)
    
    # Test 3: Trading signals
    test_signal_sequence()
    
    print("\n" + "=" * 50)
    print("🎉 Testing completed!")
    print("\nCheck your mobile app to see if notifications were received:")
    print("1. Look for notifications in the notification panel")
    print("2. Check if signals appear in the History tab")
    print("3. Verify watchlist updates in the Home tab")
    print("4. Check notification settings for FCM token status")

if __name__ == "__main__":
    main()

