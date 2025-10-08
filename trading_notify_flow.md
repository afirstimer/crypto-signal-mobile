Push Notifications + History
1. Backend Side (your cron/web service)

When a signal is generated or when TP/SL is hit:

Save the signal to database:

Direction (long/short)

Entry price

TP, SL

Status (open, hit_tp, hit_sl, expired)

Timestamps

Send Firebase Cloud Messaging (FCM) push notification:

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


You can push to:

Single device (using FCM token)

Multiple devices (using topic, e.g., btc_signals)

2. Flutter App (Frontend)

Install:

firebase_messaging
 → to receive push

flutter_local_notifications
 → to show notification

Workflow:

Subscribe to topic "btc_signals".

When push received, show a local notification.

Store signal info supabase or fetch from API for full history.