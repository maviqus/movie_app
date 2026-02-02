import 'package:flutter/foundation.dart';
import 'package:movie_app/core/apps/app_scroll_behavior.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:movie_app/data/providers/movie_provider.dart';
import 'package:movie_app/modules/booking/providers/booking_provider.dart';
import 'package:movie_app/modules/booking/providers/seat_provider.dart';
import 'package:movie_app/modules/category/providers/category_provider.dart';
import 'package:movie_app/modules/noti/providers/notification_provider.dart';
import 'package:movie_app/modules/noti/services/firebase_messaging_service.dart';
import 'package:movie_app/modules/search/providers/search_provider.dart';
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
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => MovieProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider(prefs)),
          ChangeNotifierProxyProvider<MovieProvider, CategoryProvider>(
            create:
                (context) => CategoryProvider(context.read<MovieProvider>()),
            update:
                (context, movieProvider, previous) =>
                    previous ?? CategoryProvider(movieProvider),
          ),
          ChangeNotifierProxyProvider<MovieProvider, SearchProvider>(
            create: (context) => SearchProvider(context.read<MovieProvider>()),
            update:
                (context, movieProvider, previous) =>
                    previous ?? SearchProvider(movieProvider),
          ),
          ChangeNotifierProvider(create: (_) => BookingProvider()),
          ChangeNotifierProvider(create: (_) => SeatProvider()),
        ],
        child: AppMaterial(prefs: prefs),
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
      debugShowCheckedModeBanner: false,
      title: 'Movie App',
      theme: ThemeData(primarySwatch: Colors.blue),
      useInheritedMediaQuery: true,
      initialRoute: RouterName.home,
      onGenerateRoute: RouterCustom.onGenerateRoute,
      scrollBehavior: AppScrollBehavior(),
      builder: (context, child) {
        // Wrap with ScreenUtilInit for responsive sizing
        final appContent = ScreenUtilInit(
          designSize: const Size(428, 926),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, child) => child!,
          child: child,
        );

        // On web, center content with max width for better desktop experience
        if (kIsWeb) {
          return Container(
            color: const Color(0xff181A20),
            alignment: Alignment.topCenter,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: appContent,
            ),
          );
        }

        return appContent;
      },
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
        // Chưa đăng nhập -> cho phép chọn đăng nhập hoặc tiếp tục với guest
        // Navigate to login screen which will have "Continue as Guest" option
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
