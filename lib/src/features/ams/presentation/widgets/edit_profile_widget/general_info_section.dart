import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:ems/src/features/ams/application/edit_profile_provider.dart';
import 'package:ems/src/features/ams/application/country_state_providers.dart';
import 'package:ems/utils/responsive_utils.dart';

class GeneralInfoSection extends ConsumerStatefulWidget {
  final Map<String, String> countries;
  final Map<String, String> states;
  final List<String> educationLevels;

  const GeneralInfoSection({
    Key? key,
    required this.countries,
    required this.states,
    required this.educationLevels,
  }) : super(key: key);

  @override
  ConsumerState<GeneralInfoSection> createState() => _GeneralInfoSectionState();
}

class _GeneralInfoSectionState extends ConsumerState<GeneralInfoSection> {
  final ImagePicker _picker = ImagePicker();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _dobController;
  late TextEditingController _homeAddressController;
  late TextEditingController _commencementDateController;
  late String _selectedGender;
  late String _selectedHighestEducation;
  String? _profileImagePath;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _dobController = TextEditingController();
    _homeAddressController = TextEditingController();
    _commencementDateController = TextEditingController();
    _selectedGender = '1';
    _selectedHighestEducation = '';
    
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
          _nameController.text = profile.name;
          _phoneController.text = profile.mobileNo;
          _emailController.text = profile.email;
          _dobController.text = profile.dob;
          _homeAddressController.text = profile.birthResidentialAddress;
          _commencementDateController.text = profile.commencementDate;
          _selectedGender = profile.gender;
          _selectedHighestEducation = profile.highestEducation;
          _profileImagePath = profile.profileImage.isNotEmpty ? profile.profileImage : null;
        });
        
        // Initialize country of birth outside setState
        if (profile.countryOfBirth.isNotEmpty) {
          Future.microtask(() {
            ref.read(selectedCountryNotifierProvider.notifier).setCountry(profile.countryOfBirth);
          });
        }
        
        // Initialize birth state outside of setState
        if (profile.birthStateId.isNotEmpty) {
          Future.microtask(() {
            ref.read(selectedBirthStateProvider.notifier).setState(profile.birthStateId);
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
      _updateGeneralInfo();
    }
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      setState(() {
        _profileImagePath = image.path;
      });
      
      // Update the profile image provider
      ref.read(profileImageProvider.notifier).state = File(image.path);
      
      // Also update general info to ensure consistency
      _updateGeneralInfo();
    }
  }

  void _updateGeneralInfo() {
    final selectedCountry = ref.read(selectedCountryNotifierProvider);
    final selectedBirthState = ref.read(selectedBirthStateProvider);
    
    ref.read(editProfileProvider.notifier).updateGeneralInfo(
      name: _nameController.text,
      gender: _selectedGender,
      phone: _phoneController.text,
      email: _emailController.text,
      dob: _dobController.text,
      birthCountry: selectedCountry,
      birthState: selectedBirthState,
      homeAddress: _homeAddressController.text,
      commencementDate: _commencementDateController.text,
      highestEducation: _selectedHighestEducation,
    );
  }

  void _updateSelectedCountry(String countryId) {
    // Update country provider
    ref.read(selectedCountryNotifierProvider.notifier).setCountry(countryId);
    
    // Reset state when country changes
    ref.read(selectedBirthStateProvider.notifier).setState('');
    
    // Update profile data
    _updateGeneralInfo();
  }
  
  void _updateSelectedState(String stateId) {
    // Update state provider
    ref.read(selectedBirthStateProvider.notifier).setState(stateId);
    
    // Update profile data
    _updateGeneralInfo();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _dobController.dispose();
    _homeAddressController.dispose();
    _commencementDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsyncValue = ref.watch(editProfileProvider);
    final selectedCountry = ref.read(selectedCountryNotifierProvider);
    final selectedState = ref.read(selectedBirthStateProvider);
    final birthStates = ref.watch(birthStatesProvider);
    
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
                Text(
                  'General Information',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                _buildSectionSubtitle('Personal information'),
                const SizedBox(height: 16),
                
                // For desktop and tablet, show two columns
                if (isDesktop || isTablet)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // First column
                      Expanded(
                        child: Column(
                          children: [
                            _buildTextField(
                              label: 'Full Name',
                              controller: _nameController,
                              isEditable: profile.editableFields['name'] ?? false,
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              label: 'Phone Number',
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              isEditable: profile.editableFields['mobileNo'] ?? true,
                            ),
                            const SizedBox(height: 16),
                            _buildDropdown(
                              label: 'Country of Birth',
                              items: widget.countries,
                              selectedValue: selectedCountry,
                              onChanged: (value) {
                                if (value != null) {
                                  _updateSelectedCountry(value);
                                }
                              },
                              isEditable: profile.editableFields['countryOfBirth'] ?? false,
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              label: 'Home Address',
                              controller: _homeAddressController,
                              isEditable: profile.editableFields['birthResidentialAddress'] ?? true,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Second column
                      Expanded(
                        child: Column(
                          children: [
                            _buildTextField(
                              label: 'Email',
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              isEditable: profile.editableFields['email'] ?? false,
                            ),
                            const SizedBox(height: 16),
                            _buildDatePicker(
                              label: 'Date of Birth',
                              controller: _dobController,
                              isEditable: profile.editableFields['dob'] ?? true,
                            ),
                            const SizedBox(height: 16),
                            _buildDropdown(
                              label: 'State of Birth',
                              items: birthStates,
                              selectedValue: selectedState,
                              onChanged: (value) {
                                if (value != null) {
                                  _updateSelectedState(value);
                                }
                              },
                              isEditable: profile.editableFields['birthStateId'] ?? true,
                            ),
                            const SizedBox(height: 16),
                            _buildDatePicker(
                              label: 'Commencement Date',
                              controller: _commencementDateController,
                              isEditable: profile.editableFields['commencementDate'] ?? true,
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
                      _buildTextField(
                        label: 'Full Name',
                        controller: _nameController,
                        isEditable: profile.editableFields['name'] ?? false,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Email',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        isEditable: profile.editableFields['email'] ?? false,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Phone Number',
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        isEditable: profile.editableFields['mobileNo'] ?? true,
                      ),
                      const SizedBox(height: 16),
                      _buildDatePicker(
                        label: 'Date of Birth',
                        controller: _dobController,
                        isEditable: profile.editableFields['dob'] ?? true,
                      ),
                      const SizedBox(height: 16),
                      _buildDropdown(
                        label: 'Country of Birth',
                        items: widget.countries,
                        selectedValue: selectedCountry,
                        onChanged: (value) {
                          if (value != null) {
                            _updateSelectedCountry(value);
                          }
                        },
                        isEditable: profile.editableFields['countryOfBirth'] ?? false,
                      ),
                      const SizedBox(height: 16),
                      _buildDropdown(
                        label: 'State of Birth',
                        items: birthStates,
                        selectedValue: selectedState,
                        onChanged: (value) {
                          if (value != null) {
                            _updateSelectedState(value);
                          }
                        },
                        isEditable: profile.editableFields['birthStateId'] ?? true,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        label: 'Home Address',
                        controller: _homeAddressController,
                        isEditable: profile.editableFields['birthResidentialAddress'] ?? true,
                      ),
                      const SizedBox(height: 16),
                      _buildDatePicker(
                        label: 'Commencement Date',
                        controller: _commencementDateController,
                        isEditable: profile.editableFields['commencementDate'] ?? true,
                      ),
                    ],
                  ),
                
                const SizedBox(height: 16),
                _buildGenderSelection(profile),
                const SizedBox(height: 16),
                _buildDropdown(
                  label: 'Highest Level of Education',
                  items: {for (var e in widget.educationLevels) e: e},
                  selectedValue: _selectedHighestEducation,
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedHighestEducation = value;
                      });
                      _updateGeneralInfo();
                    }
                  },
                  isEditable: profile.editableFields['highestEducation'] ?? true,
                ),
                const SizedBox(height: 16),
                _buildImagePicker(profile),
              ],
            ),
          ),
        );
      },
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
          onChanged: (_) => _updateGeneralInfo(),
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

  Widget _buildGenderSelection(dynamic profile) {
    final bool isEditable = profile.editableFields['gender'] ?? true;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gender',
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
                      value: '1',
                      groupValue: _selectedGender,
                      activeColor: const Color.fromARGB(255, 227, 10, 169),
                      onChanged: isEditable ? (value) {
                        setState(() {
                          _selectedGender = value as String;
                        });
                        _updateGeneralInfo();
                      } : null,
                    ),
                    const Text('Male'),
                  ],
                ),
              ),
              SizedBox(
                width: ResponsiveUtils.isMobile(context) ? null : 120,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio(
                      value: '2',
                      groupValue: _selectedGender,
                      activeColor: const Color.fromARGB(255, 227, 10, 169),
                      onChanged: isEditable ? (value) {
                        setState(() {
                          _selectedGender = value as String;
                        });
                        _updateGeneralInfo();
                      } : null,
                    ),
                    const Text('Female'),
                  ],
                ),
              ),
              SizedBox(
                width: ResponsiveUtils.isMobile(context) ? null : 120,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio(
                      value: '3',
                      groupValue: _selectedGender,
                      activeColor: const Color.fromARGB(255, 227, 10, 169),
                      onChanged: isEditable ? (value) {
                        setState(() {
                          _selectedGender = value as String;
                        });
                        _updateGeneralInfo();
                      } : null,
                    ),
                    const Text('Other'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildImagePicker(dynamic profile) {
    final bool isEditable = profile.editableFields['profileImage'] ?? true;
    final profileImage = ref.watch(profileImageProvider);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Profile Image',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: isEditable ? _pickImage : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                side: BorderSide(color: Colors.grey[300]!),
              ),
              child: const Text('Choose File'),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                _profileImagePath != null 
                    ? _profileImagePath!.split('/').last 
                    : 'No file chosen',
                style: GoogleFonts.poppins(color: Colors.grey[600]),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (_profileImagePath != null)
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: profileImage != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          profileImage,
                          width: 60,
                          height: 60,
                          fit: BoxFit.cover,
                        ),
                      )
                    : _profileImagePath!.startsWith('http')
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              _profileImagePath!,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                width: 60,
                                height: 60,
                                color: Colors.grey[300],
                                child: const Icon(Icons.error),
                              ),
                            ),
                          )
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(_profileImagePath!),
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => Container(
                                width: 60,
                                height: 60,
                                color: Colors.grey[300],
                                child: const Icon(Icons.error),
                              ),
                            ),
                          ),
              ),
          ],
        ),
      ],
    );
  }
}













