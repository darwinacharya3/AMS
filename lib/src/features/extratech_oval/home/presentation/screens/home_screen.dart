import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ems/src/core/constants/app_colors.dart';
import 'package:ems/core/responsive/responsive_design.dart';
import 'package:ems/services/Extratech_oval/user_details_services.dart';
import 'package:ems/src/features/extratech_oval/home/presentation/widgets/home_widget.dart';
import 'package:ems/src/features/extratech_oval/home/presentation/widgets/dashboard_drawer.dart';
import 'package:ems/src/features/extratech_oval/membership/presentation/screens/membership_card_oval_screen.dart';
import 'package:ems/src/features/extratech_oval/events/presentation/screens/events_screen.dart';

/// The home screen for the Extratech Oval application.
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late PageController _pageController;
  int _currentCarouselPage = 0;
  UserModel? _currentUser;
  bool _isLoadingUser = true;
  Timer? _autoSwipeTimer;
  
  static const List<Map<String, String>> _menuItems = [
    {'icon': 'assets/icon/Settiing Icon.png', 'title': 'Services', 'id': 'services'},
    {'icon': 'assets/icon/event-icon.png', 'title': 'Events', 'id': 'events'},
    {'icon': 'assets/icon/member-icon.png', 'title': 'Membership', 'id': 'membership'},
    {'icon': 'assets/icon/News Icon.png', 'title': 'Updates', 'id': 'updates'},
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    
    // Fetch user data from secure storage
    _fetchUserData();
    
    // Setup auto-swipe for carousel
    _setupAutoSwipe();
  }
  
  /// Sets up automatic carousel swiping
  void _setupAutoSwipe() {
    // Swipe carousel every 5 seconds
    _autoSwipeTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) return;
      
      if (_currentCarouselPage < 1) {
        _pageController.nextPage(
          duration: const Duration(milliseconds: 800), 
          curve: Curves.easeInOut,
        );
      } else {
        _pageController.animateToPage(
          0,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }
  
  /// Fetches user data from secure storage using UserService
  Future<void> _fetchUserData() async {
    try {
      setState(() {
        _isLoadingUser = true;
      });
      
      // Use UserService to get current user with all details
      final user = await UserService.getCurrentUser();
      
      if (mounted) {
        setState(() {
          _currentUser = user;
          _isLoadingUser = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingUser = false;
        });
      }
      debugPrint('Error fetching user data: $e');
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _autoSwipeTimer?.cancel();
    super.dispose();
  }

  /// Handle menu item taps based on their ID
  void _handleMenuItemTap(String itemId) {
    if (!mounted) return;
    
    // Check which menu item was tapped
    switch (itemId) {
      case 'membership':
        // Navigate to the General Membership Card Screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const GeneralMembershipCardScreen(),
          ),
        );
        break;
      
      // Add more cases for other menu items as needed
      case 'services':
      case 'events':
        // Navigate to the Events Screen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const EventsScreen(),
          ),
        );
        break;

      case 'updates':
      default:
        // Show "Coming Soon" message for other menu items
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Coming Soon!'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.lightBlueBackground,
        appBar: AppBar(
          backgroundColor: const Color(0xFFF5F5F7),
          elevation: 0,
          automaticallyImplyLeading: false,
          title: Text(
            'Home',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryBlue,
            ),
          ),
          centerTitle: true,
          leading: IconButton(
            icon: Icon(Icons.menu, color: AppColors.primaryBlue),
            onPressed: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),
        ),
        drawer: DashboardDrawer(currentUser: _currentUser),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final designSystem = ResponsiveDesignSystem(
              Size(constraints.maxWidth, constraints.maxHeight),
              devicePixelRatio: MediaQuery.of(context).devicePixelRatio,
            );
            
            return _buildMainLayout(designSystem);
          },
        ),
      ),
    );
  }

  Widget _buildMainLayout(ResponsiveDesignSystem designSystem) {
    return SingleChildScrollView(
      physics: const ClampingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. CAROUSEL SECTION - directly below app bar
          CarouselSection(
            pageController: _pageController,
            currentPage: _currentCarouselPage,
            designSystem: designSystem,
            onPageChanged: (index) {
              setState(() {
                _currentCarouselPage = index;
              });
            },
          ),
          
          SizedBox(height: 16),
          
          // 2. WELCOME CARD SECTION
          WelcomeCard(
            user: _currentUser,
            designSystem: designSystem,
            isLoading: _isLoadingUser,
          ),
          
          SizedBox(height: 20),
          
          // 3. QUICK ACCESS SECTION
          Padding(
            padding: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
            child: Text(
              'Quick Access',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF205EB5),
              ),
            ),
          ),
          
          SizedBox(height: 12),
          
          // Quick access menu items - now with support for specific navigation
          MenuSection(
            menuItems: _menuItems,
            designSystem: designSystem,
            onMenuItemTap: _handleMenuItemTap,
          ),
          
          // Bottom padding
          SizedBox(height: 24),
        ],
      ),
    );
  }
}
















// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:ems/core/app_colors.dart';
// import 'package:ems/core/responsive/responsive_design.dart';
// import 'package:ems/services/Extratech_oval/user_details_services.dart';
// import 'package:ems/widgets/Extratech_0val/home/home_widget.dart';
// import 'package:ems/widgets/Extratech_0val/home/dashboard_drawer.dart';
// import 'package:ems/screens/extratech-oval/membership/membership_card_oval_screen.dart';

// /// The home screen for the Extratech Oval application.
// class HomeScreen extends StatefulWidget {
//   const HomeScreen({Key? key}) : super(key: key);

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//   late PageController _pageController;
//   int _currentCarouselPage = 0;
//   UserModel? _currentUser;
//   bool _isLoadingUser = true;
//   Timer? _autoSwipeTimer;
  
//   static const List<Map<String, String>> _menuItems = [
//     {'icon': 'assets/Settiing Icon.png', 'title': 'Services'},
//     {'icon': 'assets/event-icon.png', 'title': 'Events'},
//     {'icon': 'assets/member-icon.png', 'title': 'Membership'},
//     {'icon': 'assets/News Icon.png', 'title': 'Updates'},
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _pageController = PageController();
    
//     // Fetch user data from secure storage
//     _fetchUserData();
    
//     // Setup auto-swipe for carousel
//     _setupAutoSwipe();
//   }
  
//   /// Sets up automatic carousel swiping
//   void _setupAutoSwipe() {
//     // Swipe carousel every 5 seconds
//     _autoSwipeTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
//       if (!mounted) return;
      
//       if (_currentCarouselPage < 1) {
//         _pageController.nextPage(
//           duration: const Duration(milliseconds: 800), 
//           curve: Curves.easeInOut,
//         );
//       } else {
//         _pageController.animateToPage(
//           0,
//           duration: const Duration(milliseconds: 800),
//           curve: Curves.easeInOut,
//         );
//       }
//     });
//   }
  
//   /// Fetches user data from secure storage using UserService
//   Future<void> _fetchUserData() async {
//     try {
//       setState(() {
//         _isLoadingUser = true;
//       });
      
//       // Use UserService to get current user with all details
//       final user = await UserService.getCurrentUser();
      
//       if (mounted) {
//         setState(() {
//           _currentUser = user;
//           _isLoadingUser = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _isLoadingUser = false;
//         });
//       }
//       debugPrint('Error fetching user data: $e');
//     }
//   }

//   @override
//   void dispose() {
//     _pageController.dispose();
//     _autoSwipeTimer?.cancel();
//     super.dispose();
//   }

