// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'membership_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MembershipEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is MembershipEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'MembershipEvent()';
  }
}

/// @nodoc
class $MembershipEventCopyWith<$Res> {
  $MembershipEventCopyWith(
      MembershipEvent _, $Res Function(MembershipEvent) __);
}

/// Adds pattern-matching-related methods to [MembershipEvent].
extension MembershipEventPatterns on MembershipEvent {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(LoadInitialData value)? loadInitialData,
    TResult Function(LoadMembershipTypes value)? loadMembershipTypes,
    TResult Function(LoadCountries value)? loadCountries,
    TResult Function(LoadStates value)? loadStates,
    TResult Function(LoadUserEmail value)? loadUserEmail,
    TResult Function(UpdateFirstName value)? updateFirstName,
    TResult Function(UpdateMiddleName value)? updateMiddleName,
    TResult Function(UpdateLastName value)? updateLastName,
    TResult Function(UpdateEmail value)? updateEmail,
    TResult Function(UpdatePhone value)? updatePhone,
    TResult Function(UpdateDateOfBirth value)? updateDateOfBirth,
    TResult Function(UpdateAddress value)? updateAddress,
    TResult Function(UpdateComments value)? updateComments,
    TResult Function(UpdatePaidAmount value)? updatePaidAmount,
    TResult Function(SelectMembershipType value)? selectMembershipType,
    TResult Function(SelectCountry value)? selectCountry,
    TResult Function(SelectState value)? selectState,
    TResult Function(UploadPhoto value)? uploadPhoto,
    TResult Function(UploadPaymentSlip value)? uploadPaymentSlip,
    TResult Function(UploadCitizenshipFront value)? uploadCitizenshipFront,
    TResult Function(UploadCitizenshipBack value)? uploadCitizenshipBack,
    TResult Function(RemovePhoto value)? removePhoto,
    TResult Function(RemovePaymentSlip value)? removePaymentSlip,
    TResult Function(RemoveCitizenshipFront value)? removeCitizenshipFront,
    TResult Function(RemoveCitizenshipBack value)? removeCitizenshipBack,
    TResult Function(SubmitForm value)? submitForm,
    TResult Function(ResetForm value)? resetForm,
    TResult Function(NextStep value)? nextStep,
    TResult Function(PreviousStep value)? previousStep,
    TResult Function(ResetSuccessState value)? resetSuccessState,
    TResult Function(ClearError value)? clearError,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case LoadInitialData() when loadInitialData != null:
        return loadInitialData(_that);
      case LoadMembershipTypes() when loadMembershipTypes != null:
        return loadMembershipTypes(_that);
      case LoadCountries() when loadCountries != null:
        return loadCountries(_that);
      case LoadStates() when loadStates != null:
        return loadStates(_that);
      case LoadUserEmail() when loadUserEmail != null:
        return loadUserEmail(_that);
      case UpdateFirstName() when updateFirstName != null:
        return updateFirstName(_that);
      case UpdateMiddleName() when updateMiddleName != null:
        return updateMiddleName(_that);
      case UpdateLastName() when updateLastName != null:
        return updateLastName(_that);
      case UpdateEmail() when updateEmail != null:
        return updateEmail(_that);
      case UpdatePhone() when updatePhone != null:
        return updatePhone(_that);
      case UpdateDateOfBirth() when updateDateOfBirth != null:
        return updateDateOfBirth(_that);
      case UpdateAddress() when updateAddress != null:
        return updateAddress(_that);
      case UpdateComments() when updateComments != null:
        return updateComments(_that);
      case UpdatePaidAmount() when updatePaidAmount != null:
        return updatePaidAmount(_that);
      case SelectMembershipType() when selectMembershipType != null:
        return selectMembershipType(_that);
      case SelectCountry() when selectCountry != null:
        return selectCountry(_that);
      case SelectState() when selectState != null:
        return selectState(_that);
      case UploadPhoto() when uploadPhoto != null:
        return uploadPhoto(_that);
      case UploadPaymentSlip() when uploadPaymentSlip != null:
        return uploadPaymentSlip(_that);
      case UploadCitizenshipFront() when uploadCitizenshipFront != null:
        return uploadCitizenshipFront(_that);
      case UploadCitizenshipBack() when uploadCitizenshipBack != null:
        return uploadCitizenshipBack(_that);
      case RemovePhoto() when removePhoto != null:
        return removePhoto(_that);
      case RemovePaymentSlip() when removePaymentSlip != null:
        return removePaymentSlip(_that);
      case RemoveCitizenshipFront() when removeCitizenshipFront != null:
        return removeCitizenshipFront(_that);
      case RemoveCitizenshipBack() when removeCitizenshipBack != null:
        return removeCitizenshipBack(_that);
      case SubmitForm() when submitForm != null:
        return submitForm(_that);
      case ResetForm() when resetForm != null:
        return resetForm(_that);
      case NextStep() when nextStep != null:
        return nextStep(_that);
      case PreviousStep() when previousStep != null:
        return previousStep(_that);
      case ResetSuccessState() when resetSuccessState != null:
        return resetSuccessState(_that);
      case ClearError() when clearError != null:
        return clearError(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(LoadInitialData value) loadInitialData,
    required TResult Function(LoadMembershipTypes value) loadMembershipTypes,
    required TResult Function(LoadCountries value) loadCountries,
    required TResult Function(LoadStates value) loadStates,
    required TResult Function(LoadUserEmail value) loadUserEmail,
    required TResult Function(UpdateFirstName value) updateFirstName,
    required TResult Function(UpdateMiddleName value) updateMiddleName,
    required TResult Function(UpdateLastName value) updateLastName,
    required TResult Function(UpdateEmail value) updateEmail,
    required TResult Function(UpdatePhone value) updatePhone,
    required TResult Function(UpdateDateOfBirth value) updateDateOfBirth,
    required TResult Function(UpdateAddress value) updateAddress,
    required TResult Function(UpdateComments value) updateComments,
    required TResult Function(UpdatePaidAmount value) updatePaidAmount,
    required TResult Function(SelectMembershipType value) selectMembershipType,
    required TResult Function(SelectCountry value) selectCountry,
    required TResult Function(SelectState value) selectState,
    required TResult Function(UploadPhoto value) uploadPhoto,
    required TResult Function(UploadPaymentSlip value) uploadPaymentSlip,
    required TResult Function(UploadCitizenshipFront value)
        uploadCitizenshipFront,
    required TResult Function(UploadCitizenshipBack value)
        uploadCitizenshipBack,
    required TResult Function(RemovePhoto value) removePhoto,
    required TResult Function(RemovePaymentSlip value) removePaymentSlip,
    required TResult Function(RemoveCitizenshipFront value)
        removeCitizenshipFront,
    required TResult Function(RemoveCitizenshipBack value)
        removeCitizenshipBack,
    required TResult Function(SubmitForm value) submitForm,
    required TResult Function(ResetForm value) resetForm,
    required TResult Function(NextStep value) nextStep,
    required TResult Function(PreviousStep value) previousStep,
    required TResult Function(ResetSuccessState value) resetSuccessState,
    required TResult Function(ClearError value) clearError,
  }) {
    final _that = this;
    switch (_that) {
      case LoadInitialData():
        return loadInitialData(_that);
      case LoadMembershipTypes():
        return loadMembershipTypes(_that);
      case LoadCountries():
        return loadCountries(_that);
      case LoadStates():
        return loadStates(_that);
      case LoadUserEmail():
        return loadUserEmail(_that);
      case UpdateFirstName():
        return updateFirstName(_that);
      case UpdateMiddleName():
        return updateMiddleName(_that);
      case UpdateLastName():
        return updateLastName(_that);
      case UpdateEmail():
        return updateEmail(_that);
      case UpdatePhone():
        return updatePhone(_that);
      case UpdateDateOfBirth():
        return updateDateOfBirth(_that);
      case UpdateAddress():
        return updateAddress(_that);
      case UpdateComments():
        return updateComments(_that);
      case UpdatePaidAmount():
        return updatePaidAmount(_that);
      case SelectMembershipType():
        return selectMembershipType(_that);
      case SelectCountry():
        return selectCountry(_that);
      case SelectState():
        return selectState(_that);
      case UploadPhoto():
        return uploadPhoto(_that);
      case UploadPaymentSlip():
        return uploadPaymentSlip(_that);
      case UploadCitizenshipFront():
        return uploadCitizenshipFront(_that);
      case UploadCitizenshipBack():
        return uploadCitizenshipBack(_that);
      case RemovePhoto():
        return removePhoto(_that);
      case RemovePaymentSlip():
        return removePaymentSlip(_that);
      case RemoveCitizenshipFront():
        return removeCitizenshipFront(_that);
      case RemoveCitizenshipBack():
        return removeCitizenshipBack(_that);
      case SubmitForm():
        return submitForm(_that);
      case ResetForm():
        return resetForm(_that);
      case NextStep():
        return nextStep(_that);
      case PreviousStep():
        return previousStep(_that);
      case ResetSuccessState():
        return resetSuccessState(_that);
      case ClearError():
        return clearError(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(LoadInitialData value)? loadInitialData,
    TResult? Function(LoadMembershipTypes value)? loadMembershipTypes,
    TResult? Function(LoadCountries value)? loadCountries,
    TResult? Function(LoadStates value)? loadStates,
    TResult? Function(LoadUserEmail value)? loadUserEmail,
    TResult? Function(UpdateFirstName value)? updateFirstName,
    TResult? Function(UpdateMiddleName value)? updateMiddleName,
    TResult? Function(UpdateLastName value)? updateLastName,
    TResult? Function(UpdateEmail value)? updateEmail,
    TResult? Function(UpdatePhone value)? updatePhone,
    TResult? Function(UpdateDateOfBirth value)? updateDateOfBirth,
    TResult? Function(UpdateAddress value)? updateAddress,
    TResult? Function(UpdateComments value)? updateComments,
    TResult? Function(UpdatePaidAmount value)? updatePaidAmount,
    TResult? Function(SelectMembershipType value)? selectMembershipType,
    TResult? Function(SelectCountry value)? selectCountry,
    TResult? Function(SelectState value)? selectState,
    TResult? Function(UploadPhoto value)? uploadPhoto,
    TResult? Function(UploadPaymentSlip value)? uploadPaymentSlip,
    TResult? Function(UploadCitizenshipFront value)? uploadCitizenshipFront,
    TResult? Function(UploadCitizenshipBack value)? uploadCitizenshipBack,
    TResult? Function(RemovePhoto value)? removePhoto,
    TResult? Function(RemovePaymentSlip value)? removePaymentSlip,
    TResult? Function(RemoveCitizenshipFront value)? removeCitizenshipFront,
    TResult? Function(RemoveCitizenshipBack value)? removeCitizenshipBack,
    TResult? Function(SubmitForm value)? submitForm,
    TResult? Function(ResetForm value)? resetForm,
    TResult? Function(NextStep value)? nextStep,
    TResult? Function(PreviousStep value)? previousStep,
    TResult? Function(ResetSuccessState value)? resetSuccessState,
    TResult? Function(ClearError value)? clearError,
  }) {
    final _that = this;
    switch (_that) {
      case LoadInitialData() when loadInitialData != null:
        return loadInitialData(_that);
      case LoadMembershipTypes() when loadMembershipTypes != null:
        return loadMembershipTypes(_that);
      case LoadCountries() when loadCountries != null:
        return loadCountries(_that);
      case LoadStates() when loadStates != null:
        return loadStates(_that);
      case LoadUserEmail() when loadUserEmail != null:
        return loadUserEmail(_that);
      case UpdateFirstName() when updateFirstName != null:
        return updateFirstName(_that);
      case UpdateMiddleName() when updateMiddleName != null:
        return updateMiddleName(_that);
      case UpdateLastName() when updateLastName != null:
        return updateLastName(_that);
      case UpdateEmail() when updateEmail != null:
        return updateEmail(_that);
      case UpdatePhone() when updatePhone != null:
        return updatePhone(_that);
      case UpdateDateOfBirth() when updateDateOfBirth != null:
        return updateDateOfBirth(_that);
      case UpdateAddress() when updateAddress != null:
        return updateAddress(_that);
      case UpdateComments() when updateComments != null:
        return updateComments(_that);
      case UpdatePaidAmount() when updatePaidAmount != null:
        return updatePaidAmount(_that);
      case SelectMembershipType() when selectMembershipType != null:
        return selectMembershipType(_that);
      case SelectCountry() when selectCountry != null:
        return selectCountry(_that);
      case SelectState() when selectState != null:
        return selectState(_that);
      case UploadPhoto() when uploadPhoto != null:
        return uploadPhoto(_that);
      case UploadPaymentSlip() when uploadPaymentSlip != null:
        return uploadPaymentSlip(_that);
      case UploadCitizenshipFront() when uploadCitizenshipFront != null:
        return uploadCitizenshipFront(_that);
      case UploadCitizenshipBack() when uploadCitizenshipBack != null:
        return uploadCitizenshipBack(_that);
      case RemovePhoto() when removePhoto != null:
        return removePhoto(_that);
      case RemovePaymentSlip() when removePaymentSlip != null:
        return removePaymentSlip(_that);
      case RemoveCitizenshipFront() when removeCitizenshipFront != null:
        return removeCitizenshipFront(_that);
      case RemoveCitizenshipBack() when removeCitizenshipBack != null:
        return removeCitizenshipBack(_that);
      case SubmitForm() when submitForm != null:
        return submitForm(_that);
      case ResetForm() when resetForm != null:
        return resetForm(_that);
      case NextStep() when nextStep != null:
        return nextStep(_that);
      case PreviousStep() when previousStep != null:
        return previousStep(_that);
      case ResetSuccessState() when resetSuccessState != null:
        return resetSuccessState(_that);
      case ClearError() when clearError != null:
        return clearError(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? loadInitialData,
    TResult Function()? loadMembershipTypes,
    TResult Function()? loadCountries,
    TResult Function(int countryId)? loadStates,
    TResult Function()? loadUserEmail,
    TResult Function(String firstName)? updateFirstName,
    TResult Function(String middleName)? updateMiddleName,
    TResult Function(String lastName)? updateLastName,
    TResult Function(String email)? updateEmail,
    TResult Function(String phone)? updatePhone,
    TResult Function(String dob)? updateDateOfBirth,
    TResult Function(String address)? updateAddress,
    TResult Function(String comments)? updateComments,
    TResult Function(String amount)? updatePaidAmount,
    TResult Function(int? membershipTypeId)? selectMembershipType,
    TResult Function(int? countryId)? selectCountry,
    TResult Function(int? stateId)? selectState,
    TResult Function(File? photo)? uploadPhoto,
    TResult Function(File? paymentSlip)? uploadPaymentSlip,
    TResult Function(File? citizenshipFront)? uploadCitizenshipFront,
    TResult Function(File? citizenshipBack)? uploadCitizenshipBack,
    TResult Function()? removePhoto,
    TResult Function()? removePaymentSlip,
    TResult Function()? removeCitizenshipFront,
    TResult Function()? removeCitizenshipBack,
    TResult Function()? submitForm,
    TResult Function()? resetForm,
    TResult Function()? nextStep,
    TResult Function()? previousStep,
    TResult Function()? resetSuccessState,
    TResult Function()? clearError,
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case LoadInitialData() when loadInitialData != null:
        return loadInitialData();
      case LoadMembershipTypes() when loadMembershipTypes != null:
        return loadMembershipTypes();
      case LoadCountries() when loadCountries != null:
        return loadCountries();
      case LoadStates() when loadStates != null:
        return loadStates(_that.countryId);
      case LoadUserEmail() when loadUserEmail != null:
        return loadUserEmail();
      case UpdateFirstName() when updateFirstName != null:
        return updateFirstName(_that.firstName);
      case UpdateMiddleName() when updateMiddleName != null:
        return updateMiddleName(_that.middleName);
      case UpdateLastName() when updateLastName != null:
        return updateLastName(_that.lastName);
      case UpdateEmail() when updateEmail != null:
        return updateEmail(_that.email);
      case UpdatePhone() when updatePhone != null:
        return updatePhone(_that.phone);
      case UpdateDateOfBirth() when updateDateOfBirth != null:
        return updateDateOfBirth(_that.dob);
      case UpdateAddress() when updateAddress != null:
        return updateAddress(_that.address);
      case UpdateComments() when updateComments != null:
        return updateComments(_that.comments);
      case UpdatePaidAmount() when updatePaidAmount != null:
        return updatePaidAmount(_that.amount);
      case SelectMembershipType() when selectMembershipType != null:
        return selectMembershipType(_that.membershipTypeId);
      case SelectCountry() when selectCountry != null:
        return selectCountry(_that.countryId);
      case SelectState() when selectState != null:
        return selectState(_that.stateId);
      case UploadPhoto() when uploadPhoto != null:
        return uploadPhoto(_that.photo);
      case UploadPaymentSlip() when uploadPaymentSlip != null:
        return uploadPaymentSlip(_that.paymentSlip);
      case UploadCitizenshipFront() when uploadCitizenshipFront != null:
        return uploadCitizenshipFront(_that.citizenshipFront);
      case UploadCitizenshipBack() when uploadCitizenshipBack != null:
        return uploadCitizenshipBack(_that.citizenshipBack);
      case RemovePhoto() when removePhoto != null:
        return removePhoto();
      case RemovePaymentSlip() when removePaymentSlip != null:
        return removePaymentSlip();
      case RemoveCitizenshipFront() when removeCitizenshipFront != null:
        return removeCitizenshipFront();
      case RemoveCitizenshipBack() when removeCitizenshipBack != null:
        return removeCitizenshipBack();
      case SubmitForm() when submitForm != null:
        return submitForm();
      case ResetForm() when resetForm != null:
        return resetForm();
      case NextStep() when nextStep != null:
        return nextStep();
      case PreviousStep() when previousStep != null:
        return previousStep();
      case ResetSuccessState() when resetSuccessState != null:
        return resetSuccessState();
      case ClearError() when clearError != null:
        return clearError();
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() loadInitialData,
    required TResult Function() loadMembershipTypes,
    required TResult Function() loadCountries,
    required TResult Function(int countryId) loadStates,
    required TResult Function() loadUserEmail,
    required TResult Function(String firstName) updateFirstName,
    required TResult Function(String middleName) updateMiddleName,
    required TResult Function(String lastName) updateLastName,
    required TResult Function(String email) updateEmail,
    required TResult Function(String phone) updatePhone,
    required TResult Function(String dob) updateDateOfBirth,
    required TResult Function(String address) updateAddress,
    required TResult Function(String comments) updateComments,
    required TResult Function(String amount) updatePaidAmount,
    required TResult Function(int? membershipTypeId) selectMembershipType,
    required TResult Function(int? countryId) selectCountry,
    required TResult Function(int? stateId) selectState,
    required TResult Function(File? photo) uploadPhoto,
    required TResult Function(File? paymentSlip) uploadPaymentSlip,
    required TResult Function(File? citizenshipFront) uploadCitizenshipFront,
    required TResult Function(File? citizenshipBack) uploadCitizenshipBack,
    required TResult Function() removePhoto,
    required TResult Function() removePaymentSlip,
    required TResult Function() removeCitizenshipFront,
    required TResult Function() removeCitizenshipBack,
    required TResult Function() submitForm,
    required TResult Function() resetForm,
    required TResult Function() nextStep,
    required TResult Function() previousStep,
    required TResult Function() resetSuccessState,
    required TResult Function() clearError,
  }) {
    final _that = this;
    switch (_that) {
      case LoadInitialData():
        return loadInitialData();
      case LoadMembershipTypes():
        return loadMembershipTypes();
      case LoadCountries():
        return loadCountries();
      case LoadStates():
        return loadStates(_that.countryId);
      case LoadUserEmail():
        return loadUserEmail();
      case UpdateFirstName():
        return updateFirstName(_that.firstName);
      case UpdateMiddleName():
        return updateMiddleName(_that.middleName);
      case UpdateLastName():
        return updateLastName(_that.lastName);
      case UpdateEmail():
        return updateEmail(_that.email);
      case UpdatePhone():
        return updatePhone(_that.phone);
      case UpdateDateOfBirth():
        return updateDateOfBirth(_that.dob);
      case UpdateAddress():
        return updateAddress(_that.address);
      case UpdateComments():
        return updateComments(_that.comments);
      case UpdatePaidAmount():
        return updatePaidAmount(_that.amount);
      case SelectMembershipType():
        return selectMembershipType(_that.membershipTypeId);
      case SelectCountry():
        return selectCountry(_that.countryId);
      case SelectState():
        return selectState(_that.stateId);
      case UploadPhoto():
        return uploadPhoto(_that.photo);
      case UploadPaymentSlip():
        return uploadPaymentSlip(_that.paymentSlip);
      case UploadCitizenshipFront():
        return uploadCitizenshipFront(_that.citizenshipFront);
      case UploadCitizenshipBack():
        return uploadCitizenshipBack(_that.citizenshipBack);
      case RemovePhoto():
        return removePhoto();
      case RemovePaymentSlip():
        return removePaymentSlip();
      case RemoveCitizenshipFront():
        return removeCitizenshipFront();
      case RemoveCitizenshipBack():
        return removeCitizenshipBack();
      case SubmitForm():
        return submitForm();
      case ResetForm():
        return resetForm();
      case NextStep():
        return nextStep();
      case PreviousStep():
        return previousStep();
      case ResetSuccessState():
        return resetSuccessState();
      case ClearError():
        return clearError();
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? loadInitialData,
    TResult? Function()? loadMembershipTypes,
    TResult? Function()? loadCountries,
    TResult? Function(int countryId)? loadStates,
    TResult? Function()? loadUserEmail,
    TResult? Function(String firstName)? updateFirstName,
    TResult? Function(String middleName)? updateMiddleName,
    TResult? Function(String lastName)? updateLastName,
    TResult? Function(String email)? updateEmail,
    TResult? Function(String phone)? updatePhone,
    TResult? Function(String dob)? updateDateOfBirth,
    TResult? Function(String address)? updateAddress,
    TResult? Function(String comments)? updateComments,
    TResult? Function(String amount)? updatePaidAmount,
    TResult? Function(int? membershipTypeId)? selectMembershipType,
    TResult? Function(int? countryId)? selectCountry,
    TResult? Function(int? stateId)? selectState,
    TResult? Function(File? photo)? uploadPhoto,
    TResult? Function(File? paymentSlip)? uploadPaymentSlip,
    TResult? Function(File? citizenshipFront)? uploadCitizenshipFront,
    TResult? Function(File? citizenshipBack)? uploadCitizenshipBack,
    TResult? Function()? removePhoto,
    TResult? Function()? removePaymentSlip,
    TResult? Function()? removeCitizenshipFront,
    TResult? Function()? removeCitizenshipBack,
    TResult? Function()? submitForm,
    TResult? Function()? resetForm,
    TResult? Function()? nextStep,
    TResult? Function()? previousStep,
    TResult? Function()? resetSuccessState,
    TResult? Function()? clearError,
  }) {
    final _that = this;
    switch (_that) {
      case LoadInitialData() when loadInitialData != null:
        return loadInitialData();
      case LoadMembershipTypes() when loadMembershipTypes != null:
        return loadMembershipTypes();
      case LoadCountries() when loadCountries != null:
        return loadCountries();
      case LoadStates() when loadStates != null:
        return loadStates(_that.countryId);
      case LoadUserEmail() when loadUserEmail != null:
        return loadUserEmail();
      case UpdateFirstName() when updateFirstName != null:
        return updateFirstName(_that.firstName);
      case UpdateMiddleName() when updateMiddleName != null:
        return updateMiddleName(_that.middleName);
      case UpdateLastName() when updateLastName != null:
        return updateLastName(_that.lastName);
      case UpdateEmail() when updateEmail != null:
        return updateEmail(_that.email);
      case UpdatePhone() when updatePhone != null:
        return updatePhone(_that.phone);
      case UpdateDateOfBirth() when updateDateOfBirth != null:
        return updateDateOfBirth(_that.dob);
      case UpdateAddress() when updateAddress != null:
        return updateAddress(_that.address);
      case UpdateComments() when updateComments != null:
        return updateComments(_that.comments);
      case UpdatePaidAmount() when updatePaidAmount != null:
        return updatePaidAmount(_that.amount);
      case SelectMembershipType() when selectMembershipType != null:
        return selectMembershipType(_that.membershipTypeId);
      case SelectCountry() when selectCountry != null:
        return selectCountry(_that.countryId);
      case SelectState() when selectState != null:
        return selectState(_that.stateId);
      case UploadPhoto() when uploadPhoto != null:
        return uploadPhoto(_that.photo);
      case UploadPaymentSlip() when uploadPaymentSlip != null:
        return uploadPaymentSlip(_that.paymentSlip);
      case UploadCitizenshipFront() when uploadCitizenshipFront != null:
        return uploadCitizenshipFront(_that.citizenshipFront);
      case UploadCitizenshipBack() when uploadCitizenshipBack != null:
        return uploadCitizenshipBack(_that.citizenshipBack);
      case RemovePhoto() when removePhoto != null:
        return removePhoto();
      case RemovePaymentSlip() when removePaymentSlip != null:
        return removePaymentSlip();
      case RemoveCitizenshipFront() when removeCitizenshipFront != null:
        return removeCitizenshipFront();
      case RemoveCitizenshipBack() when removeCitizenshipBack != null:
        return removeCitizenshipBack();
      case SubmitForm() when submitForm != null:
        return submitForm();
      case ResetForm() when resetForm != null:
        return resetForm();
      case NextStep() when nextStep != null:
        return nextStep();
      case PreviousStep() when previousStep != null:
        return previousStep();
      case ResetSuccessState() when resetSuccessState != null:
        return resetSuccessState();
      case ClearError() when clearError != null:
        return clearError();
      case _:
        return null;
    }
  }
}

/// @nodoc

class LoadInitialData implements MembershipEvent {
  const LoadInitialData();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is LoadInitialData);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'MembershipEvent.loadInitialData()';
  }
}

