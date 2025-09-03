# CoinCap Flutter App

A modern Flutter application that displays cryptocurrency prices using the CoinCap API. Built with Clean Architecture principles, BLoC state management, and reactive programming with RxDart.

## 📱 Features

- **Real-time Cryptocurrency Data**: Fetches live coin prices from CoinCap API
- **Infinite Scrolling**: Load more coins with smooth pagination
- **Pull-to-Refresh**: Refresh coin data with swipe gesture
- **Random Color Cards**: Each coin displays with a unique random color
- **Debounced Actions**: Prevents spam requests with 2-second debouncing
- **Error Handling**: Comprehensive error handling with retry mechanisms
- **Offline Support**: Shows cached data when network fails
- **Clean Architecture**: Follows Clean Architecture principles for maintainability

## 🏗️ Architecture

This project follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── app.dart                    # Main app widget
├── main.dart                   # App entry point
├── config/
│   └── dependencies.dart       # Dependency injection setup
├── core/
│   ├── api/
│   │   └── api_client.dart     # HTTP client configuration
│   ├── constants/
│   │   └── network_constants.dart # Network constants
│   ├── exceptions/
│   │   └── api_exceptions.dart # Custom exception classes
│   └── utils/
│       └── debouncer.dart      # Debouncing utility
└── features/
    └── coin/
        ├── data_sources/       # Data layer
        ├── models/             # Data models
        ├── repositories/       # Repository layer
        └── presentation/       # UI layer
            ├── application/    # BLoC/Cubit
            ├── pages/          # Screen widgets
            └── widgets/        # Reusable widgets
```

## 🛠️ Technologies Used

- **Flutter SDK**: ^3.8.1
- **Dio**: HTTP client for API requests
- **BLoC/Cubit**: State management
- **RxDart**: Reactive programming
- **flutter_dotenv**: Environment variable management
- **Equatable**: Value equality for objects

## 📋 Prerequisites

- Flutter SDK 3.8.1 or higher
- Dart SDK 3.8.1 or higher
- Android Studio / VS Code
- Android device/emulator or iOS device/simulator

## 🚀 Getting Started

### 1. Clone the Repository

```bash
git clone <repository-url>
cd coincap
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Environment Setup

Create a `.env` file in the root directory:

```env
# .env
API_KEY=your_coincap_api_key_here
```

**Note**: The CoinCap API doesn't require an API key for basic usage, but you can get one for higher rate limits from [CoinCap.io](https://pro.coincap.io/api-docs).

If you don't have an API key, you can leave it empty:

```env
# .env
API_KEY=
```

### 4. Run the Application

```bash
# For development
flutter run

# For Android release
flutter run --release

# For iOS release
flutter run --release
```

## 🔧 Configuration

### API Configuration

The app uses the CoinCap API v2. You can modify the base URL and endpoints in:

```dart
// lib/core/constants/network_constants.dart
class NetworkConstants {
  static const String baseUrl = 'https://api.coincap.io/v2';
  static const String assetsEndpoint = '/assets';
}
```

### Pagination Settings

Adjust pagination settings in the CoinCubit:

```dart
// lib/features/coin/presentation/application/coin/coin_cubit.dart
static const int _pageSize = 15; // Number of coins per page
```

### Debouncing Settings

Modify debounce duration in the CoinPage:

```dart
// lib/features/coin/presentation/pages/coin_page.dart
_debouncer = Debouncer(delay: const Duration(seconds: 2));
```

## 📦 Dependencies

### Production Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8 # iOS style icons
  dio: ^5.9.0 # HTTP client
  flutter_bloc: ^9.1.1 # State management
  flutter_dotenv: ^6.0.0 # Environment variables
  rxdart: ^0.28.0 # Reactive programming
  equatable: ^2.0.7 # Value equality
```

## 🔄 State Management

The app uses **BLoC/Cubit** pattern for state management with the following states:

- `CoinInitial`: Initial state
- `CoinLoading`: Loading first page
- `CoinLoadingMore`: Loading additional pages
- `CoinLoaded`: Successfully loaded coins
- `CoinError`: Error occurred with optional cached data

### Example Usage

```dart
BlocBuilder<CoinCubit, CoinState>(
  builder: (context, state) {
    return switch (state) {
      CoinInitial() => InitialWidget(),
      CoinLoading() => LoadingWidget(),
      CoinLoaded() => CoinsListWidget(state.coins),
      CoinError() => ErrorWidget(state.message),
    };
  },
)
```

## 🌐 API Integration

### CoinCap API Endpoints

- **Base URL**: `https://api.coincap.io/v2`
- **Assets**: `/assets` - Get cryptocurrency data
- **Pagination**: Uses `limit` and `offset` parameters

### Example API Response

```json
{
  "data": [
    {
      "id": "bitcoin",
      "rank": "1",
      "symbol": "BTC",
      "name": "Bitcoin",
      "supply": "19915362.000000000000000000",
      "maxSupply": "21000000.000000000000000000",
      "marketCapUsd": "2216445361906.500000000000000000",
      "volumeUsd24Hr": "25639276152.222045898437500000",
      "priceUsd": "111293.250000000000000000",
      "changePercent24Hr": "1.8657854726552552",
      "vwap24Hr": "111002.64049615223",
      "explorer": "https://blockchain.info/",
      "tokens": {}
    }
  ],
  "timestamp": 1699123456789
}
```

## 🎨 UI Components

### CoinCard Widget

Displays individual coin information with:

- Random colored background
- Coin name and symbol
- Formatted price (2 decimal places)
- Responsive design

### CoinsList Widget

A sliver-based list widget that:

- Displays coins in a scrollable list
- Handles empty states
- Supports infinite scrolling

## 🔧 Error Handling

The app implements comprehensive error handling:

### Network Errors

- Connection timeout
- Server errors (4xx, 5xx)
- Network unavailable

### Custom Exceptions

```dart
class NetworkException extends ApiException {
  const NetworkException(super.message);
}

class ServerException extends ApiException {
  const ServerException(super.message);
}
```

### Error Recovery

- Retry mechanisms for failed requests
- Cached data display during errors
- User-friendly error messages
