# 🚀 Quick Start - Testing Your Trading Bot Mobile App

## 📱 **Step 1: Install and Run the App**

```bash
# Navigate to the app directory
cd C:\Dev\Trading\trading_mobile_app

# Install dependencies
flutter pub get

# Run on connected Android device
flutter run

# Or install the APK
flutter install
```

## 🔑 **Step 2: Get Your FCM Credentials**

### Get FCM Server Key (for backend):
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project: `trading-bot-mobile`
3. Go to **Project Settings** (gear icon) → **Cloud Messaging**
4. Copy the **Server Key**

### Get FCM Token (from app):
1. Open the app on your device
2. Go to **Settings** → **Notification Settings**
3. Copy the **FCM Token** (long string starting with letters/numbers)

## 🧪 **Step 3: Test Notifications**

### Option A: Using Firebase Console (Easiest)
1. Go to Firebase Console → **Cloud Messaging**
2. Click **"Send your first message"**
3. Enter:
   - **Title**: `Test BTC Signal`
   - **Text**: `Entry: 50,000 | TP: 51,000 | SL: 49,000`
   - **Target**: Select your app
4. Click **Send test message**

### Option B: Using Python Script
1. Edit `test_notifications.py`
2. Replace `YOUR_FCM_SERVER_KEY` with your server key
3. Replace `YOUR_FCM_TOKEN` with your device token
4. Run the script:
   ```bash
   python test_notifications.py
   ```

### Option C: Using cURL
```bash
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

## ✅ **Step 4: Verify Everything Works**

### Check These Features:
1. **Notifications appear** on your device
2. **App opens** when you tap notifications
3. **Signals appear** in History tab
4. **Watchlist updates** in Home tab
5. **Settings show** FCM token and status

### Test Different Scenarios:
- Send notification while app is **open** (foreground)
- Send notification while app is **in background**
- Send notification while app is **closed**
- Send multiple notifications quickly
- Test with different signal types (Long/Short)

## 🔧 **Step 5: Configure Your Backend**

### Update Your Trading Bot Backend:
1. **Add FCM integration** to your Python bot
2. **Use the FCM token** for direct device targeting
3. **Use topics** for broadcasting to multiple devices
4. **Include signal data** in notification payload

### Example Backend Integration:
```python
import requests
import json

def send_trading_alert(signal_data, fcm_token, server_key):
    url = "https://fcm.googleapis.com/fcm/send"
    
    headers = {
        "Authorization": f"key={server_key}",
        "Content-Type": "application/json"
    }
    
    payload = {
        "to": fcm_token,
        "notification": {
            "title": f"{signal_data['coin']} {signal_data['direction']} Signal",
            "body": f"Entry: {signal_data['entry']:,} | TP: {signal_data['tp']:,} | SL: {signal_data['sl']:,}"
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
```

## 🐛 **Troubleshooting**

### If Notifications Don't Appear:
1. Check device notification settings
2. Verify FCM token is correct
3. Check Firebase Console for errors
4. Restart the app

### If App Crashes:
1. Check logs: `flutter logs`
2. Verify Firebase configuration
3. Check Android permissions
4. Try reinstalling the app

### If Signals Don't Store:
1. Check SharedPreferences permissions
2. Verify signal data format
3. Check console for errors
4. Restart the app

## 📊 **Step 6: Monitor Performance**

### Check These Metrics:
- Notification delivery rate
- Signal storage success
- App performance
- User engagement

### Use These Commands:
```bash
# View app logs
flutter logs

# Check Android logs
adb logcat | grep -E "(FCM|Notification|Trading)"

# Monitor app performance
flutter run --profile
```

## 🎯 **Success Criteria**

Your setup is working correctly when:
- [ ] App installs and runs without errors
- [ ] FCM token is generated and displayed
- [ ] Test notifications appear on device
- [ ] Signals are stored and displayed in app
- [ ] Watchlist updates with new signals
- [ ] All UI features work smoothly

## 🚀 **Next Steps**

Once basic testing is complete:
1. **Integrate with your trading bot backend**
2. **Set up production Firebase project**
3. **Configure topic subscriptions**
4. **Implement signal result tracking**
5. **Add advanced features** (charts, analytics, etc.)

---

**Ready to receive real-time trading alerts! 🎉📱**

For detailed testing instructions, see `TESTING_GUIDE.md`
For notification setup details, see `NOTIFICATION_SETUP.md`