/// @nodoc

class LoadMembershipTypes implements MembershipEvent {
  const LoadMembershipTypes();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is LoadMembershipTypes);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'MembershipEvent.loadMembershipTypes()';
  }
}

/// @nodoc

class LoadCountries implements MembershipEvent {
  const LoadCountries();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is LoadCountries);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'MembershipEvent.loadCountries()';
  }
}

/// @nodoc

class LoadStates implements MembershipEvent {
  const LoadStates(this.countryId);

  final int countryId;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $LoadStatesCopyWith<LoadStates> get copyWith =>
      _$LoadStatesCopyWithImpl<LoadStates>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LoadStates &&
            (identical(other.countryId, countryId) ||
                other.countryId == countryId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, countryId);

  @override
  String toString() {
    return 'MembershipEvent.loadStates(countryId: $countryId)';
  }
}

/// @nodoc
abstract mixin class $LoadStatesCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $LoadStatesCopyWith(
          LoadStates value, $Res Function(LoadStates) _then) =
      _$LoadStatesCopyWithImpl;
  @useResult
  $Res call({int countryId});
}

/// @nodoc
class _$LoadStatesCopyWithImpl<$Res> implements $LoadStatesCopyWith<$Res> {
  _$LoadStatesCopyWithImpl(this._self, this._then);

  final LoadStates _self;
  final $Res Function(LoadStates) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? countryId = null,
  }) {
    return _then(LoadStates(
      null == countryId
          ? _self.countryId
          : countryId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class LoadUserEmail implements MembershipEvent {
  const LoadUserEmail();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is LoadUserEmail);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'MembershipEvent.loadUserEmail()';
  }
}

/// @nodoc

class UpdateFirstName implements MembershipEvent {
  const UpdateFirstName(this.firstName);

  final String firstName;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdateFirstNameCopyWith<UpdateFirstName> get copyWith =>
      _$UpdateFirstNameCopyWithImpl<UpdateFirstName>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdateFirstName &&
            (identical(other.firstName, firstName) ||
                other.firstName == firstName));
  }

  @override
  int get hashCode => Object.hash(runtimeType, firstName);

  @override
  String toString() {
    return 'MembershipEvent.updateFirstName(firstName: $firstName)';
  }
}

/// @nodoc
abstract mixin class $UpdateFirstNameCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $UpdateFirstNameCopyWith(
          UpdateFirstName value, $Res Function(UpdateFirstName) _then) =
      _$UpdateFirstNameCopyWithImpl;
  @useResult
  $Res call({String firstName});
}

/// @nodoc
class _$UpdateFirstNameCopyWithImpl<$Res>
    implements $UpdateFirstNameCopyWith<$Res> {
  _$UpdateFirstNameCopyWithImpl(this._self, this._then);

  final UpdateFirstName _self;
  final $Res Function(UpdateFirstName) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? firstName = null,
  }) {
    return _then(UpdateFirstName(
      null == firstName
          ? _self.firstName
          : firstName // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class UpdateMiddleName implements MembershipEvent {
  const UpdateMiddleName(this.middleName);

  final String middleName;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdateMiddleNameCopyWith<UpdateMiddleName> get copyWith =>
      _$UpdateMiddleNameCopyWithImpl<UpdateMiddleName>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdateMiddleName &&
            (identical(other.middleName, middleName) ||
                other.middleName == middleName));
  }

  @override
  int get hashCode => Object.hash(runtimeType, middleName);

  @override
  String toString() {
    return 'MembershipEvent.updateMiddleName(middleName: $middleName)';
  }
}

