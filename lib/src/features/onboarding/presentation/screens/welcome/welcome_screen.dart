import 'package:flutter/material.dart';
// import 'dart:math' as math;
import 'package:ems/core/app_colors.dart';
import 'package:ems/core/app_text_styles.dart';
import '../../../../../../data/models/event_model.dart';
import 'package:ems/src/features/ams/presentation/screens/login_in/login_screen.dart';
import 'package:ems/src/features/extratech_oval/presentation/screens/login/login_screen.dart';
// import 'package:ems/screens/extratech-oval/membership/membership_card_oval_screen.dart';

class ResponsiveBreakpoints {
  static const double mobile = 600.0;
  static const double tablet = 840.0;
  static const double desktop = 1200.0;
  static const double largeDesktop = 1600.0;
}


class ResponsiveDesignSystem {
  final Size screenSize;
  final double width;
  final double height;
  final double devicePixelRatio;
  
  // Device type detection
  final bool isMobile;
  final bool isTablet;
  final bool isDesktop;
  final bool isLargeDesktop;
  final bool isLandscape;
  final bool isPortrait;
  
  ResponsiveDesignSystem(this.screenSize, {this.devicePixelRatio = 1.0})
      : width = screenSize.width,
        height = screenSize.height,
        isMobile = screenSize.width < ResponsiveBreakpoints.mobile,
        isTablet = screenSize.width >= ResponsiveBreakpoints.mobile && 
                   screenSize.width < ResponsiveBreakpoints.desktop,
        isDesktop = screenSize.width >= ResponsiveBreakpoints.desktop && 
                    screenSize.width < ResponsiveBreakpoints.largeDesktop,
        isLargeDesktop = screenSize.width >= ResponsiveBreakpoints.largeDesktop,
        isLandscape = screenSize.width > screenSize.height,
        isPortrait = screenSize.height > screenSize.width;

  /// Professional typography scaling system
  /// Returns larger sizes for larger screens (industry standard)
  double getScaledFontSize(double baseMobileSize) {
    if (isLargeDesktop) {
      return baseMobileSize * 1.8; // 80% larger for large desktop
    } else if (isDesktop) {
      return baseMobileSize * 1.5; // 50% larger for desktop
    } else if (isTablet) {
      return baseMobileSize * 1.25; // 25% larger for tablet
    } else {
      return baseMobileSize; // Base size for mobile
    }
  }

  /// Professional spacing system
  double get baseSpacing {
    if (isLargeDesktop) return 24.0;
    if (isDesktop) return 20.0;
    if (isTablet) return 16.0;
    return 12.0;
  }

  double get contentPadding {
    if (isLargeDesktop) return 48.0;
    if (isDesktop) return 32.0;
    if (isTablet) return 24.0;
    return 16.0;
  }

  ///  carousel sizing - INCREASES with screen size
  double get carouselHeight {
    // Base height that INCREASES with screen size
    if (isLargeDesktop) {
      return 320.0; // Largest for large desktop
    } else if (isDesktop) {
      return 280.0; // Large for desktop
    } else if (isTablet) {
      return 240.0; // Medium for tablet
    } else {
      return 200.0; // Base for mobile
    }
  }

  /// Card heights that scale properly
  double get logoCardHeight {
    if (isLargeDesktop) return 200.0;
    if (isDesktop) return 160.0;
    if (isTablet) return 140.0;
    return 120.0;
  }

  /// Icon sizes that scale properly
  double get menuIconSize {
    if (isLargeDesktop) return 80.0;
    if (isDesktop) return 70.0;
    if (isTablet) return 60.0;
    return 50.0;
  }

  /// Maximum content width for readability
  double get maxContentWidth {
    if (isLargeDesktop) return 1400.0;
    if (isDesktop) return 1200.0;
    return double.infinity;
  }

  /// Grid columns for different screen sizes
  int get menuGridColumns {
    if (isLargeDesktop) return 8;
    if (isDesktop) return 6;
    if (isTablet) return 4;
    return 4;
  }

  ///  text size definitions
  double get headingLarge => getScaledFontSize(28.0);
  double get headingMedium => getScaledFontSize(24.0);
  double get headingSmall => getScaledFontSize(20.0);
  double get bodyLarge => getScaledFontSize(16.0);
  double get bodyMedium => getScaledFontSize(14.0);
  double get bodySmall => getScaledFontSize(12.0);
  double get caption => getScaledFontSize(10.0);

  /// Carousel-specific text sizes that INCREASE with screen size
  CarouselTextSizes get carouselTextSizes {
    return CarouselTextSizes(
      title: getScaledFontSize(24.0),        // 24px -> 43px on large desktop
      subtitle: getScaledFontSize(16.0),     // 16px -> 29px on large desktop  
      description: getScaledFontSize(14.0),  // 14px -> 25px on large desktop
      icon: getScaledFontSize(80.0),         // 80px -> 144px on large desktop
    );
  }
}

/// Data class for carousel text sizes
class CarouselTextSizes {
  final double title;
  final double subtitle;
  final double description;
  final double icon;

  const CarouselTextSizes({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
  });
}

///  Home Screen Implementation
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({Key? key}) : super(key: key);

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late PageController _pageController;
  int _currentCarouselPage = 0;
  late List<EventModel> _events;
  
  static const List<Map<String, String>> _menuItems = [
    {'icon': 'assets/icon/Settiing Icon.png', 'title': 'Services'},
    {'icon': 'assets/icon/event-icon.png', 'title': 'Events'},
    {'icon': 'assets/icon/member-icon.png', 'title': 'Membership'},
    {'icon': 'assets/icon/News Icon.png', 'title': 'Updates'},
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _events = EventModel.getDummyEvents();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _showComingSoonMessage() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Coming Soon!'),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.lightBlueBackground,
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
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: designSystem.maxContentWidth),
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCarouselSection(designSystem),
              _buildCarouselIndicators(designSystem),
              SizedBox(height: designSystem.baseSpacing),
              _buildLogoCardsSection(designSystem),
              SizedBox(height: designSystem.baseSpacing),
              _buildMenuSection(designSystem),
              SizedBox(height: designSystem.baseSpacing),
              _buildEventsSection(designSystem),
              SizedBox(height: designSystem.baseSpacing),
            ],
          ),
        ),
      ),
    );
  }

  /// Professional Carousel Implementation
  Widget _buildCarouselSection(ResponsiveDesignSystem designSystem) {
    return Container(
      height: designSystem.carouselHeight,
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
      child: PageView.builder(
        controller: _pageController,
        onPageChanged: (index) {
          if (mounted) {
            setState(() {
              _currentCarouselPage = index;
            });
          }
        },
        itemCount: 2,
        itemBuilder: (context, index) {
          return _buildCarouselItem(designSystem, isSecondPage: index == 1);
        },
      ),
    );
  }

  /// Professional Carousel Item with guaranteed scaling
  Widget _buildCarouselItem(ResponsiveDesignSystem designSystem, {bool isSecondPage = false}) {
    final textSizes = designSystem.carouselTextSizes;
    
    return Container(
      padding: EdgeInsets.all(designSystem.contentPadding * 0.5),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12.0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Text Content Section
          Expanded(
            flex: 7,
            child: Padding(
              padding: EdgeInsets.all(designSystem.baseSpacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  
                  Text(
                    isSecondPage ? 'Stay Connected' : 'Extratech AMS',
                    style: TextStyle(
                      fontSize: textSizes.title,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                      letterSpacing: 0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  SizedBox(height: designSystem.baseSpacing * 0.5),
                  
                  
                  Text(
                    isSecondPage ? 'With Extratech AMS' : 'Academic Management System',
                    style: TextStyle(
                      fontSize: textSizes.subtitle,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBlue.withOpacity(0.8),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  
                  SizedBox(height: designSystem.baseSpacing * 0.5),
                  
                  
                  Flexible(
                    child: Text(
                      isSecondPage
                          ? 'Access all academic resources on the go'
                          : 'Simplifying enrollment, resources, attendance, quiz and communication',
                      style: TextStyle(
                        fontSize: textSizes.description,
                        color: AppColors.darkGrey,
                        height: 1.4,
                        letterSpacing: 0.2,
                      ),
                      maxLines: designSystem.isDesktop ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          
          Expanded(
            flex: 3,
            child: Center(
              child: Container(
                width: textSizes.icon,
                height: textSizes.icon,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryBlue.withOpacity(0.1),
                ),
                child: Padding(
                  padding: EdgeInsets.all(designSystem.baseSpacing),
                  child: Image.asset(
                    'assets/icon/AMS Icon.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCarouselIndicators(ResponsiveDesignSystem designSystem) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: designSystem.baseSpacing),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(2, (index) {
            return Container(
              width: designSystem.isDesktop ? 12.0 : 8.0,
              height: designSystem.isDesktop ? 12.0 : 8.0,
              margin: const EdgeInsets.symmetric(horizontal: 4.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _currentCarouselPage == index
                    ? AppColors.primaryBlue
                    : AppColors.lightGrey,
              ),
            );
          }),
        ),
      ),
    );
  }

  ///  Logo Cards Section
  Widget _buildLogoCardsSection(ResponsiveDesignSystem designSystem) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
      child: Row(
        children: [
          Expanded(child: _buildAMSCard(designSystem)),
          SizedBox(width: designSystem.baseSpacing),
          Expanded(child: _buildExtratechCard(designSystem)),
        ],
      ),
    );
  }

  Widget _buildAMSCard(ResponsiveDesignSystem designSystem) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AmsScreen()),
        );
      },
      child: Container(
        height: designSystem.logoCardHeight,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(designSystem.baseSpacing),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                flex: 5,
                child: Image.asset(
                  'assets/icon/AMS Icon.png',
                  fit: BoxFit.contain,
                ),
              ),
              Expanded(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'AMS',
                    style: TextStyle(
                      fontSize: designSystem.headingMedium,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Academic Management System',
                    style: TextStyle(
                      fontSize: designSystem.bodySmall,
                      color: const Color(0xFF111213),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExtratechCard(ResponsiveDesignSystem designSystem) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const ExtratechOvalScreen()),
          // MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
        );
      },
      child: Container(
        height: designSystem.logoCardHeight,
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(designSystem.baseSpacing),
          child: Image.asset(
            'assets/logo/Oval Logo.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  ///  Menu Section
  Widget _buildMenuSection(ResponsiveDesignSystem designSystem) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
      child: designSystem.isDesktop || designSystem.isTablet
          ? _buildMenuGrid(designSystem)
          : _buildMenuRow(designSystem),
    );
  }

  Widget _buildMenuRow(ResponsiveDesignSystem designSystem) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: _menuItems.map((item) => _buildMenuItem(item, designSystem)).toList(),
    );
  }

  Widget _buildMenuGrid(ResponsiveDesignSystem designSystem) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: designSystem.menuGridColumns,
        childAspectRatio: 1.0,
        crossAxisSpacing: designSystem.baseSpacing,
        mainAxisSpacing: designSystem.baseSpacing,
      ),
      itemCount: _menuItems.length,
      itemBuilder: (context, index) {
        return _buildMenuItem(_menuItems[index], designSystem);
      },
    );
  }

  Widget _buildMenuItem(Map<String, String> item, ResponsiveDesignSystem designSystem) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: _showComingSoonMessage,
          child: Container(
            width: designSystem.menuIconSize,
            height: designSystem.menuIconSize,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.all(designSystem.baseSpacing * 0.5),
              child: Image.asset(
                item['icon']!,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
        SizedBox(height: designSystem.baseSpacing * 0.25),
        Text(
          item['title']!,
          style: TextStyle(
            fontSize: designSystem.bodyMedium,
            color: Colors.black,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  ///  Events Section
  Widget _buildEventsSection(ResponsiveDesignSystem designSystem) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildEventsHeader(designSystem),
        SizedBox(height: designSystem.baseSpacing * 0.5),
        _buildEventsList(designSystem),
      ],
    );
  }

  Widget _buildEventsHeader(ResponsiveDesignSystem designSystem) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppColors.primaryBlue,
                size: designSystem.headingSmall,
              ),
              SizedBox(width: designSystem.baseSpacing * 0.5),
              Text(
                'Events',
                style: AppTextStyles.heading2.copyWith(
                  fontSize: designSystem.headingSmall,
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(40, 30),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'See all',
              style: AppTextStyles.link.copyWith(
                fontSize: designSystem.bodyMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventsList(ResponsiveDesignSystem designSystem) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: _events.length,
      itemBuilder: (context, index) {
        return Container(
          margin: EdgeInsets.symmetric(
            vertical: designSystem.baseSpacing * 0.25,
            horizontal: designSystem.contentPadding,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      bottomLeft: Radius.circular(12),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(designSystem.baseSpacing),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                _events[index].title,
                                style: AppTextStyles.eventTitle.copyWith(
                                  fontSize: designSystem.bodyLarge,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              _events[index].timeRemaining,
                              style: AppTextStyles.eventTimer.copyWith(
                                fontSize: designSystem.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: designSystem.baseSpacing * 0.25),
                        Text(
                          _events[index].venue,
                          style: AppTextStyles.eventSubtitle.copyWith(
                            fontSize: designSystem.bodyMedium,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}






























// import 'package:flutter/material.dart';
// // import 'dart:math' as math;
// import 'package:ems/core/app_colors.dart';
// import 'package:ems/core/app_text_styles.dart';
// import '../../data/models/event_model.dart';
// import 'package:ems/screens/AMS/login_in/login_screen.dart';
// import 'package:ems/screens/extratech-oval/login/login_screen.dart';
// // import 'package:ems/screens/extratech-oval/membership/membership_card_oval_screen.dart';

// class ResponsiveBreakpoints {
//   static const double mobile = 600.0;
//   static const double tablet = 840.0;
//   static const double desktop = 1200.0;
//   static const double largeDesktop = 1600.0;
// }


// class ResponsiveDesignSystem {
//   final Size screenSize;
//   final double width;
//   final double height;
//   final double devicePixelRatio;
  
//   // Device type detection
//   final bool isMobile;
//   final bool isTablet;
//   final bool isDesktop;
//   final bool isLargeDesktop;
//   final bool isLandscape;
//   final bool isPortrait;
  
//   ResponsiveDesignSystem(this.screenSize, {this.devicePixelRatio = 1.0})
//       : width = screenSize.width,
//         height = screenSize.height,
//         isMobile = screenSize.width < ResponsiveBreakpoints.mobile,
//         isTablet = screenSize.width >= ResponsiveBreakpoints.mobile && 
//                    screenSize.width < ResponsiveBreakpoints.desktop,
//         isDesktop = screenSize.width >= ResponsiveBreakpoints.desktop && 
//                     screenSize.width < ResponsiveBreakpoints.largeDesktop,
//         isLargeDesktop = screenSize.width >= ResponsiveBreakpoints.largeDesktop,
//         isLandscape = screenSize.width > screenSize.height,
//         isPortrait = screenSize.height > screenSize.width;

  
//   double getScaledFontSize(double baseMobileSize) {
//     if (isLargeDesktop) {
//       return baseMobileSize * 1.8; // 80% larger for large desktop
//     } else if (isDesktop) {
//       return baseMobileSize * 1.5; // 50% larger for desktop
//     } else if (isTablet) {
//       return baseMobileSize * 1.25; // 25% larger for tablet
//     } else {
//       return baseMobileSize; // Base size for mobile
//     }
//   }

//   ///  spacing system
//   double get baseSpacing {
//     if (isLargeDesktop) return 24.0;
//     if (isDesktop) return 20.0;
//     if (isTablet) return 16.0;
//     return 12.0;
//   }

//   double get contentPadding {
//     if (isLargeDesktop) return 48.0;
//     if (isDesktop) return 32.0;
//     if (isTablet) return 24.0;
//     return 16.0;
//   }

//   ///  carousel sizing - INCREASES with screen size
//   double get carouselHeight {
//     // Base height that INCREASES with screen size
//     if (isLargeDesktop) {
//       return 320.0; // Largest for large desktop
//     } else if (isDesktop) {
//       return 280.0; // Large for desktop
//     } else if (isTablet) {
//       return 240.0; // Medium for tablet
//     } else {
//       return 200.0; // Base for mobile
//     }
//   }

//   /// Card heights that scale properly
//   double get logoCardHeight {
//     if (isLargeDesktop) return 200.0;
//     if (isDesktop) return 160.0;
//     if (isTablet) return 140.0;
//     return 120.0;
//   }

//   /// Icon sizes that scale properly
//   double get menuIconSize {
//     if (isLargeDesktop) return 80.0;
//     if (isDesktop) return 70.0;
//     if (isTablet) return 60.0;
//     return 50.0;
//   }

//   /// Maximum content width for readability
//   double get maxContentWidth {
//     if (isLargeDesktop) return 1400.0;
//     if (isDesktop) return 1200.0;
//     return double.infinity;
//   }

//   /// Grid columns for different screen sizes
//   int get menuGridColumns {
//     if (isLargeDesktop) return 8;
//     if (isDesktop) return 6;
//     if (isTablet) return 4;
//     return 4;
//   }

//   ///  text size definitions
//   double get headingLarge => getScaledFontSize(28.0);
//   double get headingMedium => getScaledFontSize(24.0);
//   double get headingSmall => getScaledFontSize(20.0);
//   double get bodyLarge => getScaledFontSize(16.0);
//   double get bodyMedium => getScaledFontSize(14.0);
//   double get bodySmall => getScaledFontSize(12.0);
//   double get caption => getScaledFontSize(10.0);

//   /// Carousel-specific text sizes that INCREASE with screen size
//   CarouselTextSizes get carouselTextSizes {
//     return CarouselTextSizes(
//       title: getScaledFontSize(24.0),        // 24px -> 43px on large desktop
//       subtitle: getScaledFontSize(16.0),     // 16px -> 29px on large desktop  
//       description: getScaledFontSize(14.0),  // 14px -> 25px on large desktop
//       icon: getScaledFontSize(80.0),         // 80px -> 144px on large desktop
//     );
//   }
// }

// /// Data class for carousel text sizes
// class CarouselTextSizes {
//   final double title;
//   final double subtitle;
//   final double description;
//   final double icon;

//   const CarouselTextSizes({
//     required this.title,
//     required this.subtitle,
//     required this.description,
//     required this.icon,
//   });
// }

// ///  Home Screen Implementation
// class WelcomeScreen extends StatefulWidget {
//   const WelcomeScreen({Key? key}) : super(key: key);

//   @override
//   State<WelcomeScreen> createState() => _WelcomeScreenState();
// }

// class _WelcomeScreenState extends State<WelcomeScreen> {
//   late PageController _pageController;
//   int _currentCarouselPage = 0;
//   late List<EventModel> _events;
  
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
//     _events = EventModel.getDummyEvents();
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
//         backgroundColor: AppColors.lightBlueBackground,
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
//     return Center(
//       child: ConstrainedBox(
//         constraints: BoxConstraints(maxWidth: designSystem.maxContentWidth),
//         child: SingleChildScrollView(
//           physics: const ClampingScrollPhysics(),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _buildCarouselSection(designSystem),
//               _buildCarouselIndicators(designSystem),
//               SizedBox(height: designSystem.baseSpacing),
//               _buildLogoCardsSection(designSystem),
//               SizedBox(height: designSystem.baseSpacing),
//               _buildMenuSection(designSystem),
//               SizedBox(height: designSystem.baseSpacing),
//               _buildEventsSection(designSystem),
//               SizedBox(height: designSystem.baseSpacing),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   /// Professional Carousel Implementation
//   Widget _buildCarouselSection(ResponsiveDesignSystem designSystem) {
//     return Container(
//       height: designSystem.carouselHeight,
//       width: double.infinity,
//       margin: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
//       child: PageView.builder(
//         controller: _pageController,
//         onPageChanged: (index) {
//           if (mounted) {
//             setState(() {
//               _currentCarouselPage = index;
//             });
//           }
//         },
//         itemCount: 2,
//         itemBuilder: (context, index) {
//           return _buildCarouselItem(designSystem, isSecondPage: index == 1);
//         },
//       ),
//     );
//   }

//   /// Professional Carousel Item with guaranteed scaling
//   Widget _buildCarouselItem(ResponsiveDesignSystem designSystem, {bool isSecondPage = false}) {
//     final textSizes = designSystem.carouselTextSizes;
    
//     return Container(
//       padding: EdgeInsets.all(designSystem.contentPadding * 0.5),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.9),
//         borderRadius: BorderRadius.circular(16.0),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 12.0,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           // Text Content Section
//           Expanded(
//             flex: 7,
//             child: Padding(
//               padding: EdgeInsets.all(designSystem.baseSpacing),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
                  
//                   Text(
//                     isSecondPage ? 'Stay Connected' : 'Extratech AMS',
//                     style: TextStyle(
//                       fontSize: textSizes.title,
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.primaryBlue,
//                       letterSpacing: 0.5,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
                  
//                   SizedBox(height: designSystem.baseSpacing * 0.5),
                  
                  
//                   Text(
//                     isSecondPage ? 'With Extratech AMS' : 'Academic Management System',
//                     style: TextStyle(
//                       fontSize: textSizes.subtitle,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.primaryBlue.withOpacity(0.8),
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
                  
//                   SizedBox(height: designSystem.baseSpacing * 0.5),
                  
                  
//                   Flexible(
//                     child: Text(
//                       isSecondPage
//                           ? 'Access all academic resources on the go'
//                           : 'Simplifying enrollment, resources, attendance, quiz and communication',
//                       style: TextStyle(
//                         fontSize: textSizes.description,
//                         color: AppColors.darkGrey,
//                         height: 1.4,
//                         letterSpacing: 0.2,
//                       ),
//                       maxLines: designSystem.isDesktop ? 3 : 2,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
          
          
//           Expanded(
//             flex: 3,
//             child: Center(
//               child: Container(
//                 width: textSizes.icon,
//                 height: textSizes.icon,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: AppColors.primaryBlue.withOpacity(0.1),
//                 ),
//                 child: Padding(
//                   padding: EdgeInsets.all(designSystem.baseSpacing),
//                   child: Image.asset(
//                     'assets/AMS Icon.png',
//                     fit: BoxFit.contain,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCarouselIndicators(ResponsiveDesignSystem designSystem) {
//     return Padding(
//       padding: EdgeInsets.symmetric(vertical: designSystem.baseSpacing),
//       child: Center(
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: List.generate(2, (index) {
//             return Container(
//               width: designSystem.isDesktop ? 12.0 : 8.0,
//               height: designSystem.isDesktop ? 12.0 : 8.0,
//               margin: const EdgeInsets.symmetric(horizontal: 4.0),
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: _currentCarouselPage == index
//                     ? AppColors.primaryBlue
//                     : AppColors.lightGrey,
//               ),
//             );
//           }),
//         ),
//       ),
//     );
//   }

//   ///  Logo Cards Section
//   Widget _buildLogoCardsSection(ResponsiveDesignSystem designSystem) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
//       child: Row(
//         children: [
//           Expanded(child: _buildAMSCard(designSystem)),
//           SizedBox(width: designSystem.baseSpacing),
//           Expanded(child: _buildExtratechCard(designSystem)),
//         ],
//       ),
//     );
//   }

//   Widget _buildAMSCard(ResponsiveDesignSystem designSystem) {
//     return GestureDetector(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (context) => const AmsScreen()),
//         );
//       },
//       child: Container(
//         height: designSystem.logoCardHeight,
//         decoration: BoxDecoration(
//           color: AppColors.cardBackground,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.08),
//               blurRadius: 12,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Padding(
//           padding: EdgeInsets.all(designSystem.baseSpacing),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Expanded(
//                 flex: 5,
//                 child: Image.asset(
//                   'assets/AMS Icon.png',
//                   fit: BoxFit.contain,
//                 ),
//               ),
//               Expanded(
//                 flex: 2,
//                 child: FittedBox(
//                   fit: BoxFit.scaleDown,
//                   child: Text(
//                     'AMS',
//                     style: TextStyle(
//                       fontSize: designSystem.headingMedium,
//                       fontWeight: FontWeight.bold,
//                       color: AppColors.primaryBlue,
//                     ),
//                   ),
//                 ),
//               ),
//               Expanded(
//                 flex: 1,
//                 child: FittedBox(
//                   fit: BoxFit.scaleDown,
//                   child: Text(
//                     'Academic Management System',
//                     style: TextStyle(
//                       fontSize: designSystem.bodySmall,
//                       color: const Color(0xFF111213),
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildExtratechCard(ResponsiveDesignSystem designSystem) {
//     return GestureDetector(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (context) => const ExtratechOvalScreen()),
//           // MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//         );
//       },
//       child: Container(
//         height: designSystem.logoCardHeight,
//         decoration: BoxDecoration(
//           color: AppColors.cardBackground,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.08),
//               blurRadius: 12,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Padding(
//           padding: EdgeInsets.all(designSystem.baseSpacing),
//           child: Image.asset(
//             'assets/Oval Logo.png',
//             fit: BoxFit.contain,
//           ),
//         ),
//       ),
//     );
//   }

//   ///  Menu Section
//   Widget _buildMenuSection(ResponsiveDesignSystem designSystem) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
//       child: designSystem.isDesktop || designSystem.isTablet
//           ? _buildMenuGrid(designSystem)
//           : _buildMenuRow(designSystem),
//     );
//   }

//   Widget _buildMenuRow(ResponsiveDesignSystem designSystem) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//       children: _menuItems.map((item) => _buildMenuItem(item, designSystem)).toList(),
//     );
//   }

//   Widget _buildMenuGrid(ResponsiveDesignSystem designSystem) {
//     return GridView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: designSystem.menuGridColumns,
//         childAspectRatio: 1.0,
//         crossAxisSpacing: designSystem.baseSpacing,
//         mainAxisSpacing: designSystem.baseSpacing,
//       ),
//       itemCount: _menuItems.length,
//       itemBuilder: (context, index) {
//         return _buildMenuItem(_menuItems[index], designSystem);
//       },
//     );
//   }

//   Widget _buildMenuItem(Map<String, String> item, ResponsiveDesignSystem designSystem) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         GestureDetector(
//           onTap: _showComingSoonMessage,
//           child: Container(
//             width: designSystem.menuIconSize,
//             height: designSystem.menuIconSize,
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(16),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.08),
//                   blurRadius: 8,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Padding(
//               padding: EdgeInsets.all(designSystem.baseSpacing * 0.5),
//               child: Image.asset(
//                 item['icon']!,
//                 fit: BoxFit.contain,
//               ),
//             ),
//           ),
//         ),
//         SizedBox(height: designSystem.baseSpacing * 0.25),
//         Text(
//           item['title']!,
//           style: TextStyle(
//             fontSize: designSystem.bodyMedium,
//             color: Colors.black,
//             fontWeight: FontWeight.w500,
//           ),
//           textAlign: TextAlign.center,
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//         ),
//       ],
//     );
//   }

//   ///  Events Section
//   Widget _buildEventsSection(ResponsiveDesignSystem designSystem) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         _buildEventsHeader(designSystem),
//         SizedBox(height: designSystem.baseSpacing * 0.5),
//         _buildEventsList(designSystem),
//       ],
//     );
//   }

//   Widget _buildEventsHeader(ResponsiveDesignSystem designSystem) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 Icons.info_outline,
//                 color: AppColors.primaryBlue,
//                 size: designSystem.headingSmall,
//               ),
//               SizedBox(width: designSystem.baseSpacing * 0.5),
//               Text(
//                 'Events',
//                 style: AppTextStyles.heading2.copyWith(
//                   fontSize: designSystem.headingSmall,
//                 ),
//               ),
//             ],
//           ),
//           TextButton(
//             onPressed: () {},
//             style: TextButton.styleFrom(
//               padding: EdgeInsets.zero,
//               minimumSize: const Size(40, 30),
//               tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//             ),
//             child: Text(
//               'See all',
//               style: AppTextStyles.link.copyWith(
//                 fontSize: designSystem.bodyMedium,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildEventsList(ResponsiveDesignSystem designSystem) {
//     return ListView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       padding: EdgeInsets.zero,
//       itemCount: _events.length,
//       itemBuilder: (context, index) {
//         return Container(
//           margin: EdgeInsets.symmetric(
//             vertical: designSystem.baseSpacing * 0.25,
//             horizontal: designSystem.contentPadding,
//           ),
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.06),
//                 blurRadius: 8,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: IntrinsicHeight(
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 Container(
//                   width: 4,
//                   decoration: BoxDecoration(
//                     color: AppColors.primaryBlue,
//                     borderRadius: const BorderRadius.only(
//                       topLeft: Radius.circular(12),
//                       bottomLeft: Radius.circular(12),
//                     ),
//                   ),
//                 ),
//                 Expanded(
//                   child: Padding(
//                     padding: EdgeInsets.all(designSystem.baseSpacing),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Expanded(
//                               child: Text(
//                                 _events[index].title,
//                                 style: AppTextStyles.eventTitle.copyWith(
//                                   fontSize: designSystem.bodyLarge,
//                                 ),
//                                 maxLines: 1,
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ),
//                             Text(
//                               _events[index].timeRemaining,
//                               style: AppTextStyles.eventTimer.copyWith(
//                                 fontSize: designSystem.bodyMedium,
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: designSystem.baseSpacing * 0.25),
//                         Text(
//                           _events[index].venue,
//                           style: AppTextStyles.eventSubtitle.copyWith(
//                             fontSize: designSystem.bodyMedium,
//                           ),
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }












