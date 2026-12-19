# 🥑 NUTRIVERSE
### Your Healthy World, All in One Place.
**Eat Better. Live Better. Feel Better.**

<p align="center">
  A Healthy Food E-Commerce Mobile Application built with Flutter and Firebase.
</p>

---

## 🌱 About the Project

**NUTRIVERSE** is a healthy food e-commerce mobile application designed to make healthy living easier and more accessible.

The application provides a platform where users can explore healthy food products, manage their shopping experience, discover nutritional content, and interact with healthy lifestyle features.

Built using Flutter and Firebase, NUTRIVERSE focuses on providing a modern user interface, cloud-based data management, and a personalized mobile experience.

## ✨ Key Features

### 🔐 Authentication & User Management
- Firebase Authentication integration.
- User account management.
- User profile information.
- Personalized user experience.

### 🛍️ Healthy Food Shopping
- Browse available healthy food products.
- Explore product categories.
- View product information and details.
- Manage shopping preferences.
- Save favorite products.

### ❤️ Favorites
- Save favorite products.
- Access saved items through the user account.
- Keep favorites synchronized with Firestore.

### 🛒 Shopping Cart & Orders
- Manage shopping cart items.
- Review order information.
- Place orders.
- View order details.
- Manage order-related information.

### 🤖 AI Diet Coach
- Gemini API integration for the Diet Coach feature.
- AI-powered interaction related to healthy eating.

### 🌍 Location & Maps
- Map integration using Flutter Map.
- Location services using Geolocator.
- Support for location-based functionality.

### 🎨 Personalization
- English and Arabic language support.
- Right-to-left (RTL) layout for Arabic.
- Light and Dark themes.
- Modern and user-friendly interface.

### 🔔 Notifications
- Local notification integration.
- Notification scheduling support.

### 🏃 Activity Features
- Pedometer integration.
- Activity and step-counting support.

---

## 🛠️ Technologies & Packages

| Technology | Usage |
|---|---|
| Flutter | Cross-platform mobile development |
| Dart | Programming language |
| Firebase Core | Firebase initialization |
| Firebase Authentication | User authentication |
| Cloud Firestore | Cloud database |
| Firebase Storage | Image storage |
| Google Gemini | AI Diet Coach |
| Flutter Map | Map integration |
| Geolocator | Location services |
| LatLong2 | Geographic coordinates |
| Speech to Text | Voice input support |
| Pedometer | Step counting |
| Flutter Local Notifications | Local notifications |
| Timezone | Notification timezone management |
| Cached Network Image | Efficient image loading |
| URL Launcher | Opening external links |
| Flutter Localizations | Arabic and English support |

---

## 🔥 Firebase Integration

NUTRIVERSE uses Firebase services to manage application data and user accounts.

**Firebase Authentication**
- Handles user authentication.
- Manages authenticated user sessions.

**Cloud Firestore**
- Stores user information.
- Manages products and categories.
- Stores orders.
- Manages community posts, likes, and comments.
- Provides recipe and article data.

**Firebase Storage**
- Supports cloud-based image storage.

**Firestore Security Rules**
- Protect user-specific information.
- Control access to orders.
- Restrict product and category modifications.
- Manage community permissions.

---

## 🏗️ Project Structure

The project is organized into separate directories to improve maintainability and code organization.

```text
NUTRIVERSE/
│
├── android/
├── ios/
├── linux/
├── macos/
├── web/
├── windows/
│
├── assets/
│   └── images/
│
├── lib/
│   ├── core/
│   │   ├── l10n.dart
│   │   └── theme/
│   │
│   ├── features/
│   │   └── presentation/
│   │       └── screens/
│   │
│   ├── state/
│   │   └── shell.dart
│   │
│   ├── firebase_options.dart
│   └── main.dart
│
├── test/
│
├── firebase.json
├── firestore.rules
├── pubspec.yaml
├── pubspec.lock
├── SETUP.md
└── README.md
```

---

## 🚀 Getting Started

Follow these steps to run NUTRIVERSE locally.

### Prerequisites

Make sure you have installed:

- Flutter SDK
- Dart SDK
- Android Studio or VS Code
- Git
- A Firebase account

### 1. Clone the Repository

```bash
git clone https://github.com/malakmostafashehata/NUTRIVERSE.git
```

### 2. Open the Project

```bash
cd NUTRIVERSE
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Configure Firebase

Configure your Firebase project using FlutterFire CLI:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Make sure Firebase Authentication, Cloud Firestore, and Firebase Storage are configured.

### 5. Configure Gemini API

The Diet Coach feature requires a Gemini API key.

1. Create an API key through Google AI Studio.
2. Copy `env.json.example` to `env.json`.
3. Add your API key to the appropriate configuration field.
4. Run the application using:

```bash
flutter run --dart-define-from-file=env.json
```

**Important:** Never commit your API keys or private credentials to GitHub.

### 6. Configure Firestore Security Rules

Deploy the provided Firestore rules:

```bash
firebase deploy --only firestore:rules
```

Alternatively, copy the rules from `firestore.rules` into the Firebase Console and publish them.

### 7. Run the Application

```bash
flutter run
```

---

## 💳 Payment Information

The application includes card information validation.

**Note:** The current card entry flow validates card details but does not connect to an actual payment gateway or process real payments.

---

## 🎨 Design & User Experience

NUTRIVERSE focuses on a clean, modern, and nature-inspired visual experience.

The application supports:

- Arabic and English interfaces.
- Light and Dark modes.
- Responsive Flutter layouts.
- User-friendly navigation.
- Healthy food-inspired design elements.

---

## 🔒 Security

Security is an important part of the application.

- Firebase Authentication for user access.
- Firestore Security Rules for database permissions.
- User-specific access to private information.
- Restricted access to product and category modifications.
- Secure handling of API configuration.

---

## 📌 Project Information

| Detail | Description |
|---|---|
| Project Name | NUTRIVERSE |
| Project Type | Healthy Food E-Commerce Mobile App |
| Framework | Flutter |
| Language | Dart |
| Backend | Firebase |
| AI Integration | Google Gemini |
| Platforms | Android, iOS, Web, Desktop (Flutter-supported targets) |
| Repository | [GitHub – NUTRIVERSE](https://github.com/malakmostafashehata/NUTRIVERSE) |

---

## 🔮 Future Improvements

Potential improvements include:

- Advanced meal customization.
- Personalized food recommendations.
- More AI-powered nutrition features.
- Enhanced order tracking.
- Online payment gateway integration.
- Expanded healthy lifestyle community features.
- Additional nutrition and activity dashboards.

---

## 👩‍💻 Author

**Malak Mostafa Shehata**

GitHub: [@malakmostafashehata](https://github.com/malakmostafashehata)

Project Repository: [NUTRIVERSE](https://github.com/malakmostafashehata/NUTRIVERSE)

---

## 💚 Project Vision

NUTRIVERSE is more than a food shopping application. It aims to create a connected experience that encourages healthier choices through technology, accessibility, and innovation.

**NUTRIVERSE – Eat Better. Live Better. Feel Better. 🌱**