/// @nodoc
abstract mixin class $UpdateMiddleNameCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $UpdateMiddleNameCopyWith(
          UpdateMiddleName value, $Res Function(UpdateMiddleName) _then) =
      _$UpdateMiddleNameCopyWithImpl;
  @useResult
  $Res call({String middleName});
}

/// @nodoc
class _$UpdateMiddleNameCopyWithImpl<$Res>
    implements $UpdateMiddleNameCopyWith<$Res> {
  _$UpdateMiddleNameCopyWithImpl(this._self, this._then);

  final UpdateMiddleName _self;
  final $Res Function(UpdateMiddleName) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? middleName = null,
  }) {
    return _then(UpdateMiddleName(
      null == middleName
          ? _self.middleName
          : middleName // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class UpdateLastName implements MembershipEvent {
  const UpdateLastName(this.lastName);

  final String lastName;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdateLastNameCopyWith<UpdateLastName> get copyWith =>
      _$UpdateLastNameCopyWithImpl<UpdateLastName>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdateLastName &&
            (identical(other.lastName, lastName) ||
                other.lastName == lastName));
  }

  @override
  int get hashCode => Object.hash(runtimeType, lastName);

  @override
  String toString() {
    return 'MembershipEvent.updateLastName(lastName: $lastName)';
  }
}

