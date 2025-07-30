import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ems/src/core/di/dependency_injection.dart';
import 'package:ems/src/features/onboarding/presentation/bloc/welcome_bloc.dart';
import 'package:ems/src/features/onboarding/domain/repositories/events_repository.dart';

// Import AuthBloc
import 'package:ems/src/features/extratech_oval/login/presentation/bloc/auth/auth_bloc.dart';

import 'package:ems/src/core/constants/app_colors.dart';
import 'package:ems/src/features/onboarding/presentation/screens/welcome/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Setup dependency injection (this now includes login dependencies)
  await setupDependencyInjection();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Provide AuthBloc globally so it's available throughout the app
        BlocProvider<AuthBloc>(
          create: (context) => getIt<AuthBloc>(),
        ),
        // You can add other global BLoCs here if needed
      ],
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Extratech AMS',
        theme: ThemeData(
          primaryColor: AppColors.primaryBlue,
          primarySwatch: Colors.blue,
          scaffoldBackgroundColor: AppColors.lightBlueBackground,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          fontFamily: 'Poppins',
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: const MainScreen(),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          // WelcomeBloc is provided locally since it's screen-specific
          BlocProvider(
            create: (context) => WelcomeBloc(
              eventsRepository: getIt<EventsRepository>(),
            ),
            child: const WelcomeScreen(),
          ),
          const Center(child: Text('Events Screen')),
          const Center(child: Text('Alerts Screen')),
          const Center(child: Text('Profile Screen')),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: Colors.grey,
        elevation: 8,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        iconSize: 24,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view_outlined),
            activeIcon: Icon(Icons.grid_view),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today),
            label: 'Events',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none),
            activeIcon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}












// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// // Remove Riverpod import since we're moving to BLoC
// // import 'package:flutter_riverpod/flutter_riverpod.dart';
// // Import Firebase core package
// import 'package:firebase_core/firebase_core.dart';
// // Import the generated Firebase options file
// import 'firebase_options.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:ems/src/core/di/dependency_injection.dart';
// import 'package:ems/src/features/onboarding/presentation/bloc/welcome_bloc.dart';
// import 'package:ems/src/features/onboarding/domain/repositories/events_repository.dart';
// // Import our screens and constants
// import 'package:ems/core/app_colors.dart';
// import 'package:ems/src/features/onboarding/presentation/screens/welcome/welcome_screen.dart';

// // Make main async to initialize Firebase
// void main() async {
//   // This needs to be called before any platform channels are used
//   WidgetsFlutterBinding.ensureInitialized();
  
//   // Set system UI overlay style
//   SystemChrome.setSystemUIOverlayStyle(
//     const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//     ),
//   );
  
//   // Initialize Firebase with the default options for the current platform
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );

//   // Setup dependency injection
//   await setupDependencyInjection();
  
//   // Run the app
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Extratech AMS',
//       theme: ThemeData(
//         primaryColor: AppColors.primaryBlue,
//         primarySwatch: Colors.blue,
//         scaffoldBackgroundColor: AppColors.lightBlueBackground,
//         appBarTheme: const AppBarTheme(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//         ),
//         fontFamily: 'Poppins',
//         visualDensity: VisualDensity.adaptivePlatformDensity,
//       ),
//       home: const MainScreen(),
//     );
//   }
// }

// class MainScreen extends StatefulWidget {
//   const MainScreen({super.key});

//   @override
//   State<MainScreen> createState() => _MainScreenState();
// }

