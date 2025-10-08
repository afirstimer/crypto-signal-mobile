# 📱 Trading Bot Mobile App - Installation Guide

## 🚀 **Quick Installation**

### **Step 1: Download the APK**
- **File**: `TradingBotMobileApp.apk` (45.5MB)
- **Version**: 1.0.0 (Release)
- **Target**: Android 8.0+ (API Level 26+)

### **Step 2: Install on Android Device**

#### **Method A: Direct Installation**
1. **Download** the APK to your Android device
2. **Open** the downloaded APK file
3. **Allow** installation from unknown sources if prompted
4. **Tap** "Install" and wait for completion
5. **Open** the app from your app drawer

#### **Method B: Via Google Drive**
1. **Upload** the APK to your Google Drive
2. **Open** Google Drive on your Android device
3. **Download** the APK file
4. **Install** following Method A steps

#### **Method C: Via ADB (Advanced)**
```bash
# Connect device via USB
adb install TradingBotMobileApp.apk

# Or install with specific package name
adb install -r TradingBotMobileApp.apk
```

## ⚙️ **App Configuration**

### **Initial Setup**
1. **Open** the Trading Bot Mobile App
2. **Grant** notification permissions when prompted
3. **Go to** Settings → Notification Settings
4. **Copy** your FCM Token (you'll need this for backend)
5. **Enable** notifications if desired

### **Firebase Configuration**
- **Project**: trading-bot-mobile
- **Configuration**: Already included in the APK
- **FCM**: Ready for push notifications
- **No additional setup required**

## 🔔 **Notification Setup**

### **For Testing Notifications**
1. **Get FCM Token**: Settings → Notification Settings
2. **Test Local**: Tap "Send Test Notification"
3. **Test FCM**: Use Firebase Console or your backend

### **For Production Use**
1. **Configure your backend** to send FCM messages
2. **Use the FCM token** from the app
3. **Set up topics** for different signal types

## 📊 **App Features**

### **Home Tab**
- **Watchlist**: View followed coins (BTC, ETH)
- **Latest Signals**: See most recent trading signals
- **Add Coins**: Add new coins to watchlist
- **Real-time Updates**: Automatic price and signal updates

### **History Tab**
- **Signal History**: All past trading signals
- **Filters**: Long/Short, Day/Week/Month
- **Status**: Running, Done, Fail, Expired
- **Search**: Find specific signals

### **PnL Tab**
- **Performance Stats**: Total signals, wins, losses
- **Win Rate**: Success percentage
- **Charts**: Visual performance data
- **Date Range**: Customizable reporting periods

### **Settings Tab**
- **Notification Settings**: FCM configuration
- **Refresh Settings**: Auto-refresh intervals
- **About**: App information and version

## 🔧 **Troubleshooting**

### **Installation Issues**
- **"Unknown Sources"**: Enable in Android Settings → Security
- **"App not installed"**: Check available storage space
- **"Package corrupted"**: Re-download the APK file

### **App Issues**
- **Notifications not working**: Check app permissions
- **Signals not loading**: Check internet connection
- **App crashes**: Restart the app or reinstall

### **Permission Issues**
- **Notifications**: Settings → Apps → Trading Bot → Notifications
- **Storage**: Settings → Apps → Trading Bot → Permissions
- **Internet**: Settings → Apps → Trading Bot → Permissions

## 📱 **Device Requirements**

### **Minimum Requirements**
- **Android**: 8.0 (API Level 26)
- **RAM**: 2GB
- **Storage**: 100MB free space
- **Internet**: Required for data sync

### **Recommended Requirements**
- **Android**: 10.0+ (API Level 29+)
- **RAM**: 4GB+
- **Storage**: 500MB+ free space
- **Internet**: Stable connection

## 🚀 **Backend Integration**

### **FCM Token Usage**
```python
# Example backend integration
def send_trading_signal(signal_data, fcm_token):
    url = "https://fcm.googleapis.com/fcm/send"
    
    headers = {
        "Authorization": f"key={FCM_SERVER_KEY}",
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

### **Topic Subscriptions**
- **BTC Signals**: `/topics/btc_signals`
- **ETH Signals**: `/topics/eth_signals`
- **General Alerts**: `/topics/trading_alerts`

## 📞 **Support**

### **Common Questions**
- **Q**: How do I get my FCM token?
- **A**: Open app → Settings → Notification Settings → Copy FCM Token

- **Q**: Why aren't notifications working?
- **A**: Check app permissions and notification settings

- **Q**: How do I add more coins to watchlist?
- **A**: Go to Home tab → Tap "Add Coin" button

### **Technical Support**
- **Logs**: Use `flutter logs` for debugging
- **Issues**: Check notification permissions
- **Updates**: Reinstall APK for updates

## 🎯 **Success Indicators**

Your app is working correctly when:
- [ ] App opens without errors
- [ ] FCM token is displayed in settings
- [ ] Test notification works
- [ ] Watchlist loads with BTC/ETH
- [ ] History tab shows signal data
- [ ] All tabs are accessible

## 📋 **Installation Checklist**

- [ ] APK downloaded successfully
- [ ] Android device meets requirements
- [ ] Unknown sources enabled
- [ ] App installed without errors
- [ ] Permissions granted
- [ ] FCM token obtained
- [ ] Test notification sent
- [ ] Backend integration configured

---

**Ready to receive real-time trading alerts! 🚀📱**

**App Version**: 1.0.0  
**Build Date**: September 29, 2025  
**Package Size**: 45.5MB  
**Target Platform**: Android 8.0+