/// @nodoc
abstract mixin class $UpdateLastNameCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $UpdateLastNameCopyWith(
          UpdateLastName value, $Res Function(UpdateLastName) _then) =
      _$UpdateLastNameCopyWithImpl;
  @useResult
  $Res call({String lastName});
}

/// @nodoc
class _$UpdateLastNameCopyWithImpl<$Res>
    implements $UpdateLastNameCopyWith<$Res> {
  _$UpdateLastNameCopyWithImpl(this._self, this._then);

  final UpdateLastName _self;
  final $Res Function(UpdateLastName) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? lastName = null,
  }) {
    return _then(UpdateLastName(
      null == lastName
          ? _self.lastName
          : lastName // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class UpdateEmail implements MembershipEvent {
  const UpdateEmail(this.email);

  final String email;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdateEmailCopyWith<UpdateEmail> get copyWith =>
      _$UpdateEmailCopyWithImpl<UpdateEmail>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdateEmail &&
            (identical(other.email, email) || other.email == email));
  }

  @override
  int get hashCode => Object.hash(runtimeType, email);

  @override
  String toString() {
    return 'MembershipEvent.updateEmail(email: $email)';
  }
}

/// @nodoc
abstract mixin class $UpdateEmailCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $UpdateEmailCopyWith(
          UpdateEmail value, $Res Function(UpdateEmail) _then) =
      _$UpdateEmailCopyWithImpl;
  @useResult
  $Res call({String email});
}

