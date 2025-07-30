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
    
    // Current step in the form (0 = personal details, 1 = documents)
    @Default(0) int currentStep,
    
    // Data lists from API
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
    
    // Dropdown selections
    int? selectedMembershipTypeId,
    int? selectedCountryId,
    int? selectedStateId,
    
    // File uploads
    File? photo,
    File? paymentSlip,
    File? citizenshipFront,
    File? citizenshipBack,
    
    // Form validation and status
    @Default(false) bool isFormValid,
    @Default(false) bool isSubmissionSuccessful,
    String? errorMessage,
    
    // Field-specific validation errors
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

// Extension to add computed properties and helper methods
extension MembershipStateX on MembershipState {
  /// Checks if there are any validation errors in personal details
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
  
  /// Checks if all required files are uploaded
  bool get hasRequiredFiles =>
      photo != null &&
      paymentSlip != null &&
      citizenshipFront != null &&
      citizenshipBack != null;
  
  /// Checks if form can be submitted (no errors and all files uploaded)
  bool get canSubmit =>
      !hasPersonalDetailsErrors &&
      hasRequiredFiles &&
      !isSubmitting;
  
  /// Checks if personal details step is valid and can proceed to next step
  bool get canProceedToDocuments =>
      !hasPersonalDetailsErrors &&
      firstName.trim().isNotEmpty &&
      lastName.trim().isNotEmpty &&
      email.trim().isNotEmpty &&
      phone.trim().isNotEmpty &&
      dateOfBirth.trim().isNotEmpty &&
      address.trim().isNotEmpty &&
      selectedMembershipTypeId != null &&
      selectedCountryId != null &&
      paidAmount.trim().isNotEmpty;
  
  /// Gets the selected membership type details
  Map<String, dynamic>? get selectedMembershipType {
    if (selectedMembershipTypeId == null) return null;
    
    try {
      return membershipTypes.firstWhere(
        (type) => type['id'] == selectedMembershipTypeId,
      );
    } catch (e) {
      return null;
    }
  }
  
  /// Gets the selected country details
  Map<String, dynamic>? get selectedCountry {
    if (selectedCountryId == null) return null;
    
    try {
      return countries.firstWhere(
        (country) => country['id'] == selectedCountryId,
      );
    } catch (e) {
      return null;
    }
  }
  
  /// Gets the selected state details
  Map<String, dynamic>? get selectedState {
    if (selectedStateId == null) return null;
    
    try {
      return states.firstWhere(
        (state) => state['id'] == selectedStateId,
      );
    } catch (e) {
      return null;
    }
  }
  
  /// Gets the membership type name
  String get membershipTypeName {
    final type = selectedMembershipType;
    return type?['type']?.toString() ?? 'Not Selected';
  }
  
  /// Gets the country name
  String get countryName {
    final country = selectedCountry;
    return country?['name']?.toString() ?? 'Not Selected';
  }
  
  /// Gets the state name
  String get stateName {
    final state = selectedState;
    return state?['state_name']?.toString() ?? state?['name']?.toString() ?? 'Not Selected';
  }
  
  /// Gets formatted currency and amount for selected membership type
  String get formattedMembershipAmount {
    final type = selectedMembershipType;
    if (type == null) return '';
    
    final currency = type['currency']?.toString() ?? 'USD';
    final amount = type['amount']?.toString() ?? '0';
    return '$currency $amount';
  }
  
  /// Checks if any loading operation is in progress
  bool get isAnyLoading =>
      isLoading ||
      isSubmitting ||
      isLoadingMembershipTypes ||
      isLoadingCountries ||
      isLoadingStates;
  
  /// Gets upload progress for documents (0.0 to 1.0)
  double get documentUploadProgress {
    int uploadedCount = 0;
    const int totalRequired = 4; // photo, payment slip, citizenship front, citizenship back
    
    if (photo != null) uploadedCount++;
    if (paymentSlip != null) uploadedCount++;
    if (citizenshipFront != null) uploadedCount++;
    if (citizenshipBack != null) uploadedCount++;
    
    return uploadedCount / totalRequired;
  }
  
