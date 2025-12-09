// import 'package:e_yatra/screens/home_screen.dart';
import 'package:e_yatra/screens/main_navigation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/translation_provider.dart';
// import 'screens/sign_in_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
 
  runApp(const EYatraApp());
}

class EYatraApp extends StatelessWidget {
  const EYatraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => TranslationProvider()),
      ],
      child: MaterialApp(
        title: 'E-Yatra - Tourist Safety',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(),
        home: const MainNavigationScreen(),
      ),
    );
  }
}
