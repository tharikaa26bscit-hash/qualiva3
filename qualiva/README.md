# Qualiva

A clean, Material 3 Flutter mobile application for quality assurance, checklists, and inspection tracking.

## Features

- **Dashboard:** Live overview of total, passed, in-progress, and failed inspections with a pass-rate summary.
- **Inspections List:** Search and filter inspections by status (`All`, `Pending`, `In Progress`, `Passed`, `Failed`).
- **Create & Update Inspections:** Add new quality checks with title, category, priority, assignee, and checklist items.
- **Inspection Detail:** Toggle checklist items, update inspection status, and delete entries.
- **Settings:** Switch between Light, Dark, and System themes, or reset sample data.

## Folder Structure

```text
qualiva/
├── pubspec.yaml
├── analysis_options.yaml
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── constants/app_constants.dart
│   │   ├── theme/app_theme.dart
│   │   └── utils/date_formatter.dart
│   ├── models/
│   │   ├── inspection_item.dart
│   │   └── project_summary.dart
│   ├── services/
│   │   └── qualiva_store.dart
│   ├── widgets/
│   │   ├── empty_state.dart
│   │   ├── inspection_tile.dart
│   │   └── metric_card.dart
│   └── screens/
│       ├── create_inspection_screen.dart
│       ├── dashboard_screen.dart
│       ├── home_shell.dart
│       ├── inspection_detail_screen.dart
│       ├── inspections_screen.dart
│       └── settings_screen.dart
└── test/
    └── widget_test.dart
```

## Getting Started

1. Ensure the Flutter SDK is installed and available on your `PATH`.
2. Navigate to the project folder and generate platform runners if needed:
   ```bash
   cd qualiva
   flutter create . --project-name qualiva --org com.example --platforms=android,web
   ```
3. Install dependencies and run:
   ```bash
   flutter pub get
   flutter run
   ```
4. Analyze and test:
   ```bash
   flutter analyze
   flutter test
   ```
