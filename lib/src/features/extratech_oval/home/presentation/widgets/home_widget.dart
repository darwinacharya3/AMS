import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ems/src/core/constants/app_colors.dart';
import 'package:ems/core/responsive/responsive_design.dart';
import 'package:ems/services/Extratech_oval/user_details_services.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// A card widget that displays a welcome message to the user.
class WelcomeCard extends StatelessWidget {
  final UserModel? user;
  final ResponsiveDesignSystem designSystem;
  final bool isLoading;

  const WelcomeCard({
    Key? key,
    required this.user,
    required this.designSystem,
    required this.isLoading,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(
        horizontal: designSystem.contentPadding,
        vertical: designSystem.baseSpacing * 0.5,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryBlue,
            AppColors.primaryBlue.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(designSystem.contentPadding * 0.75),
        child: isLoading
            ? _buildLoadingState(designSystem)
            : _buildContent(designSystem),
      ),
    );
  }

  /// Builds a shimmer loading state for the welcome card.
  Widget _buildLoadingState(ResponsiveDesignSystem designSystem) {
    return Shimmer.fromColors(
      baseColor: Colors.white.withOpacity(0.4),
      highlightColor: Colors.white.withOpacity(0.8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 120,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          SizedBox(height: designSystem.baseSpacing * 0.5),
          Row(
            children: [
              Expanded(
                child: Container(
                  width: 200,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              // Shimmer for profile image
              Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Builds the content of the welcome card with user information.
  Widget _buildContent(ResponsiveDesignSystem designSystem) {
    // Get proper display name
    final displayName = _getFormattedName();
    
    // Current date
    final DateTime currentDate = DateTime.now();
    final formattedDate = DateFormat('E, dd MMM yyyy').format(currentDate);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back,',
          style: GoogleFonts.poppins(
            fontSize: designSystem.bodyLarge,
            fontWeight: FontWeight.w500,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
        SizedBox(height: designSystem.baseSpacing * 0.25),
        Row(
          children: [
            Expanded(
              child: Text(
                displayName,
                style: GoogleFonts.poppins(
                  fontSize: designSystem.headingMedium,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            // Profile image
            _buildProfileImage(designSystem),
          ],
        ),
        SizedBox(height: designSystem.baseSpacing * 0.5),
        Text(
          formattedDate,
          style: GoogleFonts.poppins(
            fontSize: designSystem.bodyMedium,
            fontWeight: FontWeight.w400,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
  
  /// Gets properly formatted name from user data
  String _getFormattedName() {
    // If no user data, return empty string
    if (user == null || user!.name.isEmpty) {
      return 'User';
    }
    
    // // Debug output
    // debugPrint('Original user name: ${user!.name}');
    
    // Check if name contains email pattern (like acharyadarwin4)
    if (user!.name.contains('@') || !user!.name.contains(' ')) {
      // Try to extract just the name part if it's an email
      if (user!.name.contains('@')) {
        final namePart = user!.name.split('@')[0];
        // Attempt to format email username for better display
        return _formatEmailUsername(namePart);
      }
      
      // Just format the single name if it's not an email but has no spaces
      return _formatEmailUsername(user!.name);
    }
    
    // If name contains spaces (like "Darwin Acharya"), format each part
    final parts = user!.name.split(' ');
    final formattedParts = parts.map((part) {
      if (part.isEmpty) return '';
      return part[0].toUpperCase() + 
          (part.length > 1 ? part.substring(1).toLowerCase() : '');
    }).toList();
    
    final result = formattedParts.join(' ');
    // debugPrint('Formatted name: $result');
    return result;
  }
  
  /// Formats email username into more readable form
  String _formatEmailUsername(String username) {
    // Check for common separators in usernames
    if (username.contains('.')) {
      final parts = username.split('.');
      return parts.map((part) => 
          part.isNotEmpty ? part[0].toUpperCase() + part.substring(1).toLowerCase() : ''
      ).join(' ');
    } else if (username.contains('_')) {
      final parts = username.split('_');
      return parts.map((part) => 
          part.isNotEmpty ? part[0].toUpperCase() + part.substring(1).toLowerCase() : ''
      ).join(' ');
    }
    
    // If no separators, just capitalize first letter
    return username.isNotEmpty ? 
        username[0].toUpperCase() + username.substring(1).toLowerCase() : 'User';
  }
  
  /// Builds the profile image widget with proper caching and fallback
  Widget _buildProfileImage(ResponsiveDesignSystem designSystem) {
    final profileSize = designSystem.isDesktop ? 60.0 : 50.0;
    
    // // Debug info to help diagnose image loading issues
    // debugPrint('Profile Image URL: ${user?.profileImage ?? "null"}');
    
    // If user has a valid profile image URL
    if (user?.profileImage != null && user!.profileImage!.isNotEmpty) {
      // Normalize URL if needed (some APIs return relative paths)
      String imageUrl = user!.profileImage!;
      if (!imageUrl.startsWith('http')) {
        imageUrl = 'https://extratech.extratechweb.com/$imageUrl';
        debugPrint('Normalized image URL: $imageUrl');
      }
      
      return Container(
        width: profileSize,
        height: profileSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 2.0,
          ),
          // Fallback color in case image fails
          color: Colors.white.withOpacity(0.2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(profileSize / 2),
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.white.withOpacity(0.2),
              child: const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            errorWidget: (context, url, error) {
              // debugPrint('Profile image error: $error for URL: $url');
              return const Center(
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 30,
                ),
              );
            },
          ),
        ),
      );
    }
    
    // Fallback to placeholder
    return Container(
      width: profileSize,
      height: profileSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.2),
        border: Border.all(
          color: Colors.white,
          width: 2.0,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.person,
          color: Colors.white,
          size: 30,
        ),
      ),
    );
  }
}

/// A carousel section widget for the home screen.
class CarouselSection extends StatelessWidget {
  final PageController pageController;
  final int currentPage;
  final ResponsiveDesignSystem designSystem;
  final Function(int) onPageChanged;

  const CarouselSection({
    Key? key,
    required this.pageController,
    required this.currentPage,
    required this.designSystem,
    required this.onPageChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: designSystem.carouselHeight,
          width: double.infinity,
          margin: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
          child: PageView.builder(
            controller: pageController,
            onPageChanged: onPageChanged,
            itemCount: 2,
            itemBuilder: (context, index) {
              return _buildCarouselItem(designSystem, isSecondPage: index == 1);
            },
          ),
        ),
        SizedBox(height: designSystem.baseSpacing * 0.5),
        Row(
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
      ],
    );
  }

  /// Builds a carousel item with different content based on page number.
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
}

/// A menu section widget that displays service icons.
class MenuSection extends StatelessWidget {
  final List<Map<String, String>> menuItems;
  final ResponsiveDesignSystem designSystem;
  final Function(String) onMenuItemTap; // Updated to accept item ID

  const MenuSection({
    Key? key,
    required this.menuItems,
    required this.designSystem,
    required this.onMenuItemTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
      child: designSystem.isDesktop || designSystem.isTablet
          ? _buildMenuGrid()
          : _buildMenuRow(),
    );
  }

  /// Builds a row layout for menu items on smaller screens.
  Widget _buildMenuRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: menuItems.map((item) => _buildMenuItem(item)).toList(),
    );
  }

  /// Builds a grid layout for menu items on larger screens.
  Widget _buildMenuGrid() {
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
        return _buildMenuItem(menuItems[index]);
      },
    );
  }

  /// Builds an individual menu item with icon and label.
  Widget _buildMenuItem(Map<String, String> item) {
    // Get the item ID or use the title as fallback
    final itemId = item['id'] ?? item['title']?.toLowerCase() ?? '';
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => onMenuItemTap(itemId),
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
}



































// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:ems/core/app_colors.dart';
// // import 'package:ems/core/app_text_styles.dart';
// import 'package:ems/core/responsive/responsive_design.dart';
// // import 'package:ems/data/models/event_model.dart';
// import 'package:ems/services/Extratech_oval/user_details_services.dart';
// import 'package:shimmer/shimmer.dart';
// import 'package:intl/intl.dart';

// /// A card widget that displays a welcome message to the user.
// class WelcomeCard extends StatelessWidget {
//   final UserModel? user;
//   final ResponsiveDesignSystem designSystem;
//   final bool isLoading;

//   const WelcomeCard({
//     Key? key,
//     required this.user,
//     required this.designSystem,
//     required this.isLoading,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       margin: EdgeInsets.symmetric(
//         horizontal: designSystem.contentPadding,
//         vertical: designSystem.baseSpacing * 0.5,
//       ),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             AppColors.primaryBlue,
//             AppColors.primaryBlue.withOpacity(0.8),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.primaryBlue.withOpacity(0.2),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: EdgeInsets.all(designSystem.contentPadding * 0.75),
//         child: isLoading
//             ? _buildLoadingState(designSystem)
//             : _buildContent(designSystem),
//       ),
//     );
//   }

//   /// Builds a shimmer loading state for the welcome card.
//   Widget _buildLoadingState(ResponsiveDesignSystem designSystem) {
//     return Shimmer.fromColors(
//       baseColor: Colors.white.withOpacity(0.4),
//       highlightColor: Colors.white.withOpacity(0.8),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 120,
//             height: 24,
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(4),
//             ),
//           ),
//           SizedBox(height: designSystem.baseSpacing * 0.5),
//           Container(
//             width: 200,
//             height: 32,
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(4),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   /// Builds the content of the welcome card with user information.
//   Widget _buildContent(ResponsiveDesignSystem designSystem) {
//     // Format name (capitalize first letters of first and last name)
//     String formatName() {
//       String firstName = user?.name.split(' ').first ?? '';
//       if (firstName.isNotEmpty) {
//         firstName = firstName[0].toUpperCase() + firstName.substring(1).toLowerCase();
//       }
      
//       final nameParts = user?.name.split(' ');
//       if (nameParts != null && nameParts.length > 1) {
//         String lastName = nameParts.last;
//         if (lastName.isNotEmpty) {
//           lastName = lastName[0].toUpperCase() + lastName.substring(1).toLowerCase();
//         }
//         return '$firstName $lastName';
//       }
      
//       return firstName;
//     }
    
//     // Get formatted display name or empty string
//     final displayName = user != null ? formatName() : '';
    
//     // For testing/demo purposes, use fixed date: 2025-06-19 02:41:27
//     final DateTime currentDate = DateTime.now();
//     final formattedDate = DateFormat('E, dd MMM yyyy').format(currentDate);
    
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Welcome back,',
//           style: GoogleFonts.poppins(
//             fontSize: designSystem.bodyLarge,
//             fontWeight: FontWeight.w500,
//             color: Colors.white.withOpacity(0.9),
//           ),
//         ),
//         SizedBox(height: designSystem.baseSpacing * 0.25),
//         Row(
//           children: [
//             Expanded(
//               child: Text(
//                 displayName,
//                 style: GoogleFonts.poppins(
//                   fontSize: designSystem.headingMedium,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                   letterSpacing: 0.2,
//                 ),
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: designSystem.baseSpacing * 0.5),
//         Text(
//           formattedDate,
//           style: GoogleFonts.poppins(
//             fontSize: designSystem.bodyMedium,
//             fontWeight: FontWeight.w400,
//             color: Colors.white.withOpacity(0.7),
//           ),
//         ),
//       ],
//     );
//   }
// }

// /// A carousel section widget for the home screen.
// class CarouselSection extends StatelessWidget {
//   final PageController pageController;
//   final int currentPage;
//   final ResponsiveDesignSystem designSystem;
//   final Function(int) onPageChanged;

//   const CarouselSection({
//     Key? key,
//     required this.pageController,
//     required this.currentPage,
//     required this.designSystem,
//     required this.onPageChanged,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Container(
//           height: designSystem.carouselHeight,
//           width: double.infinity,
//           margin: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
//           child: PageView.builder(
//             controller: pageController,
//             onPageChanged: onPageChanged,
//             itemCount: 2,
//             itemBuilder: (context, index) {
//               return _buildCarouselItem(designSystem, isSecondPage: index == 1);
//             },
//           ),
//         ),
//         SizedBox(height: designSystem.baseSpacing * 0.5),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: List.generate(2, (index) {
//             return Container(
//               width: designSystem.isDesktop ? 12.0 : 8.0,
//               height: designSystem.isDesktop ? 12.0 : 8.0,
//               margin: const EdgeInsets.symmetric(horizontal: 4.0),
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: currentPage == index
//                     ? AppColors.primaryBlue
//                     : AppColors.lightGrey,
//               ),
//             );
//           }),
//         ),
//       ],
//     );
//   }

//   /// Builds a carousel item with different content based on page number.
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
// }

// /// A menu section widget that displays service icons.
// class MenuSection extends StatelessWidget {
//   final List<Map<String, String>> menuItems;
//   final ResponsiveDesignSystem designSystem;
//   final VoidCallback onMenuItemTap;

//   const MenuSection({
//     Key? key,
//     required this.menuItems,
//     required this.designSystem,
//     required this.onMenuItemTap,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
//       child: designSystem.isDesktop || designSystem.isTablet
//           ? _buildMenuGrid()
//           : _buildMenuRow(),
//     );
//   }

//   /// Builds a row layout for menu items on smaller screens.
//   Widget _buildMenuRow() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//       children: menuItems.map((item) => _buildMenuItem(item)).toList(),
//     );
//   }

//   /// Builds a grid layout for menu items on larger screens.
//   Widget _buildMenuGrid() {
//     return GridView.builder(
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: designSystem.menuGridColumns,
//         childAspectRatio: 1.0,
//         crossAxisSpacing: designSystem.baseSpacing,
//         mainAxisSpacing: designSystem.baseSpacing,
//       ),
//       itemCount: menuItems.length,
//       itemBuilder: (context, index) {
//         return _buildMenuItem(menuItems[index]);
//       },
//     );
//   }

//   /// Builds an individual menu item with icon and label.
//   Widget _buildMenuItem(Map<String, String> item) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         GestureDetector(
//           onTap: onMenuItemTap,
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
// }

// // /// A section widget that displays a list of events.
// // class EventsSection extends StatelessWidget {
// //   final List<EventModel> events;
// //   final ResponsiveDesignSystem designSystem;
// //   final VoidCallback onSeeAllTap;

// //   const EventsSection({
// //     Key? key,
// //     required this.events,
// //     required this.designSystem,
// //     required this.onSeeAllTap,
// //   }) : super(key: key);

// //   @override
// //   Widget build(BuildContext context) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         _buildEventsHeader(),
// //         SizedBox(height: designSystem.baseSpacing * 0.5),
// //         _buildEventsList(),
// //       ],
// //     );
// //   }

// //   /// Builds the header for the events section with title and action button.
// //   Widget _buildEventsHeader() {
// //     return Padding(
// //       padding: EdgeInsets.symmetric(horizontal: designSystem.contentPadding),
// //       child: Row(
// //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //         children: [
// //           Row(
// //             children: [
// //               Icon(
// //                 Icons.info_outline,
// //                 color: AppColors.primaryBlue,
// //                 size: designSystem.headingSmall,
// //               ),
// //               SizedBox(width: designSystem.baseSpacing * 0.5),
// //               Text(
// //                 'Events',
// //                 style: AppTextStyles.heading2.copyWith(
// //                   fontSize: designSystem.headingSmall,
// //                 ),
// //               ),
// //             ],
// //           ),
// //           TextButton(
// //             onPressed: onSeeAllTap,
// //             style: TextButton.styleFrom(
// //               padding: EdgeInsets.zero,
// //               minimumSize: const Size(40, 30),
// //               tapTargetSize: MaterialTapTargetSize.shrinkWrap,
// //             ),
// //             child: Text(
// //               'See all',
// //               style: AppTextStyles.link.copyWith(
// //                 fontSize: designSystem.bodyMedium,
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   /// Builds a list of event cards.
// //   Widget _buildEventsList() {
// //     return ListView.builder(
// //       shrinkWrap: true,
// //       physics: const NeverScrollableScrollPhysics(),
// //       padding: EdgeInsets.zero,
// //       itemCount: events.length,
// //       itemBuilder: (context, index) {
// //         return Container(
// //           margin: EdgeInsets.symmetric(
// //             vertical: designSystem.baseSpacing * 0.25,
// //             horizontal: designSystem.contentPadding,
// //           ),
// //           decoration: BoxDecoration(
// //             color: Colors.white,
// //             borderRadius: BorderRadius.circular(12),
// //             boxShadow: [
// //               BoxShadow(
// //                 color: Colors.black.withOpacity(0.06),
// //                 blurRadius: 8,
// //                 offset: const Offset(0, 2),
// //               ),
// //             ],
// //           ),
// //           child: IntrinsicHeight(
// //             child: Row(
// //               crossAxisAlignment: CrossAxisAlignment.stretch,
// //               children: [
// //                 Container(
// //                   width: 4,
// //                   decoration: BoxDecoration(
// //                     color: AppColors.primaryBlue,
// //                     borderRadius: const BorderRadius.only(
// //                       topLeft: Radius.circular(12),
// //                       bottomLeft: Radius.circular(12),
// //                     ),
// //                   ),
// //                 ),
// //                 Expanded(
// //                   child: Padding(
// //                     padding: EdgeInsets.all(designSystem.baseSpacing),
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         Row(
// //                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                           children: [
// //                             Expanded(
// //                               child: Text(
// //                                 events[index].title,
// //                                 style: AppTextStyles.eventTitle.copyWith(
// //                                   fontSize: designSystem.bodyLarge,
// //                                 ),
// //                                 maxLines: 1,
// //                                 overflow: TextOverflow.ellipsis,
// //                               ),
// //                             ),
// //                             Text(
// //                               events[index].timeRemaining,
// //                               style: AppTextStyles.eventTimer.copyWith(
// //                                 fontSize: designSystem.bodyMedium,
// //                               ),
// //                             ),
// //                           ],
// //                         ),
// //                         SizedBox(height: designSystem.baseSpacing * 0.25),
// //                         Text(
// //                           events[index].venue,
// //                           style: AppTextStyles.eventSubtitle.copyWith(
// //                             fontSize: designSystem.bodyMedium,
// //                           ),
// //                           maxLines: 1,
// //                           overflow: TextOverflow.ellipsis,
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         );
// //       },
// //     );
// //   }
// // }
