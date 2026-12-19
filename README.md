<div align="center">
  <img src="lib/image/Icon%20Expenza.png" alt="Expenza Logo" width="110" />
  <h1>Expenza</h1>
  <p><strong>A minimal, neumorphic, responsive Expense Tracker app built with Flutter</strong></p>

  <p>
    <a href="https://expense-tracker-expenza.vercel.app" target="_blank">
      <img src="https://img.shields.io/badge/Live%20Demo-Vercel-000000?logo=vercel&logoColor=white" alt="Live Demo" />
    </a>
    <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/Storage-Hive-FFA000" alt="Hive" />
    <img src="https://img.shields.io/badge/State-Provider-4CAF50" alt="Provider" />
    <img src="https://img.shields.io/badge/UI-Neumorphic-333333" alt="Neumorphic UI" />
  </p>
</div>

---

## ✨ Features

- **Neumorphic Design** — Soft, tactile cards and containers (`NeuCard` & `NeuContainer`) with crisp typography.
- **Responsive & Adaptive Layouts** — Powered by `responsive_framework` and `LayoutBuilder`:
  - **Mobile**: Compact single-column layout.
  - **Tablet Portrait**: Balanced full-width view with scaled charts and full-width expense cards.
  - **Tablet Landscape / Desktop**: Split-pane dashboard (summary & chart on the left, search, filters & expense list on the right).
- **Platform-Adaptive Date & Time Pickers** — Automatically renders native **iOS `CupertinoDatePicker`** wheels on iOS devices and **Material Date/Time Pickers** on Android devices.
- **Web Device Preview** — Built-in `device_preview` support on Flutter Web (`kIsWeb`) with iOS & Android device frames for instant multi-device testing.
- **Interactive Weekly Bar Chart** — Built with `fl_chart`, featuring auto-rounded Y-axis intervals, dashed horizontal gridlines, and tap/hover tooltips.
- **Swipe Actions** — Slide any expense card left or right (`flutter_slidable`) to quickly **Edit** or **Delete**.
- **Search & Time Filters** — Live search by category or note, plus **All**, **Day**, **Week**, and **Month** filters.
- **Budget Alerts & Currency Support** — Configurable weekly budget limit with visual warning banner and currency switching (`$` / `₹`).
- **PDF Export** — Generate and share/print formatted expense reports with `pdf` and `printing`.
- **Offline-First Storage** — Fast local persistence using `hive` and `hive_flutter`.

---

## 📸 Screenshots

| Home Screen | Budget Warning | Add Expense |
| :---: | :---: | :---: |
| <img src="lib/image/Expenza%20Project%20Image%20%20(Home%20Screen).png" width="240" alt="Home Screen" /> | <img src="lib/image/Expenza%20Project%20Image%20(Home%20Screen%20Warning).png" width="240" alt="Budget Warning" /> | <img src="lib/image/Expenza%20Project%20Image%20(Add%20Expense%20Screen).png" width="240" alt="Add Expense" /> |

| Update Expense | Settings | Export PDF |
| :---: | :---: | :---: |
| <img src="lib/image/Expenza%20Project%20Image%20(Update%20Expense%20Screen).png" width="240" alt="Update Expense" /> | <img src="lib/image/Expenza%20Project%20Image%20(Setting%20Screen).png" width="240" alt="Settings" /> | <img src="lib/image/Expenza%20Project%20Image%20(Export%20PDF).png" width="240" alt="Export PDF" /> |

---

## 🛠️ Tech Stack

| Layer | Package |
| :--- | :--- |
| **Framework** | Flutter & Dart |
| **State Management** | `provider` |
| **Local Database** | `hive`, `hive_flutter` |
| **Charts** | `fl_chart` |
| **Responsiveness** | `responsive_framework` |
| **Web Preview** | `device_preview` |
| **UI & Interactions** | `flutter_slidable`, `google_fonts`, `cupertino_icons` |
| **PDF & Formatting** | `pdf`, `printing`, `intl` |

---

## 📁 Project Structure

```text
lib/
├── main.dart                          # App entry point, Hive init, DevicePreview & ResponsiveBreakpoints
├── models/
│   ├── expense.dart                   # Hive Expense model
│   └── expense.g.dart                 # Generated Hive TypeAdapter
├── provider/
│   └── expense_provider.dart          # State management, CRUD, filtering & budget settings
├── screens/
│   └── home_screen.dart               # Adaptive dashboard (Mobile, Tablet, Landscape/Desktop)
├── utils/
│   └── pdf_generator.dart             # PDF report generation & export
└── widgets/
    ├── add_expense_bottom_sheet.dart  # Add/Edit sheet with iOS Cupertino & Android Material pickers
    ├── expense_bar_chart.dart         # Weekly bar chart with auto-scaled Y-axis & tooltips
    ├── expense_item.dart              # Slidable neumorphic expense card
    ├── mobile_device_section.dart     # Custom DevicePreview panel (iOS & Android only)
    ├── neu_card.dart                  # Neumorphic card widget
    ├── neu_container.dart             # Neumorphic container widget
    └── settings_bottom_sheet.dart     # Budget limit & currency selector
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (`>=3.7.0`)
- Chrome (for Web + Device Preview) or an Android/iOS device/emulator

### Installation & Run

```bash
# 1. Clone the repository
git clone https://github.com/priYansHSoni563/Expense-Tracker-App-Expenza.git
cd Expense-Tracker-App-Expenza

# 2. Install dependencies
flutter pub get

# 3. Run on Web with Device Preview (iOS & Android frames)
flutter run -d chrome

# Or run on a connected Android / iOS device
flutter run
```

---

## 👤 Author

**Priyansh Soni**  
GitHub: [@priYansHSoni563](https://github.com/priYansHSoni563)
