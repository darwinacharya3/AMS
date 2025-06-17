import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ems/models/edit_user_details.dart';
import 'package:ems/services/edit_profile_service.dart';
import 'package:ems/services/secure_storage_service.dart';

/// Profile state notifier to manage the user profile data
class EditProfileNotifier extends StateNotifier<AsyncValue<EditUserDetail?>> {
  final ProfileService _profileService;
  EditUserDetail? _originalProfile; // Store original profile for comparison
  bool _hasChanges = false; // Track whether changes were made
  
  EditProfileNotifier(this._profileService) : super(const AsyncValue.loading()) {
    getUserProfile();
  }

  /// Get user profile data from the server
  Future<void> getUserProfile() async {
    try {
      state = const AsyncValue.loading();
      final profile = await _profileService.getUserProfile();
      
      // Store original profile for comparison
      _originalProfile = profile.copy();
      
      // Log the profile data for debugging
      debugPrint('Loaded profile: ${profile.name} (ID: ${profile.studentId})');
      
      if (mounted) {
        state = AsyncValue.data(profile);
        _hasChanges = false; // Reset changes flag when profile is loaded
      }
    } catch (e, stackTrace) {
      debugPrint('Error fetching profile: $e');
      if (mounted) {
        state = AsyncValue.error(e, stackTrace);
      }
    }
  }

  /// Update user profile on the server
  /// Returns a Map with success status and messages
  Future<Map<String, dynamic>> updateUserProfile({required File? profileImage}) async {
    try {
      if (state.value == null) {
        debugPrint('Cannot update profile: no profile data available');
        return {"success": false, "message": "No profile data available", "noChanges": false};
      }

      // Check if there are any changes to save
      if (!_hasChanges && profileImage == null) {
        debugPrint('No changes detected in profile data');
        return {"success": true, "message": "No changes detected", "noChanges": true};
      }

      final userDetail = state.value!;
      
      // Detailed logging for debugging
      debugPrint('=== UPDATING PROFILE DATA ===');
      debugPrint('User ID: ${userDetail.userId}, Student ID: ${userDetail.studentId}');
      
      // CRITICAL FIX: Ensure is_aus_permanent_resident is never empty
      // This was causing emergency contact updates to fail
      String isAusResident = userDetail.isAusPermanentResident;
      if (isAusResident.isEmpty) {
        isAusResident = "0"; // Default to "0" if empty
      }
      
      final success = await _profileService.updateUserProfile(
        // Personal information
        name: userDetail.name,
        email: userDetail.email,
        mobileNo: userDetail.mobileNo,
        gender: userDetail.gender,
        dob: userDetail.dob,
        highestEducation: userDetail.highestEducation,
        
        // ID fields
        status: userDetail.status,
        userId: userDetail.userId,
        studentId: userDetail.studentId,
        
        // Birth and origin information
        countryOfBirth: userDetail.countryOfBirth,
        birthStateId: userDetail.birthStateId,
        birthResidentialAddress: userDetail.birthResidentialAddress,
        commencementDate: userDetail.commencementDate,
        
        // Signature
        signature: userDetail.signature,
        
        // Residency information - critical for updates to work
        // Using fixed value for isAusPermanentResident
        isAusPermanentResident: isAusResident,
        countryOfLiving: userDetail.countryOfLiving,
        residentialAddress: userDetail.residentialAddress,
        postCode: userDetail.postCode,
        visaType: userDetail.visaType,
        currentStateId: userDetail.currentStateId,
        passportNumber: userDetail.passportNumber,
        passportExpiryDate: userDetail.passportExpiryDate,
        
        // Emergency contact information
        eContactName: userDetail.eContactName,
        relation: userDetail.relation,
        eContactNo: userDetail.eContactNo,
        
        // Profile image if provided
        profileImage: profileImage,
      );

      if (success) {
        // Update original profile after successful save
        _originalProfile = state.value!.copy();
        _hasChanges = false;
        
        // IMPORTANT NEW CODE: Record update timestamp for dashboard refresh mechanism
        final currentTime = DateTime.now().toIso8601String();
        await SecureStorageService.saveLastProfileUpdateTime(currentTime);
        debugPrint('Profile updated successfully at $currentTime');
        
        return {"success": true, "message": "Profile updated successfully", "noChanges": false};
      } else {
        debugPrint('Failed to update profile');
        return {"success": false, "message": "Failed to update profile", "noChanges": false};
      }
    } catch (e) {
      debugPrint('Error updating profile: $e');
      return {"success": false, "message": "Error: ${e.toString()}", "noChanges": false};
    }
  }