// class _MainScreenState extends State<MainScreen> {
//   int _currentIndex = 0;
  
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: IndexedStack(
//         index: _currentIndex,
//         children: [
//           // Wrap WelcomeScreen with BlocProvider
//           BlocProvider(
//             create: (context) => WelcomeBloc(
//               eventsRepository: getIt<EventsRepository>(),
//             ),
//             child: const WelcomeScreen(),
//           ),
//           const Center(child: Text('Events Screen')),
//           const Center(child: Text('Alerts Screen')),
//           const Center(child: Text('Profile Screen')),
//         ],
//       ),
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _currentIndex,
//         onTap: (index) {
//           setState(() {
//             _currentIndex = index;
//           });
//         },
//         backgroundColor: Colors.white,
//         type: BottomNavigationBarType.fixed,
//         selectedItemColor: AppColors.primaryBlue,
//         unselectedItemColor: Colors.grey,
//         elevation: 8,
//         selectedFontSize: 12,
//         unselectedFontSize: 12,
//         iconSize: 24,
//         items: const [
//           BottomNavigationBarItem(
//             icon: Icon(Icons.grid_view_outlined),
//             activeIcon: Icon(Icons.grid_view),
//             label: 'Home',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.calendar_today_outlined),
//             activeIcon: Icon(Icons.calendar_today),
//             label: 'Events',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.notifications_none),
//             activeIcon: Icon(Icons.notifications),
//             label: 'Alerts',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.person_outline),
//             activeIcon: Icon(Icons.person),
//             label: 'Profile',
//           ),
//         ],
//       ),
//     );
//   }
// }




























// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:get/get.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// // Import Firebase core package
// import 'package:firebase_core/firebase_core.dart';
// // Import the generated Firebase options file
// import 'firebase_options.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:ems/src/core/di/dependency_injection.dart';
// import 'package:ems/src/features/onboarding/presentation/bloc/welcome_bloc.dart';
// // Import our screens and constants
// import 'package:ems/core/app_colors.dart';
// import 'package:ems/src/features/onboarding/presentation/screens/welcome/welcome_screen.dart';

// // Make main async to initialize Firebase
// void main() async {
//   // This needs to be called before any platform channels are used
//   WidgetsFlutterBinding.ensureInitialized();
  
//   // Set system UI overlay style
//   SystemChrome.setSystemUIOverlayStyle(
//     SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//     ),
//   );
  
//   // Initialize Firebase with the default options for the current platform
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );

//     // Setup dependency injection
//   await setupDependencyInjection();
//    runApp(MyApp());
  
//   // // Run the app within ProviderScope for Riverpod
//   // runApp(
//   //   ProviderScope(
//   //     child: MyApp(),
//   //   ),
//   // );
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return GetMaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Extratech AMS',
//       theme: ThemeData(
//         primaryColor: AppColors.primaryBlue,
//         primarySwatch: Colors.blue,
//         scaffoldBackgroundColor: AppColors.lightBlueBackground,
//         appBarTheme: AppBarTheme(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//         ),
//         fontFamily: 'Poppins',
//         visualDensity: VisualDensity.adaptivePlatformDensity,
//       ),
//       home: MainScreen(),
//     );
//   }
// }

// class MainScreen extends StatefulWidget {
//   @override
//   _MainScreenState createState() => _MainScreenState();
// }

// class _MainScreenState extends State<MainScreen> {
//   int _currentIndex = 0;
  
//   final List<Widget> _screens = [
//     WelcomeScreen(),
//     Center(child: Text('Events Screen')),
//     Center(child: Text('Alerts Screen')),
//     Center(child: Text('Profile Screen')),
//   ];
  
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _screens[_currentIndex],
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _currentIndex,
//         onTap: (index) {
//           setState(() {
//             _currentIndex = index;
//           });
//         },
//         backgroundColor: Colors.white,
//         type: BottomNavigationBarType.fixed,
//         selectedItemColor: AppColors.primaryBlue,
//         unselectedItemColor: Colors.grey,
//         elevation: 8,
//         selectedFontSize: 12,
//         unselectedFontSize: 12,
//         iconSize: 24,
//         items: [
//           BottomNavigationBarItem(
//             icon: Icon(Icons.grid_view_outlined),
//             activeIcon: Icon(Icons.grid_view),
//             label: 'Home',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.calendar_today_outlined),
//             activeIcon: Icon(Icons.calendar_today),
//             label: 'Events',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.notifications_none),
//             activeIcon: Icon(Icons.notifications),
//             label: 'Alerts',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.person_outline),
//             activeIcon: Icon(Icons.person),
//             label: 'Profile',
//           ),
//         ],
//       ),
//     );
//   }
// }


