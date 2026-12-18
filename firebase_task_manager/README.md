# Firebase Task Manager — Module 13

Flutter starter implementation for the assignment requirements:

- Firebase email/password sign-in and registration
- Google sign-in
- Cloud Firestore task create, read, update and delete
- Task title, description, due date, priority, completion state, creation date and owner ID
- Firebase Cloud Messaging (FCM) device-token registration and refresh
- Foreground FCM handling with `flutter_local_notifications`
- Background notification tap handling with `onMessageOpenedApp`
- Terminated-state notification tap handling with `getInitialMessage`
- Optional `taskId` data payload opens the matching task detail screen; without it, the task list opens
- Secure Firebase Cloud Function sender (`sendTaskPushNotification`) using the Firebase Admin SDK; no server key is stored in Flutter

The UI is a clean task-manager layout based on the written assignment brief. The linked Figma/Drive design file was not included in the uploaded screenshots, so pixel-perfect matching to that file is not claimed.

## 1. Requirements

- Flutter SDK installed
- Android Studio / Android SDK
- A Firebase project
- Google account OAuth configuration if Google sign-in is required

## 2. Create / connect the Firebase Android app

1. Open [Firebase Console](https://console.firebase.google.com/) and create a project.
2. Add an Android app. Use this package/application ID: `com.example.firebase_task_manager`.
3. Download `google-services.json` and place it at `android/app/google-services.json`.
4. In Firebase Console, enable **Authentication → Sign-in method → Email/Password**.
5. Enable **Google** in Authentication if you want Google sign-in.
6. Create a **Cloud Firestore** database.
7. Copy the contents of `firestore.rules` into Firestore → Rules and publish them.
8. Enable **Cloud Messaging** (FCM is available with the Firebase project).

### Google sign-in setup

In Firebase Project Settings → Your apps, add your Android SHA-1 and SHA-256 fingerprints. You can obtain debug fingerprints with:

```bash
cd android
./gradlew signingReport
```

For Windows PowerShell use `gradlew signingReport`. Download the updated `google-services.json` again after adding fingerprints. Also enable the Google provider in Firebase Authentication.

## 3. Android Gradle Firebase plugin

If this is a new Flutter project, add the Google Services Gradle plugin using the current FlutterFire Android setup instructions:

- In `android/settings.gradle` (or `settings.gradle.kts`), add the plugin declaration in the `plugins` block:

```gradle
id "com.google.gms.google-services" version "4.4.4" apply false
```

- In `android/app/build.gradle` (or `.kts`), apply it in the app plugins block:

```gradle
id "com.google.gms.google-services"
```

Keep the Flutter-generated Android Gradle files and other plugin declarations intact. If your Flutter template already has the Google Services plugin, do not add it twice.

## 4. Install dependencies and run

From the project directory:

```bash
flutter pub get
flutter run
```

`main.dart` uses `Firebase.initializeApp()` and reads the native Android configuration from `google-services.json`. No generated `firebase_options.dart` file is needed for this Android-only setup.

## 5. Firestore data structure

Collection: `tasks`

Each document contains:

```json
{
  "title": "Complete assignment",
  "description": "Finish Module 13",
  "dueDate": "Firestore Timestamp",
  "priority": "High",
  "isCompleted": false,
  "createdAt": "Firestore Timestamp",
  "userId": "Firebase Authentication UID"
}
```

The app creates a document ID automatically and uses it as the task ID.

## 6. Firebase push notifications (FCM)

The project includes both the Flutter receiver and a secure server-side sender:

- **Foreground:** `FirebaseMessaging.onMessage` receives the FCM message and `flutter_local_notifications` displays a local notification.
- **Background:** Android displays an FCM notification payload. `onMessageOpenedApp` handles the tap.
- **Terminated:** `getInitialMessage()` handles the notification that launched the app.
- **Navigation:** If the message data contains `taskId`, the app opens that task's details; otherwise it opens the task list.
- **Device registration:** The app requests notification permission, obtains the FCM registration token, stores it under `users/{uid}/fcmTokens/{token}`, and updates it when the token rotates.

### A. Enable FCM

1. In Firebase Console, open **Project settings → Cloud Messaging** and make sure Cloud Messaging is enabled for the project.
2. Install the app on a real Android device or emulator with Google Play services.
3. Sign in and allow notification permission (required on Android 13+).
4. The app registers its FCM token in Firestore after sign-in.

### B. Send a test push from Firebase Console

Use Firebase Console → **Messaging** → create a test notification. Target the app/device token. Send a **notification + data** message. Add custom data keys:

- `taskId`: exact Firestore task document ID (optional)
- `title`: optional title fallback
- `body`: optional body fallback

Example data:

```json
{
  "taskId": "YOUR_FIRESTORE_TASK_DOCUMENT_ID",
  "title": "Task reminder",
  "body": "Your task is due soon"
}
```

For background/terminated display, include a notification payload as well as the data payload. Data-only messages are not automatically displayed by Android.

### C. Deploy the included secure sender Cloud Function

The `functions/` folder contains `sendTaskPushNotification`, a callable Cloud Function. It verifies the caller is signed in, checks that the task belongs to that user, and sends a notification to that user's registered device tokens. It uses the Firebase Admin SDK on the server; never put service-account credentials or FCM server keys in the Flutter app.

Install and deploy (requires Node.js 20+, Firebase CLI, and a Firebase project with billing/Cloud Functions requirements satisfied):

```bash
npm install -g firebase-tools
firebase login
firebase use YOUR_FIREBASE_PROJECT_ID
cd functions
npm install
cd ..
firebase deploy --only functions,firestore:rules
```

The callable function is ready for invocation from a trusted app action using the Firebase Functions SDK, or from another authenticated Firebase client. It sends a notification about a task owned by the caller. It is not automatically invoked when a task is created.

### Important distinction

The app receives and displays FCM notifications. The included callable Cloud Function can send a push when invoked. Automatic due-date reminders require an additional scheduled backend job (for example, a scheduled Cloud Function) that checks upcoming due dates and invokes FCM. Do not attempt to send FCM directly from Flutter using a server key.

Android 13+ requires the user to grant notification permission. Android notification display may also be affected by device notification settings and battery restrictions.

## 7. Notes

- The app uses Provider for authentication and task state.
- The Firestore rules restrict task access to the signed-in owner.
- For production, add stronger validation, account deletion, password reset, token registration/cleanup and server-side reminder scheduling.
- The `android/app/src/main/AndroidManifest.xml` in this archive contains the notification permission and default notification channel metadata. If merging into an existing project, preserve any custom manifest entries already present.
