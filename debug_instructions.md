# Flutter App Debug Instructions

## 🔍 **Debug App is Now Installed**

I've installed a debug version of the Flutter app with extensive logging. Here's what to do:

### **Step 1: Open the App**
1. **Open the Flutter app** on your Android device
2. **Look for debug logs** - The app should show detailed logs in the console

### **Step 2: Check the Logs**
The debug version will show detailed logs for:

**🔔 Notification Service:**
- FCM permission status
- FCM token generation
- Topic subscription status
- Message reception

**📊 API Service:**
- Backend connection status
- JSON parsing details
- Signal data structure
- Error messages

**🔄 Provider:**
- Data loading process
- Signal count and details
- Error handling

### **Step 3: Test Each Tab**

**Home Tab:**
- Should show empty watchlist (no hardcoded coins)
- Add some coins (BTC, ETH, SOL)
- Tap "Run Strategy" button
- Check for notifications

**History Tab:**
- Should show real Supabase data (not mock)
- Check if status icons work (🟢/🔴)
- Look for debug logs about signal parsing

**Settings Tab:**
- Check FCM token display
- Check topic subscription status
- Check notification settings

### **Step 4: What to Look For**

**✅ Expected Logs:**
```
🔔 NOTIFICATION: Starting notification service initialization...
🔔 NOTIFICATION: FCM permission status: AuthorizationStatus.authorized
🔔 NOTIFICATION: Successfully subscribed to FCM topic: signals
🔄 PROVIDER: Loading recent signals from API...
📊 API: Successfully parsed signals JSON
📊 API: Found 20 signals
✅ API: Successfully parsed 20 signals from Supabase
```

**❌ Problem Logs:**
```
❌ API: Signals JSON parsing error: ...
⚠️ API: Falling back to mock data due to parsing error
❌ NOTIFICATION: Error subscribing to FCM topic: ...
```

### **Step 5: Report Back**

Please tell me:
1. **What logs do you see?** (especially any error messages)
2. **Does History show real data or mock data?**
3. **Do you see any notifications?**
4. **What does the Settings tab show for FCM token?**

The debug logs will help us identify exactly where the problem is!