  /// Update general info section
  void updateGeneralInfo({
    required String name,
    required String gender,
    required String phone,
    required String email,
    required String dob,
    required String birthCountry,
    required String birthState,
    required String homeAddress,
    required String commencementDate,
    required String highestEducation,
  }) {
    state.whenData((profile) {
      if (profile != null) {
        debugPrint('Updating general info for: $name');
        
        final updatedProfile = EditUserDetail(
          id: profile.id,
          userId: profile.userId,
          studentId: profile.studentId,
          name: name.trim(),
          email: email.trim(),
          mobileNo: phone.trim(),
          gender: gender,
          dob: dob,
          countryOfBirth: birthCountry,
          birthStateId: birthState,
          birthResidentialAddress: homeAddress.trim(),
          commencementDate: commencementDate,
          signature: profile.signature,
          
          // IMPORTANT: Ensure isAusPermanentResident is never empty
          isAusPermanentResident: profile.isAusPermanentResident.isEmpty ? "0" : profile.isAusPermanentResident,
          countryOfLiving: profile.countryOfLiving,
          residentialAddress: profile.residentialAddress,
          postCode: profile.postCode,
          visaType: profile.visaType,
          currentStateId: profile.currentStateId,
          passportNumber: profile.passportNumber,
          passportExpiryDate: profile.passportExpiryDate,
          
          eContactName: profile.eContactName,
          relation: profile.relation,
          eContactNo: profile.eContactNo,
          
          highestEducation: highestEducation,
          profileImage: profile.profileImage,
          status: profile.status,
          editableFields: profile.editableFields,
        );
        
        // Check if anything changed
        _checkForChanges(updatedProfile);
        state = AsyncValue.data(updatedProfile);
      }
    });
  }

  /// Update signature
  void updateSignature(String signature) {
    state.whenData((profile) {
      if (profile != null) {
        debugPrint('Updating signature');
        
        final updatedProfile = EditUserDetail(
          id: profile.id,
          userId: profile.userId,
          studentId: profile.studentId,
          name: profile.name,
          email: profile.email,
          mobileNo: profile.mobileNo,
          gender: profile.gender,
          dob: profile.dob,
          countryOfBirth: profile.countryOfBirth,
          birthStateId: profile.birthStateId,
          birthResidentialAddress: profile.birthResidentialAddress,
          commencementDate: profile.commencementDate,
          signature: signature.trim(),
          
          // IMPORTANT: Ensure isAusPermanentResident is never empty
          isAusPermanentResident: profile.isAusPermanentResident.isEmpty ? "0" : profile.isAusPermanentResident,
          countryOfLiving: profile.countryOfLiving,
          residentialAddress: profile.residentialAddress,
          postCode: profile.postCode,
          visaType: profile.visaType,
          currentStateId: profile.currentStateId,
          passportNumber: profile.passportNumber,
          passportExpiryDate: profile.passportExpiryDate,
          
          eContactName: profile.eContactName,
          relation: profile.relation,
          eContactNo: profile.eContactNo,
          
          highestEducation: profile.highestEducation,
          profileImage: profile.profileImage,
          status: profile.status,
          editableFields: profile.editableFields,
        );
        
        // Check if anything changed
        _checkForChanges(updatedProfile);
        state = AsyncValue.data(updatedProfile);
      }
    });
  }