/// @nodoc
class _$UpdateEmailCopyWithImpl<$Res> implements $UpdateEmailCopyWith<$Res> {
  _$UpdateEmailCopyWithImpl(this._self, this._then);

  final UpdateEmail _self;
  final $Res Function(UpdateEmail) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? email = null,
  }) {
    return _then(UpdateEmail(
      null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class UpdatePhone implements MembershipEvent {
  const UpdatePhone(this.phone);

  final String phone;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdatePhoneCopyWith<UpdatePhone> get copyWith =>
      _$UpdatePhoneCopyWithImpl<UpdatePhone>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdatePhone &&
            (identical(other.phone, phone) || other.phone == phone));
  }

  @override
  int get hashCode => Object.hash(runtimeType, phone);

  @override
  String toString() {
    return 'MembershipEvent.updatePhone(phone: $phone)';
  }
}

/// @nodoc
abstract mixin class $UpdatePhoneCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $UpdatePhoneCopyWith(
          UpdatePhone value, $Res Function(UpdatePhone) _then) =
      _$UpdatePhoneCopyWithImpl;
  @useResult
  $Res call({String phone});
}

/// @nodoc
class _$UpdatePhoneCopyWithImpl<$Res> implements $UpdatePhoneCopyWith<$Res> {
  _$UpdatePhoneCopyWithImpl(this._self, this._then);

  final UpdatePhone _self;
  final $Res Function(UpdatePhone) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? phone = null,
  }) {
    return _then(UpdatePhone(
      null == phone
          ? _self.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class UpdateDateOfBirth implements MembershipEvent {
  const UpdateDateOfBirth(this.dob);

  final String dob;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdateDateOfBirthCopyWith<UpdateDateOfBirth> get copyWith =>
      _$UpdateDateOfBirthCopyWithImpl<UpdateDateOfBirth>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdateDateOfBirth &&
            (identical(other.dob, dob) || other.dob == dob));
  }

  @override
  int get hashCode => Object.hash(runtimeType, dob);

  @override
  String toString() {
    return 'MembershipEvent.updateDateOfBirth(dob: $dob)';
  }
}

/// @nodoc
abstract mixin class $UpdateDateOfBirthCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $UpdateDateOfBirthCopyWith(
          UpdateDateOfBirth value, $Res Function(UpdateDateOfBirth) _then) =
      _$UpdateDateOfBirthCopyWithImpl;
  @useResult
  $Res call({String dob});
}

/// @nodoc
class _$UpdateDateOfBirthCopyWithImpl<$Res>
    implements $UpdateDateOfBirthCopyWith<$Res> {
  _$UpdateDateOfBirthCopyWithImpl(this._self, this._then);

  final UpdateDateOfBirth _self;
  final $Res Function(UpdateDateOfBirth) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? dob = null,
  }) {
    return _then(UpdateDateOfBirth(
      null == dob
          ? _self.dob
          : dob // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class UpdateAddress implements MembershipEvent {
  const UpdateAddress(this.address);

  final String address;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdateAddressCopyWith<UpdateAddress> get copyWith =>
      _$UpdateAddressCopyWithImpl<UpdateAddress>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdateAddress &&
            (identical(other.address, address) || other.address == address));
  }

  @override
  int get hashCode => Object.hash(runtimeType, address);

  @override
  String toString() {
    return 'MembershipEvent.updateAddress(address: $address)';
  }
}

/// @nodoc
abstract mixin class $UpdateAddressCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $UpdateAddressCopyWith(
          UpdateAddress value, $Res Function(UpdateAddress) _then) =
      _$UpdateAddressCopyWithImpl;
  @useResult
  $Res call({String address});
}

/// @nodoc
class _$UpdateAddressCopyWithImpl<$Res>
    implements $UpdateAddressCopyWith<$Res> {
  _$UpdateAddressCopyWithImpl(this._self, this._then);

  final UpdateAddress _self;
  final $Res Function(UpdateAddress) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? address = null,
  }) {
    return _then(UpdateAddress(
      null == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class UpdateComments implements MembershipEvent {
  const UpdateComments(this.comments);

  final String comments;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdateCommentsCopyWith<UpdateComments> get copyWith =>
      _$UpdateCommentsCopyWithImpl<UpdateComments>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdateComments &&
            (identical(other.comments, comments) ||
                other.comments == comments));
  }

  @override
  int get hashCode => Object.hash(runtimeType, comments);

  @override
  String toString() {
    return 'MembershipEvent.updateComments(comments: $comments)';
  }
}

/// @nodoc
abstract mixin class $UpdateCommentsCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $UpdateCommentsCopyWith(
          UpdateComments value, $Res Function(UpdateComments) _then) =
      _$UpdateCommentsCopyWithImpl;
  @useResult
  $Res call({String comments});
}

/// @nodoc
class _$UpdateCommentsCopyWithImpl<$Res>
    implements $UpdateCommentsCopyWith<$Res> {
  _$UpdateCommentsCopyWithImpl(this._self, this._then);

  final UpdateComments _self;
  final $Res Function(UpdateComments) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? comments = null,
  }) {
    return _then(UpdateComments(
      null == comments
          ? _self.comments
          : comments // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class UpdatePaidAmount implements MembershipEvent {
  const UpdatePaidAmount(this.amount);

  final String amount;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdatePaidAmountCopyWith<UpdatePaidAmount> get copyWith =>
      _$UpdatePaidAmountCopyWithImpl<UpdatePaidAmount>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdatePaidAmount &&
            (identical(other.amount, amount) || other.amount == amount));
  }

  @override
  int get hashCode => Object.hash(runtimeType, amount);

  @override
  String toString() {
    return 'MembershipEvent.updatePaidAmount(amount: $amount)';
  }
}

