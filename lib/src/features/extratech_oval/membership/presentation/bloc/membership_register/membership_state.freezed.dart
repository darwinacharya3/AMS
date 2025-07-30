// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'membership_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MembershipState {
// Loading states
  bool get isLoading;
  bool get isSubmitting;
  bool get isLoadingMembershipTypes;
  bool get isLoadingCountries;
  bool
      get isLoadingStates; // Current step in the form (0 = personal details, 1 = documents)
  int get currentStep; // Data lists from API
  List<Map<String, dynamic>> get membershipTypes;
  List<Map<String, dynamic>> get countries;
  List<Map<String, dynamic>> get states; // Form data - Personal Details
  String get firstName;
  String get middleName;
  String get lastName;
  String get email;
  String get phone;
  String get dateOfBirth;
  String get address;
  String get paidAmount;
  String get comments; // Dropdown selections
  int? get selectedMembershipTypeId;
  int? get selectedCountryId;
  int? get selectedStateId; // File uploads
  File? get photo;
  File? get paymentSlip;
  File? get citizenshipFront;
  File? get citizenshipBack; // Form validation and status
  bool get isFormValid;
  bool get isSubmissionSuccessful;
  String? get errorMessage; // Field-specific validation errors
  String? get firstNameError;
  String? get lastNameError;
  String? get emailError;
  String? get phoneError;
  String? get dobError;
  String? get addressError;
  String? get membershipTypeError;
  String? get countryError;
  String? get amountError;

  /// Create a copy of MembershipState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $MembershipStateCopyWith<MembershipState> get copyWith =>
      _$MembershipStateCopyWithImpl<MembershipState>(
          this as MembershipState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is MembershipState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isSubmitting, isSubmitting) ||
                other.isSubmitting == isSubmitting) &&
            (identical(other.isLoadingMembershipTypes, isLoadingMembershipTypes) ||
                other.isLoadingMembershipTypes == isLoadingMembershipTypes) &&
            (identical(other.isLoadingCountries, isLoadingCountries) ||
                other.isLoadingCountries == isLoadingCountries) &&
            (identical(other.isLoadingStates, isLoadingStates) ||
                other.isLoadingStates == isLoadingStates) &&
            (identical(other.currentStep, currentStep) ||
                other.currentStep == currentStep) &&
            const DeepCollectionEquality()
                .equals(other.membershipTypes, membershipTypes) &&
            const DeepCollectionEquality().equals(other.countries, countries) &&
            const DeepCollectionEquality().equals(other.states, states) &&
            (identical(other.firstName, firstName) ||
                other.firstName == firstName) &&
            (identical(other.middleName, middleName) ||
                other.middleName == middleName) &&
            (identical(other.lastName, lastName) ||
                other.lastName == lastName) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.dateOfBirth, dateOfBirth) ||
                other.dateOfBirth == dateOfBirth) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.paidAmount, paidAmount) ||
                other.paidAmount == paidAmount) &&
            (identical(other.comments, comments) ||
                other.comments == comments) &&
            (identical(other.selectedMembershipTypeId, selectedMembershipTypeId) ||
                other.selectedMembershipTypeId == selectedMembershipTypeId) &&
            (identical(other.selectedCountryId, selectedCountryId) ||
                other.selectedCountryId == selectedCountryId) &&
            (identical(other.selectedStateId, selectedStateId) ||
                other.selectedStateId == selectedStateId) &&
            (identical(other.photo, photo) || other.photo == photo) &&
            (identical(other.paymentSlip, paymentSlip) ||
                other.paymentSlip == paymentSlip) &&
            (identical(other.citizenshipFront, citizenshipFront) ||
                other.citizenshipFront == citizenshipFront) &&
            (identical(other.citizenshipBack, citizenshipBack) ||
                other.citizenshipBack == citizenshipBack) &&
            (identical(other.isFormValid, isFormValid) ||
                other.isFormValid == isFormValid) &&
            (identical(other.isSubmissionSuccessful, isSubmissionSuccessful) ||
                other.isSubmissionSuccessful == isSubmissionSuccessful) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.firstNameError, firstNameError) ||
                other.firstNameError == firstNameError) &&
            (identical(other.lastNameError, lastNameError) ||
                other.lastNameError == lastNameError) &&
            (identical(other.emailError, emailError) ||
                other.emailError == emailError) &&
            (identical(other.phoneError, phoneError) ||
                other.phoneError == phoneError) &&
            (identical(other.dobError, dobError) ||
                other.dobError == dobError) &&
            (identical(other.addressError, addressError) ||
                other.addressError == addressError) &&
            (identical(other.membershipTypeError, membershipTypeError) ||
                other.membershipTypeError == membershipTypeError) &&
            (identical(other.countryError, countryError) ||
                other.countryError == countryError) &&
            (identical(other.amountError, amountError) || other.amountError == amountError));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        isLoading,
        isSubmitting,
        isLoadingMembershipTypes,
        isLoadingCountries,
        isLoadingStates,
        currentStep,
        const DeepCollectionEquality().hash(membershipTypes),
        const DeepCollectionEquality().hash(countries),
        const DeepCollectionEquality().hash(states),
        firstName,
        middleName,
        lastName,
        email,
        phone,
        dateOfBirth,
        address,
        paidAmount,
        comments,
        selectedMembershipTypeId,
        selectedCountryId,
        selectedStateId,
        photo,
        paymentSlip,
        citizenshipFront,
        citizenshipBack,
        isFormValid,
        isSubmissionSuccessful,
        errorMessage,
        firstNameError,
        lastNameError,
        emailError,
        phoneError,
        dobError,
        addressError,
        membershipTypeError,
        countryError,
        amountError
      ]);

  @override
  String toString() {
    return 'MembershipState(isLoading: $isLoading, isSubmitting: $isSubmitting, isLoadingMembershipTypes: $isLoadingMembershipTypes, isLoadingCountries: $isLoadingCountries, isLoadingStates: $isLoadingStates, currentStep: $currentStep, membershipTypes: $membershipTypes, countries: $countries, states: $states, firstName: $firstName, middleName: $middleName, lastName: $lastName, email: $email, phone: $phone, dateOfBirth: $dateOfBirth, address: $address, paidAmount: $paidAmount, comments: $comments, selectedMembershipTypeId: $selectedMembershipTypeId, selectedCountryId: $selectedCountryId, selectedStateId: $selectedStateId, photo: $photo, paymentSlip: $paymentSlip, citizenshipFront: $citizenshipFront, citizenshipBack: $citizenshipBack, isFormValid: $isFormValid, isSubmissionSuccessful: $isSubmissionSuccessful, errorMessage: $errorMessage, firstNameError: $firstNameError, lastNameError: $lastNameError, emailError: $emailError, phoneError: $phoneError, dobError: $dobError, addressError: $addressError, membershipTypeError: $membershipTypeError, countryError: $countryError, amountError: $amountError)';
  }
}

