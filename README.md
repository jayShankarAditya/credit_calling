# Credit Calling - IBSA Report Web App

An interactive Flutter web application for HDFC Bank to manage and submit "Credit Calling IBSA Reports" for different business segments (SME & Retail).

This application allows bank employees to:
- View all drafted, submitted, and failed IBSA reports on a dynamic Dashboard.
- Search reports by Customer ID, Phone Number, Customer Name, or Proposal ID.
- Open individual IBSA reports to view and edit Customer Details and Date Ranges.
- Edit Account Details directly within a data table.
- Add and remove Company and Sister Company names dynamically.
- Save progress as "Draft" or "Submit" the final report.

> **Note:** The current version of this app works completely **standalone**. Data is handled via a static in-memory data store for easy setup and testing, requiring no external backend or database.

---

## 1. Setup Instructions

To run this Flutter Web application, you need to install the Flutter SDK on your machine.

### Windows Setup

1. **System Requirements**: Windows 10 or later (64-bit), Git for Windows.
2. **Download Flutter**: Get the latest stable release of the Flutter SDK from the [official Flutter Windows install page](https://docs.flutter.dev/get-started/install/windows).
3. **Extract**: Extract the zip file and place the contained `flutter` folder in a desired installation location (e.g., `C:\src\flutter`).
4. **Update Path**:
   - Open Windows Search, type **"env"** and select **"Edit environment variables for your account"**.
   - Under "User variables", find the `Path` variable and click **Edit**.
   - Click **New** and add the full path to `flutter\bin` (e.g., `C:\src\flutter\bin`).
5. **Install Chrome**: Make sure Google Chrome is installed, as this is required for Flutter Web debugging.
6. **Verify Installation**: Open a new Command Prompt or PowerShell window and run:
   ```cmd
   flutter doctor
   ```
   Ensure that the "Chrome" and "Flutter" checks pass.

### macOS Setup

1. **System Requirements**: macOS Yosemite (10.10) or later, Xcode (for developer tools).
2. **Download Flutter**: Get the latest stable release for Apple Silicon (or Intel) from the [official Flutter macOS install page](https://docs.flutter.dev/get-started/install/macos).
   *(Alternatively, if using Homebrew, you can run `brew install --cask flutter`)*
3. **Extract**: Extract the file to a desired location, for example:
   ```bash
   cd ~/development
   unzip ~/Downloads/flutter_macos_arm64_x.x.x-stable.zip
   ```
4. **Update Path**:
   Add flutter to your PATH by adding the following line to your `~/.zshrc` (or `~/.bash_profile`):
   ```bash
   export PATH="$PATH:`pwd`/flutter/bin"
   ```
   Then run `source ~/.zshrc`.
5. **Install Chrome**: Ensure Google Chrome is installed.
6. **Verify Installation**: Open a new terminal and run:
   ```bash
   flutter doctor
   ```

---

## 2. Run and Test

Once Flutter is installed and configured, follow these steps to run the application locally in the browser:

1. Open a terminal or command prompt.
2. Navigate to the root directory of the project:
   ```bash
   cd /Users/jay/.gemini/antigravity/scratch/credit_calling
   ```
   *(Windows users: adjust the path to wherever you cloned or unzipped the repository).*
3. Get the project dependencies:
   ```bash
   flutter pub get
   ```
4. Run the web application on Google Chrome:
   ```bash
   flutter run -d chrome
   ```

A Chrome window will automatically open and load the application.

---

## 3. Understanding the Codebase

The application is modularized into several directories under the `/lib` folder. Below is a comprehensive breakdown of every folder and what exactly each file does.

### `lib/` (Root App Logic)
- **`main.dart`**: The entry point of the Flutter application. It initializes the app, sets globally applied themed properties (from `AppTheme`), and defines `DashboardScreen` as the initial home screen.

### `lib/models/` (Data Structures & State)
Contains the conceptual blueprints for the data used throughout the app.
- **`models.dart`**: Defines the data models.
  - `ReportStatus` Enum: Tracks if a report is `completed`, `drafted`, or `failed`.
  - `Report` Class: A lightweight model used specifically for the Dashboard summary row.
  - `AccountDetail` Class: Represents a single bank account row (Account number, type, limits).
  - `ReportDetail` Class: The heavy model containing the full breadth of a single proposal (Customer Info, Dates, nested lists of `AccountDetail`, Company names, Sister Company names).
  - `SampleData` Class: Acts as the static, hardcoded data provider. It contains 10 dummy customer records initialized into memory to simulate a real database.

### `lib/services/` (Data Fetching Layer)
Handles communication between the UI and the data source.
- **`api_service.dart`**: The orchestrator for fetching data. It used to connect to a REST API but now intercepts requests and returns data instantly from `SampleData` in `models.dart`. It handles:
  - `fetchReports()`: Pulls the list of reports, handling local searching/filtering.
  - `fetchReportDetail()`: Pulls a specific report by its `proposalId`.
  - `saveReport()`: Simulates the action of saving a draft or submitting a report.

### `lib/theme/` (Design System)
Centralized styling configuration to ensure visual consistency across all screens without hardcoding colors everywhere.
- **`app_theme.dart`**: Contains the `AppColors` class, a static dictionary representing the color palette (Primary Blue, Text Colors, Background hues, Status Badge colors, etc.) and typography text styles.

### `lib/screens/` (Full Page Layouts)
Contains the top-level structural pages that manage navigation and full page state.
- **`dashboard_screen.dart`**: The default starting view. It loads the `ApiService.fetchReports()`, handles the search bar input locally filtering the list, and renders the data table of reports. Clicking a row navigates the user to `ReportDetailScreen`.
- **`report_detail_screen.dart`**: The detail view when navigating into a specific proposal. Extensively manages local state via `TextEditingController`s for customer details. It constructs the split layout: Date Pickers, the editable Account Table, the Company chips, and routes action buttons back to `ApiService.saveReport()`.
- **`coming_soon_screen.dart`**: A simple, visually appealing placeholder screen. When the user toggles from the "SME" segment to "Retail" segment from the top-level toggle widget, this screen appears instead of the underlying data table since Retail is not yet built.

### `lib/widgets/` (Reusable UI Components)
Granular, modular UI pieces that are used repeatedly inside screens to keep code clean and DRS ("Don't Repeat Yourself").
- **`header_widget.dart`**: The top-most blue navigation bar. Contains the HDFC Bank logo (loaded from `/assets/hdfc_logo.png`) and the static application title "Credit calling • IBSA Report".
- **`segment_toggle.dart`**: The sliding pill-box toggle button located right below the header. It switches the app state between the "SME" and "Retail" contexts.
- **`company_chips_section.dart`**: Used twice inside the Report Detail screen. It is a custom component that iterates over a list of strings and renders them as pill-shaped "Chips" with an "X" delete icon. It also exposes a text field to let the user type and dynamically append a newest string into the list.
- **`validation_dialog.dart`**: A reusable popup modal (AlertDialog). It is triggered (for example, in the Report Detail screen if a user tries to add more than 5 bank accounts) presenting an error icon, a customizable message string, and an "Okay" dismissal button.
- **`bank_tabs.dart`**: *(Legacy/Unused)* A generic tab bar component originally intended to split functionality, kept in case of future structural changes but not actively rendered in the current flow.

### Outside of `lib/`
- **`pubspec.yaml`**: The Flutter package manager file. It registers external dependencies (like `intl` for Date Formatting, `cupertino_icons` for Apple styling defaults) and declares local static assets (like `assets/hdfc_logo.png`) so the Flutter bundler can pack them into the web build.
- **`web/`**: Contains the HTML `index.html` structure and app manifest required specifically for compiling the codebase into a Javascript-based Web App.
- **`test/`**: Contains `widget_test.dart`, a boilerplate template file for structuring automated unit and component testing.
