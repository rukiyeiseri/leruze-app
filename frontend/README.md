# Leruze — Conscious Personal Finance App

A Flutter application for expense tracking, boycott brand awareness, and environmental impact monitoring.

---

## Table of Contents

- [Overview](#overview)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Architecture](#architecture)
- [Features](#features)
- [State Management](#state-management)
- [Navigation](#navigation)
- [Data Layer](#data-layer)
- [Setup](#setup)

---

## Overview

Leruze helps users track their spending, avoid boycotted brands, and visualize the environmental cost (carbon, water, land use) of their purchases. The app is fully offline — all data is stored locally on the device.

---

## Tech Stack

| Component | Technology |
|---|---|
| Framework | Flutter (Dart 3.0+) |
| State Management | BLoC / Cubit (`flutter_bloc ^8.1.6`) |
| Local Storage | `shared_preferences ^2.3.2` |
| Charts | `fl_chart ^0.68.0` |
| Unique IDs | `uuid ^4.4.2` |
| Date Formatting | `intl ^0.19.0` (tr_TR locale) |
| Network Image Cache | `cached_network_image ^3.4.1` |
| Platform Support | Android, iOS, macOS, Web |

---

## Project Structure

```
leruze/
├── lib/
│   ├── main.dart                        # App entry point
│   ├── app.dart                         # Root widget, tab navigation shell
│   │
│   ├── core/                            # Shared infrastructure
│   │   ├── constants/
│   │   │   └── app_constants.dart       # Category list, alternative brands
│   │   ├── themes/
│   │   │   └── app_theme.dart           # Material theme, color scheme, text styles
│   │   ├── utils/
│   │   │   └── sustainability_calc.dart # Environmental impact calculation helper
│   │   └── widgets/
│   │       ├── bottom_nav_bar.dart      # Bottom navigation bar (4 tabs)
│   │       ├── main_app_bar.dart        # Top header (user icon + notification)
│   │       └── future_vision_banner.dart# Placeholder banner for upcoming features
│   │
│   └── features/                        # Feature-based modules
│       ├── splash/                      # Splash screen
│       │   └── presentation/pages/
│       │       └── splash_screen.dart
│       │
│       ├── home/                        # Dashboard
│       │   └── presentation/
│       │       ├── pages/
│       │       │   └── home_page.dart
│       │       └── widgets/
│       │           ├── expense_chart.dart          # Pie chart by category
│       │           ├── carbon_banner.dart           # Environmental impact summary
│       │           ├── recent_transactions_card.dart
│       │           └── boycott_warning_section.dart
│       │
│       ├── activity/                    # Expense history
│       │   └── presentation/
│       │       ├── pages/
│       │       │   └── activity_page.dart
│       │       └── widgets/
│       │           ├── dismissible_card.dart  # Swipe-to-delete card
│       │           ├── expense_card.dart
│       │           └── empty_screen.dart
│       │
│       ├── harcama/                     # Expense data layer + Cubit
│       │   ├── data/model/
│       │   │   └── expense_model.dart   # Expense model (includes carbon calc)
│       │   └── logic/
│       │       ├── expense_cubit.dart   # Load / add / delete operations
│       │       └── expense_state.dart   # ExpenseInitial | ExpenseLoaded
│       │
│       ├── calendar/                    # Monthly calendar view
│       │   └── presentation/
│       │       ├── pages/
│       │       │   └── calendar_page.dart
│       │       └── widgets/
│       │           ├── monthly_calendar.dart
│       │           ├── monthly_total_card.dart
│       │           ├── today_card.dart
│       │           ├── calendar_header.dart
│       │           ├── calendar_legend.dart
│       │           ├── ecological_impact_banner.dart
│       │           └── weekly_analysis.dart
│       │
│       ├── boykot/                      # Boycott brand database (boykot.co)
│       │   ├── data/
│       │   │   ├── model/
│       │   │   │   └── boycott_brand_model.dart
│       │   │   └── services/
│       │   │       └── boycott_service.dart  # JSON asset loader + filters
│       │   ├── logic/
│       │   │   ├── boycott_cubit.dart
│       │   │   └── boycott_state.dart   # Initial | Loading | Loaded | Error
│       │   └── presentation/
│       │       ├── pages/
│       │       │   ├── boycott_list_page.dart
│       │       │   └── boycott_brand_detail_page.dart
│       │       └── widgets/
│       │           ├── boycott_brand_card.dart
│       │           ├── boycott_empty_screen.dart
│       │           ├── boycott_list_header.dart
│       │           ├── boycott_reason_card.dart
│       │           ├── brand_detail_app_bar.dart
│       │           ├── brand_info_card.dart
│       │           ├── category_filter_bar.dart
│       │           └── llm_placeholder_card.dart  # Placeholder for AI feature
│       │
│       ├── boykot_dedektif/             # Boycott Dedektif brand lookup (boykotdedektifi.com)
│       │   ├── data/
│       │   │   ├── model/
│       │   │   │   └── boycott_dedektif_brand_model.dart  # Model + DedektifBrandStatus enum
│       │   │   └── services/
│       │   │       └── boycott_dedektif_service.dart  # Category-keyed JSON loader
│       │   ├── logic/
│       │   │   ├── boycott_dedektif_cubit.dart
│       │   │   └── boycott_dedektif_state.dart  # Initial | Loading | Loaded | Error
│       │   └── presentation/
│       │       ├── pages/
│       │       │   ├── boycott_dedektif_list_page.dart   # List with status + category filters
│       │       │   └── boycott_dedektif_detail_page.dart # Detail with alternatives carousel
│       │       └── widgets/
│       │           ├── dedektif_brand_card.dart          # Card with status badge
│       │           ├── dedektif_list_header.dart
│       │           ├── dedektif_status_filter.dart       # BOYKOT / ŞÜPHELİ / TEMİZ tabs
│       │           └── dedektif_alternatives_section.dart # Horizontal alternatives scroll
│       │
│       ├── add_expense/                 # Add expense form
│       │   └── presentation/
│       │       ├── pages/
│       │       │   └── add_expense_page.dart
│       │       └── widgets/
│       │           ├── add_expense_header.dart
│       │           ├── boycott_warning_box.dart    # Alert when brand is boycotted
│       │           ├── category_grid.dart          # Category selection grid
│       │           └── recent_boycott_brands.dart
│       │
│       └── rehber/                      # Guide / Education page
│           └── presentation/
│               ├── pages/
│               │   └── guide_page.dart
│               └── widgets/
│                   ├── goal_form.dart        # Savings goal creation form
│                   └── quick_actions.dart
│
├── assets/
│   └── data/
│       ├── boykot_firmalar.json         # 100+ boycott brand database (boykot.co)
│       └── boykot_dedektif.json         # Category-keyed dedektif database (boykotdedektifi.com)
│
├── pubspec.yaml
└── analysis_options.yaml
```

---

## Architecture

The app uses a **feature-based** folder structure with a **layered architecture** inside each feature:

```
features/<feature>/
├── data/
│   ├── model/    → Data models (fromJson / toJson)
│   └── services/ → External data sources (JSON asset, SharedPreferences)
├── logic/
│   ├── <feature>_cubit.dart   → Business logic and state transitions
│   └── <feature>_state.dart   → State classes
└── presentation/
    ├── pages/    → Full-screen pages
    └── widgets/  → Page-scoped UI components
```

The `core/` directory holds app-wide shared theme, constants, utilities, and reusable widgets.

---

## Features

### Dashboard (Home)
- Monthly total spending
- Pie chart by category (`fl_chart`)
- Recent transactions list
- Boycott brand warning section
- Carbon footprint summary

### Activity
- All expenses for the current month
- Swipe-to-delete (Dismissible)
- Empty state UI

### Calendar
- Monthly grid calendar
- Daily spending intensity coloring
- Weekly breakdown analysis
- Ecological impact banner

### Add Expense
- Brand name, category, amount, date input
- Real-time boycott brand detection
- Category selection grid

### Boycott Guide (boykot.co)
- JSON database with 100+ brands
- Category filtering and search
- Brand detail page (reason, alternatives)

### Boycott Dedektif (boykotdedektifi.com)
- Category-keyed JSON database covering BOYKOT / ŞÜPHELİ / TEMİZ statuses
- Status filter tabs + category filter + search
- Detail page with parsed parent company and horizontal alternatives carousel with logos
- Lazy-loaded (BlocProvider scoped to page, not global)

### Guide (Rehber)
- Conscious consumption educational content
- Savings goal creation form
- Quick action buttons

---

## State Management

The **Cubit** pattern from `flutter_bloc` is used throughout. Two global Cubits are provided to the entire widget tree via `MultiBlocProvider` in `main.dart`:

### ExpenseCubit

```
States: ExpenseInitial → ExpenseLoaded
Storage: SharedPreferences (key: 'harcamalar_v1', JSON-serialized)
Methods:
  loadExpenses()   → Load from storage
  addExpense()     → Add and auto-sort (newest first)
  deleteExpense()  → Remove by ID
```

`ExpenseLoaded` exposes derived computed fields:

| Field | Description |
|---|---|
| `currentMonthTotal` | Total spending for the current month |
| `categoryTotals` | Map of spending per category |
| `totalCarbon` | Total carbon footprint across all expenses |
| `boycottCount` | Number of purchases from boycotted brands |
| `expensesByMonth(year, month)` | Filter expenses by month |

### BoycottCubit

```
States: BoycottInitial → BoycottLoading → BoycottLoaded | BoycottError
Source: assets/data/boykot_firmalar.json
Methods:
  loadBrands()       → Parse JSON + deduplicate by brand name
Helpers on BoycottLoaded:
  isBoycotted(name)  → Case-insensitive brand name check
  getBrand(name)     → Retrieve full brand details
```

---

## Navigation

Routing uses Flutter's built-in `Navigator` API — no third-party routing package.

### Tab Navigation

`MainApp` in `app.dart` manages 4 tabs with `IndexedStack`, preserving tab state between switches:

| Tab | Page |
|---|---|
| Dashboard | `HomePage` |
| Activity | `ActivityPage` |
| Calendar | `CalendarPage` |
| Guide | `GuidePage` |

### Page Transitions

```
SplashScreen
  └─(pushReplacement)→ MainApp

ActivityPage
  └─(push)→ AddExpensePage

HomePage
  └─(push)→ BoycottListPage
              └─(push)→ BoycottBrandDetailPage
```

---

## Data Layer

### Expense Model (`expense_model.dart`)

```dart
class Expense {
  final String id;              // UUID v4
  final String brand;           // Brand name
  final String category;        // Spending category
  final double amount;          // Amount in TRY
  final DateTime date;
  final bool isBoycotted;       // Boycott status at the time of entry
  final double carbonFootprint; // Calculated by sustainability_calc
}
```

Serialization: `toJson()` / `fromJson()` for SharedPreferences persistence.

### Boycott Brand Model (`boycott_brand_model.dart`)

```dart
class BoycottBrand {
  final String name;
  final String category;
  final String reason;
  final String? imageUrl;
  final List<String> alternatives;
}
```

Source: `assets/data/boykot_firmalar.json` (bundled static data).

### Environmental Impact (`sustainability_calc.dart`)

Calculates carbon footprint, water usage, and land impact per expense based on category and amount.

---

## Setup

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run

# Build for a specific platform
flutter build apk    # Android
flutter build ios    # iOS
flutter build web    # Web
```

**Requirements:** Flutter 3.0+, Dart 3.0+
