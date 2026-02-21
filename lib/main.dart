import 'package:taller/controllers/notifications_controller.dart';
import 'package:taller/controllers/permission_handler.dart';
import 'package:taller/models/providers/cita_provider.dart';
import 'package:taller/models/providers/database.dart';
import 'package:taller/models/providers/notificacion_provider.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'views/splash_screen.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();

  await MongoDatabase.initDatabase();
  var notifyPrefs = await Permission.notification.isGranted;
  if (!notifyPrefs) notifyPrefs = await requestNotificationPermissions();
  NotificationsController.instance.isNotificationPermsGranted = true;
  await NotificationsController.instance.initializeNotifications();

  await CitaProvider.instance.checkAppointmentsStatus();
  await NotificationProvider.instance.removeOldNotifications();
  runApp(const CasabikeApp());
}

class CasabikeApp extends StatelessWidget {
  const CasabikeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      supportedLocales: [const Locale('es', 'PE')],
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      locale: Locale('es'),
      theme: ThemeData(
        primaryColor: Color(0xFFFF5757),
        primaryColorDark: Color(0xFF993a35),
        colorScheme: ColorScheme.light(primary: Color(0xFFFF5757), surface: Colors.grey.shade100),
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: AppBarTheme(
            backgroundColor: Colors.grey[100],
            actionsIconTheme: IconThemeData(
              color: Color(0xff2c2c2c),
            ),
            titleTextStyle: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: Color(0xff2c2c2c))),
        textTheme: TextTheme(
          bodyLarge: TextStyle(
            fontFamily: 'Poppins',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Color(0xff2c2c2c),
          ),
          bodyMedium: TextStyle(
              fontFamily: 'Poppins', color: Colors.grey[800], fontSize: 13),
          bodySmall: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w300,
              color: Colors.grey[700],
              fontSize: 10),
        ),
        datePickerTheme: DatePickerThemeData(
          backgroundColor: Colors.white,
          headerBackgroundColor: Color(0xFFFF5757),
          headerForegroundColor: Colors.white,
          dividerColor: Colors.transparent,
          cancelButtonStyle: OutlinedButton.styleFrom(
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(35)),
            overlayColor: Color(0xFFFF5757),
          ),
          //yearForegroundColor: WidgetStatePropertyAll(Colors.grey[600]),
          yearStyle:
          TextStyle(fontWeight: FontWeight.normal, color: Colors.grey[800]),
          dayStyle: TextStyle(fontFamily: 'Poppins', color: Colors.grey[800]),
          weekdayStyle: TextStyle(
              fontFamily: 'Poppins',
              color: Color(0xFF622020),
              fontWeight: FontWeight.bold),
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: SplashScreen(action: 'login'),
      showSemanticsDebugger: false,
    );
  }
}