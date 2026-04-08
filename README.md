# হিসাবের খাতা — Digital Ledger for Small Businesses

A simple, offline-first digital ledger app designed for Bangladeshi small shop owners to manage customer credit, transactions, and business reports.

**App Name:** হিসাবের খাতা (Hishaher Khata)  
**Status:** MVP - Ready for Beta Testing  
**Language:** Bengali (UI)  
**Platform:** Flutter (Android + iOS)  
**Last Updated:** April 2026

---

## 🎯 Core Features (MVP v1.0)

### ✅ Customer Management
- Add/view/delete customers with name and phone
- Live balance calculation (what customers owe us vs. what we owe them)
- Quick customer search

### ✅ Transaction Ledger
- Record two types of transactions:
  - **দিলাম (Given/Credited)**: Money we gave to customer → they owe us
  - **পেলাম (Received/Paid)**: Money we received from customer → reduces balance
- Optional transaction notes, date tracking
- Automatic balance updates

### ✅ Dashboard
- Quick view of total receivable, total payable, and recent transactions
- Fast access buttons

### ✅ Reports
- Transaction history by date range (Today / 7 days / 30 days / All time)
- Given vs. Received breakdown with pie chart
- Top customers by balance

### ✅ Offline-First
- All data stored locally on device using Hive
- App works 100% without internet
- Data persists between sessions

---

## 📱 Tech Stack

- **Framework:** Flutter 3.41.5 + Dart 3.11.3
- **State Management:** Provider (ChangeNotifierProvider)
- **Local Database:** Hive 2.2.3 (optimized mobile NoSQL)
- **UI:** Material 3 + Google Fonts (Noto Sans Bengali)
- **Charts:** FL Chart 0.69.0

---

## 🏗️ Architecture

### Key Components

**DatabaseService** (Singleton)
- Wraps all Hive box operations
- CRUD for Customer & LedgerTransaction
- Aggregates: totalReceivable, totalPayable, totalGiven, totalReceived
- Balance calculated from transaction history

**Providers** (State Management)
- CustomerProvider: manages customer list, search
- TransactionProvider: manages transaction history

**Screens** (Bottom Nav)
- Home Tab: Dashboard + recent transactions
- Customers Tab: Customer list + search
- Reports Tab: Charts & analytics

**Models** (Hive-backed)
- Customer: id, name, phone, balance, createdAt
- LedgerTransaction: id, customerId, amount, isGiven, date, note

---

## 🚀 Quick Start

```bash
cd /path/to/Ledger-app

# Install dependencies
flutter pub get

# Run on desktop (development)
flutter run -d linux

# Build APK for Android
flutter build apk --release

# Build for iOS
flutter build ios --release
```

---

## 📊 Data Models

**Customer**
- `id`: UUID
- `name`: গ্রাহকের নাম
- `phone`: Optional
- `balance`: Cached total (auto-computed)
- `createdAt`: Timestamp

**LedgerTransaction**
- `id`: UUID
- `customerId`: Reference to Customer
- `amount`: টাকা
- `isGiven`: true = দিলাম, false = পেলাম
- `date`: Transaction date
- `note`: Optional memo

---

## 🎨 Design

**Colors**
- Teal (#00897B): Primary — familiar fintech brand
- Green (#388E3C): Given/Receivable
- Blue (#1565C0): Received
- Red (#D32F2F): Payable/Danger

**Typography**
- Font: Noto Sans Bengali (Google Fonts)
- Sizes: Responsive (28px headlines → 13px labels)

**Principles**
- One action per screen
- Large, accessible buttons (≥48pt)
- Fast input (≤5 seconds per transaction)
- Flat, card-based layout

---

## 🧪 Testing

```bash
# Analyze code
flutter analyze

# Run tests
flutter test

# Profile performance
flutter run --profile
```

---

## 📦 Deployment

### Android (Google Play)
```bash
flutter build appbundle --release
# Upload to Google Play Console
```

### iOS (App Store)
```bash
flutter build ios --release
# Use Xcode/Transporter to upload
```

**Pre-Release Checklist**
- Update version in pubspec.yaml
- Test on low-end devices (target demographic)
- Create privacy policy
- Prepare Bengali app icons & screenshots
- Test offline scenarios

---

## 🔄 Phase 2 Roadmap

- Cloud sync (Firebase Firestore)
- SMS/WhatsApp payment reminders
- Multi-user & roles
- QR payments (bKash/Nagad)
- PDF reports
- Inventory tracking (optional)

---

## 🐛 Known Limitations (v1.0)

- Single user (multi-user in Phase 2)
- No cloud backup (Phase 2)
- No payment gateway (Phase 2)
- Data deletions are permanent (no undo)
- Limited offline-to-online sync planning

---

## 📞 Support

- Bug Reports: issues@hishaherkhata.com
- Feature Requests: features@hishaherkhata.com
- Beta Testing: beta@hishaherkhata.com

---

## 📄 License

Proprietary © 2026 Ledger App Ltd. All rights reserved.

---

## 🙏 Credits

Built with Flutter best practices for small business owners in Bangladesh.

Inspired by: TallyKhata, simple business accounting principles.

---

**Version:** 1.0.0 (MVP)  
**Status:** ✅ Ready for Beta
