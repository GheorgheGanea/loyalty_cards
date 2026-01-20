# Loyalty Cards

A cross-platform Flutter app for managing all your loyalty cards in one place. Scan, store, and quickly access your cards without carrying physical cards.

## Features

### Card Management
- **Add cards** via camera scan, manual entry, or import from screenshots
- **Auto-detect** barcode vs QR code type
- **Auto-recognize card names** from text in images using Google ML Kit
- **Search** cards by name for quick access
- **Smart sorting** - most frequently used cards appear at the top

### Import from Screenshots
- Import loyalty cards directly from screenshots in your gallery
- Full image preserved as card thumbnail
- Automatic barcode/QR code detection
- Text recognition to auto-fill card names (supports 50+ common brands)

### Soft Delete & Recovery
- Deleted cards are hidden, not permanently removed
- View all deleted cards in a dedicated screen
- Restore accidentally deleted cards
- Permanently delete when you're sure

### Card Display
- Clean card list with thumbnails
- Full-screen barcode/QR code display for scanning at checkout
- Card name and value shown clearly
- Usage counter tracks how often you use each card

## Screenshots

| Home Screen | Add Card | Card Detail |
|-------------|----------|-------------|
| Card list with search | Scan or import | Full barcode display |

## Tech Stack

- **Flutter** - Cross-platform UI framework
- **Provider** - State management
- **mobile_scanner** - Camera barcode/QR scanning
- **google_mlkit_text_recognition** - OCR for card name detection
- **barcode_widget** - Barcode/QR code rendering
- **shared_preferences** - Local data persistence
- **image_picker** - Gallery/camera image selection

## Getting Started

### Prerequisites
- Flutter SDK 3.10.7 or higher
- Xcode (for iOS)
- Android Studio (for Android)

### Installation

1. Clone the repository:
```bash
git clone https://github.com/yourusername/loyalty-cards.git
cd loyalty-cards
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run on iOS:
```bash
cd ios && pod install && cd ..
flutter run
```

4. Run on Android:
```bash
flutter run
```

### iOS Setup
The app requires camera access. Permissions are already configured in `Info.plist`:
- `NSCameraUsageDescription` - For scanning barcodes
- `NSPhotoLibraryUsageDescription` - For importing from gallery

Minimum iOS deployment target: **15.5**

**Before building for iOS:**
1. Open `ios/Runner.xcodeproj` in Xcode
2. Select the Runner target → Signing & Capabilities
3. Set your Development Team
4. Change the Bundle Identifier to your own (e.g., `com.yourname.loyaltycards`)

### Android Setup
Camera permission is configured in `AndroidManifest.xml`.

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── loyalty_card.dart     # Card data model
├── providers/
│   └── cards_provider.dart   # State management
├── screens/
│   ├── home_screen.dart      # Main card list
│   ├── add_card_screen.dart  # Add/import cards
│   ├── card_detail_screen.dart # Full barcode view
│   ├── scan_card_screen.dart # Camera scanner
│   └── deleted_cards_screen.dart # Manage deleted
└── widgets/
    └── card_tile.dart        # Card list item
```

## Supported Barcode Formats

- QR Code
- Code 128 (standard loyalty card format)
- All formats supported by mobile_scanner

## Brand Recognition

The app recognizes 50+ common brands including:
- Retail: Target, Walmart, Costco, IKEA, Best Buy, Home Depot
- Grocery: Kroger, Safeway, Whole Foods, Trader Joe's, Aldi, Lidl, Kaufland
- Pharmacy: CVS, Walgreens
- Food: Starbucks, Panera, Chipotle, Subway, Dunkin'
- Fashion: Nordstrom, Macy's, Kohl's, Gap, H&M, Zara
- And many more...

## Data Storage

All card data is stored locally on your device using SharedPreferences. No data is sent to external servers.

## License

This project is licensed under the MIT License.

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.
