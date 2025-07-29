import 'dart:io';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'membership_state.freezed.dart';

@freezed
abstract class MembershipState with _$MembershipState {
  const factory MembershipState({
    // Loading states
    @Default(false) bool isLoading,
    @Default(false) bool isSubmitting,
    @Default(false) bool isLoadingMembershipTypes,
    @Default(false) bool isLoadingCountries,
    @Default(false) bool isLoadingStates,
    
    // Current step
    @Default(0) int currentStep,
    
    // Data lists
    @Default([]) List<Map<String, dynamic>> membershipTypes,
    @Default([]) List<Map<String, dynamic>> countries,
    @Default([]) List<Map<String, dynamic>> states,
    
    // Form data - Personal Details
    @Default('') String firstName,
    @Default('') String middleName,
    @Default('') String lastName,
    @Default('') String email,
    @Default('') String phone,
    @Default('') String dateOfBirth,
    @Default('') String address,
    @Default('') String paidAmount,
    @Default('') String comments,
    
    // Selections
    int? selectedMembershipTypeId,
    int? selectedCountryId,
    int? selectedStateId,
    
    // Files
    File? photo,
    File? paymentSlip,
    File? citizenshipFront,
    File? citizenshipBack,
    
    // Status
    @Default(false) bool isFormValid,
    @Default(false) bool isSubmissionSuccessful,
    String? errorMessage,
    
    // Validation errors
    String? firstNameError,
    String? lastNameError,
    String? emailError,
    String? phoneError,
    String? dobError,
    String? addressError,
    String? membershipTypeError,
    String? countryError,
    String? amountError,
  }) = _MembershipState;
}

// Extension to add helper methods
extension MembershipStateX on MembershipState {
  bool get hasPersonalDetailsErrors =>
      firstNameError != null ||
      lastNameError != null ||
      emailError != null ||
      phoneError != null ||
      dobError != null ||
      addressError != null ||
      membershipTypeError != null ||
      countryError != null ||
      amountError != null;
      
  bool get hasRequiredFiles =>
      photo != null &&
      paymentSlip != null &&
      citizenshipFront != null &&
      citizenshipBack != null;
      
  bool get canSubmit =>
      !hasPersonalDetailsErrors &&
      hasRequiredFiles &&
      !isSubmitting;
}










// import 'dart:io';
// import 'package:freezed_annotation/freezed_annotation.dart';

// part 'membership_state.freezed.dart';

// @freezed
// class MembershipState with _$MembershipState {
//   const factory MembershipState({
//     // Loading states
//     @Default(false) bool isLoading,
//     @Default(false) bool isSubmitting,
//     @Default(false) bool isLoadingMembershipTypes,
//     @Default(false) bool isLoadingCountries,
//     @Default(false) bool isLoadingStates,
    
//     // Current step
//     @Default(0) int currentStep,
    
//     // Data lists
//     @Default([]) List<Map<String, dynamic>> membershipTypes,
//     @Default([]) List<Map<String, dynamic>> countries,
//     @Default([]) List<Map<String, dynamic>> states,
    
//     // Form data - Personal Details
//     @Default('') String firstName,
//     @Default('') String middleName,
//     @Default('') String lastName,
//     @Default('') String email,
//     @Default('') String phone,
//     @Default('') String dateOfBirth,
//     @Default('') String address,
//     @Default('') String paidAmount,
//     @Default('') String comments,
    
//     // Selections
//     int? selectedMembershipTypeId,
//     int? selectedCountryId,
//     int? selectedStateId,
    
//     // Files
//     File? photo,
//     File? paymentSlip,
//     File? citizenshipFront,
//     File? citizenshipBack,
    
//     // Status
//     @Default(false) bool isFormValid,
//     @Default(false) bool isSubmissionSuccessful,
//     String? errorMessage,
    
//     // Validation errors
//     String? firstNameError,
//     String? lastNameError,
//     String? emailError,
//     String? phoneError,
//     String? dobError,
//     String? addressError,
//     String? membershipTypeError,
//     String? countryError,
//     String? amountError,
//   }) = _MembershipState;
// }

// // Extension to add helper methods
// extension MembershipStateX on MembershipState {
//   bool get hasPersonalDetailsErrors =>
//       firstNameError != null ||
//       lastNameError != null ||
//       emailError != null ||
//       phoneError != null ||
//       dobError != null ||
//       addressError != null ||
//       membershipTypeError != null ||
//       countryError != null ||
//       amountError != null;
      
//   bool get hasRequiredFiles =>
//       photo != null &&
//       paymentSlip != null &&
//       citizenshipFront != null &&
//       citizenshipBack != null;
      
//   bool get canSubmit =>
//       !hasPersonalDetailsErrors &&
//       hasRequiredFiles &&
//       !isSubmitting;
// }








// import 'dart:io';
// import 'package:freezed_annotation/freezed_annotation.dart';

// part 'membership_state.freezed.dart';

// @freezed
// class MembershipState with _$MembershipState {
//   const factory MembershipState({
//     // Loading states
//     @Default(false) bool isLoading,
//     @Default(false) bool isSubmitting,
//     @Default(false) bool isLoadingMembershipTypes,
//     @Default(false) bool isLoadingCountries,
//     @Default(false) bool isLoadingStates,
    
//     // Current step
//     @Default(0) int currentStep,
    
//     // Data lists
//     @Default([]) List<Map<String, dynamic>> membershipTypes,
//     @Default([]) List<Map<String, dynamic>> countries,
//     @Default([]) List<Map<String, dynamic>> states,
    
//     // Form data - Personal Details
//     @Default('') String firstName,
//     @Default('') String middleName,
//     @Default('') String lastName,
//     @Default('') String email,
//     @Default('') String phone,
//     @Default('') String dateOfBirth,
//     @Default('') String address,
//     @Default('') String paidAmount,
//     @Default('') String comments,
    
//     // Selections
//     int? selectedMembershipTypeId,
//     int? selectedCountryId,
//     int? selectedStateId,
    
//     // Files
//     File? photo,
//     File? paymentSlip,
//     File? citizenshipFront,
//     File? citizenshipBack,
    
//     // Status
//     @Default(false) bool isFormValid,
//     @Default(false) bool isSubmissionSuccessful,
//     String? errorMessage,
    
//     // Validation errors
//     String? firstNameError,
//     String? lastNameError,
//     String? emailError,
//     String? phoneError,
//     String? dobError,
//     String? addressError,
//     String? membershipTypeError,
//     String? countryError,
//     String? amountError,
//   }) = _MembershipState; // Changed from *MembershipState to _MembershipState
// }

// // Extension to add helper methods
// extension MembershipStateX on MembershipState {
//   bool get hasPersonalDetailsErrors =>
//       firstNameError != null ||
//       lastNameError != null ||
//       emailError != null ||
//       phoneError != null ||
//       dobError != null ||
//       addressError != null ||
//       membershipTypeError != null ||
//       countryError != null ||
//       amountError != null;
      
//   bool get hasRequiredFiles =>
//       photo != null &&
//       paymentSlip != null &&
//       citizenshipFront != null &&
//       citizenshipBack != null;
      
//   bool get canSubmit =>
//       !hasPersonalDetailsErrors &&
//       hasRequiredFiles &&
//       !isSubmitting;
// }