/// @nodoc
abstract mixin class $MembershipStateCopyWith<$Res> {
  factory $MembershipStateCopyWith(
          MembershipState value, $Res Function(MembershipState) _then) =
      _$MembershipStateCopyWithImpl;
  @useResult
  $Res call(
      {bool isLoading,
      bool isSubmitting,
      bool isLoadingMembershipTypes,
      bool isLoadingCountries,
      bool isLoadingStates,
      int currentStep,
      List<Map<String, dynamic>> membershipTypes,
      List<Map<String, dynamic>> countries,
      List<Map<String, dynamic>> states,
      String firstName,
      String middleName,
      String lastName,
      String email,
      String phone,
      String dateOfBirth,
      String address,
      String paidAmount,
      String comments,
      int? selectedMembershipTypeId,
      int? selectedCountryId,
      int? selectedStateId,
      File? photo,
      File? paymentSlip,
      File? citizenshipFront,
      File? citizenshipBack,
      bool isFormValid,
      bool isSubmissionSuccessful,
      String? errorMessage,
      String? firstNameError,
      String? lastNameError,
      String? emailError,
      String? phoneError,
      String? dobError,
      String? addressError,
      String? membershipTypeError,
      String? countryError,
      String? amountError});
}

/// @nodoc
class _$MembershipStateCopyWithImpl<$Res>
    implements $MembershipStateCopyWith<$Res> {
  _$MembershipStateCopyWithImpl(this._self, this._then);

  final MembershipState _self;
  final $Res Function(MembershipState) _then;

  /// Create a copy of MembershipState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isSubmitting = null,
    Object? isLoadingMembershipTypes = null,
    Object? isLoadingCountries = null,
    Object? isLoadingStates = null,
    Object? currentStep = null,
    Object? membershipTypes = null,
    Object? countries = null,
    Object? states = null,
    Object? firstName = null,
    Object? middleName = null,
    Object? lastName = null,
    Object? email = null,
    Object? phone = null,
    Object? dateOfBirth = null,
    Object? address = null,
    Object? paidAmount = null,
    Object? comments = null,
    Object? selectedMembershipTypeId = freezed,
    Object? selectedCountryId = freezed,
    Object? selectedStateId = freezed,
    Object? photo = freezed,
    Object? paymentSlip = freezed,
    Object? citizenshipFront = freezed,
    Object? citizenshipBack = freezed,
    Object? isFormValid = null,
    Object? isSubmissionSuccessful = null,
    Object? errorMessage = freezed,
    Object? firstNameError = freezed,
    Object? lastNameError = freezed,
    Object? emailError = freezed,
    Object? phoneError = freezed,
    Object? dobError = freezed,
    Object? addressError = freezed,
    Object? membershipTypeError = freezed,
    Object? countryError = freezed,
    Object? amountError = freezed,
  }) {
    return _then(_self.copyWith(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSubmitting: null == isSubmitting
          ? _self.isSubmitting
          : isSubmitting // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingMembershipTypes: null == isLoadingMembershipTypes
          ? _self.isLoadingMembershipTypes
          : isLoadingMembershipTypes // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingCountries: null == isLoadingCountries
          ? _self.isLoadingCountries
          : isLoadingCountries // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingStates: null == isLoadingStates
          ? _self.isLoadingStates
          : isLoadingStates // ignore: cast_nullable_to_non_nullable
              as bool,
      currentStep: null == currentStep
          ? _self.currentStep
          : currentStep // ignore: cast_nullable_to_non_nullable
              as int,
      membershipTypes: null == membershipTypes
          ? _self.membershipTypes
          : membershipTypes // ignore: cast_nullable_to_non_nullable
              as List<Map<String, dynamic>>,
      countries: null == countries
          ? _self.countries
          : countries // ignore: cast_nullable_to_non_nullable
              as List<Map<String, dynamic>>,
      states: null == states
          ? _self.states
          : states // ignore: cast_nullable_to_non_nullable
              as List<Map<String, dynamic>>,
      firstName: null == firstName
          ? _self.firstName
          : firstName // ignore: cast_nullable_to_non_nullable
              as String,
      middleName: null == middleName
          ? _self.middleName
          : middleName // ignore: cast_nullable_to_non_nullable
              as String,
      lastName: null == lastName
          ? _self.lastName
          : lastName // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _self.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      dateOfBirth: null == dateOfBirth
          ? _self.dateOfBirth
          : dateOfBirth // ignore: cast_nullable_to_non_nullable
              as String,
      address: null == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String,
      paidAmount: null == paidAmount
          ? _self.paidAmount
          : paidAmount // ignore: cast_nullable_to_non_nullable
              as String,
      comments: null == comments
          ? _self.comments
          : comments // ignore: cast_nullable_to_non_nullable
              as String,
      selectedMembershipTypeId: freezed == selectedMembershipTypeId
          ? _self.selectedMembershipTypeId
          : selectedMembershipTypeId // ignore: cast_nullable_to_non_nullable
              as int?,
      selectedCountryId: freezed == selectedCountryId
          ? _self.selectedCountryId
          : selectedCountryId // ignore: cast_nullable_to_non_nullable
              as int?,
      selectedStateId: freezed == selectedStateId
          ? _self.selectedStateId
          : selectedStateId // ignore: cast_nullable_to_non_nullable
              as int?,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as File?,
      paymentSlip: freezed == paymentSlip
          ? _self.paymentSlip
          : paymentSlip // ignore: cast_nullable_to_non_nullable
              as File?,
      citizenshipFront: freezed == citizenshipFront
          ? _self.citizenshipFront
          : citizenshipFront // ignore: cast_nullable_to_non_nullable
              as File?,
      citizenshipBack: freezed == citizenshipBack
          ? _self.citizenshipBack
          : citizenshipBack // ignore: cast_nullable_to_non_nullable
              as File?,
      isFormValid: null == isFormValid
          ? _self.isFormValid
          : isFormValid // ignore: cast_nullable_to_non_nullable
              as bool,
      isSubmissionSuccessful: null == isSubmissionSuccessful
          ? _self.isSubmissionSuccessful
          : isSubmissionSuccessful // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      firstNameError: freezed == firstNameError
          ? _self.firstNameError
          : firstNameError // ignore: cast_nullable_to_non_nullable
              as String?,
      lastNameError: freezed == lastNameError
          ? _self.lastNameError
          : lastNameError // ignore: cast_nullable_to_non_nullable
              as String?,
      emailError: freezed == emailError
          ? _self.emailError
          : emailError // ignore: cast_nullable_to_non_nullable
              as String?,
      phoneError: freezed == phoneError
          ? _self.phoneError
          : phoneError // ignore: cast_nullable_to_non_nullable
              as String?,
      dobError: freezed == dobError
          ? _self.dobError
          : dobError // ignore: cast_nullable_to_non_nullable
              as String?,
      addressError: freezed == addressError
          ? _self.addressError
          : addressError // ignore: cast_nullable_to_non_nullable
              as String?,
      membershipTypeError: freezed == membershipTypeError
          ? _self.membershipTypeError
          : membershipTypeError // ignore: cast_nullable_to_non_nullable
              as String?,
      countryError: freezed == countryError
          ? _self.countryError
          : countryError // ignore: cast_nullable_to_non_nullable
              as String?,
      amountError: freezed == amountError
          ? _self.amountError
          : amountError // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [MembershipState].
extension MembershipStatePatterns on MembershipState {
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
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_MembershipState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _MembershipState() when $default != null:
        return $default(_that);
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
  TResult map<TResult extends Object?>(
    TResult Function(_MembershipState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MembershipState():
        return $default(_that);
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
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_MembershipState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MembershipState() when $default != null:
        return $default(_that);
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
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
            bool isLoading,
            bool isSubmitting,
            bool isLoadingMembershipTypes,
            bool isLoadingCountries,
            bool isLoadingStates,
            int currentStep,
            List<Map<String, dynamic>> membershipTypes,
            List<Map<String, dynamic>> countries,
            List<Map<String, dynamic>> states,
            String firstName,
            String middleName,
            String lastName,
            String email,
            String phone,
            String dateOfBirth,
            String address,
            String paidAmount,
            String comments,
            int? selectedMembershipTypeId,
            int? selectedCountryId,
            int? selectedStateId,
            File? photo,
            File? paymentSlip,
            File? citizenshipFront,
            File? citizenshipBack,
            bool isFormValid,
            bool isSubmissionSuccessful,
            String? errorMessage,
            String? firstNameError,
            String? lastNameError,
            String? emailError,
            String? phoneError,
            String? dobError,
            String? addressError,
            String? membershipTypeError,
            String? countryError,
            String? amountError)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _MembershipState() when $default != null:
        return $default(
            _that.isLoading,
            _that.isSubmitting,
            _that.isLoadingMembershipTypes,
            _that.isLoadingCountries,
            _that.isLoadingStates,
            _that.currentStep,
            _that.membershipTypes,
            _that.countries,
            _that.states,
            _that.firstName,
            _that.middleName,
            _that.lastName,
            _that.email,
            _that.phone,
            _that.dateOfBirth,
            _that.address,
            _that.paidAmount,
            _that.comments,
            _that.selectedMembershipTypeId,
            _that.selectedCountryId,
            _that.selectedStateId,
            _that.photo,
            _that.paymentSlip,
            _that.citizenshipFront,
            _that.citizenshipBack,
            _that.isFormValid,
            _that.isSubmissionSuccessful,
            _that.errorMessage,
            _that.firstNameError,
            _that.lastNameError,
            _that.emailError,
            _that.phoneError,
            _that.dobError,
            _that.addressError,
            _that.membershipTypeError,
            _that.countryError,
            _that.amountError);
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
  TResult when<TResult extends Object?>(
    TResult Function(
            bool isLoading,
            bool isSubmitting,
            bool isLoadingMembershipTypes,
            bool isLoadingCountries,
            bool isLoadingStates,
            int currentStep,
            List<Map<String, dynamic>> membershipTypes,
            List<Map<String, dynamic>> countries,
            List<Map<String, dynamic>> states,
            String firstName,
            String middleName,
            String lastName,
            String email,
            String phone,
            String dateOfBirth,
            String address,
            String paidAmount,
            String comments,
            int? selectedMembershipTypeId,
            int? selectedCountryId,
            int? selectedStateId,
            File? photo,
            File? paymentSlip,
            File? citizenshipFront,
            File? citizenshipBack,
            bool isFormValid,
            bool isSubmissionSuccessful,
            String? errorMessage,
            String? firstNameError,
            String? lastNameError,
            String? emailError,
            String? phoneError,
            String? dobError,
            String? addressError,
            String? membershipTypeError,
            String? countryError,
            String? amountError)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MembershipState():
        return $default(
            _that.isLoading,
            _that.isSubmitting,
            _that.isLoadingMembershipTypes,
            _that.isLoadingCountries,
            _that.isLoadingStates,
            _that.currentStep,
            _that.membershipTypes,
            _that.countries,
            _that.states,
            _that.firstName,
            _that.middleName,
            _that.lastName,
            _that.email,
            _that.phone,
            _that.dateOfBirth,
            _that.address,
            _that.paidAmount,
            _that.comments,
            _that.selectedMembershipTypeId,
            _that.selectedCountryId,
            _that.selectedStateId,
            _that.photo,
            _that.paymentSlip,
            _that.citizenshipFront,
            _that.citizenshipBack,
            _that.isFormValid,
            _that.isSubmissionSuccessful,
            _that.errorMessage,
            _that.firstNameError,
            _that.lastNameError,
            _that.emailError,
            _that.phoneError,
            _that.dobError,
            _that.addressError,
            _that.membershipTypeError,
            _that.countryError,
            _that.amountError);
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
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
            bool isLoading,
            bool isSubmitting,
            bool isLoadingMembershipTypes,
            bool isLoadingCountries,
            bool isLoadingStates,
            int currentStep,
            List<Map<String, dynamic>> membershipTypes,
            List<Map<String, dynamic>> countries,
            List<Map<String, dynamic>> states,
            String firstName,
            String middleName,
            String lastName,
            String email,
            String phone,
            String dateOfBirth,
            String address,
            String paidAmount,
            String comments,
            int? selectedMembershipTypeId,
            int? selectedCountryId,
            int? selectedStateId,
            File? photo,
            File? paymentSlip,
            File? citizenshipFront,
            File? citizenshipBack,
            bool isFormValid,
            bool isSubmissionSuccessful,
            String? errorMessage,
            String? firstNameError,
            String? lastNameError,
            String? emailError,
            String? phoneError,
            String? dobError,
            String? addressError,
            String? membershipTypeError,
            String? countryError,
            String? amountError)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MembershipState() when $default != null:
        return $default(
            _that.isLoading,
            _that.isSubmitting,
            _that.isLoadingMembershipTypes,
            _that.isLoadingCountries,
            _that.isLoadingStates,
            _that.currentStep,
            _that.membershipTypes,
            _that.countries,
            _that.states,
            _that.firstName,
            _that.middleName,
            _that.lastName,
            _that.email,
            _that.phone,
            _that.dateOfBirth,
            _that.address,
            _that.paidAmount,
            _that.comments,
            _that.selectedMembershipTypeId,
            _that.selectedCountryId,
            _that.selectedStateId,
            _that.photo,
            _that.paymentSlip,
            _that.citizenshipFront,
            _that.citizenshipBack,
            _that.isFormValid,
            _that.isSubmissionSuccessful,
            _that.errorMessage,
            _that.firstNameError,
            _that.lastNameError,
            _that.emailError,
            _that.phoneError,
            _that.dobError,
            _that.addressError,
            _that.membershipTypeError,
            _that.countryError,
            _that.amountError);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _MembershipState implements MembershipState {
  const _MembershipState(
      {this.isLoading = false,
      this.isSubmitting = false,
      this.isLoadingMembershipTypes = false,
      this.isLoadingCountries = false,
      this.isLoadingStates = false,
      this.currentStep = 0,
      final List<Map<String, dynamic>> membershipTypes = const [],
      final List<Map<String, dynamic>> countries = const [],
      final List<Map<String, dynamic>> states = const [],
      this.firstName = '',
      this.middleName = '',
      this.lastName = '',
      this.email = '',
      this.phone = '',
      this.dateOfBirth = '',
      this.address = '',
      this.paidAmount = '',
      this.comments = '',
      this.selectedMembershipTypeId,
      this.selectedCountryId,
      this.selectedStateId,
      this.photo,
      this.paymentSlip,
      this.citizenshipFront,
      this.citizenshipBack,
      this.isFormValid = false,
      this.isSubmissionSuccessful = false,
      this.errorMessage,
      this.firstNameError,
      this.lastNameError,
      this.emailError,
      this.phoneError,
      this.dobError,
      this.addressError,
      this.membershipTypeError,
      this.countryError,
      this.amountError})
      : _membershipTypes = membershipTypes,
        _countries = countries,
        _states = states;

// Loading states
  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isSubmitting;
  @override
  @JsonKey()
  final bool isLoadingMembershipTypes;
  @override
  @JsonKey()
  final bool isLoadingCountries;
  @override
  @JsonKey()
  final bool isLoadingStates;
// Current step in the form (0 = personal details, 1 = documents)
  @override
  @JsonKey()
  final int currentStep;
// Data lists from API
  final List<Map<String, dynamic>> _membershipTypes;
// Data lists from API
  @override
  @JsonKey()
  List<Map<String, dynamic>> get membershipTypes {
    if (_membershipTypes is EqualUnmodifiableListView) return _membershipTypes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_membershipTypes);
  }

  final List<Map<String, dynamic>> _countries;
  @override
  @JsonKey()
  List<Map<String, dynamic>> get countries {
    if (_countries is EqualUnmodifiableListView) return _countries;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_countries);
  }

  final List<Map<String, dynamic>> _states;
  @override
  @JsonKey()
  List<Map<String, dynamic>> get states {
    if (_states is EqualUnmodifiableListView) return _states;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_states);
  }

// Form data - Personal Details
  @override
  @JsonKey()
  final String firstName;
  @override
  @JsonKey()
  final String middleName;
  @override
  @JsonKey()
  final String lastName;
  @override
  @JsonKey()
  final String email;
  @override
  @JsonKey()
  final String phone;
  @override
  @JsonKey()
  final String dateOfBirth;
  @override
  @JsonKey()
  final String address;
  @override
  @JsonKey()
  final String paidAmount;
  @override
  @JsonKey()
  final String comments;
// Dropdown selections
  @override
  final int? selectedMembershipTypeId;
  @override
  final int? selectedCountryId;
  @override
  final int? selectedStateId;
// File uploads
  @override
  final File? photo;
  @override
  final File? paymentSlip;
  @override
  final File? citizenshipFront;
  @override
  final File? citizenshipBack;
// Form validation and status
  @override
  @JsonKey()
  final bool isFormValid;
  @override
  @JsonKey()
  final bool isSubmissionSuccessful;
  @override
  final String? errorMessage;
// Field-specific validation errors
  @override
  final String? firstNameError;
  @override
  final String? lastNameError;
  @override
  final String? emailError;
  @override
  final String? phoneError;
  @override
  final String? dobError;
  @override
  final String? addressError;
  @override
  final String? membershipTypeError;
  @override
  final String? countryError;
  @override
  final String? amountError;

  /// Create a copy of MembershipState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$MembershipStateCopyWith<_MembershipState> get copyWith =>
      __$MembershipStateCopyWithImpl<_MembershipState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _MembershipState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isSubmitting, isSubmitting) ||
                other.isSubmitting == isSubmitting) &&
            (identical(other.isLoadingMembershipTypes, isLoadingMembershipTypes) ||
                other.isLoadingMembershipTypes == isLoadingMembershipTypes) &&
            (identical(other.isLoadingCountries, isLoadingCountries) ||
                other.isLoadingCountries == isLoadingCountries) &&
            (identical(other.isLoadingStates, isLoadingStates) ||
                other.isLoadingStates == isLoadingStates) &&
            (identical(other.currentStep, currentStep) ||
                other.currentStep == currentStep) &&
            const DeepCollectionEquality()
                .equals(other._membershipTypes, _membershipTypes) &&
            const DeepCollectionEquality()
                .equals(other._countries, _countries) &&
            const DeepCollectionEquality().equals(other._states, _states) &&
            (identical(other.firstName, firstName) ||
                other.firstName == firstName) &&
            (identical(other.middleName, middleName) ||
                other.middleName == middleName) &&
            (identical(other.lastName, lastName) ||
                other.lastName == lastName) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.dateOfBirth, dateOfBirth) ||
                other.dateOfBirth == dateOfBirth) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.paidAmount, paidAmount) ||
                other.paidAmount == paidAmount) &&
            (identical(other.comments, comments) ||
                other.comments == comments) &&
            (identical(other.selectedMembershipTypeId, selectedMembershipTypeId) ||
                other.selectedMembershipTypeId == selectedMembershipTypeId) &&
            (identical(other.selectedCountryId, selectedCountryId) ||
                other.selectedCountryId == selectedCountryId) &&
            (identical(other.selectedStateId, selectedStateId) ||
                other.selectedStateId == selectedStateId) &&
            (identical(other.photo, photo) || other.photo == photo) &&
            (identical(other.paymentSlip, paymentSlip) ||
                other.paymentSlip == paymentSlip) &&
            (identical(other.citizenshipFront, citizenshipFront) ||
                other.citizenshipFront == citizenshipFront) &&
            (identical(other.citizenshipBack, citizenshipBack) ||
                other.citizenshipBack == citizenshipBack) &&
            (identical(other.isFormValid, isFormValid) ||
                other.isFormValid == isFormValid) &&
            (identical(other.isSubmissionSuccessful, isSubmissionSuccessful) ||
                other.isSubmissionSuccessful == isSubmissionSuccessful) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.firstNameError, firstNameError) ||
                other.firstNameError == firstNameError) &&
            (identical(other.lastNameError, lastNameError) ||
                other.lastNameError == lastNameError) &&
            (identical(other.emailError, emailError) ||
                other.emailError == emailError) &&
            (identical(other.phoneError, phoneError) ||
                other.phoneError == phoneError) &&
            (identical(other.dobError, dobError) ||
                other.dobError == dobError) &&
            (identical(other.addressError, addressError) ||
                other.addressError == addressError) &&
            (identical(other.membershipTypeError, membershipTypeError) ||
                other.membershipTypeError == membershipTypeError) &&
            (identical(other.countryError, countryError) ||
                other.countryError == countryError) &&
            (identical(other.amountError, amountError) || other.amountError == amountError));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        isLoading,
        isSubmitting,
        isLoadingMembershipTypes,
        isLoadingCountries,
        isLoadingStates,
        currentStep,
        const DeepCollectionEquality().hash(_membershipTypes),
        const DeepCollectionEquality().hash(_countries),
        const DeepCollectionEquality().hash(_states),
        firstName,
        middleName,
        lastName,
        email,
        phone,
        dateOfBirth,
        address,
        paidAmount,
        comments,
        selectedMembershipTypeId,
        selectedCountryId,
        selectedStateId,
        photo,
        paymentSlip,
        citizenshipFront,
        citizenshipBack,
        isFormValid,
        isSubmissionSuccessful,
        errorMessage,
        firstNameError,
        lastNameError,
        emailError,
        phoneError,
        dobError,
        addressError,
        membershipTypeError,
        countryError,
        amountError
      ]);

  @override
  String toString() {
    return 'MembershipState(isLoading: $isLoading, isSubmitting: $isSubmitting, isLoadingMembershipTypes: $isLoadingMembershipTypes, isLoadingCountries: $isLoadingCountries, isLoadingStates: $isLoadingStates, currentStep: $currentStep, membershipTypes: $membershipTypes, countries: $countries, states: $states, firstName: $firstName, middleName: $middleName, lastName: $lastName, email: $email, phone: $phone, dateOfBirth: $dateOfBirth, address: $address, paidAmount: $paidAmount, comments: $comments, selectedMembershipTypeId: $selectedMembershipTypeId, selectedCountryId: $selectedCountryId, selectedStateId: $selectedStateId, photo: $photo, paymentSlip: $paymentSlip, citizenshipFront: $citizenshipFront, citizenshipBack: $citizenshipBack, isFormValid: $isFormValid, isSubmissionSuccessful: $isSubmissionSuccessful, errorMessage: $errorMessage, firstNameError: $firstNameError, lastNameError: $lastNameError, emailError: $emailError, phoneError: $phoneError, dobError: $dobError, addressError: $addressError, membershipTypeError: $membershipTypeError, countryError: $countryError, amountError: $amountError)';
  }
}

