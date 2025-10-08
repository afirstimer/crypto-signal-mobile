# 🔔 Push Notifications Setup Guide

This guide explains how to set up the complete notification flow for your trading bot mobile app.

## 📋 Overview

The notification system follows this flow:
1. **Backend**: Cron job generates signals → saves to DB → sends FCM push → marks result later
2. **Flutter App**: Receives push → shows notification → queries API for history + success/fail summary

## 🛠 Backend Integration

### 1. Firebase Cloud Messaging Setup

Your backend needs to send FCM messages in this format:

```json
{
  "to": "<device_token_or_topic>",
  "notification": {
    "title": "BTC Long Signal",
    "body": "Entry: 100,000 | TP: 101,000 | SL: 99,500"
  },
  "data": {
    "signal_id": "1234"
  }
}
```

### 2. Topics to Use

The app subscribes to these topics:
- `btc_signals` - BTC trading signals
- `eth_signals` - ETH trading signals  
- `trading_alerts` - General trading alerts

### 3. Backend API Endpoints

Your backend should provide these endpoints:

```
GET /status - Bot status and current position
GET /price-check - Current BTC price
GET /signals - Recent trading signals
GET /signals/{id} - Specific signal details
GET /daily-report - Daily performance report
GET /weekly-report - Weekly performance report
```

## 📱 Flutter App Setup

### 1. Firebase Configuration

1. **Create Firebase Project**:
   - Go to [Firebase Console](https://console.firebase.google.com)
   - Create a new project: `trading-bot-mobile`
   - Enable Cloud Messaging

2. **Add Android App**:
   - Add Android app with package name: `com.example.trading_mobile_app`
   - Download `google-services.json`
   - Replace the placeholder file in `android/app/google-services.json`

3. **Configure FCM**:
   - Enable Cloud Messaging in Firebase Console
   - Note down your Server Key for backend use

### 2. App Configuration

The app automatically:
- ✅ Requests notification permissions
- ✅ Subscribes to trading topics
- ✅ Handles foreground and background messages
- ✅ Stores signals locally
- ✅ Updates watchlist with new signals

### 3. Testing Notifications

1. **Get FCM Token**:
   - Open app → Settings → Notification Settings
   - Copy the FCM Token
   - Use this token for direct device targeting

2. **Test with Backend**:
   ```bash
   # Send test notification
   curl -X POST https://fcm.googleapis.com/fcm/send \
     -H "Authorization: key=YOUR_SERVER_KEY" \
     -H "Content-Type: application/json" \
     -d '{
       "to": "DEVICE_FCM_TOKEN",
       "notification": {
         "title": "Test Signal",
         "body": "Entry: 50,000 | TP: 51,000 | SL: 49,000"
       },
       "data": {
         "signal_id": "999"
       }
     }'
   ```

3. **Test in App**:
   - Use "Send Test Notification" button in settings
   - Verify notification appears and app updates

## 🔧 Implementation Details

### Signal Storage

The app stores signals locally using SharedPreferences:
- Automatic storage when notifications received
- Merge with API data to avoid duplicates
- Persistent storage across app restarts
- Statistics calculation from stored data

### Notification Handling

```dart
// Foreground messages
FirebaseMessaging.onMessage.listen((message) {
  // Show local notification
  // Store signal data
  // Update UI
});

// Background messages
FirebaseMessaging.onBackgroundMessage((message) {
  // Process signal data
  // Store to local database
});
```

### Data Flow

1. **Signal Generated** (Backend):
   ```
   Cron Job → Generate Signal → Save to DB → Send FCM → Mark Result
   ```

2. **Notification Received** (App):
   ```
   FCM Message → Local Notification → Store Signal → Update Watchlist → Refresh UI
   ```

3. **User Interaction**:
   ```
   Tap Notification → Open App → View Signal Details → Check History
   ```

## 📊 Monitoring & Debugging

### 1. FCM Token Management

- Token refreshes automatically
- Use "Refresh Token" button in settings
- Copy token for backend configuration

### 2. Notification History

- View stored signals in History tab
- Filter by status (Running, Done, Fail, Expired)
- Check signal statistics in PnL tab

### 3. Debug Information

- Check console logs for FCM messages
- Verify topic subscriptions
- Monitor signal storage

## 🚀 Production Deployment

### 1. Backend Requirements

- Set up FCM server key securely
- Implement proper error handling
- Add retry logic for failed sends
- Monitor delivery rates

### 2. App Store Deployment

- Test on real devices
- Verify notification permissions
- Test background message handling
- Ensure proper app state management

### 3. Monitoring

- Track notification delivery rates
- Monitor signal storage performance
- Check user engagement metrics
- Set up error alerting

## 🔒 Security Considerations

1. **FCM Token Security**:
   - Tokens are device-specific
   - Rotate tokens periodically
   - Don't log tokens in production

2. **Data Validation**:
   - Validate signal data from notifications
   - Sanitize user inputs
   - Implement proper error handling

3. **Privacy**:
   - Request minimal permissions
   - Clear sensitive data when needed
   - Follow platform guidelines

## 📞 Troubleshooting

### Common Issues

1. **Notifications Not Received**:
   - Check FCM token validity
   - Verify topic subscriptions
   - Check device notification settings

2. **Signals Not Storing**:
   - Check SharedPreferences permissions
   - Verify signal data format
   - Check error logs

3. **UI Not Updating**:
   - Verify Provider state management
   - Check notification handlers
   - Restart app if needed

### Debug Commands

```bash
# Check FCM token
adb logcat | grep "FCM"

# Check notification permissions
adb shell dumpsys notification

# Monitor app logs
flutter logs
```

## 📈 Performance Optimization

1. **Signal Storage**:
   - Limit stored signals (default: 100)
   - Implement cleanup routines
   - Use efficient data structures

2. **Notification Handling**:
   - Batch signal updates
   - Debounce UI updates
   - Use background isolates for heavy processing

3. **Memory Management**:
   - Clear old notifications
   - Optimize image loading
   - Monitor memory usage

---

**Ready to receive real-time trading alerts! 🚀📱**

