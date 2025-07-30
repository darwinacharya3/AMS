import 'dart:async';
// import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ems/services/Extratech_oval/membership_card_oval_services.dart';
import 'package:ems/src/core/services/secure_storage_service.dart';
import 'membership_event.dart';
import 'membership_state.dart';
import 'package:bloc/src/bloc.dart';

class MembershipBloc extends Bloc<MembershipEvent, MembershipState> {
  MembershipBloc() : super(const MembershipState()) {
    on<LoadInitialData>(_onLoadInitialData);
    on<LoadMembershipTypes>(_onLoadMembershipTypes);
    on<LoadCountries>(_onLoadCountries);
    on<LoadStates>(_onLoadStates);
    on<LoadUserEmail>(_onLoadUserEmail);
    
    // Form field updates
    on<UpdateFirstName>(_onUpdateFirstName);
    on<UpdateMiddleName>(_onUpdateMiddleName);
    on<UpdateLastName>(_onUpdateLastName);
    on<UpdateEmail>(_onUpdateEmail);
    on<UpdatePhone>(_onUpdatePhone);
    on<UpdateDateOfBirth>(_onUpdateDateOfBirth);
    on<UpdateAddress>(_onUpdateAddress);
    on<UpdateComments>(_onUpdateComments);
    on<UpdatePaidAmount>(_onUpdatePaidAmount);
    
    // Dropdown selections
    on<SelectMembershipType>(_onSelectMembershipType);
    on<SelectCountry>(_onSelectCountry);
    on<SelectState>(_onSelectState);
    
    // File uploads
    on<UploadPhoto>(_onUploadPhoto);
    on<UploadPaymentSlip>(_onUploadPaymentSlip);
    on<UploadCitizenshipFront>(_onUploadCitizenshipFront);
    on<UploadCitizenshipBack>(_onUploadCitizenshipBack);
    
    // File removal
    on<RemovePhoto>(_onRemovePhoto);
    on<RemovePaymentSlip>(_onRemovePaymentSlip);
    on<RemoveCitizenshipFront>(_onRemoveCitizenshipFront);
    on<RemoveCitizenshipBack>(_onRemoveCitizenshipBack);
    
    // Form management
    on<NextStep>(_onNextStep);
    on<PreviousStep>(_onPreviousStep);
    on<SubmitForm>(_onSubmitForm);
    on<ResetForm>(_onResetForm);
    on<ResetSuccessState>(_onResetSuccessState);
    on<ClearError>(_onClearError);
  }

