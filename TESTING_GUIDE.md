# 🧪 Testing Guide - Trading Bot Mobile App

This guide will help you test all the features of your trading bot mobile app, including the notification system.

## 📱 **1. Basic App Testing**

### Install and Run the App

```bash
# Install on connected Android device
flutter install

# Or run in debug mode
flutter run

# Or install the APK directly
flutter install --debug
```

### Test Basic Navigation
1. **Home Tab**: Check if watchlist loads with BTC/ETH coins
2. **History Tab**: Verify signal history with filters
3. **PnL Tab**: Check performance statistics and charts
4. **Settings**: Navigate through all settings screens

## 🔔 **2. Notification System Testing**

### Step 1: Get FCM Token
1. Open the app
2. Go to **Settings** → **Notification Settings**
3. Copy the **FCM Token** (it should look like: `cXyZ...`)
4. Note this token for backend testing

### Step 2: Test Local Notifications
1. In **Notification Settings**, tap **"Send Test Notification"**
2. You should see a notification appear
3. Tap the notification to open the app

### Step 3: Test FCM Integration

#### Option A: Using Firebase Console (Easiest)
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project: `trading-bot-mobile`
3. Go to **Cloud Messaging** → **Send your first message**
4. Enter:
   - **Title**: `Test BTC Signal`
   - **Text**: `Entry: 50,000 | TP: 51,000 | SL: 49,000`
   - **Target**: Select your app
5. Click **Send test message**
6. Check if notification appears on your device

#### Option B: Using cURL (Advanced)
```bash
# Replace with your actual server key and FCM token
curl -X POST https://fcm.googleapis.com/fcm/send \
  -H "Authorization: key=YOUR_SERVER_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "to": "YOUR_FCM_TOKEN",
    "notification": {
      "title": "BTC Long Signal",
      "body": "Entry: 50,000 | TP: 51,000 | SL: 49,000"
    },
    "data": {
      "signal_id": "1234"
    }
  }'
```

#### Option C: Using Topic (Recommended for Production)
```bash
curl -X POST https://fcm.googleapis.com/fcm/send \
  -H "Authorization: key=YOUR_SERVER_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "to": "/topics/btc_signals",
    "notification": {
      "title": "BTC Long Signal",
      "body": "Entry: 50,000 | TP: 51,000 | SL: 49,000"
    },
    "data": {
      "signal_id": "1234"
    }
  }'
```

## 📊 **3. Signal Storage Testing**

### Test Signal Storage
1. Send a test notification with `signal_id` in data
2. Check if signal appears in **History** tab
3. Verify signal details are stored correctly
4. Test filtering by status (Running, Done, Fail, Expired)

### Test Watchlist Updates
1. Send notifications for different coins
2. Check if **Home** tab updates with latest signals
3. Verify signal status badges work correctly

## 🔧 **4. Backend Integration Testing**

### Test Your Trading Bot Backend
1. **Configure your backend** to send FCM messages
2. **Use the FCM token** from the app
3. **Test the complete flow**:
   ```
   Backend generates signal → Saves to DB → Sends FCM → App receives → Stores signal → Updates UI
   ```

### Backend FCM Implementation Example (Python)
```python
import requests
import json

def send_trading_signal(signal_data, fcm_token, server_key):
    url = "https://fcm.googleapis.com/fcm/send"
    
    headers = {
        "Authorization": f"key={server_key}",
        "Content-Type": "application/json"
    }
    
    payload = {
        "to": fcm_token,  # or "/topics/btc_signals" for topics
        "notification": {
            "title": f"{signal_data['coin']} {signal_data['direction']} Signal",
            "body": f"Entry: {signal_data['entry']} | TP: {signal_data['tp']} | SL: {signal_data['sl']}"
        },
        "data": {
            "signal_id": str(signal_data['id']),
            "coin": signal_data['coin'],
            "direction": signal_data['direction'],
            "entry_price": str(signal_data['entry']),
            "tp_price": str(signal_data['tp']),
            "sl_price": str(signal_data['sl'])
        }
    }
    
    response = requests.post(url, headers=headers, data=json.dumps(payload))
    return response.json()

# Example usage
signal = {
    "id": 1234,
    "coin": "BTC",
    "direction": "Long",
    "entry": 50000,
    "tp": 51000,
    "sl": 49000
}

result = send_trading_signal(signal, "YOUR_FCM_TOKEN", "YOUR_SERVER_KEY")
print(result)
```