/// @nodoc
abstract mixin class $UpdatePaidAmountCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $UpdatePaidAmountCopyWith(
          UpdatePaidAmount value, $Res Function(UpdatePaidAmount) _then) =
      _$UpdatePaidAmountCopyWithImpl;
  @useResult
  $Res call({String amount});
}

/// @nodoc
class _$UpdatePaidAmountCopyWithImpl<$Res>
    implements $UpdatePaidAmountCopyWith<$Res> {
  _$UpdatePaidAmountCopyWithImpl(this._self, this._then);

  final UpdatePaidAmount _self;
  final $Res Function(UpdatePaidAmount) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? amount = null,
  }) {
    return _then(UpdatePaidAmount(
      null == amount
          ? _self.amount
          : amount // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class SelectMembershipType implements MembershipEvent {
  const SelectMembershipType(this.membershipTypeId);

  final int? membershipTypeId;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SelectMembershipTypeCopyWith<SelectMembershipType> get copyWith =>
      _$SelectMembershipTypeCopyWithImpl<SelectMembershipType>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SelectMembershipType &&
            (identical(other.membershipTypeId, membershipTypeId) ||
                other.membershipTypeId == membershipTypeId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, membershipTypeId);

  @override
  String toString() {
    return 'MembershipEvent.selectMembershipType(membershipTypeId: $membershipTypeId)';
  }
}

/// @nodoc
abstract mixin class $SelectMembershipTypeCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $SelectMembershipTypeCopyWith(SelectMembershipType value,
          $Res Function(SelectMembershipType) _then) =
      _$SelectMembershipTypeCopyWithImpl;
  @useResult
  $Res call({int? membershipTypeId});
}

/// @nodoc
class _$SelectMembershipTypeCopyWithImpl<$Res>
    implements $SelectMembershipTypeCopyWith<$Res> {
  _$SelectMembershipTypeCopyWithImpl(this._self, this._then);

  final SelectMembershipType _self;
  final $Res Function(SelectMembershipType) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? membershipTypeId = freezed,
  }) {
    return _then(SelectMembershipType(
      freezed == membershipTypeId
          ? _self.membershipTypeId
          : membershipTypeId // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc

class SelectCountry implements MembershipEvent {
  const SelectCountry(this.countryId);

  final int? countryId;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SelectCountryCopyWith<SelectCountry> get copyWith =>
      _$SelectCountryCopyWithImpl<SelectCountry>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SelectCountry &&
            (identical(other.countryId, countryId) ||
                other.countryId == countryId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, countryId);

  @override
  String toString() {
    return 'MembershipEvent.selectCountry(countryId: $countryId)';
  }
}

/// @nodoc
abstract mixin class $SelectCountryCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $SelectCountryCopyWith(
          SelectCountry value, $Res Function(SelectCountry) _then) =
      _$SelectCountryCopyWithImpl;
  @useResult
  $Res call({int? countryId});
}

/// @nodoc
class _$SelectCountryCopyWithImpl<$Res>
    implements $SelectCountryCopyWith<$Res> {
  _$SelectCountryCopyWithImpl(this._self, this._then);

  final SelectCountry _self;
  final $Res Function(SelectCountry) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? countryId = freezed,
  }) {
    return _then(SelectCountry(
      freezed == countryId
          ? _self.countryId
          : countryId // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc

class SelectState implements MembershipEvent {
  const SelectState(this.stateId);

  final int? stateId;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SelectStateCopyWith<SelectState> get copyWith =>
      _$SelectStateCopyWithImpl<SelectState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SelectState &&
            (identical(other.stateId, stateId) || other.stateId == stateId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, stateId);

  @override
  String toString() {
    return 'MembershipEvent.selectState(stateId: $stateId)';
  }
}

/// @nodoc
abstract mixin class $SelectStateCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $SelectStateCopyWith(
          SelectState value, $Res Function(SelectState) _then) =
      _$SelectStateCopyWithImpl;
  @useResult
  $Res call({int? stateId});
}

/// @nodoc
class _$SelectStateCopyWithImpl<$Res> implements $SelectStateCopyWith<$Res> {
  _$SelectStateCopyWithImpl(this._self, this._then);

  final SelectState _self;
  final $Res Function(SelectState) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? stateId = freezed,
  }) {
    return _then(SelectState(
      freezed == stateId
          ? _self.stateId
          : stateId // ignore: cast_nullable_to_non_nullable
              as int?,
    ));
  }
}

/// @nodoc

class UploadPhoto implements MembershipEvent {
  const UploadPhoto(this.photo);

  final File? photo;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UploadPhotoCopyWith<UploadPhoto> get copyWith =>
      _$UploadPhotoCopyWithImpl<UploadPhoto>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UploadPhoto &&
            (identical(other.photo, photo) || other.photo == photo));
  }

  @override
  int get hashCode => Object.hash(runtimeType, photo);

  @override
  String toString() {
    return 'MembershipEvent.uploadPhoto(photo: $photo)';
  }
}

/// @nodoc
abstract mixin class $UploadPhotoCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $UploadPhotoCopyWith(
          UploadPhoto value, $Res Function(UploadPhoto) _then) =
      _$UploadPhotoCopyWithImpl;
  @useResult
  $Res call({File? photo});
}

/// @nodoc
class _$UploadPhotoCopyWithImpl<$Res> implements $UploadPhotoCopyWith<$Res> {
  _$UploadPhotoCopyWithImpl(this._self, this._then);

  final UploadPhoto _self;
  final $Res Function(UploadPhoto) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? photo = freezed,
  }) {
    return _then(UploadPhoto(
      freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as File?,
    ));
  }
}

/// @nodoc

class UploadPaymentSlip implements MembershipEvent {
  const UploadPaymentSlip(this.paymentSlip);

  final File? paymentSlip;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UploadPaymentSlipCopyWith<UploadPaymentSlip> get copyWith =>
      _$UploadPaymentSlipCopyWithImpl<UploadPaymentSlip>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UploadPaymentSlip &&
            (identical(other.paymentSlip, paymentSlip) ||
                other.paymentSlip == paymentSlip));
  }

  @override
  int get hashCode => Object.hash(runtimeType, paymentSlip);

  @override
  String toString() {
    return 'MembershipEvent.uploadPaymentSlip(paymentSlip: $paymentSlip)';
  }
}