  Future<void> _onLoadInitialData(LoadInitialData event, Emitter<MembershipState> emit) async {
    emit(state.copyWith(isLoading: true));
    
    try {
      // Load all initial data concurrently
      final futures = await Future.wait([
        _loadMembershipTypes(),
        _loadCountries(),
        _loadUserEmail(),
      ]);
      
      final membershipTypes = futures[0] as List<Map<String, dynamic>>;
      final countries = futures[1] as List<Map<String, dynamic>>;
      final userEmail = futures[2] as String?;
      
      emit(state.copyWith(
        isLoading: false,
        membershipTypes: membershipTypes,
        countries: countries,
        email: userEmail ?? '',
      ));
      
      // Auto-select membership type if only one option
      if (membershipTypes.length == 1) {
        final type = membershipTypes.first;
        final id = type['id'] as int? ?? 0;
        final amount = type['amount']?.toString() ?? '';
        
        emit(state.copyWith(
          selectedMembershipTypeId: id,
          paidAmount: amount,
        ));
      }
      
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load initial data: ${e.toString()}',
      ));
    }
  }

  Future<void> _onLoadMembershipTypes(LoadMembershipTypes event, Emitter<MembershipState> emit) async {
    emit(state.copyWith(isLoadingMembershipTypes: true));
    
    try {
      final types = await _loadMembershipTypes();
      emit(state.copyWith(
        isLoadingMembershipTypes: false,
        membershipTypes: types,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingMembershipTypes: false,
        errorMessage: 'Failed to load membership types: ${e.toString()}',
      ));
    }
  }

  Future<void> _onLoadCountries(LoadCountries event, Emitter<MembershipState> emit) async {
    emit(state.copyWith(isLoadingCountries: true));
    
    try {
      final countries = await _loadCountries();
      emit(state.copyWith(
        isLoadingCountries: false,
        countries: countries,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingCountries: false,
        errorMessage: 'Failed to load countries: ${e.toString()}',
      ));
    }
  }

  Future<void> _onLoadStates(LoadStates event, Emitter<MembershipState> emit) async {
    emit(state.copyWith(isLoadingStates: true));
    
    try {
      final states = await GeneralMembershipCardService.getStateList(event.countryId);
      emit(state.copyWith(
        isLoadingStates: false,
        states: states,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingStates: false,
        errorMessage: 'Failed to load states: ${e.toString()}',
      ));
    }
  }

  Future<void> _onLoadUserEmail(LoadUserEmail event, Emitter<MembershipState> emit) async {
    try {
      final email = await _loadUserEmail();
      emit(state.copyWith(email: email ?? ''));
    } catch (e) {
      debugPrint('Error loading user email: $e');
    }
  }

  // Form field update handlers
  void _onUpdateFirstName(UpdateFirstName event, Emitter<MembershipState> emit) {
    final error = _validateFirstName(event.firstName);
    emit(state.copyWith(
      firstName: event.firstName,
      firstNameError: error,
    ));
  }

  void _onUpdateMiddleName(UpdateMiddleName event, Emitter<MembershipState> emit) {
    emit(state.copyWith(middleName: event.middleName));
  }

  void _onUpdateLastName(UpdateLastName event, Emitter<MembershipState> emit) {
    final error = _validateLastName(event.lastName);
    emit(state.copyWith(
      lastName: event.lastName,
      lastNameError: error,
    ));
  }

  void _onUpdateEmail(UpdateEmail event, Emitter<MembershipState> emit) {
    final error = _validateEmail(event.email);
    emit(state.copyWith(
      email: event.email,
      emailError: error,
    ));
  }

  void _onUpdatePhone(UpdatePhone event, Emitter<MembershipState> emit) {
    final error = _validatePhone(event.phone);
    emit(state.copyWith(
      phone: event.phone,
      phoneError: error,
    ));
  }

  void _onUpdateDateOfBirth(UpdateDateOfBirth event, Emitter<MembershipState> emit) {
    final error = _validateDateOfBirth(event.dob);
    emit(state.copyWith(
      dateOfBirth: event.dob,
      dobError: error,
    ));
  }

  void _onUpdateAddress(UpdateAddress event, Emitter<MembershipState> emit) {
    final error = _validateAddress(event.address);
    emit(state.copyWith(
      address: event.address,
      addressError: error,
    ));
  }

  void _onUpdateComments(UpdateComments event, Emitter<MembershipState> emit) {
    emit(state.copyWith(comments: event.comments));
  }

  void _onUpdatePaidAmount(UpdatePaidAmount event, Emitter<MembershipState> emit) {
    final error = _validatePaidAmount(event.amount);
    emit(state.copyWith(
      paidAmount: event.amount,
      amountError: error,
    ));
  }

  // Selection handlers
  void _onSelectMembershipType(SelectMembershipType event, Emitter<MembershipState> emit) {
    String amount = '';
    
    if (event.membershipTypeId != null) {
      // Find the selected membership type and get its amount
      for (var type in state.membershipTypes) {
        if (type['id'] == event.membershipTypeId) {
          amount = type['amount']?.toString() ?? '';
          break;
        }
      }
    }
    
    final membershipTypeError = event.membershipTypeId == null ? 'Please select a membership type' : null;
    final amountError = _validatePaidAmount(amount);
    
    emit(state.copyWith(
      selectedMembershipTypeId: event.membershipTypeId,
      paidAmount: amount,
      membershipTypeError: membershipTypeError,
      amountError: amountError,
    ));
  }

  void _onSelectCountry(SelectCountry event, Emitter<MembershipState> emit) {
    final countryError = event.countryId == null ? 'Please select a country' : null;
    
    emit(state.copyWith(
      selectedCountryId: event.countryId,
      selectedStateId: null, // Reset state when country changes
      states: [], // Clear states list
      countryError: countryError,
    ));
    
    // Load states for the selected country
    if (event.countryId != null) {
      add(LoadStates(event.countryId!));
    }
  }

  void _onSelectState(SelectState event, Emitter<MembershipState> emit) {
    emit(state.copyWith(selectedStateId: event.stateId));
  }

  // File upload handlers
  void _onUploadPhoto(UploadPhoto event, Emitter<MembershipState> emit) {
    emit(state.copyWith(photo: event.photo));
  }

  void _onUploadPaymentSlip(UploadPaymentSlip event, Emitter<MembershipState> emit) {
    emit(state.copyWith(paymentSlip: event.paymentSlip));
  }

  void _onUploadCitizenshipFront(UploadCitizenshipFront event, Emitter<MembershipState> emit) {
    emit(state.copyWith(citizenshipFront: event.citizenshipFront));
  }

  void _onUploadCitizenshipBack(UploadCitizenshipBack event, Emitter<MembershipState> emit) {
    emit(state.copyWith(citizenshipBack: event.citizenshipBack));
  }

  // File removal handlers
  void _onRemovePhoto(RemovePhoto event, Emitter<MembershipState> emit) {
    emit(state.copyWith(photo: null));
  }

  void _onRemovePaymentSlip(RemovePaymentSlip event, Emitter<MembershipState> emit) {
    emit(state.copyWith(paymentSlip: null));
  }

  void _onRemoveCitizenshipFront(RemoveCitizenshipFront event, Emitter<MembershipState> emit) {
    emit(state.copyWith(citizenshipFront: null));
  }

  void _onRemoveCitizenshipBack(RemoveCitizenshipBack event, Emitter<MembershipState> emit) {
    emit(state.copyWith(citizenshipBack: null));
  }

  // Form management handlers
  void _onNextStep(NextStep event, Emitter<MembershipState> emit) {
    if (_validatePersonalDetails()) {
      emit(state.copyWith(currentStep: 1));
    }
  }

  void _onPreviousStep(PreviousStep event, Emitter<MembershipState> emit) {
    if (state.currentStep > 0) {
      emit(state.copyWith(currentStep: state.currentStep - 1));
    }
  }

  Future<void> _onSubmitForm(SubmitForm event, Emitter<MembershipState> emit) async {
    if (!state.canSubmit) return;
    
    emit(state.copyWith(isSubmitting: true, errorMessage: null));
    
    try {
      // Validate all required files
      if (!state.hasRequiredFiles) {
        emit(state.copyWith(
          isSubmitting: false,
          errorMessage: 'Please upload all required documents',
        ));
        return;
      }
      
      // Create form data
      final formData = {
        'card_type_id': state.selectedMembershipTypeId,
        'first_name': state.firstName,
        'middle_name': state.middleName,
        'last_name': state.lastName,
        'dob': state.dateOfBirth,
        'email': state.email,
        'phone': state.phone,
        'country_id': state.selectedCountryId,
        'state_id': state.selectedStateId,
        'address': state.address,
        'amount': state.paidAmount,
        'comment': state.comments,
        'photo': state.photo,
        'payment_slip': state.paymentSlip,
        'citizenship_front': state.citizenshipFront,
        'citizenship_back': state.citizenshipBack,
      };
      
      final result = await GeneralMembershipCardService.submitMembershipApplication(formData);
      
      if (result) {
        emit(state.copyWith(
          isSubmitting: false,
          isSubmissionSuccessful: true,
        ));
      } else {
        emit(state.copyWith(
          isSubmitting: false,
          errorMessage: 'Failed to submit application',
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'Error submitting application: ${e.toString()}',
      ));
    }
  }

  void _onResetForm(ResetForm event, Emitter<MembershipState> emit) {
    emit(const MembershipState());
  }

  // NEW: Reset success state handler
  void _onResetSuccessState(ResetSuccessState event, Emitter<MembershipState> emit) {
    emit(state.copyWith(isSubmissionSuccessful: false));
  }

  void _onClearError(ClearError event, Emitter<MembershipState> emit) {
    emit(state.copyWith(errorMessage: null));
  }

  // Helper methods for loading data
  Future<List<Map<String, dynamic>>> _loadMembershipTypes() async {
    try {
      final types = await GeneralMembershipCardService.getMembershipTypes();
      debugPrint('Retrieved ${types.length} membership types');
      return types;
    } catch (e) {
      debugPrint('Error loading membership types: $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> _loadCountries() async {
    try {
      final countries = await GeneralMembershipCardService.getCountryList();
      debugPrint('Retrieved ${countries.length} countries');
      return countries;
    } catch (e) {
      debugPrint('Error loading countries: $e');
      rethrow;
    }
  }

  Future<String?> _loadUserEmail() async {
    try {
      return await SecureStorageService.getUserEmail();
    } catch (e) {
      debugPrint('Error loading user email: $e');
      return null;
    }
  }

  // Validation methods
  String? _validateFirstName(String value) {
    return value.trim().isEmpty ? 'Please enter first name' : null;
  }

  String? _validateLastName(String value) {
    return value.trim().isEmpty ? 'Please enter last name' : null;
  }

  String? _validateEmail(String value) {
    if (value.trim().isEmpty) {
      return 'Please enter an email address';
    }
    
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }

  String? _validatePhone(String value) {
    return value.trim().isEmpty ? 'Please enter phone number' : null;
  }

  String? _validateDateOfBirth(String value) {
    return value.trim().isEmpty ? 'Please select date of birth' : null;
  }

  String? _validateAddress(String value) {
    return value.trim().isEmpty ? 'Please enter address' : null;
  }

  String? _validatePaidAmount(String value) {
    return value.trim().isEmpty ? 'Please enter paid amount' : null;
  }

  bool _validatePersonalDetails() {
    // Update validation errors for all fields
    final firstNameError = _validateFirstName(state.firstName);
    final lastNameError = _validateLastName(state.lastName);
    final emailError = _validateEmail(state.email);
    final phoneError = _validatePhone(state.phone);
    final dobError = _validateDateOfBirth(state.dateOfBirth);
    final addressError = _validateAddress(state.address);
    final membershipTypeError = state.selectedMembershipTypeId == null ? 'Please select a membership type' : null;
    final countryError = state.selectedCountryId == null ? 'Please select a country' : null;
    final amountError = _validatePaidAmount(state.paidAmount);

    emit(state.copyWith(
      firstNameError: firstNameError,
      lastNameError: lastNameError,
      emailError: emailError,
      phoneError: phoneError,
      dobError: dobError,
      addressError: addressError,
      membershipTypeError: membershipTypeError,
      countryError: countryError,
      amountError: amountError,
    ));

    return !state.hasPersonalDetailsErrors;
  }
}