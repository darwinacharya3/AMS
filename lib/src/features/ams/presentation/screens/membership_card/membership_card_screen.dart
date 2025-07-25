import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ems/src/features/ams/presentation/screens/home/dashboard_screen.dart';
import 'package:ems/src/features/ams/presentation/widgets/custom_widgets/dashboard_drawer.dart';
import 'package:ems/src/features/ams/presentation/widgets/custom_widgets/custom_app_bar.dart';
import 'package:ems/src/features/ams/presentation/widgets/custom_widgets/custom_navigation.dart';
import 'package:ems/src/features/ams/application/membership_card_providers.dart';

// Import the widgets
import 'package:ems/src/features/ams/presentation/widgets/membership_widgets/membership_card_widget.dart';
import 'package:ems/src/features/ams/presentation/widgets/membership_widgets/membership_form_widget.dart';

class MembershipCardScreen extends ConsumerWidget {
  const MembershipCardScreen({super.key});

  Future<bool> _onWillPop() async {
    if (Get.previousRoute.isNotEmpty) {
      Get.to(() => DashboardScreen());
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the membership data using Riverpod
    final membershipDataAsync = ref.watch(membershipDataProvider);
    final membershipCardAsync = ref.watch(membershipCardProvider);
    final membershipTypesAsync = ref.watch(membershipTypesProvider);
    
    // Get screen dimensions for responsive sizing
    final Size screenSize = MediaQuery.of(context).size;
    final double screenWidth = screenSize.width;
    final double screenHeight = screenSize.height;
    
    // Calculate responsive padding based on screen size
    final double horizontalPadding = screenWidth * 0.05;
    final double verticalPadding = screenHeight * 0.025;
    
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: CustomAppBar(
          title: 'Membership Card',
          showBackButton: true,
        ),
        endDrawer: DashboardDrawer(
          selectedItem: 'Membership Card',
          onItemSelected: (String item) {
            CustomNavigation.navigateToScreen(item, context);
          },
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: membershipDataAsync.when(
                data: (_) {
                  return membershipCardAsync.when(
                    data: (cardData) {
                      if (cardData != null) {
                        // User has a membership card
                        return MembershipCardDisplay(
                          cardData: cardData,
                          membershipTypes: membershipTypesAsync.value ?? [],
                        );
                      } else {
                        // User doesn't have a card, show form
                        return membershipTypesAsync.when(
                          data: (types) {
                            if (types.isNotEmpty) {
                              return MembershipForm(membershipTypes: types);
                            } else {
                              return _buildNoTypesWidget(screenHeight, screenWidth);
                            }
                          },
                          loading: () => _buildLoadingWidget(screenHeight),
                          error: (error, _) => _buildErrorWidget(
                            screenSize, 
                            'Error loading membership types: $error',
                            () => ref.refresh(membershipTypesProvider),
                          ),
                        );
                      }
                    },
                    loading: () => _buildLoadingWidget(screenHeight),
                    error: (error, _) => _buildErrorWidget(
                      screenSize, 
                      'Failed to load membership card: $error',
                      () => ref.refresh(membershipCardProvider),
                    ),
                  );
                },
                loading: () => _buildLoadingWidget(screenHeight),
                error: (error, _) => _buildErrorWidget(
                  screenSize, 
                  'Failed to load membership data: $error',
                  () => ref.refresh(membershipDataProvider),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildLoadingWidget(double screenHeight) {
    return SizedBox(
      height: screenHeight * 0.7, // 70% of screen height for centering
      child: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF205EB5)),
        ),
      ),
    );
  }
  
  Widget _buildNoTypesWidget(double screenHeight, double screenWidth) {
    return SizedBox(
      height: screenHeight * 0.5, // 50% of screen height for centering
      child: Center(
        child: Text(
          'No membership types available. Please try again later.',
          style: GoogleFonts.poppins(
            color: Colors.grey[700],
            fontSize: screenWidth * 0.04, // Responsive text size
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
  
  Widget _buildErrorWidget(Size screenSize, String errorMessage, VoidCallback onRetry) {
    final double screenWidth = screenSize.width;
    final double screenHeight = screenSize.height;
    
    return SizedBox(
      height: screenHeight * 0.7, // 70% of screen height for centering
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Error',
              style: GoogleFonts.poppins(
                fontSize: screenWidth * 0.05, // 5% of screen width
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            SizedBox(height: screenHeight * 0.01), // 1% of screen height
            Container(
              width: screenWidth * 0.85, // 85% of screen width
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.05),
              child: Text(
                errorMessage,
                style: GoogleFonts.poppins(
                  color: Colors.red[700],
                  fontSize: screenWidth * 0.035, // 3.5% of screen width
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: screenHeight * 0.025), // 2.5% of screen height
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF205EB5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(screenWidth * 0.05), // 5% of screen width
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.08, // 8% of screen width
                  vertical: screenHeight * 0.015, // 1.5% of screen height
                ),
              ),
              child: Text(
                'Try Again',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: screenWidth * 0.04, // 4% of screen width
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


