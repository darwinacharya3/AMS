import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:ems/src/features/ams/application/edit_profile_provider.dart';
import 'package:ems/src/features/ams/application/country_state_providers.dart';
import 'package:ems/utils/responsive_utils.dart';

class ResidencySection extends ConsumerStatefulWidget {
  final Map<String, String> countries;
  final List<String> visaTypes;

  const ResidencySection({
    Key? key,
    required this.countries,
    required this.visaTypes,
  }) : super(key: key);

  @override
  ConsumerState<ResidencySection> createState() => _ResidencySectionState();
}

class _ResidencySectionState extends ConsumerState<ResidencySection> {
  late bool _isAustralianResident;
  late TextEditingController _residentialAddressController;
  late TextEditingController _postalCodeController;
  late TextEditingController _passportNumberController;
  late TextEditingController _passportExpiryController;
  late String _selectedVisaType;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _isAustralianResident = false;
    _residentialAddressController = TextEditingController();
    _postalCodeController = TextEditingController();
    _passportNumberController = TextEditingController();
    _passportExpiryController = TextEditingController();
    _selectedVisaType = '';
    
    // Schedule initialization after first build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeFormData();
    });
  }

  void _initializeFormData() {
    if (_isInitialized) return;
    
    final profileData = ref.read(editProfileProvider);
    profileData.whenData((profile) {
      if (profile != null && mounted) {
        setState(() {
          _isInitialized = true;
          _isAustralianResident = profile.isAusPermanentResident == '1';
          _residentialAddressController.text = profile.residentialAddress;
          _postalCodeController.text = profile.postCode;
          _passportNumberController.text = profile.passportNumber;
          _passportExpiryController.text = profile.passportExpiryDate;
          _selectedVisaType = profile.visaType;
        });
        
        // Initialize country and state outside of setState
        // This ensures previously selected country is shown
        if (profile.countryOfLiving.isNotEmpty) {
          Future.microtask(() {
            ref.read(selectedCountryNotifierProvider.notifier).setCountry(profile.countryOfLiving);
          });
        }
        
        // Initialize current state
        if (profile.currentStateId.isNotEmpty) {
          Future.microtask(() {
            ref.read(selectedCurrentStateProvider.notifier).setState(profile.currentStateId);
          });
        }
      }
    });
  }

  Future<void> _selectDate(BuildContext context, TextEditingController controller, bool isEditable) async {
    if (!isEditable) return;
    
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: controller.text.isNotEmpty 
          ? DateFormat('yyyy-MM-dd').parse(controller.text) 
          : DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    
    if (picked != null) {
      setState(() {
        controller.text = DateFormat('yyyy-MM-dd').format(picked);
      });
      _updateResidencyInfo();
    }
  }

  void _updateResidencyInfo() {
    final selectedCountry = ref.read(selectedCountryNotifierProvider);
    final selectedState = ref.read(selectedCurrentStateProvider);
    
    ref.read(editProfileProvider.notifier).updateResidencyInfo(
      isAusPermanentResident: _isAustralianResident ? '1' : '0',
      countryOfLiving: selectedCountry,
      currentStateId: selectedState,
      residentialAddress: _residentialAddressController.text,
      postCode: _postalCodeController.text,
      visaType: _selectedVisaType,
      passportNumber: _passportNumberController.text,
      passportExpiryDate: _passportExpiryController.text,
    );
  }

  void _updateSelectedCountry(String countryId) {
    // Update the provider safely in an event handler (not in build)
    ref.read(selectedCountryNotifierProvider.notifier).setCountry(countryId);
    
    // Reset state when country changes
    ref.read(selectedCurrentStateProvider.notifier).setState('');
    
    // Update profile data
    _updateResidencyInfo();
  }
  
  void _updateSelectedState(String stateId) {
    // Update state provider
    ref.read(selectedCurrentStateProvider.notifier).setState(stateId);
    
    // Update profile data
    _updateResidencyInfo();
  }

  @override
  void dispose() {
    _residentialAddressController.dispose();
    _postalCodeController.dispose();
    _passportNumberController.dispose();
    _passportExpiryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsyncValue = ref.watch(editProfileProvider);
    final selectedCountry = ref.watch(selectedCountryNotifierProvider);
    final selectedState = ref.watch(selectedCurrentStateProvider);
    final statesByCountry = ref.watch(currentStatesProvider);
    
    return profileAsyncValue.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
      data: (profile) {
        if (profile == null) {
          return const Center(child: Text('No profile data available'));
        }
        
        final isDesktop = ResponsiveUtils.isDesktop(context);
        final isTablet = ResponsiveUtils.isTablet(context);

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSectionHeader('Residency Information'),
                _buildSectionSubtitle('Residential information'),
                const SizedBox(height: 16),
                
                _buildAustralianResidenceSelection(profile),
                
                const SizedBox(height: 16),
                
                // For desktop and tablet, show two columns
                if (isDesktop || isTablet)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left column
                      Expanded(
                        child: Column(
                          children: [
                            _buildDropdown(
                              label: 'Currently Living Country',
                              items: widget.countries,
                              selectedValue: selectedCountry,
                              onChanged: (value) {
                                if (value != null) {
                                  _updateSelectedCountry(value);
                                }
                              },
                              isEditable: profile.editableFields['countryOfLiving'] ?? true,
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              label: 'Residential Address',
                              controller: _residentialAddressController,
                              isEditable: profile.editableFields['residentialAddress'] ?? true,
                              onChanged: (_) => _updateResidencyInfo(),
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              label: 'Passport Number',
                              controller: _passportNumberController,
                              isEditable: profile.editableFields['passportNumber'] ?? false,
                              onChanged: (_) => _updateResidencyInfo(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Right column
                      Expanded(
                        child: Column(
                          children: [
                            _buildDropdown(
                              label: 'State',
                              items: statesByCountry,
                              selectedValue: selectedState,
                              onChanged: (value) {
                                if (value != null) {
                                  _updateSelectedState(value);
                                }
                              },
                              isEditable: profile.editableFields['currentStateId'] ?? true,
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              label: 'Postal Code',
                              controller: _postalCodeController,
                              keyboardType: TextInputType.number,
                              isEditable: profile.editableFields['postCode'] ?? true,
                              onChanged: (_) => _updateResidencyInfo(),
                            ),
                            const SizedBox(height: 16),
                            _buildDatePicker(
                              label: 'Passport Expiry Date',
                              controller: _passportExpiryController,
                              isEditable: profile.editableFields['passportExpiryDate'] ?? true,
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                else
                  // For mobile, show single column
                  Column(
                    children: [
                      _buildDropdown(
                        label: 'Currently Living Country',
                        items: widget.countries,
                        selectedValue: selectedCountry,
                        onChanged: (value) {
                          if (value != null) {
                            _updateSelectedCountry(value);
                          }
                        },
                        isEditable: profile.editableFields['countryOfLiving'] ?? true,
                      ),
                      const SizedBox(height: 16),
                      _buildDropdown(
                        label: 'State',
                        items: statesByCountry,
                        selectedValue: selectedState,
                        onChanged: (value) {
                          if (value != null) {
                            _updateSelectedState(value);
                          }
                        },
                        isEditable: profile.editableFields['currentStateId'] ?? true,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Residential Address',
                        controller: _residentialAddressController,
                        isEditable: profile.editableFields['residentialAddress'] ?? true,
                        onChanged: (_) => _updateResidencyInfo(),
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Postal Code',
                        controller: _postalCodeController,
                        keyboardType: TextInputType.number,
                        isEditable: profile.editableFields['postCode'] ?? true,
                        onChanged: (_) => _updateResidencyInfo(),
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Passport Number',
                        controller: _passportNumberController,
                        isEditable: profile.editableFields['passportNumber'] ?? false,
                        onChanged: (_) => _updateResidencyInfo(),
                      ),
                      const SizedBox(height: 16),
                      _buildDatePicker(
                        label: 'Passport Expiry Date',
                        controller: _passportExpiryController,
                        isEditable: profile.editableFields['passportExpiryDate'] ?? true,
                      ),
                    ],
                  ),
                
                const SizedBox(height: 16),
                _buildDropdown(
                  label: 'Visa Type',
                  items: {for (var e in widget.visaTypes) e: e},
                  selectedValue: _selectedVisaType,
                  onChanged: (value) {
                    // Visa type is not editable by students
                    return null; 
                  },
                  isEditable: false, // Always set to false
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildSectionSubtitle(String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        subtitle,
        style: GoogleFonts.poppins(
          fontSize: 16,
          color: const Color.fromARGB(255, 227, 10, 169),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label, 
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    required bool isEditable,
    Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: !isEditable,
          enabled: isEditable,
          onChanged: onChanged,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color.fromARGB(255, 227, 10, 169)),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red),
            ),
            filled: true,
            fillColor: isEditable ? Colors.white : Colors.grey[100], // Grey background for non-editable fields
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildDatePicker({
    required String label,
    required TextEditingController controller,
    String? Function(String?)? validator,
    required bool isEditable,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          readOnly: true, // Always read-only as it's a date picker
          onTap: () => _selectDate(context, controller, isEditable), // Only show date picker if editable
          enabled: isEditable,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color.fromARGB(255, 227, 10, 169)),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red),
            ),
            filled: true,
            fillColor: isEditable ? Colors.white : Colors.grey[100], // Grey background for non-editable fields
            suffixIcon: isEditable ? const Icon(Icons.calendar_today_outlined) : null,
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required Map<String, String> items,
    required String selectedValue,
    required void Function(String?)? onChanged,
    required bool isEditable,
  }) {
    // Select the right value to display - either the selected value or the first item if not found
    String? displayValue = selectedValue.isEmpty ? null : selectedValue;
    if (displayValue != null && !items.containsKey(displayValue)) {
      displayValue = items.isNotEmpty ? items.keys.first : null;
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
            color: isEditable ? Colors.white : Colors.grey[100], // Grey background for non-editable fields
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: displayValue,
                isExpanded: true,
                hint: Text(
                  'Select ${label}',
                  style: GoogleFonts.poppins(color: Colors.grey[600]),
                ),
                items: items.entries
                    .map((entry) => DropdownMenuItem<String>(
                          value: entry.key,
                          child: Text(entry.value),
                        ))
                    .toList(),
                onChanged: isEditable ? onChanged : null, // Disable dropdown if not editable
                icon: isEditable ? const Icon(Icons.keyboard_arrow_down) : null,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAustralianResidenceSelection(dynamic profile) {
    final bool isEditable = profile.editableFields['isAusPermanentResident'] ?? true;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Are you an Australian permanent residence?',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          decoration: BoxDecoration(
            color: isEditable ? Colors.white : Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Wrap(
            spacing: 8,
            children: [
              SizedBox(
                width: ResponsiveUtils.isMobile(context) ? null : 120,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio(
                      value: true,
                      groupValue: _isAustralianResident,
                      activeColor: const Color.fromARGB(255, 227, 10, 169),
                      onChanged: isEditable ? (value) {
                        setState(() {
                          _isAustralianResident = value as bool;
                        });
                        _updateResidencyInfo();
                      } : null,
                    ),
                    const Text('Yes'),
                  ],
                ),
              ),
              SizedBox(
                width: ResponsiveUtils.isMobile(context) ? null : 120,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio(
                      value: false,
                      groupValue: _isAustralianResident,
                      activeColor: const Color.fromARGB(255, 227, 10, 169),
                      onChanged: isEditable ? (value) {
                        setState(() {
                          _isAustralianResident = value as bool;
                        });
                        _updateResidencyInfo();
                      } : null,
                    ),
                    const Text('No'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}


