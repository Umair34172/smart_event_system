# Smart Event Management System

A modern **Flutter-based Smart Event Management System** designed to simplify event registration, attendance management, certificate generation, and event administration through a single mobile application.

The system uses **QR codes** to make event registration and attendance faster and more convenient, while providing administrators with tools to manage events, registered users, attendance, certificates, and analytics.

## 🚀 Features

### 👤 User Features

* User registration and login
* Onboarding screens
* Browse available events
* View detailed event information
* Register for events
* View registered events
* Generate and display event QR codes
* Mark attendance through QR-based verification
* View attendance information
* View and download certificates
* Certificate preview
* Certificate QR verification
* Favorite events
* Search events
* Edit profile
* Change password
* About application section

### 👨‍💼 Admin Features

* Secure admin login
* Admin dashboard
* Create new events
* Edit existing events
* Manage events
* View event details
* View registered users
* QR-based attendance scanning
* Attendance management
* Student attendance details
* Attendance statistics
* Event analytics
* Generate certificates
* Manage generated certificates
* Certificate verification

## 📱 Technology Stack

| Technology        | Purpose                                                     |
| ----------------- | ----------------------------------------------------------- |
| Flutter           | Cross-platform mobile application                           |
| Dart              | Application programming language                            |
| Firebase          | Backend services and data management                        |
| QR Code           | Event registration, attendance and certificate verification |
| PDF               | Certificate generation and export                           |
| HTML              | Certificate template generation                             |
| REST/API Services | Application service integration                             |
| Git & GitHub      | Version control and project management                      |

## 🏗️ Project Architecture

The project follows a structured Flutter architecture with separate screens, models, services, widgets, and utilities.

```text
lib/
├── models/
├── screens/
│   ├── admin/
│   ├── auth/
│   ├── onboarding/
│   ├── splash/
│   └── user/
├── services/
├── shared/
├── utils/
├── widgets/
└── main.dart
```

### Main Components

**Models**

* User
* Event
* Registration
* Attendance
* Certificate

**Services**

* Authentication/User Service
* Event Service
* Registration Service
* Attendance Service
* Certificate Service
* Storage Service
* Favorite Service
* PDF Service
* Map Service
* Export Service

**Admin Module**

* Dashboard
* Event Management
* Attendance Management
* Certificate Management
* Analytics

**User Module**

* Home
* Events
* Registration
* QR Code
* Attendance
* Certificates
* Profile

## 🔄 System Workflow

```text
User Registration/Login
        ↓
Browse Events
        ↓
Select Event
        ↓
Register for Event
        ↓
Generate QR Code
        ↓
Admin Scans QR Code
        ↓
Attendance Recorded
        ↓
Admin Generates Certificate
        ↓
User Views Certificate
        ↓
Certificate QR Verification
```

## 📊 Admin Dashboard

The administrator can monitor the overall event system through a centralized dashboard.

The dashboard provides access to:

* Total events
* Registered users
* Attendance information
* Event statistics
* Certificate management
* Event analytics

## 📜 Certificate System

The application provides an automated certificate workflow.

Administrators can generate certificates for eligible participants, while users can:

* View certificates
* Preview certificates
* Export certificates
* Verify certificates using QR codes

## 🔐 QR-Based System

QR codes are used to simplify different parts of the system:

* Event registration
* Attendance verification
* Certificate verification

This reduces manual data entry and makes event management more efficient.

## 🎯 Project Objectives

The main objectives of the Smart Event Management System are:

1. Reduce manual event registration processes.
2. Simplify attendance tracking.
3. Reduce errors in attendance records.
4. Provide centralized event management.
5. Automate certificate generation.
6. Provide QR-based certificate verification.
7. Improve the overall event management experience.
8. Provide administrators with useful event analytics.

## 🖼️ Screenshots

Project screenshots and UI previews can be added here as the project evolves.

Example:

```text
screenshots/
├── onboarding.png
├── login.png
├── user_home.png
├── event_details.png
├── admin_dashboard.png
├── attendance.png
└── certificate.png
```

## ⚙️ Installation

### 1. Clone the repository

```bash
git clone https://github.com/Umair34172/smart_event_system.git
```

### 2. Open the project

```bash
cd smart_event_system
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Run the application

```bash
flutter run
```

## 🛠️ Development

Make sure Flutter and Dart are properly installed and configured.

Check your Flutter environment with:

```bash
flutter doctor
```

Then install project dependencies:

```bash
flutter pub get
```

## 🔮 Future Improvements

Planned improvements may include:

* AI-powered personalized event recommendations
* Push notifications
* Advanced event analytics
* Improved certificate verification
* Event reminders
* Improved admin reporting
* Cloud-based synchronization
* Role-based access control
* More advanced search and filtering

## 👨‍💻 Developer

**Muhammad Umair**

Bachelor of Science in Computer Science

Pakistan

## 📄 License

This project was developed as an academic/software development project. Further use, modification, or distribution should follow the project's applicable requirements.
