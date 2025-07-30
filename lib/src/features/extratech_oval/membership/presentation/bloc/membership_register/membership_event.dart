import 'dart:io';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'membership_event.freezed.dart';

@freezed
class MembershipEvent with _$MembershipEvent {
  // Initial data loading
  const factory MembershipEvent.loadInitialData() = LoadInitialData;
  const factory MembershipEvent.loadMembershipTypes() = LoadMembershipTypes;
  const factory MembershipEvent.loadCountries() = LoadCountries;
  const factory MembershipEvent.loadStates(int countryId) = LoadStates;
  const factory MembershipEvent.loadUserEmail() = LoadUserEmail;
  
  // Form field updates
  const factory MembershipEvent.updateFirstName(String firstName) = UpdateFirstName;
  const factory MembershipEvent.updateMiddleName(String middleName) = UpdateMiddleName;
  const factory MembershipEvent.updateLastName(String lastName) = UpdateLastName;
  const factory MembershipEvent.updateEmail(String email) = UpdateEmail;
  const factory MembershipEvent.updatePhone(String phone) = UpdatePhone;
  const factory MembershipEvent.updateDateOfBirth(String dob) = UpdateDateOfBirth;
  const factory MembershipEvent.updateAddress(String address) = UpdateAddress;
  const factory MembershipEvent.updateComments(String comments) = UpdateComments;
  const factory MembershipEvent.updatePaidAmount(String amount) = UpdatePaidAmount;
  
  // Dropdown selections
  const factory MembershipEvent.selectMembershipType(int? membershipTypeId) = SelectMembershipType;
  const factory MembershipEvent.selectCountry(int? countryId) = SelectCountry;
  const factory MembershipEvent.selectState(int? stateId) = SelectState;
  
  // File uploads
  const factory MembershipEvent.uploadPhoto(File? photo) = UploadPhoto;
  const factory MembershipEvent.uploadPaymentSlip(File? paymentSlip) = UploadPaymentSlip;
  const factory MembershipEvent.uploadCitizenshipFront(File? citizenshipFront) = UploadCitizenshipFront;
  const factory MembershipEvent.uploadCitizenshipBack(File? citizenshipBack) = UploadCitizenshipBack;
  
  // File removal
  const factory MembershipEvent.removePhoto() = RemovePhoto;
  const factory MembershipEvent.removePaymentSlip() = RemovePaymentSlip;
  const factory MembershipEvent.removeCitizenshipFront() = RemoveCitizenshipFront;
  const factory MembershipEvent.removeCitizenshipBack() = RemoveCitizenshipBack;
  
  // Form submission
  const factory MembershipEvent.submitForm() = SubmitForm;
  
  // Form management
  const factory MembershipEvent.resetForm() = ResetForm;
  const factory MembershipEvent.nextStep() = NextStep;
  const factory MembershipEvent.previousStep() = PreviousStep;
  
  // Success state management
  const factory MembershipEvent.resetSuccessState() = ResetSuccessState;
  
  // Error handling
  const factory MembershipEvent.clearError() = ClearError;
}