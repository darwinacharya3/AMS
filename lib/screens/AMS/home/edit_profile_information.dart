import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ems/Providers/AMS/edit_profile_provider.dart';
import 'package:ems/Providers/AMS/country_state_providers.dart';
import 'package:ems/widgets/AMS/edit_profile_widget/residency_section.dart';
import 'package:ems/widgets/AMS/edit_profile_widget/general_info_section.dart';
import 'package:ems/widgets/AMS/edit_profile_widget/signature_section.dart';
import 'package:ems/widgets/AMS/edit_profile_widget/emergency_contact_section.dart';
import 'package:ems/utils/responsive_utils.dart';
import 'package:ems/widgets/AMS/custom_widgets/custom_app_bar.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Initialize profile data after first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeProfileData();
    });
  }
  
  void _initializeProfileData() {
    if (_isInitialized) return;
    
    final profileAsync = ref.read(editProfileProvider);
    
    profileAsync.whenData((profile) {
      if (profile != null && !_isInitialized) {
        setState(() {
          _isInitialized = true;
        });
        
        // Initialize all required selections from profile data
        if (profile.countryOfBirth.isNotEmpty) {
          Future.microtask(() {
            ref.read(selectedCountryNotifierProvider.notifier).setCountry(profile.countryOfBirth);
          });
        }
        
        if (profile.birthStateId.isNotEmpty) {
          Future.microtask(() {
            ref.read(selectedBirthStateProvider.notifier).setState(profile.birthStateId);
          });
        }
        
        if (profile.countryOfLiving.isNotEmpty) {
          Future.microtask(() {
            ref.read(selectedCountryNotifierProvider.notifier).setCountry(profile.countryOfLiving);
          });
        }
        
        if (profile.currentStateId.isNotEmpty) {
          Future.microtask(() {
            ref.read(selectedCurrentStateProvider.notifier).setState(profile.currentStateId);
          });
        }
        
        // Initialize profile image if available
        if (profile.profileImage.isNotEmpty && profile.profileImage.startsWith('http')) {
          debugPrint('Profile has image: ${profile.profileImage}');
        }
      }
    });
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      debugPrint('Form validation failed');
      return;
    }

    // Set submitting state to true
    ref.read(isSubmittingProvider.notifier).state = true;

    try {
      debugPrint('==== SUBMITTING PROFILE DATA ====');
      
      // Get profile data and image
      final profileData = ref.read(editProfileProvider).valueOrNull;
      final profileImage = ref.read(profileImageProvider);
      
      if (profileData == null) {
        throw Exception('Cannot update: No profile data available');
      }
      
      debugPrint('Updating profile for user: ${profileData.name} (ID: ${profileData.studentId})');
      
      // Update profile
      final result = await ref.read(editProfileProvider.notifier).updateUserProfile(
        profileImage: profileImage,
      );
      
      if (mounted) {
        // Reset submitting state before showing any message
        ref.read(isSubmittingProvider.notifier).state = false;
        
        // Handle the different response cases
        if (result['noChanges'] == true) {
          // No changes were detected
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No changes detected to save'),
              backgroundColor: Colors.blue,
              duration: Duration(seconds: 2),
            ),
          );
        } else if (result['success']) {
          // Changes were successfully saved
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
          
          // Navigate back after successful update
          Navigator.pop(context, true);
        } else {
          // There was an error saving changes
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Failed to update profile. Please try again.'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error updating profile: $e');
      
      if (mounted) {
        // Reset submitting state
        ref.read(isSubmittingProvider.notifier).state = false;
        
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            duration: const Duration(seconds: 3),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch providers
    final profileAsyncValue = ref.watch(editProfileProvider);
    final isSubmitting = ref.watch(isSubmittingProvider);
    final countryStateAsync = ref.watch(countryStateProvider);
    
    // Use static education levels and visa types
    final educationLevels = ref.watch(educationLevelsProvider);
    final visaTypes = ref.watch(visaTypesProvider);
    
    return Scaffold(
      appBar: CustomAppBar(
        title: 'Edit Profile',
        showBackButton: true,
      ),
      body: profileAsyncValue.when(
        loading: () => _buildLoadingIndicator('Loading profile data...'),
        error: (error, stackTrace) => _buildErrorWidget(error, ref),
        data: (profile) {
          if (profile == null) {
            return _buildErrorWidget('Profile data is null', ref);
          }
          
          return countryStateAsync.when(
            loading: () => _buildLoadingIndicator('Loading country and state data...'),
            error: (error, _) => _buildErrorWidget(error, ref),
            data: (countryStateData) {
              return _buildForm(
                profile: profile,
                countryStateData: countryStateData,
                educationLevels: educationLevels,
                visaTypes: visaTypes,
                isSubmitting: isSubmitting,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildLoadingIndicator(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(message),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(Object error, WidgetRef ref) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Error: ${error.toString()}',
            style: const TextStyle(fontSize: 18),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => ref.refresh(editProfileProvider),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildForm({
    required dynamic profile,
    required dynamic countryStateData,
    required List<String> educationLevels,
    required List<String> visaTypes,
    required bool isSubmitting,
  }) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: ResponsiveUtils.getScreenPadding(context),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ResponsiveUtils.getFormWidth(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GeneralInfoSection(
                  countries: countryStateData.countries,
                  states: countryStateData.statesByCountry[profile.countryOfBirth] ?? {},
                  educationLevels: educationLevels,
                ),
                const SizedBox(height: 24),
                
                const SignatureSection(),
                const SizedBox(height: 24),
                
                ResidencySection(
                  countries: countryStateData.countries,
                  visaTypes: visaTypes,
                ),
                const SizedBox(height: 24),
                
                const EmergencyContactSection(),
                const SizedBox(height: 32),
                
                _buildSaveButton(isSubmitting),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSaveButton(bool isSubmitting) {
    return ElevatedButton.icon(
      onPressed: isSubmitting ? null : _saveProfile,
      icon: isSubmitting
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          : const Icon(Icons.check),
      label: Text(
        'Save & Continue',
        style: GoogleFonts.poppins(
          fontSize: 16, 
          fontWeight: FontWeight.w500
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1976D2), // Blue color
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}


















// // import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:ems/Providers/AMS/edit_profile_provider.dart';
// import 'package:ems/Providers/AMS/country_state_providers.dart';
// import 'package:ems/widgets/AMS/edit_profile_widget/residency_section.dart';
// import 'package:ems/widgets/AMS/edit_profile_widget/general_info_section.dart';
// import 'package:ems/widgets/AMS/edit_profile_widget/signature_section.dart';
// import 'package:ems/widgets/AMS/edit_profile_widget/emergency_contact_section.dart';
// import 'package:ems/utils/responsive_utils.dart';
// import 'package:ems/widgets/AMS/custom_widgets/custom_app_bar.dart';

// class EditProfileScreen extends ConsumerStatefulWidget {
//   const EditProfileScreen({Key? key}) : super(key: key);

//   @override
//   ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
// }

// class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
//   final _formKey = GlobalKey<FormState>();
//   bool _isInitialized = false;

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
    
//     // Initialize profile data after first build
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _initializeProfileData();
//     });
//   }
  
//   void _initializeProfileData() {
//     if (_isInitialized) return;
    
//     final profileAsync = ref.read(editProfileProvider);
    
//     profileAsync.whenData((profile) {
//       if (profile != null && !_isInitialized) {
//         setState(() {
//           _isInitialized = true;
//         });
        
//         // Initialize all required selections from profile data
//         if (profile.countryOfBirth.isNotEmpty) {
//           Future.microtask(() {
//             ref.read(selectedCountryNotifierProvider.notifier).setCountry(profile.countryOfBirth);
//           });
//         }
        
//         if (profile.birthStateId.isNotEmpty) {
//           Future.microtask(() {
//             ref.read(selectedBirthStateProvider.notifier).setState(profile.birthStateId);
//           });
//         }
        
//         if (profile.countryOfLiving.isNotEmpty) {
//           Future.microtask(() {
//             ref.read(selectedCountryNotifierProvider.notifier).setCountry(profile.countryOfLiving);
//           });
//         }
        
//         if (profile.currentStateId.isNotEmpty) {
//           Future.microtask(() {
//             ref.read(selectedCurrentStateProvider.notifier).setState(profile.currentStateId);
//           });
//         }
        
//         // Initialize profile image if available
//         if (profile.profileImage.isNotEmpty && profile.profileImage.startsWith('http')) {
//           debugPrint('Profile has image: ${profile.profileImage}');
//         }
//       }
//     });
//   }

//   Future<void> _saveProfile() async {
//     if (!_formKey.currentState!.validate()) {
//       debugPrint('Form validation failed');
//       return;
//     }

//     // Set submitting state to true
//     ref.read(isSubmittingProvider.notifier).state = true;

//     try {
//       debugPrint('==== SUBMITTING PROFILE DATA ====');
      
//       // Get profile data and image
//       final profileData = ref.read(editProfileProvider).valueOrNull;
//       final profileImage = ref.read(profileImageProvider);
      
//       if (profileData == null) {
//         throw Exception('Cannot update: No profile data available');
//       }
      
//       debugPrint('Updating profile for user: ${profileData.name} (ID: ${profileData.studentId})');
      
//       // Update profile
//       final success = await ref.read(editProfileProvider.notifier).updateUserProfile(
//         profileImage: profileImage,
//       );
      
//       if (mounted) {
//         if (success) {
//           debugPrint('Profile updated successfully');
          
//           // Show success message
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('Profile updated successfully'),
//               duration: Duration(seconds: 2),
//               backgroundColor: Colors.green,
//             ),
//           );
          
//           // Navigate back after successful update
//           Navigator.pop(context, true);
//         } else {
//           debugPrint('Failed to update profile: API returned unsuccessful status');
//           // Reset submitting state
//           ref.read(isSubmittingProvider.notifier).state = false;
          
//           // Show error message
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('Failed to update profile. Please try again.'),
//               duration: Duration(seconds: 2),
//               backgroundColor: Colors.red,
//             ),
//           );
//         }
//       }
//     } catch (e) {
//       debugPrint('Error updating profile: $e');
      
//       if (mounted) {
//         // Reset submitting state
//         ref.read(isSubmittingProvider.notifier).state = false;
        
//         // Show error message
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Error: ${e.toString()}'),
//             duration: const Duration(seconds: 3),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Watch providers
//     final profileAsyncValue = ref.watch(editProfileProvider);
//     final isSubmitting = ref.watch(isSubmittingProvider);
//     final countryStateAsync = ref.watch(countryStateProvider);
    
//     // Use static education levels and visa types
//     final educationLevels = ref.watch(educationLevelsProvider);
//     final visaTypes = ref.watch(visaTypesProvider);
    
//     return Scaffold(
//       appBar: CustomAppBar(
//         title: 'Edit Profile',
//         showBackButton: true,
//       ),
//       body: profileAsyncValue.when(
//         loading: () => _buildLoadingIndicator('Loading profile data...'),
//         error: (error, stackTrace) => _buildErrorWidget(error, ref),
//         data: (profile) {
//           if (profile == null) {
//             return _buildErrorWidget('Profile data is null', ref);
//           }
          
//           return countryStateAsync.when(
//             loading: () => _buildLoadingIndicator('Loading country and state data...'),
//             error: (error, _) => _buildErrorWidget(error, ref),
//             data: (countryStateData) {
//               return _buildForm(
//                 profile: profile,
//                 countryStateData: countryStateData,
//                 educationLevels: educationLevels,
//                 visaTypes: visaTypes,
//                 isSubmitting: isSubmitting,
//               );
//             },
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildLoadingIndicator(String message) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const CircularProgressIndicator(),
//           const SizedBox(height: 16),
//           Text(message),
//         ],
//       ),
//     );
//   }

//   Widget _buildErrorWidget(Object error, WidgetRef ref) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const Icon(Icons.error_outline, size: 48, color: Colors.red),
//           const SizedBox(height: 16),
//           Text(
//             'Error: ${error.toString()}',
//             style: const TextStyle(fontSize: 18),
//             textAlign: TextAlign.center,
//           ),
//           const SizedBox(height: 16),
//           ElevatedButton(
//             onPressed: () => ref.refresh(editProfileProvider),
//             child: const Text('Try Again'),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildForm({
//     required dynamic profile,
//     required dynamic countryStateData,
//     required List<String> educationLevels,
//     required List<String> visaTypes,
//     required bool isSubmitting,
//   }) {
//     return Form(
//       key: _formKey,
//       child: SingleChildScrollView(
//         padding: ResponsiveUtils.getScreenPadding(context),
//         child: Center(
//           child: ConstrainedBox(
//             constraints: BoxConstraints(
//               maxWidth: ResponsiveUtils.getFormWidth(context),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
           
//                 GeneralInfoSection(
//                   countries: countryStateData.countries,
//                   states: countryStateData.statesByCountry[profile.countryOfBirth] ?? {},
//                   educationLevels: educationLevels,
//                 ),
//                 const SizedBox(height: 24),
                
//                 const SignatureSection(),
//                 const SizedBox(height: 24),
                
//                 ResidencySection(
//                   countries: countryStateData.countries,
//                   visaTypes: visaTypes,
//                 ),
//                 const SizedBox(height: 24),
                
//                 const EmergencyContactSection(),
//                 const SizedBox(height: 32),
                
//                 _buildSaveButton(isSubmitting),
//                 const SizedBox(height: 32),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSaveButton(bool isSubmitting) {
//     return ElevatedButton.icon(
//       onPressed: isSubmitting ? null : _saveProfile,
//       icon: isSubmitting
//           ? const SizedBox(
//               width: 16,
//               height: 16,
//               child: CircularProgressIndicator(
//                 color: Colors.white,
//                 strokeWidth: 2,
//               ),
//             )
//           : const Icon(Icons.check),
//       label: Text(
//         'Save & Continue',
//         style: GoogleFonts.poppins(
//           fontSize: 16, 
//           fontWeight: FontWeight.w500
//         ),
//       ),
//       style: ElevatedButton.styleFrom(
//         backgroundColor: const Color(0xFF1976D2), // Blue color
//         foregroundColor: Colors.white,
//         padding: const EdgeInsets.symmetric(vertical: 16),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(8),
//         ),
//       ),
//     );
//   }
// }