/// @nodoc
abstract mixin class $UploadPaymentSlipCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $UploadPaymentSlipCopyWith(
          UploadPaymentSlip value, $Res Function(UploadPaymentSlip) _then) =
      _$UploadPaymentSlipCopyWithImpl;
  @useResult
  $Res call({File? paymentSlip});
}

/// @nodoc
class _$UploadPaymentSlipCopyWithImpl<$Res>
    implements $UploadPaymentSlipCopyWith<$Res> {
  _$UploadPaymentSlipCopyWithImpl(this._self, this._then);

  final UploadPaymentSlip _self;
  final $Res Function(UploadPaymentSlip) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? paymentSlip = freezed,
  }) {
    return _then(UploadPaymentSlip(
      freezed == paymentSlip
          ? _self.paymentSlip
          : paymentSlip // ignore: cast_nullable_to_non_nullable
              as File?,
    ));
  }
}

/// @nodoc

class UploadCitizenshipFront implements MembershipEvent {
  const UploadCitizenshipFront(this.citizenshipFront);

  final File? citizenshipFront;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UploadCitizenshipFrontCopyWith<UploadCitizenshipFront> get copyWith =>
      _$UploadCitizenshipFrontCopyWithImpl<UploadCitizenshipFront>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UploadCitizenshipFront &&
            (identical(other.citizenshipFront, citizenshipFront) ||
                other.citizenshipFront == citizenshipFront));
  }

  @override
  int get hashCode => Object.hash(runtimeType, citizenshipFront);

  @override
  String toString() {
    return 'MembershipEvent.uploadCitizenshipFront(citizenshipFront: $citizenshipFront)';
  }
}

/// @nodoc
abstract mixin class $UploadCitizenshipFrontCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $UploadCitizenshipFrontCopyWith(UploadCitizenshipFront value,
          $Res Function(UploadCitizenshipFront) _then) =
      _$UploadCitizenshipFrontCopyWithImpl;
  @useResult
  $Res call({File? citizenshipFront});
}

/// @nodoc
class _$UploadCitizenshipFrontCopyWithImpl<$Res>
    implements $UploadCitizenshipFrontCopyWith<$Res> {
  _$UploadCitizenshipFrontCopyWithImpl(this._self, this._then);

  final UploadCitizenshipFront _self;
  final $Res Function(UploadCitizenshipFront) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? citizenshipFront = freezed,
  }) {
    return _then(UploadCitizenshipFront(
      freezed == citizenshipFront
          ? _self.citizenshipFront
          : citizenshipFront // ignore: cast_nullable_to_non_nullable
              as File?,
    ));
  }
}

/// @nodoc

class UploadCitizenshipBack implements MembershipEvent {
  const UploadCitizenshipBack(this.citizenshipBack);

  final File? citizenshipBack;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UploadCitizenshipBackCopyWith<UploadCitizenshipBack> get copyWith =>
      _$UploadCitizenshipBackCopyWithImpl<UploadCitizenshipBack>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UploadCitizenshipBack &&
            (identical(other.citizenshipBack, citizenshipBack) ||
                other.citizenshipBack == citizenshipBack));
  }

  @override
  int get hashCode => Object.hash(runtimeType, citizenshipBack);

  @override
  String toString() {
    return 'MembershipEvent.uploadCitizenshipBack(citizenshipBack: $citizenshipBack)';
  }
}

/// @nodoc
abstract mixin class $UploadCitizenshipBackCopyWith<$Res>
    implements $MembershipEventCopyWith<$Res> {
  factory $UploadCitizenshipBackCopyWith(UploadCitizenshipBack value,
          $Res Function(UploadCitizenshipBack) _then) =
      _$UploadCitizenshipBackCopyWithImpl;
  @useResult
  $Res call({File? citizenshipBack});
}

/// @nodoc
class _$UploadCitizenshipBackCopyWithImpl<$Res>
    implements $UploadCitizenshipBackCopyWith<$Res> {
  _$UploadCitizenshipBackCopyWithImpl(this._self, this._then);

  final UploadCitizenshipBack _self;
  final $Res Function(UploadCitizenshipBack) _then;

  /// Create a copy of MembershipEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? citizenshipBack = freezed,
  }) {
    return _then(UploadCitizenshipBack(
      freezed == citizenshipBack
          ? _self.citizenshipBack
          : citizenshipBack // ignore: cast_nullable_to_non_nullable
              as File?,
    ));
  }
}

/// @nodoc

class RemovePhoto implements MembershipEvent {
  const RemovePhoto();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is RemovePhoto);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'MembershipEvent.removePhoto()';
  }
}

/// @nodoc

class RemovePaymentSlip implements MembershipEvent {
  const RemovePaymentSlip();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is RemovePaymentSlip);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'MembershipEvent.removePaymentSlip()';
  }
}

/// @nodoc

class RemoveCitizenshipFront implements MembershipEvent {
  const RemoveCitizenshipFront();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is RemoveCitizenshipFront);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'MembershipEvent.removeCitizenshipFront()';
  }
}

/// @nodoc

class RemoveCitizenshipBack implements MembershipEvent {
  const RemoveCitizenshipBack();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is RemoveCitizenshipBack);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'MembershipEvent.removeCitizenshipBack()';
  }
}

/// @nodoc

class SubmitForm implements MembershipEvent {
  const SubmitForm();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is SubmitForm);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'MembershipEvent.submitForm()';
  }
}

/// @nodoc

class ResetForm implements MembershipEvent {
  const ResetForm();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is ResetForm);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'MembershipEvent.resetForm()';
  }
}

/// @nodoc

class NextStep implements MembershipEvent {
  const NextStep();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is NextStep);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'MembershipEvent.nextStep()';
  }
}

/// @nodoc

class PreviousStep implements MembershipEvent {
  const PreviousStep();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is PreviousStep);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'MembershipEvent.previousStep()';
  }
}

/// @nodoc

class ResetSuccessState implements MembershipEvent {
  const ResetSuccessState();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is ResetSuccessState);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'MembershipEvent.resetSuccessState()';
  }
}

/// @nodoc

class ClearError implements MembershipEvent {
  const ClearError();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is ClearError);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'MembershipEvent.clearError()';
  }
}

// dart format on
