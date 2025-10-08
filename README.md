# 📱 Trading Bot Mobile App

A Flutter mobile application for monitoring and managing your BTC/USDT trading bot. This app provides real-time monitoring of trading signals, performance reports, and bot status management.

## 🚀 Features

### Core Functionality
- **Real-time Dashboard**: Monitor bot status, current BTC price, and recent signals
- **Signal Management**: View all trading signals with detailed information
- **Performance Reports**: Daily and weekly performance analytics
- **Settings Management**: Configure API endpoints and notification preferences
- **Pull-to-Refresh**: Easy data refresh with intuitive gestures

### Signal Monitoring
- ✅ **Signal History**: Complete history of all trading signals
- 📊 **Status Tracking**: Real-time signal status (OPEN, CLOSED, TP_HIT, SL_HIT)
- 💰 **P&L Tracking**: Profit/loss tracking for each signal
- 🎯 **Target Monitoring**: Take profit and stop loss level tracking

### Performance Analytics
- 📈 **Daily Reports**: Today's trading performance summary
- 📊 **Weekly Reports**: Extended performance analysis
- 🎯 **Win Rate**: Success rate calculations
- 💰 **Net P&L**: Overall profit/loss tracking

## 🛠 Tech Stack

- **Framework**: Flutter 3.9.2+
- **State Management**: Provider
- **HTTP Client**: http package
- **Local Storage**: SharedPreferences
- **Notifications**: flutter_local_notifications
- **UI Components**: Material Design 3
- **Charts**: charts_flutter

## 📱 Screenshots

### Dashboard
- Bot status and current BTC price
- Recent signals overview
- Performance summary
- Quick action buttons

### Signals
- Complete signal history
- Filter by status (All, Open, Closed)
- Detailed signal information
- P&L tracking

### Reports
- Daily and weekly performance reports
- Win rate and success metrics
- Overall performance summary

### Settings
- API configuration
- Notification preferences
- Auto-refresh settings
- App information

## 🔧 Setup Instructions

### Prerequisites
- Flutter SDK 3.9.2 or higher
- Android Studio or VS Code with Flutter extension
- Android device or emulator

### Installation

1. **Clone the repository**:
   ```bash
   git clone <your-repo-url>
   cd trading_mobile_app
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Configure API endpoint**:
   - Open `lib/services/api_service.dart`
   - Update the `baseUrl` with your trading bot's API endpoint
   - Example: `https://your-trading-bot.onrender.com`

4. **Run the app**:
   ```bash
   flutter run
   ```

### Configuration

#### API Configuration
The app connects to your trading bot's REST API. Make sure your bot is running and accessible at the configured URL.

#### Required API Endpoints
Your trading bot should provide these endpoints:
- `GET /status` - Bot status and current position
- `GET /price-check` - Current BTC price
- `GET /signals` - Recent trading signals
- `GET /daily-report` - Daily performance report
- `GET /weekly-report` - Weekly performance report
- `GET /test-telegram` - Test Telegram connection
- `GET /send-status` - Send status update
- `GET /run-strategy` - Manually run strategy
- `GET /check-targets` - Check price targets

## 📱 App Structure

```
lib/
├── models/           # Data models
│   ├── signal.dart
│   ├── bot_status.dart
│   └── report.dart
├── providers/        # State management
│   └── trading_provider.dart
├── screens/          # UI screens
│   ├── dashboard_screen.dart
│   ├── signals_screen.dart
│   ├── reports_screen.dart
│   └── settings_screen.dart
├── services/         # API services
│   └── api_service.dart
├── widgets/          # Reusable widgets
│   ├── status_card.dart
│   ├── price_card.dart
│   ├── signal_list_tile.dart
│   └── pnl_summary_card.dart
└── main.dart         # App entry point
```

## 🎨 UI/UX Features

### Material Design 3
- Modern Material Design 3 components
- Consistent theming and color schemes
- Dark and light theme support
- Responsive design for different screen sizes

### User Experience
- Intuitive navigation with clear visual hierarchy
- Pull-to-refresh functionality
- Loading states and error handling
- Smooth animations and transitions

### Accessibility
- Screen reader support
- High contrast support
- Scalable text
- Touch target optimization

## 🔔 Notifications

The app supports local notifications for:
- New trading signals
- Signal status changes
- Performance alerts
- Error notifications

## 📊 Data Models

### Signal
```dart
class Signal {
  final int id;
  final DateTime signalTime;
  final String type; // 'BUY' or 'SELL'
  final double entryPrice;
  final double? tpPrice;
  final double? slPrice;
  final String status; // 'OPEN', 'CLOSED', 'TP_HIT', 'SL_HIT'
  final double? exitPrice;
  final DateTime? exitTime;
  final double? pnlPercent;
}
```

### Bot Status
```dart
class BotStatus {
  final String status; // 'RUNNING', 'STOPPED', 'ERROR'
  final String currentPosition; // 'NONE', 'LONG', 'SHORT'
  final double? currentPrice;
  final DateTime? lastUpdate;
  final String? errorMessage;
}
```

### Report
```dart
class Report {
  final int id;
  final DateTime reportDate;
  final int totalSignals;
  final int tpCount;
  final int slCount;
  final double netPnlPercent;
  final int closedSignals;
  final int openSignals;
}
```

## 🚀 Deployment

### Android APK
```bash
flutter build apk --release
```

### Android App Bundle
```bash
flutter build appbundle --release
```

## 🔧 Development

### Code Generation
If you modify the data models, run:
```bash
flutter packages pub run build_runner build
```

### Testing
```bash
flutter test
```

### Linting
```bash
flutter analyze
```

## 📱 Requirements

- **Android**: API level 21+ (Android 5.0+)
- **Flutter**: 3.9.2+
- **Dart**: 3.0.0+

## 🔒 Security

- API endpoints should use HTTPS
- Sensitive data is stored locally using SharedPreferences
- No API keys or secrets are hardcoded in the app
- All network requests use proper error handling

## 🐛 Troubleshooting

### Common Issues

1. **Connection Errors**
   - Check if the trading bot API is running
   - Verify the API URL in settings
   - Check network connectivity

2. **Data Not Loading**
   - Pull down to refresh
   - Check API endpoint configuration
   - Verify bot status

3. **Notifications Not Working**
   - Check notification permissions
   - Verify notification settings
   - Restart the app

## 🔮 Future Enhancements

- [ ] Push notifications for real-time alerts
- [ ] Offline mode with data caching
- [ ] Advanced charting and technical analysis
- [ ] Multi-asset support
- [ ] Portfolio management
- [ ] Social features and sharing
- [ ] Advanced filtering and search
- [ ] Export functionality for reports

## 📞 Support

For issues and questions:
1. Check the troubleshooting section
2. Verify API endpoint configuration
3. Check Flutter and Android setup
4. Review app logs for error details

## ⚠️ Disclaimer

This mobile app is designed to work with your trading bot system. Always ensure your trading bot is properly configured and tested before using in live trading environments. Trading cryptocurrencies involves substantial risk of loss.

---

**Happy Trading! 📈📱**