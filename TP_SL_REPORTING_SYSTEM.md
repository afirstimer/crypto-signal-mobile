# TP/SL Checking and Reporting System

## Overview
The system now automatically checks for Take Profit (TP) and Stop Loss (SL) hits on existing signals and logs them to a comprehensive reporting system that feeds into the PnL tab.

## How It Works

### 1. **Automatic TP/SL Checking**

#### `/run-strategy` Endpoint (Primary)
- **What it does**: Creates new signals AND automatically checks existing signals for TP/SL hits
- **When it runs**: Called by cron job or manually from mobile app
- **Process**:
  1. Creates new signals based on watchlist coins
  2. **Automatically checks all open signals for TP/SL hits**
  3. Logs any hits to the reporting system
  4. Updates signal status in database
  5. Sends notifications

#### `/check-targets` Endpoint (Standalone)
- **What it does**: Only checks existing signals for TP/SL hits (doesn't create new signals)
- **When to use**: For manual checking or separate monitoring
- **Process**:
  1. Gets current market prices
  2. Checks all open signals against TP/SL levels
  3. Logs hits to reporting system
  4. Updates signal status

### 2. **TP/SL Hit Detection Logic**

```python
# For LONG signals:
if current_price >= signal.tp_price:
    hit_target = "HIT_TP"  # WIN (Green)
elif current_price <= signal.sl_price:
    hit_target = "HIT_SL"  # LOSS (Red)

# For SHORT signals:
if current_price <= signal.tp_price:
    hit_target = "HIT_TP"  # WIN (Green)
elif current_price >= signal.sl_price:
    hit_target = "HIT_SL"  # LOSS (Red)
```

### 3. **Reporting System Integration**

#### When TP/SL is Hit:
1. **Signal Status Updated**: `OPEN` → `HIT_TP` or `HIT_SL`
2. **Exit Price Recorded**: Price when TP/SL was hit
3. **PnL Calculated**: Profit/Loss percentage
4. **Reporting Logged**: Entry added to `signal_outcomes` table
5. **Daily Report Updated**: Aggregated statistics updated
6. **Notifications Sent**: FCM and Telegram alerts

#### Reporting Tables:
- **`signal_outcomes`**: Individual signal results
- **`daily_reports`**: Daily aggregated PnL data
- **`weekly_reports`**: Weekly aggregated PnL data
- **`monthly_reports`**: Monthly aggregated PnL data

### 4. **Mobile App PnL Tab**

#### Real-Time Data:
- **Statistics**: Total signals, wins, losses, win rate
- **Performance**: Total PnL %, Total PnL $
- **Top Performers**: Best and worst coins
- **Time Ranges**: Day, Week, Month views

#### Data Sources:
- **Daily**: `/pnl/daily/{date}` endpoint
- **Weekly**: `/pnl/weekly/{week_start}` endpoint  
- **Monthly**: `/pnl/monthly/{month_year}` endpoint

## API Endpoints

### 1. **`/run-strategy`** (Recommended)
```http
GET /run-strategy?coins=BTC,ETH,SOL
```
**Response includes:**
- New signals created
- Targets checked count
- Reporting logged status

### 2. **`/check-targets`** (Standalone)
```http
GET /check-targets
```
**Response includes:**
- Number of targets processed
- Details of each hit signal

### 3. **`/pnl/daily/{date}`**
```http
GET /pnl/daily/2024-01-15
```
**Response includes:**
- Daily statistics (wins, losses, win rate)
- Total PnL percentage and amount
- Best/worst performing coins

## Signal Lifecycle

### 1. **Signal Creation**
```
Signal Created → Status: OPEN → TP/SL Set
```

### 2. **Price Monitoring**
```
Current Price Check → Compare with TP/SL → Hit Detected?
```

### 3. **TP Hit (WIN)**
```
TP Hit → Status: HIT_TP → Green Panel → WIN Logged → PnL Updated
```

### 4. **SL Hit (LOSS)**
```
SL Hit → Status: HIT_SL → Red Panel → LOSS Logged → PnL Updated
```

### 5. **Expired Signal**
```
No Hit After Time → Status: EXPIRED → Orange Panel → EXPIRED Logged
```

## Visual Indicators

### Mobile App Panels:
- **🟢 Green Panel**: TP Hit (WIN) - Success
- **🔴 Red Panel**: SL Hit (LOSS) - Failure  
- **🟠 Orange Panel**: Expired - No TP/SL hit
- **⚪ Gray Panel**: No Signal - Waiting

### PnL Tab Display:
- **Statistics Card**: Total signals, wins, losses, win rate
- **Performance Card**: Total PnL %, Total PnL $
- **Top Performers Card**: Best and worst coins

## Database Schema

### Signal Outcomes Table:
```sql
CREATE TABLE signal_outcomes (
    id BIGINT PRIMARY KEY,
    signal_id BIGINT REFERENCES signals(id),
    symbol TEXT NOT NULL,
    signal_type TEXT NOT NULL,
    entry_price NUMERIC(18,2),
    exit_price NUMERIC(18,2),
    tp_price NUMERIC(18,2),
    sl_price NUMERIC(18,2),
    outcome TEXT NOT NULL, -- 'WIN', 'LOSS', 'EXPIRED'
    pnl_percent NUMERIC(6,2),
    pnl_amount NUMERIC(18,2),
    signal_time TIMESTAMPTZ,
    exit_time TIMESTAMPTZ,
    duration_minutes INT
);
```

### Daily Reports Table:
```sql
CREATE TABLE daily_reports (
    id BIGINT PRIMARY KEY,
    report_date DATE UNIQUE,
    total_signals INT,
    wins INT,
    losses INT,
    expired INT,
    win_rate NUMERIC(5,2),
    total_pnl_percent NUMERIC(8,2),
    total_pnl_amount NUMERIC(18,2),
    best_coin TEXT,
    worst_coin TEXT
);
```

## Testing the System

### 1. **Create Signals**
```bash
curl "https://trading-btc-bot.onrender.com/run-strategy?coins=BTC,ETH"
```

### 2. **Check Targets**
```bash
curl "https://trading-btc-bot.onrender.com/check-targets"
```

### 3. **View PnL Report**
```bash
curl "https://trading-btc-bot.onrender.com/pnl/daily/2024-01-15"
```

### 4. **Mobile App**
- Install: `TradingBotMobileApp_PnLReporting.apk`
- Open PnL tab to see real-time reporting data
- Generate signals and watch them resolve automatically

## Key Features

### ✅ **Automatic TP/SL Checking**
- Every `/run-strategy` call checks existing signals
- Real-time price monitoring
- Automatic status updates

### ✅ **Comprehensive Reporting**
- Individual signal outcomes tracked
- Daily/Weekly/Monthly aggregation
- Best/worst coin performance

### ✅ **Real-Time PnL Display**
- Live statistics in mobile app
- Visual indicators for signal status
- Historical performance tracking

### ✅ **Notification System**
- FCM push notifications for TP/SL hits
- Telegram alerts for outcomes
- Sound notifications in mobile app

## Summary

The system now provides **complete TP/SL monitoring and reporting**:

1. **`/run-strategy`** creates new signals AND checks existing ones for TP/SL hits
2. **`/check-targets`** can be used standalone for manual checking
3. **All hits are automatically logged** to the reporting system
4. **PnL tab shows real-time data** from the reporting tables
5. **Green panels for wins, red panels for losses** with proper PnL tracking

The mobile app's PnL tab now displays **real aggregated data** instead of mock data, showing actual trading performance with proper win/loss tracking and reporting.

