# Trading App Project

A comprehensive Flutter-based trading application featuring stock analysis, portfolio management, and security features.

## Project Structure

The project has been refactored to separate the entry point from the core structure:
- **`lib/main.dart`**: The application entry point.
- **`lib/mainv1.dart`**: The core application structure (Screens, Navigation, Themes).
- **`lib/`**: Contains active feature modules (profile, trading, news, etc.).

## Key Features

### 📈 Trading & Analysis
- **Stock Screener & Trending**: Analyze market trends (`treanding.dart`, `screener.dart`).
- **Stock Details**: Deep dive into stock performance (`stock_details.dart`).
- **Portfolio Management**: Track your assets and holdings (`portfolio.dart`).
- **Simulation**: Practice trading with a built-in simulator (`simulator.dart`).
- **Wishlist**: Watch favorite stocks (`wishlist.dart`).

### 🔐 Security & User
- **Biometric & PIN Lock**: Secure access (`bio.dart`, `pin_lock_screen.dart`).
- **Authentication**: Two-factor authentication (`two_factor.dart`).
- **Profile**: User management and KYC (`profile.dart`, `pinfo.dart`).

### 💸 Financials
- **Transactions**: Buy and Sell operations (`buy.dart`, `sell.dart`).
- **Wallet**: Top-up and withdraw funds (`topup.dart`).
- **Tax**: Tax calculation Features (`tax.dart`).

### 📰 Information
- **News**: Real-time news feed and sentiment (`newsmail.dart`).
- **Notifications**: Alerts and updates (`notification.dart`).

## Getting Started

1.  **Dependencies**: Run `flutter pub get` to install required packages.
2.  **Run**: Execute `flutter run lib/main.dart` to start the application.

## Development

The main application logic resides in `lib/mainv1.dart`.
Feature-specific code is modularized in the `lib` directory.
