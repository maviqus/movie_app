import 'package:flutter/material.dart';
import 'package:movie_app/data/providers/movie_provider.dart'; // Thêm import MovieProvider
import 'package:movie_app/modules/404/screens/error_screen.dart';
import 'package:movie_app/modules/auth/screens/sign_in_blank_screen.dart';
import 'package:movie_app/modules/auth/screens/sign_up_blank_screen.dart';
import 'package:movie_app/modules/category/screens/category_page.dart';
import 'package:movie_app/modules/details/screens/movie_details_screen.dart';
import 'package:movie_app/modules/home_page_code/screens/home_screen.dart';
import 'package:movie_app/modules/lets_you_in_code/screens/lets_you_in_screen.dart';
import 'package:movie_app/modules/noti/screens/notification_screen.dart';
import 'package:movie_app/modules/slash/screens/splash_screen.dart';
import 'package:movie_app/modules/welcome_code/screens/welcome_screen.dart';
import 'package:movie_app/routers/router_name.dart';
import 'package:page_transition/page_transition.dart';
import 'package:provider/provider.dart';
import 'package:movie_app/modules/search/screens/search_screen.dart';
import 'package:movie_app/modules/search/providers/search_provider.dart';

class RouterCustom {
  static const String initial = RouterName.home;

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouterName.slash:
        return PageTransition(
          type: PageTransitionType.fade,
          child: SplashScreen(),
          settings: settings,
        );

      // Auth
      case RouterName.signup:
        return PageTransition(
          type: PageTransitionType.fade,
          child: SignUpBlankScreen(),
          settings: settings,
        );
      case RouterName.login:
        return PageTransition(
          type: PageTransitionType.fade,
          child: SignInBlankScreen(),
          settings: settings,
        );

      //Welcome
      case RouterName.welcome:
        return PageTransition(
          type: PageTransitionType.fade,
          child: WelcomeScreen(),
          settings: settings,
        );

      //Lestcode
      case RouterName.lestCode:
        return PageTransition(
          type: PageTransitionType.fade,
          child: LetsYouInScreen(),
          settings: settings,
        );
      // Home
      case RouterName.home:
        return PageTransition(
          type: PageTransitionType.fade,
          child: HomeScreen(),
          settings: settings,
        );

      // Search
      case RouterName.search:
        return PageTransition(
          type: PageTransitionType.rightToLeft,
          child: Builder(
            builder:
                (builderContext) => ChangeNotifierProvider(
                  create:
                      (_) => SearchProvider(
                        Provider.of<MovieProvider>(
                          builderContext,
                          listen: false,
                        ),
                      ),
                  child: const SearchScreen(),
                ),
          ),
          settings: settings,
        );
      case RouterName.notification:
        return PageTransition(
          type: PageTransitionType.rightToLeft,
          child: const NotificationScreen(),
          settings: settings,
        );
      case RouterName.category:
        return PageTransition(
          type: PageTransitionType.fade,
          child: CategoryPage(),
          settings: settings, // Add this line to pass route settings
        );
      case RouterName.movieDetails:
        // Safely handle movieId argument
        try {
          final arguments = settings.arguments;
          int movieId;

          if (arguments is int) {
            movieId = arguments;
          } else if (arguments is String) {
            movieId = int.tryParse(arguments) ?? 0;
          } else {
            movieId = 0;
          }
          // Validate movieId
          if (movieId <= 0) {
            return MaterialPageRoute(
              builder:
                  (context) => Scaffold(
                    backgroundColor: const Color(0xff181A20),
                    body: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'Invalid movie ID',
                            style: TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Go Back'),
                          ),
                        ],
                      ),
                    ),
                  ),
            );
          }

          return PageTransition(
            type: PageTransitionType.fade,
            child: MovieDetailsScreen(movieId: movieId),
            settings: settings,
          );
        } catch (e) {
          return MaterialPageRoute(builder: (context) => const ErrorScreen());
        }
      default:
        return MaterialPageRoute(builder: (context) => const ErrorScreen());
    }
  }
}