/// @nodoc
abstract mixin class _$MembershipStateCopyWith<$Res>
    implements $MembershipStateCopyWith<$Res> {
  factory _$MembershipStateCopyWith(
          _MembershipState value, $Res Function(_MembershipState) _then) =
      __$MembershipStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isSubmitting,
      bool isLoadingMembershipTypes,
      bool isLoadingCountries,
      bool isLoadingStates,
      int currentStep,
      List<Map<String, dynamic>> membershipTypes,
      List<Map<String, dynamic>> countries,
      List<Map<String, dynamic>> states,
      String firstName,
      String middleName,
      String lastName,
      String email,
      String phone,
      String dateOfBirth,
      String address,
      String paidAmount,
      String comments,
      int? selectedMembershipTypeId,
      int? selectedCountryId,
      int? selectedStateId,
      File? photo,
      File? paymentSlip,
      File? citizenshipFront,
      File? citizenshipBack,
      bool isFormValid,
      bool isSubmissionSuccessful,
      String? errorMessage,
      String? firstNameError,
      String? lastNameError,
      String? emailError,
      String? phoneError,
      String? dobError,
      String? addressError,
      String? membershipTypeError,
      String? countryError,
      String? amountError});
}

/// @nodoc
class __$MembershipStateCopyWithImpl<$Res>
    implements _$MembershipStateCopyWith<$Res> {
  __$MembershipStateCopyWithImpl(this._self, this._then);

  final _MembershipState _self;
  final $Res Function(_MembershipState) _then;

  /// Create a copy of MembershipState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoading = null,
    Object? isSubmitting = null,
    Object? isLoadingMembershipTypes = null,
    Object? isLoadingCountries = null,
    Object? isLoadingStates = null,
    Object? currentStep = null,
    Object? membershipTypes = null,
    Object? countries = null,
    Object? states = null,
    Object? firstName = null,
    Object? middleName = null,
    Object? lastName = null,
    Object? email = null,
    Object? phone = null,
    Object? dateOfBirth = null,
    Object? address = null,
    Object? paidAmount = null,
    Object? comments = null,
    Object? selectedMembershipTypeId = freezed,
    Object? selectedCountryId = freezed,
    Object? selectedStateId = freezed,
    Object? photo = freezed,
    Object? paymentSlip = freezed,
    Object? citizenshipFront = freezed,
    Object? citizenshipBack = freezed,
    Object? isFormValid = null,
    Object? isSubmissionSuccessful = null,
    Object? errorMessage = freezed,
    Object? firstNameError = freezed,
    Object? lastNameError = freezed,
    Object? emailError = freezed,
    Object? phoneError = freezed,
    Object? dobError = freezed,
    Object? addressError = freezed,
    Object? membershipTypeError = freezed,
    Object? countryError = freezed,
    Object? amountError = freezed,
  }) {
    return _then(_MembershipState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSubmitting: null == isSubmitting
          ? _self.isSubmitting
          : isSubmitting // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingMembershipTypes: null == isLoadingMembershipTypes
          ? _self.isLoadingMembershipTypes
          : isLoadingMembershipTypes // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingCountries: null == isLoadingCountries
          ? _self.isLoadingCountries
          : isLoadingCountries // ignore: cast_nullable_to_non_nullable
              as bool,
      isLoadingStates: null == isLoadingStates
          ? _self.isLoadingStates
          : isLoadingStates // ignore: cast_nullable_to_non_nullable
              as bool,
      currentStep: null == currentStep
          ? _self.currentStep
          : currentStep // ignore: cast_nullable_to_non_nullable
              as int,
      membershipTypes: null == membershipTypes
          ? _self._membershipTypes
          : membershipTypes // ignore: cast_nullable_to_non_nullable
              as List<Map<String, dynamic>>,
      countries: null == countries
          ? _self._countries
          : countries // ignore: cast_nullable_to_non_nullable
              as List<Map<String, dynamic>>,
      states: null == states
          ? _self._states
          : states // ignore: cast_nullable_to_non_nullable
              as List<Map<String, dynamic>>,
      firstName: null == firstName
          ? _self.firstName
          : firstName // ignore: cast_nullable_to_non_nullable
              as String,
      middleName: null == middleName
          ? _self.middleName
          : middleName // ignore: cast_nullable_to_non_nullable
              as String,
      lastName: null == lastName
          ? _self.lastName
          : lastName // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _self.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      dateOfBirth: null == dateOfBirth
          ? _self.dateOfBirth
          : dateOfBirth // ignore: cast_nullable_to_non_nullable
              as String,
      address: null == address
          ? _self.address
          : address // ignore: cast_nullable_to_non_nullable
              as String,
      paidAmount: null == paidAmount
          ? _self.paidAmount
          : paidAmount // ignore: cast_nullable_to_non_nullable
              as String,
      comments: null == comments
          ? _self.comments
          : comments // ignore: cast_nullable_to_non_nullable
              as String,
      selectedMembershipTypeId: freezed == selectedMembershipTypeId
          ? _self.selectedMembershipTypeId
          : selectedMembershipTypeId // ignore: cast_nullable_to_non_nullable
              as int?,
      selectedCountryId: freezed == selectedCountryId
          ? _self.selectedCountryId
          : selectedCountryId // ignore: cast_nullable_to_non_nullable
              as int?,
      selectedStateId: freezed == selectedStateId
          ? _self.selectedStateId
          : selectedStateId // ignore: cast_nullable_to_non_nullable
              as int?,
      photo: freezed == photo
          ? _self.photo
          : photo // ignore: cast_nullable_to_non_nullable
              as File?,
      paymentSlip: freezed == paymentSlip
          ? _self.paymentSlip
          : paymentSlip // ignore: cast_nullable_to_non_nullable
              as File?,
      citizenshipFront: freezed == citizenshipFront
          ? _self.citizenshipFront
          : citizenshipFront // ignore: cast_nullable_to_non_nullable
              as File?,
      citizenshipBack: freezed == citizenshipBack
          ? _self.citizenshipBack
          : citizenshipBack // ignore: cast_nullable_to_non_nullable
              as File?,
      isFormValid: null == isFormValid
          ? _self.isFormValid
          : isFormValid // ignore: cast_nullable_to_non_nullable
              as bool,
      isSubmissionSuccessful: null == isSubmissionSuccessful
          ? _self.isSubmissionSuccessful
          : isSubmissionSuccessful // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _self.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      firstNameError: freezed == firstNameError
          ? _self.firstNameError
          : firstNameError // ignore: cast_nullable_to_non_nullable
              as String?,
      lastNameError: freezed == lastNameError
          ? _self.lastNameError
          : lastNameError // ignore: cast_nullable_to_non_nullable
              as String?,
      emailError: freezed == emailError
          ? _self.emailError
          : emailError // ignore: cast_nullable_to_non_nullable
              as String?,
      phoneError: freezed == phoneError
          ? _self.phoneError
          : phoneError // ignore: cast_nullable_to_non_nullable
              as String?,
      dobError: freezed == dobError
          ? _self.dobError
          : dobError // ignore: cast_nullable_to_non_nullable
              as String?,
      addressError: freezed == addressError
          ? _self.addressError
          : addressError // ignore: cast_nullable_to_non_nullable
              as String?,
      membershipTypeError: freezed == membershipTypeError
          ? _self.membershipTypeError
          : membershipTypeError // ignore: cast_nullable_to_non_nullable
              as String?,
      countryError: freezed == countryError
          ? _self.countryError
          : countryError // ignore: cast_nullable_to_non_nullable
              as String?,
      amountError: freezed == amountError
          ? _self.amountError
          : amountError // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
