# 📍 Location Tracker

A Flutter-based real-time location tracking application that allows users to create check-in points and manage attendee sessions. Built with Firebase backend for real-time data synchronization.

## 🚀 Features

### Core Functionality
- **📍 Location Check-in Points**: Create and manage check-in locations with customizable radius
- **👥 Real-time Attendee Tracking**: See who's checked in with live updates
- **🗺️ Interactive Maps**: Google Maps and OpenStreetMap integration for location visualization
- **⏰ Auto Check-out**: Automatic check-out when users move outside the radius
- **🔄 Real-time Updates**: 30-second refresh cycles for live data synchronization

### User Roles
- **🎯 Check-in Creator**: Create, activate, deactivate, and remove check-in locations
- **👤 Attendee**: View active check-ins, check in/out, and see distance from location

### Advanced Features
- **🔒 Single Active Location**: Only one check-in can be active at a time
- **📱 Device-based Identification**: Unique device ID tracking
- **🌐 Cross-platform**: Works on Android, iOS, Web, Windows, macOS, and Linux
- **☁️ Cloud Backend**: Firebase Firestore for reliable data persistence

## 🛠️ Technology Stack

### Frontend
- **Flutter** - Cross-platform UI framework
- **GetX** - State management and navigation
- **Material Design 3** - Modern UI components

### Maps & Location
- **Flutter Map** - OpenStreetMap integration
- **Geolocator** - Location services and permissions
- **LatLong2** - Geographic calculations

### Backend & Storage
- **Firebase Core** - Firebase initialization
- **Cloud Firestore** - Real-time NoSQL database
- **Shared Preferences** - Local device storage

### Device Management
- **Device Info Plus** - Device identification
- **Shared Preferences** - Local data persistence

## 📱 Screenshots

### Main Dashboard Scenarios

#### No Active Check-in
![No Active Check-in](screenshots/no_active_check_in.jpg)
*When no check-in is active, users see the option to create a new check-in location*

#### Your Check-in is Live
![Check-in Live Main Page](screenshots/check_in_live_main_page.jpg)
*When you've created an active check-in, you can view details and manage the session*

#### Attendee View - Main Page
![Attendee Check-in Main Page](screenshots/attendee_check_in_main_page.jpg)
*When someone else has created a check-in, you see the location and can join the session*

### Check-in Creation Process

#### Setting Up Check-in
![Check-in Set](screenshots/check_in_set.jpg)
*Interactive map interface for selecting check-in location and setting radius*

#### Check-in Activated
![Check-in Set Done](screenshots/check_in_set_done.jpg)
*Confirmation screen showing the check-in has been successfully activated*

### Attendee Experience

#### Attendee Session Details
![Attendee Details Check-in](screenshots/attendee_details_check_in.jpg)
*Detailed view showing distance, check-in status, and session information*

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (^3.7.2)
- Dart SDK
- Firebase project setup
- Android Studio / VS Code
- Git

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd LocationTracker
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Enable Firestore Database
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place files in appropriate directories:
     - `android/app/google-services.json`
     - `ios/Runner/GoogleService-Info.plist`

4. **Run the application**
   ```bash
   flutter run
   ```

### Build for Production

#### Android APK
```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# Split APKs by architecture
flutter build apk --split-per-abi
```

#### iOS
```bash
flutter build ios --release
```

#### Web
```bash
flutter build web
```

## 📁 Project Structure

```
lib/
├── core/
│   ├── helper/           # Utility functions
│   └── osm.dart          # OpenStreetMap configuration
├── data/
│   ├── api/              # API services
│   ├── models/           # Data models
│   │   ├── location_data.dart
│   │   └── event_model.dart
│   └── services/         # Firebase services
│       └── firebase_location_service.dart
├── presentation/
│   ├── attendee_session/ # Attendee screens and controllers
│   ├── create_checkIn_screen/ # Check-in creation screens
│   └── home_screen/      # Main dashboard
├── routes/
│   └── app_routes.dart   # Navigation configuration
├── widget/               # Reusable UI components
└── main.dart            # Application entry point
```

## 🔧 Configuration

### Firebase Rules
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /locations/{document} {
      allow read, write: if true; // Configure based on your security needs
    }
  }
}
```

### Permissions

#### Android (`android/app/src/main/AndroidManifest.xml`)
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.INTERNET" />
```

#### iOS (`ios/Runner/Info.plist`)
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs location access to track check-ins.</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>This app needs location access to track check-ins.</string>
```

## 🎯 Usage Guide

### Creating a Check-in
1. Open the app
2. Tap "Create Check-in"
3. Select location on map
4. Adjust radius (50m - 1000m)
5. Tap "Go Active"

### Joining a Check-in
1. Open the app
2. View active check-in on map
3. Tap "Check In" when within radius
4. Monitor distance and status

### Managing Check-ins
- **View Details**: See attendee count and location info
- **Deactivate**: Temporarily disable check-in
- **Remove**: Permanently delete check-in

## 🔄 Real-time Features

### Auto-refresh (30 seconds)
- Attendee count updates
- Location status changes
- Check-in availability

### Auto Check-out
- Triggers when user moves outside radius
- Configurable distance threshold
- Real-time status updates

## 🛡️ Security & Privacy

### Data Protection
- Device IDs are locally generated
- No personal information stored
- Location data encrypted in transit

### Permissions
- Location access only when needed
- No background tracking
- User-controlled data sharing

## 🐛 Troubleshooting

### Common Issues

#### Firebase Connection
```
Error: Firebase is not properly initialized
```
**Solution**: Ensure Firebase is configured and `firebase_options.dart` exists

#### Location Permissions
```
Error: Location permission denied
```
**Solution**: Grant location permissions in device settings

#### Map Not Loading
```
Error: Map tiles not loading
```
**Solution**: Check internet connection and API keys

### Debug Mode
```bash
flutter run --debug
```

### Logs
```bash
flutter logs
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👥 Support

For support and questions:
- Create an issue in the repository
- Check the [Flutter documentation](https://docs.flutter.dev/)
- Review [Firebase documentation](https://firebase.google.com/docs)

## 🔮 Roadmap

### Planned Features
- [ ] Push notifications for check-ins
- [ ] User authentication
- [ ] Check-in history
- [ ] Export attendee data
- [ ] Custom check-in themes
- [ ] Offline mode support

### Version History
- **v1.0.0** - Initial release with core functionality
- **v1.1.0** - Added real-time updates and auto check-out
- **v1.2.0** - Enhanced UI and remove location feature

---

**Built with ❤️ using Flutter and Firebase**