import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:mahafort/AdminDashboard/view/Admin.dart';
import 'package:mahafort/auth/splash_screen.dart';
import 'package:sizer/sizer.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "AIzaSyAC3dBPEeuNKgR5L6Gk-FQFhaVngTu4laA",
      appId: "1:244692635875:android:5d3ae38ab02052558ef5d6",
      messagingSenderId: "244692635875",
      projectId: "mahafort-4b999",
      storageBucket: "mahafort-4b999.firebasestorage.app",
    ),
  );
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          home: AdminDashboard(),
        );
      },
    ); //Demo
  }
}