  /// Update residency information
  void updateResidencyInfo({
    required String isAusPermanentResident,
    required String countryOfLiving,
    required String currentStateId,
    required String residentialAddress,
    required String postCode,
    required String visaType,
    required String passportNumber,
    required String passportExpiryDate,
  }) {
    state.whenData((profile) {
      if (profile != null) {
        debugPrint('Updating residency info');
        
        final updatedProfile = EditUserDetail(
          id: profile.id,
          userId: profile.userId,
          studentId: profile.studentId,
          name: profile.name,
          email: profile.email,
          mobileNo: profile.mobileNo,
          gender: profile.gender,
          dob: profile.dob,
          countryOfBirth: profile.countryOfBirth,
          birthStateId: profile.birthStateId,
          birthResidentialAddress: profile.birthResidentialAddress,
          commencementDate: profile.commencementDate,
          signature: profile.signature,
          
          // Update residency information with default for empty isAusPermanentResident
          isAusPermanentResident: isAusPermanentResident.isEmpty ? "0" : isAusPermanentResident,
          countryOfLiving: countryOfLiving,
          residentialAddress: residentialAddress.trim(),
          postCode: postCode.trim(),
          visaType: visaType,
          currentStateId: currentStateId,
          passportNumber: passportNumber.trim(),
          passportExpiryDate: passportExpiryDate,
          
          eContactName: profile.eContactName,
          relation: profile.relation,
          eContactNo: profile.eContactNo,
          
          highestEducation: profile.highestEducation,
          profileImage: profile.profileImage,
          status: profile.status,
          editableFields: profile.editableFields,
        );
        
        // Check if anything changed
        _checkForChanges(updatedProfile);
        state = AsyncValue.data(updatedProfile);
      }
    });
  }

  /// Update emergency contact information
  void updateEmergencyContact({
    required String eContactName,
    required String relation,
    required String eContactNo,
  }) {
    state.whenData((profile) {
      if (profile != null) {
        debugPrint('Updating emergency contact: Name=$eContactName, Relation=$relation, Contact=$eContactNo');
        
        final updatedProfile = EditUserDetail(
          id: profile.id,
          userId: profile.userId,
          studentId: profile.studentId,
          name: profile.name,
          email: profile.email,
          mobileNo: profile.mobileNo,
          gender: profile.gender,
          dob: profile.dob,
          countryOfBirth: profile.countryOfBirth,
          birthStateId: profile.birthStateId,
          birthResidentialAddress: profile.birthResidentialAddress,
          commencementDate: profile.commencementDate,
          signature: profile.signature,
          
          // CRITICAL FIX: Ensure isAusPermanentResident is never empty
          isAusPermanentResident: profile.isAusPermanentResident.isEmpty ? "0" : profile.isAusPermanentResident,
          countryOfLiving: profile.countryOfLiving,
          residentialAddress: profile.residentialAddress,
          postCode: profile.postCode,
          visaType: profile.visaType,
          currentStateId: profile.currentStateId,
          passportNumber: profile.passportNumber,
          passportExpiryDate: profile.passportExpiryDate,
          
          // Update emergency contact fields
          eContactName: eContactName.trim(),
          relation: relation.trim(),
          eContactNo: eContactNo.trim(),
          
          highestEducation: profile.highestEducation,
          profileImage: profile.profileImage,
          status: profile.status,
          editableFields: profile.editableFields,
        );
        
        // Check if anything changed
        _checkForChanges(updatedProfile);
        state = AsyncValue.data(updatedProfile);
      }
    });
  }
  