//   void _showComingSoonMessage() {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Coming Soon!'),
//         duration: Duration(seconds: 2),
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         key: _scaffoldKey,
//         backgroundColor: AppColors.lightBlueBackground,
//         appBar: AppBar(
//           backgroundColor: const Color(0xFFF5F5F7),
//           elevation: 0,
//           automaticallyImplyLeading: false,
//           title: Text(
//             'Home',
//             style: GoogleFonts.poppins(
//               fontSize: 20,
//               fontWeight: FontWeight.w600,
//               color: AppColors.primaryBlue,
//             ),
//           ),
//           centerTitle: true,
//           leading: IconButton(
//             icon: Icon(Icons.menu, color: AppColors.primaryBlue),
//             onPressed: () {
//               _scaffoldKey.currentState?.openDrawer();
//             },
//           ),
//         ),
//         drawer: DashboardDrawer(currentUser: _currentUser),
//         body: LayoutBuilder(
//           builder: (context, constraints) {
//             final designSystem = ResponsiveDesignSystem(
//               Size(constraints.maxWidth, constraints.maxHeight),
//               devicePixelRatio: MediaQuery.of(context).devicePixelRatio,
//             );
            
//             return _buildMainLayout(designSystem);
//           },
//         ),
//       ),
//     );
//   }

//   Widget _buildMainLayout(ResponsiveDesignSystem designSystem) {
//     return SingleChildScrollView(
//       physics: const ClampingScrollPhysics(),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // 1. CAROUSEL SECTION - directly below app bar
//           CarouselSection(
//             pageController: _pageController,
//             currentPage: _currentCarouselPage,
//             designSystem: designSystem,
//             onPageChanged: (index) {
//               setState(() {
//                 _currentCarouselPage = index;
//               });
//             },
//           ),
          
//           SizedBox(height: 16),
          
//           // 2. WELCOME CARD SECTION
//           WelcomeCard(
//             user: _currentUser,
//             designSystem: designSystem,
//             isLoading: _isLoadingUser,
//           ),
          
//           SizedBox(height: 20),
          
//           // 3. QUICK ACCESS SECTION
//           Padding(
//             padding: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
//             child: Text(
//               'Quick Access',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Color(0xFF205EB5),
//               ),
//             ),
//           ),
          
//           SizedBox(height: 12),
          
//           // Quick access menu items
//           MenuSection(
//             menuItems: _menuItems,
//             designSystem: designSystem,
//             onMenuItemTap: _showComingSoonMessage,
//           ),
          
//           // Bottom padding
//           SizedBox(height: 24),
//         ],
//       ),
//     );
//   }
// }
















// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'dart:io' show Platform;
// import 'package:google_fonts/google_fonts.dart';
// import 'package:ems/core/app_colors.dart';
// import 'package:ems/core/responsive/responsive_design.dart';
// // import 'package:ems/data/models/event_model.dart';
// import 'package:ems/services/secure_storage_service.dart';
// import 'package:ems/services/Extratech_oval/user_details_services.dart';
// import 'package:ems/widgets/Extratech_0val/home/home_widget.dart';
// import 'package:ems/widgets/Extratech_0val/home/dashboard_drawer.dart';

// /// The home screen for the Extratech Oval application.
// class HomeScreen extends StatefulWidget {
//   const HomeScreen({Key? key}) : super(key: key);

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//   late PageController _pageController;
//   int _currentCarouselPage = 0;
//   // late List<EventModel> _events;
//   UserModel? _currentUser;
//   bool _isLoadingUser = true;
  
//   static const List<Map<String, String>> _menuItems = [
//     {'icon': 'assets/Settiing Icon.png', 'title': 'Services'},
//     {'icon': 'assets/event-icon.png', 'title': 'Events'},
//     {'icon': 'assets/member-icon.png', 'title': 'Membership'},
//     {'icon': 'assets/News Icon.png', 'title': 'Updates'},
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _pageController = PageController();
//     // _events = EventModel.getDummyEvents();
    
//     // Fix for screenshot issue - Allow screenshots on this screen
//     _allowScreenshots();
    
//     // Fetch user data from secure storage
//     _fetchUserData();
//   }
  
//   /// Allows screenshots on Android devices for this screen.
//   void _allowScreenshots() {
//     if (Platform.isAndroid) {
//       SystemChrome.setEnabledSystemUIMode(
//         SystemUiMode.manual,
//         overlays: SystemUiOverlay.values,
//       );
//     }
//   }
  
