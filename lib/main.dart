import 'package:adheris/ui/auth/login.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:another_flutter_splash_screen/another_flutter_splash_screen.dart';
import 'core/config/app_config.dart';
import './routes/routes_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.initialize();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FlutterSplashScreen.scale(
        gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.orange,
                Colors.deepOrange,
              ],
            ),
        childWidget: SizedBox(
          height: 50,
          child: Image.asset("assets/image/adheris_white_transparent.png"),
        ),
        nextScreen: const LoginPage(),
      ),
    );
  }
}