  /// Method to check if profile has changes compared to original
  void _checkForChanges(EditUserDetail currentProfile) {
    if (_originalProfile == null) return;
    
    // Compare important fields between current and original profile
    bool hasNameChanges = currentProfile.name != _originalProfile!.name ||
                         currentProfile.email != _originalProfile!.email;

    bool hasPersonalChanges = currentProfile.mobileNo != _originalProfile!.mobileNo ||
                             currentProfile.gender != _originalProfile!.gender ||
                             currentProfile.dob != _originalProfile!.dob ||
                             currentProfile.highestEducation != _originalProfile!.highestEducation;
                             
    bool hasBirthInfoChanges = currentProfile.countryOfBirth != _originalProfile!.countryOfBirth ||
                              currentProfile.birthStateId != _originalProfile!.birthStateId ||
                              currentProfile.birthResidentialAddress != _originalProfile!.birthResidentialAddress ||
                              currentProfile.commencementDate != _originalProfile!.commencementDate ||
                              currentProfile.signature != _originalProfile!.signature;
    
    bool hasResidencyChanges = currentProfile.isAusPermanentResident != _originalProfile!.isAusPermanentResident ||
                              currentProfile.countryOfLiving != _originalProfile!.countryOfLiving ||
                              currentProfile.residentialAddress != _originalProfile!.residentialAddress ||
                              currentProfile.postCode != _originalProfile!.postCode ||
                              currentProfile.visaType != _originalProfile!.visaType ||
                              currentProfile.currentStateId != _originalProfile!.currentStateId ||
                              currentProfile.passportNumber != _originalProfile!.passportNumber ||
                              currentProfile.passportExpiryDate != _originalProfile!.passportExpiryDate;
    
    bool hasEmergencyContactChanges = currentProfile.eContactName != _originalProfile!.eContactName ||
                                     currentProfile.relation != _originalProfile!.relation ||
                                     currentProfile.eContactNo != _originalProfile!.eContactNo;
    
    _hasChanges = hasNameChanges || hasPersonalChanges || hasBirthInfoChanges || 
                  hasResidencyChanges || hasEmergencyContactChanges;
    
    // Log categorized changes for easier debugging
    if (_hasChanges) {
      debugPrint('=== PROFILE CHANGES DETECTED ===');
      if (hasNameChanges) debugPrint('- Name/email information changed');
      if (hasPersonalChanges) debugPrint('- Personal information changed');
      if (hasBirthInfoChanges) debugPrint('- Birth information changed');
      if (hasResidencyChanges) debugPrint('- Residency information changed');
      if (hasEmergencyContactChanges) debugPrint('- Emergency contact changed');
    } else {
      debugPrint('No profile changes detected');
    }
  }
}

// Provider for profile service
final profileServiceProvider = Provider<ProfileService>((ref) {
  return ProfileService();
});

// Provider for profile state
final editProfileProvider = StateNotifierProvider<EditProfileNotifier, AsyncValue<EditUserDetail?>>((ref) {
  final profileService = ref.watch(profileServiceProvider);
  return EditProfileNotifier(profileService);
});

// Provider for profile image
final profileImageProvider = StateProvider<File?>((ref) => null);

// Provider for submission state
final isSubmittingProvider = StateProvider<bool>((ref) => false);

// Provider to track if profile has been modified
final hasProfileChangesProvider = Provider<bool>((ref) {
  final profileNotifier = ref.watch(editProfileProvider.notifier);
  return profileNotifier._hasChanges;
});














// import 'dart:io';
// import 'package:flutter/foundation.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:ems/models/edit_user_details.dart';
// import 'package:ems/services/edit_profile_service.dart';

// // Profile state notifier to manage the user profile data
// class EditProfileNotifier extends StateNotifier<AsyncValue<EditUserDetail?>> {
//   final ProfileService _profileService;
  
//   EditProfileNotifier(this._profileService) : super(const AsyncValue.loading()) {
//     getUserProfile();
//   }

//   // Get user profile data
//   Future<void> getUserProfile() async {
//     try {
//       state = const AsyncValue.loading();
//       final profile = await _profileService.getUserProfile();
      
//       // Log the profile data for debugging
//       debugPrint('Loaded profile: ${profile.name} (ID: ${profile.studentId})');
      
//       if (mounted) {
//         state = AsyncValue.data(profile);
//       }
//     } catch (e, stackTrace) {
//       debugPrint('Error fetching profile: $e');
//       if (mounted) {
//         state = AsyncValue.error(e, stackTrace);
//       }
//     }
//   }

//   // Update user profile
//   Future<bool> updateUserProfile({required File? profileImage}) async {
//     try {
//       if (state.value == null) {
//         debugPrint('Cannot update profile: no profile data available');
//         return false;
//       }

//       final userDetail = state.value!;
      
