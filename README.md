# 🚨 AIDR-Net: AI-Driven Disaster Response Network

## 📌 Overview

AIDR-Net is a smart disaster response mobile application built using Flutter. It enables users to report emergencies through an SOS system, classify disasters using AI, and visualize incidents on a map — even in **offline conditions**.

The system is designed for real-world disaster scenarios where internet connectivity may be unreliable.

---

## 🎯 Core Features

### 🚨 1. SOS Emergency Reporting

* One-tap SOS button for quick disaster reporting
* Captures:

  * Location (Latitude & Longitude)
  * Timestamp
  * Description

---

### 🤖 2. AI-Based Disaster Classification

* Uses a custom classifier (`classifier.dart`)
* Automatically categorizes reports into:

  * Fire
  * Flood
  * Accident
  * Medical Emergency
* Reduces manual input and improves response speed

---

### 🗺️ 3. Map Visualization

* Displays all reported incidents as markers
* Helps responders identify:

  * High-risk zones
  * Disaster clusters
* Implemented in `map_screen.dart`

---

### 📡 4. Offline Communication

* Device-to-device communication using:

  * Bluetooth / Nearby connections
* Enables sharing of reports **without internet**
* Implemented in:

  * `bluetooth_service.dart`
  * `offline_comm_service.dart`

---

### 💾 5. Local Database (SQLite)

* Stores reports locally using:

  * `db_helper.dart`
* Ensures app works fully offline
* Data persists across sessions

---

### 🔔 6. Alert & Notification System

* Alerts users about nearby incidents
* Managed using:

  * `notification_service.dart`
  * `alert_screen.dart`

---

## 🏗️ System Architecture

```
User (SOS / Report)
        ↓
AI Classification (classifier.dart)
        ↓
Local Storage (SQLite - db_helper.dart)
        ↓
Map Visualization (map_screen.dart)
        ↓
Offline Sharing (Bluetooth / Nearby)
        ↓
Alerts & Notifications
```

---

## 🛠️ Tech Stack

| Component     | Technology Used             |
| ------------- | --------------------------- |
| Frontend      | Flutter (Dart)              |
| Database      | SQLite                      |
| AI Module     | Custom ML Classifier        |
| Maps          | Google Maps API             |
| Communication | Bluetooth / Nearby          |
| Notifications | Flutter Local Notifications |

---

## 📂 Project Structure

```
lib/
│── main.dart
│
├── ai/
│   └── classifier.dart
│
├── database/
│   └── db_helper.dart
│
├── models/
│   └── message.dart
│
├── screens/
│   ├── report_screen.dart
│   ├── map_screen.dart
│   ├── alert_screen.dart
│
├── services/
│   ├── bluetooth_service.dart
│   ├── offline_comm_service.dart
│   ├── notification_service.dart
```

---

## ⚙️ Setup Instructions

### 1️⃣ Clone Project

```bash
git clone <https://github.com/Madhushree0420/AIDR-net>
cd aidr_net
```

---

### 2️⃣ Install Dependencies

```bash
flutter pub get
```

---

### 3️⃣ Connect Device

* Enable USB Debugging
* Connect phone

```bash
flutter devices
```

---

### 4️⃣ Run Application

```bash
flutter run
```

---

## 🔑 Configuration

### 📍 Add Google Maps API Key

In `AndroidManifest.xml`:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY"/>
```

---

### 📍 Required Permissions

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.BLUETOOTH"/>
```

---

## 📱 How to Use

1. Launch the app
2. Tap **SOS Button** to report incident
3. AI automatically classifies disaster
4. Data is stored locally
5. Open **Map Screen** → View markers
6. Nearby devices receive data via offline communication
7. Alerts shown in **Alert Screen**

---

## 🚧 Future Enhancements

* 🌐 Cloud sync (Firebase backend)
* 🧠 Advanced NLP model (BERT)
* 📊 Admin dashboard for disaster analytics
* 🛰️ Real-time satellite/weather integration
* 📶 Mesh network communication

---

## 💡 Unique Highlights

* Works **completely offline**
* Combines **AI + IoT-style communication**
* Real-world disaster usability
* Scalable architecture

---

## 👩‍💻 Author

**Madhushree S.**

---

## 📄 License

MIT License

---

## ⭐ Note

This project was built as a hackathon prototype focusing on **real-time disaster response using AI and offline-first architecture**.
