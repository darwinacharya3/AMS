import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ems/src/core/constants/app_colors.dart';
import 'package:ems/src/core/services/secure_storage_service.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:ems/src/features/extratech_oval/login/presentation/widgets/login_widget.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({Key? key}) : super(key: key);

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  // Form and validation
  final _formKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  final _oldPasswordFocusNode = FocusNode();
  final _newPasswordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();
  
  // State variables
  bool _isLoading = false;
  String? _errorMessage;
  bool _obscureOldPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    
    _oldPasswordFocusNode.dispose();
    _newPasswordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    
    super.dispose();
  }

  // Password validations
  String? _validateOldPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Current password is required';
    }
    return null;
  }
  
  String? _validateNewPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'New password is required';
    }
    
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    
    if (_oldPasswordController.text == value) {
      return 'New password must be different from current password';
    }
    
    return null;
  }
  
  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    
    if (value != _newPasswordController.text) {
      return 'Passwords do not match';
    }
    
    return null;
  }
  
  // Change password API call
  Future<void> _changePassword() async {
    // Validate form first
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.vibrate(); // Haptic feedback for validation failure
      return;
    }
    
    // Dismiss keyboard and clear focus
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Get form values
      final currentPassword = _oldPasswordController.text;
      final newPassword = _newPasswordController.text;
      final confirmPassword = _confirmPasswordController.text;
      
      // Get the auth token
      final token = await SecureStorageService.getToken();
      
      if (token == null) {
        throw Exception('Authentication token not found');
      }
      
      // Call the API to change password
      final response = await http.post(
        Uri.parse('https://extratech.extratechweb.com/api/auth/general/change-password'),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
          'new_password_confirmation': confirmPassword,
        }),
      );
      
      // Debug log
      debugPrint('Change Password API Response Status: ${response.statusCode}');
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Success
        if (mounted) {
          // Success feedback
          HapticFeedback.lightImpact();
          
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Password changed successfully'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 2),
            ),
          );
          
          // Navigate back
          Navigator.pop(context);
        }
      } else {
        // Extract error message
        final data = json.decode(response.body);
        final message = data['message'] ?? 'Failed to change password';
        
        throw Exception(message);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString().contains('Exception:') 
              ? e.toString().split('Exception: ')[1] 
              : 'Failed to change password. Please try again.';
        });
        
        // Error feedback
        HapticFeedback.vibrate();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions for responsive sizing
    final size = MediaQuery.of(context).size;
    final screenHeight = size.height;
    final screenWidth = size.width;
    
    // Calculate responsive sizes
    final isSmallScreen = screenHeight < 700;
    final verticalSpacing = isSmallScreen ? 16.0 : 24.0;
    final logoHeight = isSmallScreen ? screenHeight * 0.10 : 100.0;

    return GestureDetector(
      // Dismiss keyboard when tapping outside
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.primaryBlue),
            onPressed: () => Navigator.pop(context),
            tooltip: 'Back',
          ),
          title: Text(
            'Change Password',
            style: GoogleFonts.poppins(
              color: AppColors.primaryBlue,
              fontWeight: FontWeight.w600,
              fontSize: 18,
            ),
          ),
        ),
        body: Stack(
          children: [
            // Background gradient (same as login screen)
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFA1C7FF), // 0%
                    Color(0xFFC4DCFF), // 11%
                    Color(0xFFDBE7FE), // 23%
                    Color(0xFFFEF9FC), // 41%
                    Color(0xFFFFF4FB), // 74%
                    Color(0xFFFDE8F5), // 100%
                  ],
                  stops: [0.0, 0.11, 0.23, 0.41, 0.74, 1.0],
                ),
              ),
            ),
            
            // Main content
            SafeArea(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.06,
                      vertical: screenHeight * 0.02,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: screenHeight - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom - kToolbarHeight - 32,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(height: isSmallScreen ? 10 : screenHeight * 0.02),
                          
                          // Logo
                          Semantics(
                            label: 'Extratech Oval Logo',
                            image: true,
                            child: Image.asset(
                              'assets/Oval Logo.png',
                              width: screenWidth * 0.5,
                              height: logoHeight,
                              fit: BoxFit.contain,
                            ),
                          ),
                          
                          SizedBox(height: verticalSpacing),
                          
                          // Help text
                          Text(
                            'Enter your current password and a new password.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.primaryBlue,
                              fontSize: isSmallScreen ? 14 : 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          
                          SizedBox(height: verticalSpacing * 0.8),
                          
                          // Error message if present
                          if (_errorMessage != null)
                            LoginWidgets.buildErrorMessage(_errorMessage!),
                          
                          // Old/Current Password field
                          LoginWidgets.buildTextFormField(
                            controller: _oldPasswordController,
                            focusNode: _oldPasswordFocusNode,
                            hintText: 'Current Password',
                            prefixIcon: Icons.lock_outline,
                            validator: _validateOldPassword,
                            obscureText: _obscureOldPassword,
                            toggleObscureText: true,
                            onToggleObscureText: () {
                              setState(() {
                                _obscureOldPassword = !_obscureOldPassword;
                              });
                              HapticFeedback.selectionClick();
                            },
                            textInputAction: TextInputAction.next,
                            onFieldSubmitted: (_) {
                              FocusScope.of(context).requestFocus(_newPasswordFocusNode);
                            },
                          ),
                          
                          SizedBox(height: verticalSpacing * 0.6),
                          
                          // New Password field
                          LoginWidgets.buildTextFormField(
                            controller: _newPasswordController,
                            focusNode: _newPasswordFocusNode,
                            hintText: 'New Password',
                            prefixIcon: Icons.lock_outline,
                            validator: _validateNewPassword,
                            obscureText: _obscureNewPassword,
                            toggleObscureText: true,
                            onToggleObscureText: () {
                              setState(() {
                                _obscureNewPassword = !_obscureNewPassword;
                              });
                              HapticFeedback.selectionClick();
                            },
                            textInputAction: TextInputAction.next,
                            onFieldSubmitted: (_) {
                              FocusScope.of(context).requestFocus(_confirmPasswordFocusNode);
                            },
                          ),
                          
                          SizedBox(height: verticalSpacing * 0.6),
                          
                          // Confirm Password field
                          LoginWidgets.buildTextFormField(
                            controller: _confirmPasswordController,
                            focusNode: _confirmPasswordFocusNode,
                            hintText: 'Confirm New Password',
                            prefixIcon: Icons.lock_outline,
                            validator: _validateConfirmPassword,
                            obscureText: _obscureConfirmPassword,
                            toggleObscureText: true,
                            onToggleObscureText: () {
                              setState(() {
                                _obscureConfirmPassword = !_obscureConfirmPassword;
                              });
                              HapticFeedback.selectionClick();
                            },
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) {
                              FocusScope.of(context).unfocus();
                            },
                          ),
                          
                          SizedBox(height: verticalSpacing),
                          
                          // Submit button
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _changePassword,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryBlue,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                              child: _isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    'Change Password',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                            ),
                          ),
                          
                          SizedBox(height: verticalSpacing * 0.8),
                          
                          // Password requirements
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: Colors.blue.withOpacity(0.2),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Password Requirements:',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: AppColors.primaryBlue,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _buildRequirement('At least 6 characters long'),
                                _buildRequirement('Different from your current password'),
                                _buildRequirement('Both password fields should match'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            // Loading overlay
            if (_isLoading)
              LoginWidgets.buildLoadingOverlay(),
          ],
        ),
      ),
    );
  }
  
  Widget _buildRequirement(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 16,
            color: Colors.green,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}