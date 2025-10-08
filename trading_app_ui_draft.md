# Trading Assistant App - UI Draft

## 📱 App Navigation
- Bottom Tab Bar with 3 main tabs:
  1. **Home**
  2. **History**
  3. **PnL (Summary)**

---

## 🏠 Home Tab
**Purpose:** Show the list of coins you follow (BTC, ETH, etc.) with their latest signal + status.

**Layout:**
- Top bar: “My Watchlist”
- List view (cards):
  - **Coin name (BTC/ETH)**
  - Current price
  - Latest signal:
    - Direction: 🟢 Long / 🔴 Short
    - Entry price, TP, SL
    - Status: `Open` | `Hit TP` | `Hit SL`
  - Small badge: ✅ success / ❌ fail / ⏳ open

👉 You can add a “+ Add Coin” button to follow more coins.

---

## 📜 History Tab (Enhanced)
**Purpose:** Browse signals in detail, with status categories.

**Main Layout:**
- Tabs: **Long | Short**
- Filter: **Day / Week / Month**
- Status filters (chips):
  - 🟡 **Running** (signal still open)
  - 🟢 **Done** (signal hit TP)
  - 🔴 **Fail** (signal hit SL)
  - ⚪ **Expired** (ended without TP/SL)

**Example View:**

```
📜 History
Tabs: [ Long | Short ]   Filters: [ Day | Week | Month ]
Status: [ 🟡 Running | 🟢 Done | 🔴 Fail | ⚪ Expired ]

-------------------------------------------------------
10:00 AM  BTC Long  
Entry:100k TP:101k SL:99.5k  
🟢 Done (Hit TP)  
-------------------------------------------------------
11:30 AM  ETH Short  
Entry:3.3k TP:3.1k SL:3.4k  
🔴 Fail (Hit SL)  
-------------------------------------------------------
13:00 PM  BTC Long  
Entry:102k TP:103k SL:101k  
🟡 Running  
-------------------------------------------------------
```

**Card Style Idea:**
- Top Row: Coin icon + Direction (`BTC | Long`)
- Middle Row: `Entry • TP • SL`
- Bottom Row: Status badge with colors:
  - 🟡 Running → Yellow
  - 🟢 Done → Green
  - 🔴 Fail → Red
  - ⚪ Expired → Gray

---

## 📊 PnL (Summary) Tab
**Purpose:** Show performance report.

**Layout:**
- Date range selector → **Day / Week / Month**
- Statistics section:
  - **Total signals:** 20
  - **Win (Hit TP):** 12
  - **Loss (Hit SL):** 6
  - **Expired:** 2
  - **Win Rate:** 60%
- Chart section:
  - Bar chart (Wins vs Losses per day)
  - Line chart (Equity curve: % gain/loss over time)
- Quick summary:
  - 🟢 Best coin this week: BTC (70% win)
  - 🔴 Worst coin: ETH (40% win)

---

## ✨ Improvements & Ideas
- Push → History sync: auto-save signals from notifications.
- Signal detail page: tap to view chart snapshot.
- PnL filter by coin: show performance per coin.
- Dark mode UI for traders 😎.
