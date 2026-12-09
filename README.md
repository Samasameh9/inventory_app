# Inventory Manager

A Flutter mobile app for managing a small store's inventory. It stores everything locally in a SQLite database, so it works offline with no server.

## Team Members

| Name | Student ID | Role |
|------|-----------|------|
| Sama Sameh | 202300258 | Database and models, Products screens |
| Nada Ahmed | 202300394 | Categories, Suppliers, Summary, navigation, theme |

## Features

- **Products**: add, view, edit, delete; search by name; filter by category; "Low stock" filter.
- **Stock control**: `+` / `-` buttons on the details screen (quantity never goes below 0).
- **Low-stock alert**: a product is low when `quantity <= minimum quantity` (red warning icon and text).
- **Categories**: full CRUD, unique names.
- **Suppliers**: full CRUD, phone validation.
- **Summary**: total products, low-stock count, total stock value, products per category.
- **Data integrity**: foreign keys with `ON DELETE RESTRICT` (a category or supplier that still has products cannot be deleted).
- **Validation** on all forms, delete confirmation dialogs, success/error messages.
- **Material 3 theme** (change the one `seed` color in `main.dart` to restyle the whole app).

## Tech Stack

- Flutter (Dart), Material 3
- SQLite through the `sqflite` package (+ `path`)

## Project Structure

```
lib/
├── main.dart                     # App entry point + global theme
├── data/
│   └── database_helper.dart      # All SQLite code (singleton)
├── models/
│   ├── category.dart
│   ├── product.dart
│   └── supplier.dart
├── screens/
│   ├── home_screen.dart          # Bottom navigation (4 tabs)
│   ├── products_screen.dart      # Tab 1: list + search + filters
│   ├── product_details_screen.dart
│   ├── product_form_screen.dart  # Add / edit product
│   ├── categories_screen.dart    # Tab 2
│   ├── suppliers_screen.dart     # Tab 3
│   └── summary_screen.dart       # Tab 4
└── widgets/
    └── common.dart               # showMessage, confirmDelete, EmptyState
```

## How to Run

### Requirements
- Flutter SDK (recent stable, 3.33 or newer; the code uses `PopScope` and `DropdownButtonFormField.initialValue`)
- Android Studio (or VS Code) with an Android emulator, or a phone with USB debugging

### Steps
```bash
git clone <your-repository-url>
cd <project-folder>
flutter pub get
flutter devices        # check that an emulator/phone is available
flutter run
```

### Build the APK
```bash
flutter build apk --release
```
The file is created at `build/app/outputs/flutter-apk/app-release.apk`. Copy it to a phone and install it, or drag it onto an emulator.
A ready-made copy is also in the `release/` folder (or the GitHub Releases page).

## How to Use

1. Open **Categories** and add at least one category (e.g. "Drinks").
2. Open **Suppliers** and add at least one supplier (phone: digits only, 10–15 digits).
3. Open **Products** and tap `+`. A product needs a category and a supplier.
4. Tap a product to change its stock, edit it, or delete it.
5. Open **Summary** to see totals and low-stock numbers.

## Database

Three tables with two one-to-many relationships:

- `categories (id, name UNIQUE)`
- `suppliers (id, name, phone)`
- `products (id, name, price, quantity, min_quantity, category_id → categories, supplier_id → suppliers)`

The database file `inventory.db` is created automatically on first launch.
