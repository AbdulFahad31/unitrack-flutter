# UniTrack – Student Attendance & Leave Management App

UniTrack is a modern, role-based application built with **Flutter** and **Firebase** to streamline attendance tracking and leave management in educational institutions.

## 🚀 Features

### 🔐 Multi-Role Support
- **Student**: Mark daily attendance, apply for leave, and track history.
- **Faculty**: Review and approve/reject leave requests, view detailed attendance reports.
- **Admin**: Complete system control, managing users (students/faculty), subjects, and configurations.

### 📱 User Experience
- **Premium Design**: Clean, modern UI using the Outfit font and a vibrant indigo/violet palette.
- **Real-time Updates**: Powered by Cloud Firestore for instant data synchronization.
- **Role-based Dashboards**: Customized interactions based on user account type.

## 🛠 Tech Stack
- **Frontend**: Flutter
- **Backend/Auth**: Firebase (Auth, Firestore, Cloud Messaging)
- **State Management**: Provider

## 🪜 Setup Instructions

1. **Clone the repository**
2. **Setup Firebase**:
   - Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/).
   - Enable **Authentication** (Email/Password).
   - Enable **Cloud Firestore**.
   - Install the FlutterFire CLI: `dart pub global activate flutterfire_cli`.
   - Run `flutterfire configure` to generate `firebase_options.dart`.
3. **Database Rules**:
   Ensure your Firestore rules allow access to the collections (`users`, `attendance`, `leaves`).
4. **Run the app**:
   ```bash
   flutter pub get
   flutter run
   ```

## 🗂 Firebase Collections
```javascript
users
  - userId: { name, email, role, studentId... }
attendance
  - recordId: { userId, userName, date, subject, status }
leaves
  - leaveId: { userId, userName, fromDate, toDate, reason, status, appliedAt }
```