## 🐛 **5. Debugging and Troubleshooting**

### Check App Logs
```bash
# View Flutter logs
flutter logs

# View Android logs
adb logcat | grep -E "(FCM|Notification|Trading)"
```

### Common Issues and Solutions

#### Issue: Notifications Not Received
**Solutions:**
1. Check FCM token is valid
2. Verify notification permissions are granted
3. Check device notification settings
4. Ensure app is not in battery optimization mode

#### Issue: Signals Not Storing
**Solutions:**
1. Check SharedPreferences permissions
2. Verify signal data format
3. Check error logs in console
4. Restart app to reload services

#### Issue: UI Not Updating
**Solutions:**
1. Check Provider state management
2. Verify notification handlers are working
3. Force refresh the app
4. Check for JavaScript errors

### Debug Commands
```bash
# Check FCM token
adb logcat | grep "FCM"

# Check notification permissions
adb shell dumpsys notification

# Monitor app logs
flutter logs --verbose

# Check app permissions
adb shell dumpsys package com.example.trading_mobile_app
```

## 📈 **6. Performance Testing**

### Test Signal Volume
1. Send multiple notifications rapidly
2. Check if app handles them gracefully
3. Monitor memory usage
4. Test with large number of stored signals

### Test Background Processing
1. Send notification while app is in background
2. Check if signal is stored correctly
3. Verify UI updates when app is reopened
4. Test with app completely closed

## 🔒 **7. Security Testing**

### Test Data Validation
1. Send malformed notification data
2. Check if app handles errors gracefully
3. Verify no sensitive data is logged
4. Test with invalid signal IDs

### Test Token Security
1. Verify FCM token is not logged in production
2. Check token refresh mechanism
3. Test with expired tokens
4. Verify topic subscriptions are secure

## 📱 **8. Device Testing**

### Test on Different Devices
1. **Android 8+**: Test basic functionality
2. **Android 10+**: Test notification channels
3. **Android 12+**: Test notification permissions
4. **Different screen sizes**: Test UI responsiveness

### Test Network Conditions
1. **WiFi**: Normal operation
2. **Mobile data**: Check data usage
3. **Poor connection**: Test retry mechanisms
4. **Offline**: Test local storage

## 🚀 **9. Production Testing**

### Pre-deployment Checklist
- [ ] FCM token generation works
- [ ] Notifications display correctly
- [ ] Signal storage functions properly
- [ ] UI updates in real-time
- [ ] Background processing works
- [ ] Error handling is robust
- [ ] Performance is acceptable
- [ ] Security measures are in place

### Load Testing
1. Send 100+ notifications in sequence
2. Test with multiple devices
3. Monitor server response times
4. Check database performance

## 📊 **10. Monitoring and Analytics**

### Set Up Monitoring
1. **Firebase Analytics**: Track user engagement
2. **Crashlytics**: Monitor app crashes
3. **Performance Monitoring**: Track app performance
4. **Custom Events**: Track notification interactions

### Key Metrics to Monitor
- Notification delivery rate
- Signal storage success rate
- App crash rate
- User engagement with notifications
- Signal accuracy and performance

## 🎯 **11. Success Criteria**

### App is working correctly when:
- [ ] Notifications appear within 5 seconds
- [ ] Signals are stored and displayed correctly
- [ ] UI updates in real-time
- [ ] Background processing works
- [ ] No crashes or errors
- [ ] Performance is smooth
- [ ] All features are accessible

### Backend integration is successful when:
- [ ] FCM messages are sent successfully
- [ ] Signal data is properly formatted
- [ ] Error handling is implemented
- [ ] Delivery rates are high
- [ ] Response times are acceptable

---

## 🆘 **Need Help?**

If you encounter issues during testing:

1. **Check the logs** using `flutter logs`
2. **Verify Firebase setup** in the console
3. **Test with simple notifications** first
4. **Check device permissions** and settings
5. **Restart the app** if needed

**Happy Testing! 🚀📱**