  /// Gets list of missing documents
  List<String> get missingDocuments {
    final List<String> missing = [];
    
    if (photo == null) missing.add('Photo');
    if (paymentSlip == null) missing.add('Payment Slip');
    if (citizenshipFront == null) missing.add('Citizenship Front');
    if (citizenshipBack == null) missing.add('Citizenship Back');
    
    return missing;
  }
  
  /// Checks if step is completed
  bool isStepCompleted(int step) {
    switch (step) {
      case 0: // Personal details step
        return canProceedToDocuments;
      case 1: // Documents step
        return hasRequiredFiles;
      default:
        return false;
    }
  }
  
  /// Gets step title
  String getStepTitle(int step) {
    switch (step) {
      case 0:
        return 'Personal Details';
      case 1:
        return 'Documents';
      default:
        return 'Unknown Step';
    }
  }
  
  /// Gets step description
  String getStepDescription(int step) {
    switch (step) {
      case 0:
        return 'Fill in your personal information';
      case 1:
        return 'Upload required documents';
      default:
        return '';
    }
  }
  
  /// Checks if email format is valid (additional validation)
  bool get isEmailValid {
    if (email.trim().isEmpty) return false;
    
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return emailRegex.hasMatch(email.trim());
  }
  
  /// Checks if phone format is valid (you can customize this regex)
  bool get isPhoneValid {
    if (phone.trim().isEmpty) return false;
    
    // Basic phone validation - customize based on your requirements
    final phoneRegex = RegExp(r'^\+?[\d\s\-\(\)]{7,15}$');
    return phoneRegex.hasMatch(phone.trim());
  }
  
  /// Gets full name
  String get fullName {
    final parts = <String>[];
    
    if (firstName.trim().isNotEmpty) parts.add(firstName.trim());
    if (middleName.trim().isNotEmpty) parts.add(middleName.trim());
    if (lastName.trim().isNotEmpty) parts.add(lastName.trim());
    
    return parts.join(' ');
  }
  
  /// Creates a summary map of the form data for review
  Map<String, dynamic> get formSummary => {
    'personal': {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'dateOfBirth': dateOfBirth,
      'address': address,
    },
    'membership': {
      'type': membershipTypeName,
      'amount': formattedMembershipAmount,
    },
    'location': {
      'country': countryName,
      'state': stateName,
    },
    'documents': {
      'photo': photo != null,
      'paymentSlip': paymentSlip != null,
      'citizenshipFront': citizenshipFront != null,
      'citizenshipBack': citizenshipBack != null,
    },
    'additional': {
      'comments': comments,
    },
  };
  
  /// Gets validation summary
  Map<String, List<String>> get validationSummary {
    final Map<String, List<String>> summary = {
      'errors': [],
      'warnings': [],
      'missing': [],
    };
    
    // Add errors
    if (firstNameError != null) summary['errors']!.add('First Name: $firstNameError');
    if (lastNameError != null) summary['errors']!.add('Last Name: $lastNameError');
    if (emailError != null) summary['errors']!.add('Email: $emailError');
    if (phoneError != null) summary['errors']!.add('Phone: $phoneError');
    if (dobError != null) summary['errors']!.add('Date of Birth: $dobError');
    if (addressError != null) summary['errors']!.add('Address: $addressError');
    if (membershipTypeError != null) summary['errors']!.add('Membership Type: $membershipTypeError');
    if (countryError != null) summary['errors']!.add('Country: $countryError');
    if (amountError != null) summary['errors']!.add('Amount: $amountError');
    
    // Add missing documents
    summary['missing']!.addAll(missingDocuments);
    
    // Add warnings
    if (middleName.trim().isEmpty) {
      summary['warnings']!.add('Middle name is optional but recommended');
    }
    if (comments.trim().isEmpty) {
      summary['warnings']!.add('Additional comments can help with your application');
    }
    
    return summary;
  }
}






