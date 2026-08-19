import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ================= USER MODELS =================
import 'models/ certificate_model.dart';
import 'models/event_model.dart';

// ================= AUTH =================
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';

// ================= ONBOARDING =================
import 'screens/onboarding/onboarding_screen.dart';

// ================= SPLASH SCREEN =================
import 'screens/splash/splash_screen.dart';

// ================= USER SCREENS =================
import 'screens/user/certificates/user_certificate_screen.dart';
import 'screens/user/certificates/certificate_preview_screen.dart';
import 'screens/user/user_home_screen.dart';
import 'screens/user/view_events_screen.dart';
import 'screens/user/event_details_screen.dart';
import 'screens/user/my_registered_events_screen.dart';
import 'screens/user/favorite_screen.dart';
import 'screens/user/profile_screen.dart';

// ================= ADMIN SCREENS =================
import 'screens/admin/admin_login_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/create_event_screen.dart';
import 'screens/admin/manage_events_screen.dart';
import 'screens/admin/edit_event_screen.dart';
import 'screens/admin/registered_users_screen.dart';
import 'screens/admin/event_details_admin_screen.dart';
import 'screens/admin/attendance/admin_attendance_screen.dart';
import 'screens/admin/attendance/attendance_event_screen.dart';
import 'screens/admin/certificates/admin_certificate_list_screen.dart';
import 'screens/admin/certificates/admin_generate_certificate_screen.dart';

// ================= QR SCREENS =================
import 'screens/user/qr_code_screen.dart';
import 'screens/admin/admin_qr_scanner_screen.dart';

// ================= SHARED QR SCREENS =================
import 'shared/screens/qr/certificate_qr_scanner_screen.dart';
import 'shared/screens/qr/certificate_verify_result_screen.dart';
import 'shared/screens/qr/invalid_certificate_screen.dart';

import 'screens/user/change_password_screen.dart';
import 'screens/user/about_app_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  debugPrint(
    "✅✅✅ FIREBASE CONNECTED SUCCESSFULLY! ✅✅✅",
  );

  final prefs = await SharedPreferences.getInstance();
  final seenOnboarding = prefs.getBool("onboarding") ?? false;

  runApp(
    MyApp(
      seenOnboarding: seenOnboarding,
    ),
  );
}

class MyApp extends StatelessWidget {
  final bool seenOnboarding;

  const MyApp({
    super.key,
    required this.seenOnboarding,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: "Smart Event Management",

      initialRoute: "/",

      // ================= ROUTES =================

      routes: {
        // ========= SPLASH =========
        "/": (context) => const SplashScreen(),

        // ========= ONBOARDING =========
        "/onboarding": (context) => const OnboardingScreen(),

        // ========= AUTH =========
        "/login": (context) => const Login(),
        "/signup": (context) => const Signup(),

        // ========= USER =========
        "/home": (context) => const UserHomeScreen(),
        "/view_events": (context) => const ViewEventsScreen(),
        "/my_registered_events": (context) => const MyRegisteredEventsScreen(),
        "/favorite": (context) => const FavoriteScreen(),
        "/profile": (context) => ProfileScreen(),
        "/my_certificates": (context) => const UserCertificateScreen(),

        // ========= ADMIN =========
        "/admin_login": (context) => const AdminLoginScreen(),
        "/admin_dashboard": (context) => const AdminDashboardScreen(),
        "/admin_create_event": (context) => const CreateEventScreen(),
        "/admin_manage_events": (context) => const ManageEventsScreen(),
        "/admin_qr_scanner": (context) => const AdminQRScannerScreen(),
        "/admin_certificates": (context) => const AdminCertificateListScreen(),
        "/attendance_events": (context) => const AttendanceEventsScreen(),
        "/change_password": (context) => const ChangePasswordScreen(),
        "/about_app": (context) => const AboutAppScreen(),
      },

      // ================= ROUTES WITH ARGUMENTS =================

      onGenerateRoute: (settings) {
        // ================= EVENT DETAILS =================
        if (settings.name == "/event_details") {
          final event = settings.arguments as EventModel;
          return MaterialPageRoute(
            builder: (_) => EventDetailsScreen(event: event),
          );
        }

        // ================= EDIT EVENT =================
        if (settings.name == "/admin_edit_event") {
          final event = settings.arguments as DocumentSnapshot;
          return MaterialPageRoute(
            builder: (_) => EditEventScreen(event: event),
          );
        }

        // ================= REGISTERED USERS =================
        if (settings.name == "/registered_users") {
          final event = settings.arguments as DocumentSnapshot;
          return MaterialPageRoute(
            builder: (_) => RegisteredUsersScreen(event: event),
          );
        }

        // ================= ADMIN EVENT DETAILS =================
        if (settings.name == "/admin_event_details") {
          final event = settings.arguments as DocumentSnapshot;
          return MaterialPageRoute(
            builder: (_) => AdminEventDetailsScreen(event: event),
          );
        }

        // ================= QR CODE SCREEN (User QR) =================
        if (settings.name == "/qr_code") {
          final event = settings.arguments as EventModel;
          return MaterialPageRoute(
            builder: (_) => QRCodeScreen(event: event),
          );
        }

        // ================= ADMIN ATTENDANCE =================
        if (settings.name == "/admin_attendance") {
          final args = settings.arguments as Map<String, String>;
          return MaterialPageRoute(
            builder: (_) => AdminAttendanceScreen(
              eventId: args["eventId"]!,
              eventTitle: args["eventTitle"]!,
            ),
          );
        }

        // ================= CERTIFICATE QR SCANNER =================
        if (settings.name == "/certificate_qr_scanner") {
          return MaterialPageRoute(
            builder: (_) => const CertificateQRScannerScreen(),
          );
        }

        // ================= CERTIFICATE VERIFY RESULT =================
        if (settings.name == "/certificate_verify_result") {
          final certificate = settings.arguments as CertificateModel;
          return MaterialPageRoute(
            builder: (_) => CertificateVerifyResultScreen(certificate: certificate),
          );
        }

        // ================= INVALID CERTIFICATE =================
        if (settings.name == "/invalid_certificate") {
          return MaterialPageRoute(
            builder: (_) => const InvalidCertificateScreen(),
          );
        }

        // ================= GENERATE CERTIFICATE =================
        if (settings.name == "/admin_generate_certificate") {
          final args = settings.arguments as Map<String, String>;
          return MaterialPageRoute(
            builder: (_) => AdminGenerateCertificateScreen(
              eventId: args["eventId"]!,
              eventTitle: args["eventTitle"]!,
            ),
          );
        }

        // ================= CERTIFICATE PREVIEW =================
        if (settings.name == "/certificate_preview") {
          final certificate = settings.arguments as CertificateModel;
          return MaterialPageRoute(
            builder: (_) => CertificatePreviewScreen(
              certificate: certificate,
            ),
          );
        }

        return null;
      },
    );
  }
}