//       // Log the profile data being updated
//       debugPrint('Updating profile for: ${userDetail.name} (ID: ${userDetail.studentId})');
      
//       final success = await _profileService.updateUserProfile(
//         name: userDetail.name,
//         email: userDetail.email,
//         status: userDetail.status,
//         userId: userDetail.userId,
//         studentId: userDetail.studentId,
//         gender: userDetail.gender,
//         mobileNo: userDetail.mobileNo,
//         dob: userDetail.dob,
//         countryOfBirth: userDetail.countryOfBirth,
//         birthStateId: userDetail.birthStateId,
//         birthResidentialAddress: userDetail.birthResidentialAddress,
//         commencementDate: userDetail.commencementDate,
//         signature: userDetail.signature,
//         isAusPermanentResident: userDetail.isAusPermanentResident,
//         countryOfLiving: userDetail.countryOfLiving,
//         residentialAddress: userDetail.residentialAddress,
//         postCode: userDetail.postCode,
//         visaType: userDetail.visaType,
//         currentStateId: userDetail.currentStateId,
//         passportNumber: userDetail.passportNumber,
//         passportExpiryDate: userDetail.passportExpiryDate,
//         eContactName: userDetail.eContactName,
//         relation: userDetail.relation,
//         eContactNo: userDetail.eContactNo,
//         highestEducation: userDetail.highestEducation,
//         profileImage: profileImage,
//       );
      
//       return success;
//     } catch (e) {
//       debugPrint('Error updating profile: $e');
//       return false;
//     }
//   }

//   // Update general info section
//   void updateGeneralInfo({
//     required String name,
//     required String gender,
//     required String phone,
//     required String email,
//     required String dob,
//     required String birthCountry,
//     required String birthState,
//     required String homeAddress,
//     required String commencementDate,
//     required String highestEducation,
//   }) {
//     state.whenData((profile) {
//       if (profile != null) {
//         final updatedProfile = EditUserDetail(
//           id: profile.id,
//           userId: profile.userId,
//           studentId: profile.studentId,
//           name: name,
//           email: email,
//           mobileNo: phone,
//           gender: gender,
//           dob: dob,
//           countryOfBirth: birthCountry,
//           birthStateId: birthState,
//           birthResidentialAddress: homeAddress,
//           commencementDate: commencementDate,
//           signature: profile.signature,
//           isAusPermanentResident: profile.isAusPermanentResident,
//           countryOfLiving: profile.countryOfLiving,
//           residentialAddress: profile.residentialAddress,
//           postCode: profile.postCode,
//           visaType: profile.visaType,
//           currentStateId: profile.currentStateId,
//           passportNumber: profile.passportNumber,
//           passportExpiryDate: profile.passportExpiryDate,
//           eContactName: profile.eContactName,
//           relation: profile.relation,
//           eContactNo: profile.eContactNo,
//           highestEducation: highestEducation,
//           profileImage: profile.profileImage,
//           status: profile.status,
//           editableFields: profile.editableFields,
//         );
        
//         state = AsyncValue.data(updatedProfile);
//       }
//     });
//   }

//   // Update signature
//   void updateSignature(String signature) {
//     state.whenData((profile) {
//       if (profile != null) {
//         final updatedProfile = EditUserDetail(
//           id: profile.id,
//           userId: profile.userId,
//           studentId: profile.studentId,
//           name: profile.name,
//           email: profile.email,
//           mobileNo: profile.mobileNo,
//           gender: profile.gender,
//           dob: profile.dob,
//           countryOfBirth: profile.countryOfBirth,
//           birthStateId: profile.birthStateId,
//           birthResidentialAddress: profile.birthResidentialAddress,
//           commencementDate: profile.commencementDate,
//           signature: signature,
//           isAusPermanentResident: profile.isAusPermanentResident,
//           countryOfLiving: profile.countryOfLiving,
//           residentialAddress: profile.residentialAddress,
//           postCode: profile.postCode,
//           visaType: profile.visaType,
//           currentStateId: profile.currentStateId,
//           passportNumber: profile.passportNumber,
//           passportExpiryDate: profile.passportExpiryDate,
//           eContactName: profile.eContactName,
//           relation: profile.relation,
//           eContactNo: profile.eContactNo,
//           highestEducation: profile.highestEducation,
//           profileImage: profile.profileImage,
//           status: profile.status,
//           editableFields: profile.editableFields,
//         );
        
