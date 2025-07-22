import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_app/data/providers/movie_provider.dart';
import 'package:movie_app/modules/noti/providers/notification_provider.dart';
import 'package:movie_app/modules/noti/services/firebase_messaging_service.dart';
import 'package:movie_app/routers/router_custom.dart';
import 'package:movie_app/routers/router_name.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Index extends StatelessWidget {
  final SharedPreferences prefs;
  const Index({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return ToastificationWrapper(
      child: ScreenUtilInit(
        designSize: const Size(428, 926),
        minTextAdapt: true,
        splitScreenMode: true,
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => MovieProvider()),
            ChangeNotifierProvider(create: (_) => NotificationProvider(prefs)),
          ],
          child: AppMaterial(prefs: prefs),
        ),
      ),
    );
  }
}

class AppMaterial extends StatefulWidget {
  final SharedPreferences prefs;
  const AppMaterial({super.key, required this.prefs});

  @override
  State<AppMaterial> createState() => _AppMaterialState();
}

class _AppMaterialState extends State<AppMaterial> {
  @override
  void initState() {
    super.initState();
    // Initialize Firebase Messaging Service
    final notificationProvider = Provider.of<NotificationProvider>(
      context,
      listen: false,
    );
    FirebaseMessagingService().initialize(notificationProvider);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateRoute: RouterCustom.onGenerateRoute,
      home: const _AuthGate(),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Đang kiểm tra trạng thái đăng nhập
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xff181A20),
            body: Center(child: CircularProgressIndicator()),
          );
        }
        // Đã đăng nhập -> vào Home
        if (snapshot.hasData) {
          // Sử dụng RouterCustom để chuyển đúng màn hình home
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.of(context).pushReplacementNamed(RouterName.home);
          });
          return const Scaffold(
            backgroundColor: Color(0xff181A20),
            body: SizedBox.shrink(),
          );
        }
        // Chưa đăng nhập -> vào Login
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).pushReplacementNamed(RouterName.login);
        });
        return const Scaffold(
          backgroundColor: Color(0xff181A20),
          body: SizedBox.shrink(),
        );
      },
    );
  }
}
