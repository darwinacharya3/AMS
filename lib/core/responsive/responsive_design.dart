import 'package:flutter/material.dart';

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

  /// spacing system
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