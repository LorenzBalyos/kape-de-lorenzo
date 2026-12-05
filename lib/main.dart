// Valios, John Lorence
// 3BSIT-6
// Kape De Lorenzo — Coffee Shop Mobile App 

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/intro_screen.dart';
import 'store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await store.load(); 
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );
  runApp(const CoffeeApp());
}

class CoffeeApp extends StatelessWidget {
  const CoffeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kape De Lorenzo',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.stylus,
        },
      ),
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto', 
        snackBarTheme: const SnackBarThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.caramel,
          surface: AppColors.cream,
        ),
        scaffoldBackgroundColor: AppColors.cream,
        splashFactory: NoSplash.splashFactory,
      ),
      builder: (context, child) {
        final screen = MediaQuery.sizeOf(context);
        if (screen.width < 600) return child!;
        final height = (screen.height - 40).clamp(500.0, 880.0);
        final width = height * 0.46;
        const bezel = 8.0;
        return ColoredBox(
          color: const Color(0xFF1A110C),
          child: Center(
            child: Container(
              width: width,
              height: height,
              padding: const EdgeInsets.all(bezel),
              decoration: BoxDecoration(
                color: const Color(0xFF3A2A22),
                borderRadius: BorderRadius.circular(40),
                boxShadow: const [
                  BoxShadow(color: Colors.black54, blurRadius: 30),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(40 - bezel),
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    size: Size(width - bezel * 2, height - bezel * 2),
                  ),
                  child: child!,
                ),
              ),
            ),
          ),
        );
      },
      home: const IntroScreen(),
    );
  }
}