//         state = AsyncValue.data(updatedProfile);
//       }
//     });
//   }

//   // Update residency information
//   void updateResidencyInfo({
//     required String isAusPermanentResident,
//     required String countryOfLiving,
//     required String currentStateId,
//     required String residentialAddress,
//     required String postCode,
//     required String visaType,
//     required String passportNumber,
//     required String passportExpiryDate,
//   }) {
//     state.whenData((profile) {
//       if (profile != null) {
//         final updatedProfile = EditUserDetail(
//           id: profile.id,
//           userId: profile.userId,
//           studentId: profile.studentId,
//           name: profile.name,
//           email: profile.email,
//           mobileNo: profile.mobileNo,
//           gender: profile.gender,
//           dob: profile.dob,
//           countryOfBirth: profile.countryOfBirth,
//           birthStateId: profile.birthStateId,
//           birthResidentialAddress: profile.birthResidentialAddress,
//           commencementDate: profile.commencementDate,
//           signature: profile.signature,
//           isAusPermanentResident: isAusPermanentResident,
//           countryOfLiving: countryOfLiving,
//           residentialAddress: residentialAddress,
//           postCode: postCode,
//           visaType: visaType,
//           currentStateId: currentStateId,
//           passportNumber: passportNumber,
//           passportExpiryDate: passportExpiryDate,
//           eContactName: profile.eContactName,
//           relation: profile.relation,
//           eContactNo: profile.eContactNo,
//           highestEducation: profile.highestEducation,
//           profileImage: profile.profileImage,
//           status: profile.status,
//           editableFields: profile.editableFields,
//         );
        
//         state = AsyncValue.data(updatedProfile);
//       }
//     });
//   }

//   // Update emergency contact information
//   void updateEmergencyContact({
//     required String eContactName,
//     required String relation,
//     required String eContactNo,
//   }) {
//     state.whenData((profile) {
//       if (profile != null) {
//         final updatedProfile = EditUserDetail(
//           id: profile.id,
//           userId: profile.userId,
//           studentId: profile.studentId,
//           name: profile.name,
//           email: profile.email,
//           mobileNo: profile.mobileNo,
//           gender: profile.gender,
//           dob: profile.dob,
//           countryOfBirth: profile.countryOfBirth,
//           birthStateId: profile.birthStateId,
//           birthResidentialAddress: profile.birthResidentialAddress,
//           commencementDate: profile.commencementDate,
//           signature: profile.signature,
//           isAusPermanentResident: profile.isAusPermanentResident,
//           countryOfLiving: profile.countryOfLiving,
//           residentialAddress: profile.residentialAddress,
//           postCode: profile.postCode,
//           visaType: profile.visaType,
//           currentStateId: profile.currentStateId,
//           passportNumber: profile.passportNumber,
//           passportExpiryDate: profile.passportExpiryDate,
//           eContactName: eContactName,
//           relation: relation,
//           eContactNo: eContactNo,
//           highestEducation: profile.highestEducation,
//           profileImage: profile.profileImage,
//           status: profile.status,
//           editableFields: profile.editableFields,
//         );
        
//         state = AsyncValue.data(updatedProfile);
//       }
//     });
//   }
// }

// // Provider for profile service
// final profileServiceProvider = Provider<ProfileService>((ref) {
//   return ProfileService();
// });

// // Provider for profile state
// final editProfileProvider = StateNotifierProvider<EditProfileNotifier, AsyncValue<EditUserDetail?>>((ref) {
//   final profileService = ref.watch(profileServiceProvider);
//   return EditProfileNotifier(profileService);
// });

// // Provider for profile image
// final profileImageProvider = StateProvider<File?>((ref) => null);

// // Provider for submission state
// final isSubmittingProvider = StateProvider<bool>((ref) => false);