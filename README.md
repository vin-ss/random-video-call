# Random Video Caller

A Flutter application that connects users via random video calls from around the world. Built with **Flutter**, **Firebase**, and **Zego Cloud**.

## 🚀 Features

-   **Random Matching**: Connects you with available users instantly.
-   **Real-time Video Calling**: High-quality video and audio calls powered by Zego Cloud.
-   **Waiting Pool**: Efficient queuing system using Cloud Firestore.
-   **Secure Configuration**: API keys and secrets managed via `.env`.
-   **Permission Handling**: built-in requests for Camera and Microphone access.

## 🛠 Tech Stack

-   **Frontend**: Flutter (Dart)
-   **Backend**: Firebase (Firestore, Auth)
-   **Video/Audio SDK**: Zego UIKit Prebuilt Call
-   **State Management**: Native Flutter (`setState`)
-   **Other Packages**:
    -   `flutter_dotenv` (Environment variables)
    -   `uuid` (Unique ID generation)
    -   `permission_handler` (OS permissions)
    -   `flutter_spinkit` (Loading animations)

## ⚙️ Prerequisites

Before you begin, ensure you have the following:

-   [Flutter SDK](https://flutter.dev/docs/get-started/install) installed (version 3.10.1 or higher).
-   A [Firebase Project](https://console.firebase.google.com/) set up with **Firestore Database** and **Authentication** (Anonymous or Email/Pass) enabled.
-   A [Zego Cloud](https://www.zegocloud.com/) account with an App ID and App Sign.

## 📥 Installation

1.  **Clone the repository**
    ```bash
    git clone https://github.com/vin-ss/random-video-call.git
    cd random_vid_caller
    ```

2.  **Install dependencies**
    ```bash
    flutter pub get
    ```

3.  **Configure Environment Variables**
    Create a `.env` file in the root directory and add your Zego Cloud credentials:
    ```env
    ZEGO_APP_ID=your_zego_app_id
    ZEGO_APP_SIGN=your_zego_app_sign
    ```
    > **Note**: Replace `your_zego_app_id` and `your_zego_app_sign` with the actual values from your Zego Cloud console.

4.  **Firebase Configuration**
    Ensure you have configured your app with Firebase. If not, use the FlutterFire CLI:
    ```bashadd
    flutterfire configure
    ```
    This will generate the necessary `firebase_options.dart` file.

## 📱 Usage

1.  **Run the App**
    ```bash
    flutter run
    ```
pa
2.  **Start Matching**
    -   Grant the necessary Camera and Microphone permissions.
    -   Once matched, the video call will start automatically.

## 📂 Project Structure

```
lib/
├── config/
│   └── zego_config.dart      # Zego configuration and environment loader
├── models/
│   └── user_model.dart       # User data model
├── services/
│   └── matching_services.dart # Logic for matching, waiting pool, and active calls
├── utils/
│   └── fade_route.dart       # Custom page transition
├── views/
│   ├── call_screen.dart      # Video call interface (Zego UIKit)
│   ├── home_screen.dart      # Main screen with "Start Matching" button
│   ├── splash_screen.dart    # Initial splash screen
│   └── waiting_screen.dart   # Screen shown while searching for a match
└── main.dart                 # App entry point and theme setup
```


