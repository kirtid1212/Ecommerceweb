import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'constants/app_colors.dart';
import 'Services/notification_services.dart';
import 'screens/complete_home_screen.dart';
import 'screens/card_screen.dart';
import 'widgets/login.dart';
import 'widgets/signup.dart';

/// =======================================================
/// BACKGROUND HANDLER (ONLY ANDROID & iOS)
/// =======================================================
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await FirebaseNotificationService.instance
      .handleBackgroundMessage(message);
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// =======================================================
  /// INITIALIZE FIREBASE (NON-BLOCKING)
  /// =======================================================
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('✅ Firebase initialized successfully');
  } catch (e) {
    debugPrint('❌ Firebase initialization failed: $e');
    // Continue without Firebase for now
  }

  /// =======================================================
  /// BACKGROUND MESSAGE HANDLER (NOT FOR WEB)
  /// =======================================================
  if (!kIsWeb) {
    try {
      FirebaseMessaging.onBackgroundMessage(
        firebaseMessagingBackgroundHandler,
      );
      debugPrint('✅ Background message handler set up');
    } catch (e) {
      debugPrint('❌ Background message handler setup failed: $e');
    }
  }

  /// =======================================================
  /// INITIALIZE NOTIFICATION SERVICE (NON-BLOCKING)
  /// =======================================================
  try {
    await FirebaseNotificationService.instance.initialize();
    debugPrint('✅ Notification service initialized');
  } catch (e) {
    debugPrint('❌ Notification service init failed: $e');
  }

  /// =======================================================
  /// WEB-SPECIFIC: GET FCM TOKEN (NON-BLOCKING)
  /// =======================================================
  if (kIsWeb) {
    try {
      final token = await FirebaseMessaging.instance.getToken(
        vapidKey:
            "BFaK2nTWrdk9lm_2D_C6nrFJuog434DSihYM_T3qugtmvVBkMxinpiHsBURJDktHOErjDP_v4K9NBc5g5SwU7bI",
      );

      debugPrint('🌐 WEB FCM TOKEN GENERATED SUCCESSFULLY');
      debugPrint('👉 $token');

      // TODO (NEXT STEP):
      // Send this token to Node.js backend / Firestore
    } catch (e) {
      debugPrint(
        '⚠️ WEB FCM TOKEN ERROR (Check VAPID / index.html / SW): $e',
      );
    }
  }

  runApp(const EthnicEleganceApp());
}

/// =======================================================
/// ROOT APP
/// =======================================================
class EthnicEleganceApp extends StatelessWidget {
  const EthnicEleganceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ethnic Elegance',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primary,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          secondary: AppColors.accent,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const HomeScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/cart': (context) => const CartScreen(),
      },
    );
  }
}

















// import 'package:eco/screens/complete_home_screen.dart';
// import 'package:eco/screens/card_screen.dart';
// import 'package:eco/widgets/login.dart';
// import 'package:eco/widgets/signup.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'constants/app_colors.dart';

// void main() {
//   runApp(const EthnicEleganceApp());
// }

// class EthnicEleganceApp extends StatelessWidget {
//   const EthnicEleganceApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Ethnic Elegance',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         primaryColor: AppColors.primary,
//         scaffoldBackgroundColor: AppColors.background,
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: AppColors.primary,
//           primary: AppColors.primary,
//           secondary: AppColors.accent,
//         ),
//         textTheme: GoogleFonts.poppinsTextTheme(),
//         appBarTheme: AppBarTheme(
//           backgroundColor: Colors.white,
//           elevation: 0,
//           iconTheme: IconThemeData(color: AppColors.textDark),
//           titleTextStyle: GoogleFonts.playfairDisplay(
//             fontSize: 24,
//             fontWeight: FontWeight.w700,
//             color: AppColors.textDark,
//           ),
//         ),
//         elevatedButtonTheme: ElevatedButtonThemeData(
//           style: ElevatedButton.styleFrom(
//             backgroundColor: AppColors.buttonGold,
//             foregroundColor: Colors.black,
//             textStyle: GoogleFonts.poppins(
//               fontSize: 14,
//               fontWeight: FontWeight.w600,
//               letterSpacing: 1,
//             ),
//             padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(8),
//             ),
//           ),
//         ),
//         inputDecorationTheme: InputDecorationTheme(
//           filled: true,
//           fillColor: Colors.white,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(8),
//             borderSide: BorderSide(color: AppColors.cream),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(8),
//             borderSide: BorderSide(color: AppColors.cream),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(8),
//             borderSide: BorderSide(color: AppColors.primary),
//           ),
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 20,
//             vertical: 15,
//           ),
//         ),
//       ),
//       home: const HomeScreen(),
//       routes: {
//         '/login': (context) => const LoginScreen(),
//         '/signup': (context) => const SignupScreen(),
//         '/cart': (context) => const CartScreen(),
//       },
//     );
//   }
// }