//   /// Fetches user data from secure storage
//   Future<void> _fetchUserData() async {
//     try {
//       setState(() {
//         _isLoadingUser = true;
//       });
      
//       // Get user data from secure storage
//       final firstName = await SecureStorageService.getUserFirstName() ?? 'Darwin';
//       final lastName = await SecureStorageService.getUserLastName() ?? 'Acharya';
//       final email = await SecureStorageService.getUserEmail() ?? 'darwinacharya3@example.com';
//       final userId = await SecureStorageService.getUserId() ?? 'local-id';
      
//       final user = UserModel(
//         id: userId,
//         name: '$firstName $lastName',
//         email: email,
//         profileImage: null,
//         role: 'user',
//       );
      
//       if (mounted) {
//         setState(() {
//           _currentUser = user;
//           _isLoadingUser = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _isLoadingUser = false;
//         });
//       }
//       debugPrint('Error fetching user data: $e');
//     }
//   }

//   @override
//   void dispose() {
//     _pageController.dispose();
//     super.dispose();
//   }

//   void _showComingSoonMessage() {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Coming Soon!'),
//         duration: Duration(seconds: 2),
//         behavior: SnackBarBehavior.floating,
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         key: _scaffoldKey,
//         backgroundColor: AppColors.lightBlueBackground,
//         appBar: AppBar(
//           backgroundColor: const Color(0xFFF5F5F7),
//           elevation: 0,
//           automaticallyImplyLeading: false,
//           title: Text(
//             'Home',
//             style: GoogleFonts.poppins(
//               fontSize: 20,
//               fontWeight: FontWeight.w600,
//               color: AppColors.primaryBlue,
//             ),
//           ),
//           centerTitle: true, // Center the title
//           leading: IconButton(
//             icon: Icon(Icons.menu, color: AppColors.primaryBlue),
//             onPressed: () {
//               _scaffoldKey.currentState?.openDrawer();
//             },
//           ),
//           // No actions to keep the UI clean
//         ),
//         drawer: DashboardDrawer(currentUser: _currentUser),
//         body: LayoutBuilder(
//           builder: (context, constraints) {
//             final designSystem = ResponsiveDesignSystem(
//               Size(constraints.maxWidth, constraints.maxHeight),
//               devicePixelRatio: MediaQuery.of(context).devicePixelRatio,
//             );
            
//             return _buildMainLayout(designSystem);
//           },
//         ),
//       ),
//     );
//   }

//   /// Builds the main layout of the home screen.
//   Widget _buildMainLayout(ResponsiveDesignSystem designSystem) {
//     return Center(
//       child: ConstrainedBox(
//         constraints: BoxConstraints(maxWidth: designSystem.maxContentWidth),
//         child: SingleChildScrollView(
//           physics: const ClampingScrollPhysics(),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Carousel Section
//               CarouselSection(
//                 pageController: _pageController,
//                 currentPage: _currentCarouselPage,
//                 designSystem: designSystem,
//                 onPageChanged: (index) {
//                   setState(() {
//                     _currentCarouselPage = index;
//                   });
//                 },
//               ),
              
//               SizedBox(height: designSystem.baseSpacing),
              
//               // Welcome Card
//               WelcomeCard(
//                 user: _currentUser,
//                 designSystem: designSystem,
//                 isLoading: _isLoadingUser,
//               ),
              
//               SizedBox(height: designSystem.baseSpacing),
              
//               // Menu Section
//               MenuSection(
//                 menuItems: _menuItems,
//                 designSystem: designSystem,
//                 onMenuItemTap: _showComingSoonMessage,
//               ),
              
//               SizedBox(height: designSystem.baseSpacing),
              
//               // // Events Section
//               // EventsSection(
//               //   events: _events,
//               //   designSystem: designSystem,
//               //   onSeeAllTap: _showComingSoonMessage,
//               // ),
              
//               SizedBox(height: designSystem.baseSpacing),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }