// File: lib/src/features/onboarding/presentation/screens/welcome/welcome_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ems/src/core/constants/app_colors.dart';
import 'package:ems/core/app_text_styles.dart';
import 'package:ems/src/features/ams/login/presentation/screens/login_screen.dart';
import 'package:ems/src/features/extratech_oval/login/presentation/screens/login_screen.dart';
import 'package:ems/src/features/onboarding/presentation/bloc/welcome_bloc.dart';
import 'package:ems/src/features/onboarding/presentation/bloc/welcome_event.dart';
import 'package:ems/src/features/onboarding/presentation/bloc/welcome_state.dart';
// import '../widgets/carousel_section.dart';
// import '../widgets/events_section.dart';
// import '../widgets/menu_section.dart';
// import '../widgets/logo_cards_section.dart';

// Your responsive classes remain the same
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

  // All your existing methods remain the same
  double getScaledFontSize(double baseMobileSize) {
    if (isLargeDesktop) {
      return baseMobileSize * 1.8;
    } else if (isDesktop) {
      return baseMobileSize * 1.5;
    } else if (isTablet) {
      return baseMobileSize * 1.25;
    } else {
      return baseMobileSize;
    }
  }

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

  double get carouselHeight {
    if (isLargeDesktop) {
      return 320.0;
    } else if (isDesktop) {
      return 280.0;
    } else if (isTablet) {
      return 240.0;
    } else {
      return 200.0;
    }
  }

  double get logoCardHeight {
    if (isLargeDesktop) return 200.0;
    if (isDesktop) return 160.0;
    if (isTablet) return 140.0;
    return 120.0;
  }

  double get menuIconSize {
    if (isLargeDesktop) return 80.0;
    if (isDesktop) return 70.0;
    if (isTablet) return 60.0;
    return 50.0;
  }

  double get maxContentWidth {
    if (isLargeDesktop) return 1400.0;
    if (isDesktop) return 1200.0;
    return double.infinity;
  }

  int get menuGridColumns {
    if (isLargeDesktop) return 8;
    if (isDesktop) return 6;
    if (isTablet) return 4;
    return 4;
  }

  double get headingLarge => getScaledFontSize(28.0);
  double get headingMedium => getScaledFontSize(24.0);
  double get headingSmall => getScaledFontSize(20.0);
  double get bodyLarge => getScaledFontSize(16.0);
  double get bodyMedium => getScaledFontSize(14.0);
  double get bodySmall => getScaledFontSize(12.0);
  double get caption => getScaledFontSize(10.0);

  CarouselTextSizes get carouselTextSizes {
    return CarouselTextSizes(
      title: getScaledFontSize(24.0),
      subtitle: getScaledFontSize(16.0),
      description: getScaledFontSize(14.0),
      icon: getScaledFontSize(80.0),
    );
  }
}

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

/// Welcome Screen - Now just a StatefulWidget since BlocProvider is provided upstream
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({Key? key}) : super(key: key);

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    
    // Trigger loading of welcome data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WelcomeBloc>().add(const LoadWelcomeData());
    });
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

  void _navigateToAMS() {
    // Stop auto-slide when navigating
    context.read<WelcomeBloc>().add(const StopCarouselAutoSlide());
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AmsScreen()),
    ).then((_) {
      // Resume auto-slide when coming back
      if (mounted) {
        context.read<WelcomeBloc>().add(const StartCarouselAutoSlide());
      }
    });
  }

  void _navigateToExtratechOval() {
    context.read<WelcomeBloc>().add(const StopCarouselAutoSlide());
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ExtratechOvalScreen()),
    ).then((_) {
      if (mounted) {
        context.read<WelcomeBloc>().add(const StartCarouselAutoSlide());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: AppColors.lightBlueBackground,
        body: BlocConsumer<WelcomeBloc, WelcomeState>(
          listener: (context, state) {
            // Handle carousel page changes
            if (state is WelcomeLoaded) {
              _pageController.animateToPage(
                state.currentCarouselPage,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
              );
            }
            
            // Handle errors
            if (state is WelcomeError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                  action: SnackBarAction(
                    label: 'Retry',
                    textColor: Colors.white,
                    onPressed: () {
                      context.read<WelcomeBloc>().add(const RefreshEvents());
                    },
                  ),
                ),
              );
            }
          },
          builder: (context, state) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final designSystem = ResponsiveDesignSystem(
                  Size(constraints.maxWidth, constraints.maxHeight),
                  devicePixelRatio: MediaQuery.of(context).devicePixelRatio,
                );
                
                return _buildMainLayout(context, state, designSystem);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildMainLayout(BuildContext context, WelcomeState state, ResponsiveDesignSystem designSystem) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: designSystem.maxContentWidth),
        child: RefreshIndicator(
          onRefresh: () async {
            context.read<WelcomeBloc>().add(const RefreshEvents());
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Carousel Section with BLoC
                _buildCarouselSection(context, state, designSystem),
                _buildCarouselIndicators(state, designSystem),
                SizedBox(height: designSystem.baseSpacing),
                
                // Logo Cards Section
                _buildLogoCardsSection(designSystem),
                SizedBox(height: designSystem.baseSpacing),
                
                // Menu Section
                _buildMenuSection(designSystem),
                SizedBox(height: designSystem.baseSpacing),
                
                // Events Section with BLoC
                _buildEventsSection(context, state, designSystem),
                SizedBox(height: designSystem.baseSpacing),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCarouselSection(BuildContext context, WelcomeState state, ResponsiveDesignSystem designSystem) {
    return Container(
      height: designSystem.carouselHeight,
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
      child: PageView.builder(
        controller: _pageController,
        onPageChanged: (index) {
          // User manually changed page, temporarily stop auto-slide
          context.read<WelcomeBloc>().add(CarouselPageChanged(pageIndex: index));
          context.read<WelcomeBloc>().add(const StopCarouselAutoSlide());
          
          // Resume auto-slide after 3 seconds
          Future.delayed(const Duration(seconds: 3), () {
            if (mounted) {
              context.read<WelcomeBloc>().add(const StartCarouselAutoSlide());
            }
          });
        },
        itemCount: 2,
        itemBuilder: (context, index) {
          return _buildCarouselItem(designSystem, isSecondPage: index == 1);
        },
      ),
    );
  }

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

  Widget _buildCarouselIndicators(WelcomeState state, ResponsiveDesignSystem designSystem) {
    int currentPage = 0;
    if (state is WelcomeLoaded) {
      currentPage = state.currentCarouselPage;
    } else if (state is WelcomeError) {
      currentPage = state.currentCarouselPage;
    }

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
                color: currentPage == index
                    ? AppColors.primaryBlue
                    : AppColors.lightGrey,
              ),
            );
          }),
        ),
      ),
    );
  }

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
      onTap: _navigateToAMS,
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
      onTap: _navigateToExtratechOval,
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

  Widget _buildMenuSection(ResponsiveDesignSystem designSystem) {
    const List<Map<String, String>> menuItems = [
      {'icon': 'assets/icon/Settiing Icon.png', 'title': 'Services'},
      {'icon': 'assets/icon/event-icon.png', 'title': 'Events'},
      {'icon': 'assets/icon/member-icon.png', 'title': 'Membership'},
      {'icon': 'assets/icon/News Icon.png', 'title': 'Updates'},
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
      child: designSystem.isDesktop || designSystem.isTablet
          ? _buildMenuGrid(menuItems, designSystem)
          : _buildMenuRow(menuItems, designSystem),
    );
  }

  Widget _buildMenuRow(List<Map<String, String>> menuItems, ResponsiveDesignSystem designSystem) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: menuItems.map((item) => _buildMenuItem(item, designSystem)).toList(),
    );
  }

  Widget _buildMenuGrid(List<Map<String, String>> menuItems, ResponsiveDesignSystem designSystem) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: designSystem.menuGridColumns,
        childAspectRatio: 1.0,
        crossAxisSpacing: designSystem.baseSpacing,
        mainAxisSpacing: designSystem.baseSpacing,
      ),
      itemCount: menuItems.length,
      itemBuilder: (context, index) {
        return _buildMenuItem(menuItems[index], designSystem);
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

  Widget _buildEventsSection(BuildContext context, WelcomeState state, ResponsiveDesignSystem designSystem) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildEventsHeader(designSystem),
        SizedBox(height: designSystem.baseSpacing * 0.5),
        _buildEventsList(context, state, designSystem),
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
              Image.asset(
                  'assets/icon/Vector.png',
                  width: designSystem.headingSmall,
                  height: designSystem.headingSmall,
                  color: AppColors.primaryBlue, // This will tint the image if it's a single color icon
                ),
              SizedBox(width: designSystem.baseSpacing * 0.2),
              Text(
                'Events',
                style: AppTextStyles.heading2.copyWith(
                  fontSize: designSystem.headingSmall,
                ),
              ),
            ],
          ),
          TextButton(
            onPressed: _showComingSoonMessage,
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

  Widget _buildEventsList(BuildContext context, WelcomeState state, ResponsiveDesignSystem designSystem) {
    // Handle different states
    if (state is WelcomeLoading) {
      return _buildLoadingEventsList(designSystem);
    }
    
    if (state is WelcomeError && state.cachedEvents.isEmpty) {
      return _buildErrorEventsView(context, state.message, designSystem);
    }
    
    // Get events from state
    List<dynamic> events = [];
    if (state is WelcomeLoaded) {
      events = state.events;
    } else if (state is WelcomeError) {
      events = state.cachedEvents;
    }
    
    if (events.isEmpty) {
      return _buildEmptyEventsView(designSystem);
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        return _buildEventItem(event, designSystem);
      },
    );
  }

  Widget _buildLoadingEventsList(ResponsiveDesignSystem designSystem) {
    return Column(
      children: List.generate(3, (index) => _buildLoadingEventItem(designSystem)),
    );
  }

  Widget _buildLoadingEventItem(ResponsiveDesignSystem designSystem) {
    return Container(
      margin: EdgeInsets.symmetric(
        vertical: designSystem.baseSpacing * 0.25,
        horizontal: designSystem.contentPadding,
      ),
      height: 80,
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
      child: Row(
        children: [
          Container(
            width: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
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
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 16,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  SizedBox(height: designSystem.baseSpacing * 0.5),
                  Container(
                    height: 12,
                    width: 150,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorEventsView(BuildContext context, String message, ResponsiveDesignSystem designSystem) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
      padding: EdgeInsets.all(designSystem.baseSpacing * 2),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red[600],
            size: designSystem.headingLarge,
          ),
          SizedBox(height: designSystem.baseSpacing),
          Text(
            'Failed to load cricket matches',
            style: TextStyle(
              fontSize: designSystem.bodyLarge,
              fontWeight: FontWeight.w600,
              color: Colors.red[700],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: designSystem.baseSpacing * 0.5),
          Text(
            message,
            style: TextStyle(
              fontSize: designSystem.bodyMedium,
              color: Colors.red[600],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: designSystem.baseSpacing),
          ElevatedButton(
            onPressed: () {
              context.read<WelcomeBloc>().add(const RefreshEvents());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyEventsView(ResponsiveDesignSystem designSystem) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
      padding: EdgeInsets.all(designSystem.baseSpacing * 2),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Icon(
            Icons.sports_cricket,
            color: Colors.grey[400],
            size: designSystem.headingLarge,
          ),
          SizedBox(height: designSystem.baseSpacing),
          Text(
            'No cricket matches scheduled',
            style: TextStyle(
              fontSize: designSystem.bodyLarge,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: designSystem.baseSpacing * 0.5),
          Text(
            'Check back later for upcoming matches',
            style: TextStyle(
              fontSize: designSystem.bodyMedium,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEventItem(dynamic event, ResponsiveDesignSystem designSystem) {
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
                            event.title ?? 'Cricket Match',
                            style: AppTextStyles.eventTitle.copyWith(
                              fontSize: designSystem.bodyLarge,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: designSystem.baseSpacing * 0.5,
                            vertical: designSystem.baseSpacing * 0.25,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            event.timeRemaining ?? 'Live',
                            style: AppTextStyles.eventTimer.copyWith(
                              fontSize: designSystem.bodySmall,
                              color: AppColors.primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: designSystem.baseSpacing * 0.25),
                    Text(
                      event.venue ?? 'Cricket Ground',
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
  }
}



























// import 'package:flutter/material.dart';
// // import 'dart:math' as math;
// import 'package:ems/core/app_colors.dart';
// import 'package:ems/core/app_text_styles.dart';
// import '../../../../../../data/models/event_model.dart';
// import 'package:ems/src/features/ams/presentation/screens/login_in/login_screen.dart';
// import 'package:ems/src/features/extratech_oval/presentation/screens/login/login_screen.dart';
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

//   /// Professional typography scaling system
//   /// Returns larger sizes for larger screens (industry standard)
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

//   /// Professional spacing system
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
//     {'icon': 'assets/icon/Settiing Icon.png', 'title': 'Services'},
//     {'icon': 'assets/icon/event-icon.png', 'title': 'Events'},
//     {'icon': 'assets/icon/member-icon.png', 'title': 'Membership'},
//     {'icon': 'assets/icon/News Icon.png', 'title': 'Updates'},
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
//                     'assets/icon/AMS Icon.png',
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
//                   'assets/icon/AMS Icon.png',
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
//             'assets/logo/Oval Logo.png',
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












