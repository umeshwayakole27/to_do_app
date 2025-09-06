# 📱 To-Do-App

<div align="center">
  <img src="assets/icons/todo.svg" alt="To-Do-App Logo" width="120" height="120">
  
  [![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
  [![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
  [![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](https://opensource.org/licenses/MIT)
  
  **A beautiful, responsive task management app built with Flutter**
  
  *Cross-platform • Responsive Design • Modern UI*
</div>

---

## ✨ Features

### 🎯 **Core Functionality**
- ✅ **Add Tasks** - Create new tasks with ease
- ✅ **Mark as Complete** - Check off completed tasks
- ✅ **Smart Sorting** - Completed tasks automatically move to bottom
- 🗑️ **Recycle Bin** - Safely delete and restore tasks
- 💾 **Persistent Storage** - Tasks saved locally using Hive database

### 📱 **Responsive Design**
- 📱 **Mobile**: Single column layout for phones
- 📟 **Tablet**: 2-column grid for medium screens (800px+)
- 💻 **Desktop**: 3-column grid for large screens (1200px+)
- 🔄 **Auto-Adaptive** - Layout changes based on screen size and orientation

### 🎨 **Modern UI/UX**
- 🌟 **Material Design** with custom yellow theme
- 🎭 **SVG Icons** - Crisp, scalable vector graphics
- 🔔 **Snackbar Notifications** with undo functionality
- 💫 **Smooth Animations** - Slidable delete actions
- 🎯 **Empty States** - Helpful messages when lists are empty

---

## 📸 Screenshots

<div align="center">
  <table>
    <tr>
      <td align="center">
        <b>📱 Mobile View</b><br>
        <img src="screenshots/mobile.png" alt="Mobile View" width="250">
      </td>
      <td align="center">
        <b>💻 Desktop View</b><br>
        <img src="screenshots/desktop.png" alt="Desktop View" width="400">
      </td>
    </tr>
    <tr>
      <td align="center">
        <b>🗑️ Recycle Bin</b><br>
        <img src="screenshots/recycle-bin.png" alt="Recycle Bin" width="250">
      </td>
      <td align="center">
        <b>📟 Tablet Grid</b><br>
        <img src="screenshots/tablet.png" alt="Tablet View" width="400">
      </td>
    </tr>
  </table>
</div>

---

## 🚀 Getting Started

### 📋 Prerequisites

- [Flutter SDK](https://flutter.dev/docs/get-started/install) (3.9.0+)
- [Dart SDK](https://dart.dev/get-dart) (3.0.0+)
- IDE: [VS Code](https://code.visualstudio.com/) or [Android Studio](https://developer.android.com/studio)

### 📥 Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/to_do_app.git
   cd to_do_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Generate launcher icons** (optional)
   ```bash
   dart run icons_launcher:create
   ```

4. **Run the app**
   ```bash
   # For mobile development
   flutter run
   
   # For specific platforms
   flutter run -d android    # Android
   flutter run -d ios        # iOS
   flutter run -d linux      # Linux Desktop
   flutter run -d windows    # Windows Desktop
   flutter run -d macos      # macOS Desktop
   ```

---

## 🏗️ Project Structure

```
lib/
├── main.dart                 # App entry point
├── data/
│   └── database.dart         # Hive database management
├── pages/
│   ├── home_page.dart        # Main task list page
│   └── recycle_bin_page.dart # Deleted tasks page
└── utils/
    ├── dialog_box.dart       # Add task dialog
    ├── my_button.dart        # Custom button widget
    └── to_do_tile.dart       # Task item widget

assets/
└── icons/
    ├── todo.svg             # App icon (SVG)
    └── todo.png             # App icon (PNG)
```

---

## 🛠️ Built With

| Technology | Purpose | Version |
|------------|---------|---------|
| [Flutter](https://flutter.dev) | UI Framework | Latest |
| [Dart](https://dart.dev) | Programming Language | 3.9.0+ |
| [Hive](https://pub.dev/packages/hive) | Local Database | ^2.2.3 |
| [Flutter SVG](https://pub.dev/packages/flutter_svg) | SVG Rendering | ^2.0.9 |
| [Flutter Slidable](https://pub.dev/packages/flutter_slidable) | Swipe Actions | ^4.0.1 |

---

## 📦 Key Dependencies

```yaml
dependencies:
  flutter_slidable: ^4.0.1    # Swipe-to-delete functionality
  hive: ^2.2.3                # Lightweight local database
  hive_flutter: ^1.1.0        # Flutter integration for Hive
  flutter_svg: ^2.0.9         # SVG icon support

dev_dependencies:
  icons_launcher: ^3.0.2      # Generate app icons
  hive_generator: ^2.0.1      # Code generation for Hive
  build_runner: ^2.4.10       # Build system
```

---

## 🎯 Features Breakdown

### 📱 **Responsive Layout System**
The app uses `LayoutBuilder` to detect screen width and automatically adjusts:

- **< 800px**: Single column (mobile)
- **800px - 1200px**: 2-column grid (tablet)
- **> 1200px**: 3-column grid (desktop)

### 🗑️ **Recycle Bin System**
- Tasks move to recycle bin instead of permanent deletion
- Restore functionality with one tap
- Permanent delete with confirmation dialog
- Bulk empty with confirmation
- Visual badge showing recycle bin count

### 💾 **Data Persistence**
- Uses Hive for local storage
- Automatic data backup
- Fast read/write operations
- No internet required

---

## 🔧 Configuration

### 🎨 **Customizing Theme**
Edit theme colors in `lib/main.dart`:
```dart
theme: ThemeData(
  primarySwatch: Colors.yellow,  // Change primary color
  // Add more customizations
),
```

### 📱 **App Icons**
The app uses custom SVG icons. To update:
1. Replace `assets/icons/todo.svg` with your icon
2. Run `dart run icons_launcher:create`

### 🏷️ **App Identity**
- **Package Name**: `com.uw.to_do_fl` (Android)
- **Bundle ID**: `com.uw.todoapp` (iOS/macOS)
- **App Name**: "To-Do-App"

---

## 🌐 Platform Support

| Platform | Status | Package/Bundle ID |
|----------|--------|-------------------|
| 🤖 Android | ✅ Supported | com.uw.to_do_fl |
| 🍎 iOS | ✅ Supported | com.uw.todoapp |
| 🖥️ Windows | ✅ Supported | To-Do-App |
| 🐧 Linux | ✅ Supported | com.uw.to_do_fl |
| 🍎 macOS | ✅ Supported | com.uw.todoapp |
| 🌐 Web | ✅ Supported | To-Do-App |

---

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Author

**Your Name**
- GitHub: [@yourusername](https://github.com/yourusername)
- LinkedIn: [Your LinkedIn](https://linkedin.com/in/yourprofile)

---

## 🙏 Acknowledgments

- [Flutter Team](https://flutter.dev) for the amazing framework
- [Hive Team](https://github.com/hivedb/hive) for the lightweight database
- [Material Design](https://material.io) for design guidelines
- Community contributors and testers

---

<div align="center">
  <b>⭐ If you like this project, please give it a star! ⭐</b>
  
  Made with ❤️ and Flutter
</div>
