import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:kussiya/auth/auth_gate.dart';
import 'package:kussiya/services/community_service.dart';
import 'package:kussiya/services/pantry_service.dart';
import 'package:kussiya/services/profile_service.dart';
import 'package:kussiya/theme/theme.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await MobileAds.instance.initialize();
  runApp(const KussiyaApp());
}

class KussiyaApp extends StatelessWidget {
  const KussiyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: ProfileService.instance),
        ChangeNotifierProvider.value(value: PantryService.instance),
        ChangeNotifierProvider.value(value: CommunityService.instance),
      ],
      child: MaterialApp(
        title: 'Kussiya',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: const AuthGate(),
      ),
    );
  }
}