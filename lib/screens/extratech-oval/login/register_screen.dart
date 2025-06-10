import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ems/core/app_colors.dart';
import 'package:ems/widgets/Extratech 0val/register_widget.dart';

/// A professionally implemented registration screen for general public users
/// with form validation and accessibility features.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Form and validation
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  // Focus nodes for better keyboard navigation
  final _fullNameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();
  
  // State variables
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;
  
  // Password strength indicators
  bool _hasMinLength = false;
  bool _hasUpperCase = false;
  bool _hasNumber = false;
  bool _hasSpecialChar = false;
  bool _showPasswordRules = false;

  @override
  void initState() {
    super.initState();
    
    // Set status bar settings
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));
    
    // Add listener to password field to track password strength
    _passwordController.addListener(_checkPasswordStrength);
  }

  @override
  void dispose() {
    // Clean up controllers
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    
    // Clean up focus nodes
    _fullNameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    
    super.dispose();
  }

  // Update password strength indicators as user types
  void _checkPasswordStrength() {
    final password = _passwordController.text;
    setState(() {
      _hasMinLength = password.length >= 8;
      _hasUpperCase = password.contains(RegExp(r'[A-Z]'));
      _hasNumber = password.contains(RegExp(r'[0-9]'));
      _hasSpecialChar = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
    });
  }

  // Full name validation with proper error message
  String? _validateFullName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Full name is required';
    }
    
    if (value.trim().split(' ').length < 2) {
      return 'Please enter your full name (first & last name)';
    }
    
    return null;
  }

  // Email validation with proper error message
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    // Comprehensive email pattern validation
    const emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
    if (!RegExp(emailPattern).hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }
  
  // Password validation with comprehensive checks
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (!_hasMinLength) {
      return 'Password must be at least 8 characters';
    }
    
    // Only enforce these rules for final validation, not for live checking
    if (_formKey.currentState?.validate() == true) {
      if (!_hasUpperCase) {
        return 'Password must contain at least one uppercase letter';
      }
      
      if (!_hasNumber) {
        return 'Password must contain at least one number';
      }
      
      if (!_hasSpecialChar) {
        return 'Password must contain at least one special character';
      }
    }
    
    return null;
  }
  
  // Confirm password validation
  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    
    if (value != _passwordController.text) {
      return 'Passwords do not match';
    }
    
    return null;
  }

  // Placeholder for future API integration
  Future<void> _registerUser() async {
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
      // Simulate network delay - this will be replaced with actual API call later
      await Future.delayed(const Duration(milliseconds: 1500));
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        // Success feedback
        HapticFeedback.mediumImpact();
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account created successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
        
        // Wait briefly then go back to login screen
        await Future.delayed(const Duration(milliseconds: 1500));
        if (mounted) {
          Navigator.pop(context); // Return to login screen
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'An unexpected error occurred. Please try again.';
        });
        
        // Error feedback
        HapticFeedback.vibrate();
      }
    }
  }

  // Navigate to login screen
  void _navigateToLogin() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions for responsive sizing
    final size = MediaQuery.of(context).size;
    final screenHeight = size.height;
    final screenWidth = size.width;
    
    // Calculate responsive sizes
    final isSmallScreen = screenHeight < 700;
    final verticalSpacing = isSmallScreen ? 12.0 : 16.0;
    final logoHeight = isSmallScreen ? screenHeight * 0.10 : 120.0;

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
            tooltip: 'Back', // Added for accessibility
          ),
        ),
        body: Stack(
          children: [
            // Background gradient - same as login screen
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: isSmallScreen ? 5 : screenHeight * 0.01),
                        
                        // Logo with semantic label for accessibility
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
                        
                        SizedBox(height: verticalSpacing * 0.8),
                        
                        // Registration message
                        Text(
                          'Create a new account',
                          style: TextStyle(
                            color: AppColors.primaryBlue,
                            fontSize: isSmallScreen ? 18 : 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        
                        SizedBox(height: verticalSpacing * 0.5),
                        
                        // Subtitle
                        Text(
                          'Please fill in the information below',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: isSmallScreen ? 13 : 14,
                          ),
                        ),
                        
                        SizedBox(height: verticalSpacing),
                        
                        // Error message if present
                        if (_errorMessage != null)
                          RegisterWidgets.buildErrorMessage(_errorMessage!),
                        
                        // Full name field with validation
                        RegisterWidgets.buildTextFormField(
                          controller: _fullNameController,
                          focusNode: _fullNameFocusNode,
                          hintText: 'Full Name',
                          prefixIcon: Icons.person_outline,
                          validator: _validateFullName,
                          textCapitalization: TextCapitalization.words,
                          keyboardType: TextInputType.name,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) {
                            FocusScope.of(context).requestFocus(_emailFocusNode);
                          },
                        ),
                        
                        SizedBox(height: verticalSpacing * 0.8),
                        
                        // Email field with validation
                        RegisterWidgets.buildTextFormField(
                          controller: _emailController,
                          focusNode: _emailFocusNode,
                          hintText: 'Email Address',
                          prefixIcon: Icons.email_outlined,
                          validator: _validateEmail,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) {
                            FocusScope.of(context).requestFocus(_passwordFocusNode);
                          },
                        ),
                        
                        SizedBox(height: verticalSpacing * 0.8),
                        
                        // Password field with validation
                        RegisterWidgets.buildTextFormField(
                          controller: _passwordController,
                          focusNode: _passwordFocusNode,
                          hintText: 'Password',
                          prefixIcon: Icons.lock_outline,
                          validator: _validatePassword,
                          obscureText: _obscurePassword,
                          hasSuffixIcon: true,
                          suffixIconIsVisible: !_obscurePassword,
                          onSuffixIconPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) {
                            FocusScope.of(context).requestFocus(_confirmPasswordFocusNode);
                          },
                          onTap: () {
                            setState(() {
                              _showPasswordRules = true;
                            });
                          },
                        ),
                        
                        // Password strength indicators
                        if (_showPasswordRules)
                          RegisterWidgets.buildPasswordStrengthIndicators(
                            hasMinLength: _hasMinLength,
                            hasUpperCase: _hasUpperCase,
                            hasNumber: _hasNumber,
                            hasSpecialChar: _hasSpecialChar,
                          ),
                        
                        SizedBox(height: verticalSpacing * 0.8),
                        
                        // Confirm Password field with validation
                        RegisterWidgets.buildTextFormField(
                          controller: _confirmPasswordController,
                          focusNode: _confirmPasswordFocusNode,
                          hintText: 'Confirm Password',
                          prefixIcon: Icons.lock_outline,
                          validator: _validateConfirmPassword,
                          obscureText: _obscureConfirmPassword,
                          hasSuffixIcon: true,
                          suffixIconIsVisible: !_obscureConfirmPassword,
                          onSuffixIconPressed: () {
                            setState(() {
                              _obscureConfirmPassword = !_obscureConfirmPassword;
                            });
                          },
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) {
                            FocusScope.of(context).unfocus();
                          },
                          onTap: () {
                            setState(() {
                              _showPasswordRules = false;
                            });
                          },
                        ),
                        
                        SizedBox(height: verticalSpacing * 1.5),
                        
                        // Register button
                        RegisterWidgets.buildRegisterButton(
                          onPressed: _registerUser,
                          isLoading: _isLoading,
                        ),
                        
                        SizedBox(height: verticalSpacing),
                        
                        // Already have account text
                        RegisterWidgets.buildAlreadyHaveAccountText(
                          onLoginPressed: _navigateToLogin,
                          isSmallScreen: isSmallScreen,
                        ),
                        
                        SizedBox(height: verticalSpacing),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            // Loading overlay
            if (_isLoading)
              RegisterWidgets.buildLoadingOverlay(),
          ],
        ),
      ),
    );
  }
}













// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:ems/core/app_colors.dart';

// /// A professionally implemented registration screen for general public users
// /// with form validation and accessibility features.
// class RegisterScreen extends StatefulWidget {
//   const RegisterScreen({Key? key}) : super(key: key);

//   @override
//   State<RegisterScreen> createState() => _RegisterScreenState();
// }

// class _RegisterScreenState extends State<RegisterScreen> {
//   // Form and validation
//   final _formKey = GlobalKey<FormState>();
//   final _fullNameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();
  
//   // Focus nodes for better keyboard navigation
//   final _fullNameFocusNode = FocusNode();
//   final _emailFocusNode = FocusNode();
//   final _passwordFocusNode = FocusNode();
//   final _confirmPasswordFocusNode = FocusNode();
  
//   // State variables
//   bool _isLoading = false;
//   bool _obscurePassword = true;
//   bool _obscureConfirmPassword = true;
//   String? _errorMessage;
  
//   // Password strength indicators
//   bool _hasMinLength = false;
//   bool _hasUpperCase = false;
//   bool _hasNumber = false;
//   bool _hasSpecialChar = false;
//   bool _showPasswordRules = false;

//   @override
//   void initState() {
//     super.initState();
    
//     // Set status bar settings
//     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//     ));
    
//     // Add listener to password field to track password strength
//     _passwordController.addListener(_checkPasswordStrength);
//   }

//   @override
//   void dispose() {
//     // Clean up controllers
//     _fullNameController.dispose();
//     _emailController.dispose();
//     _passwordController.dispose();
//     _confirmPasswordController.dispose();
    
//     // Clean up focus nodes
//     _fullNameFocusNode.dispose();
//     _emailFocusNode.dispose();
//     _passwordFocusNode.dispose();
//     _confirmPasswordFocusNode.dispose();
    
//     super.dispose();
//   }

//   // Update password strength indicators as user types
//   void _checkPasswordStrength() {
//     final password = _passwordController.text;
//     setState(() {
//       _hasMinLength = password.length >= 8;
//       _hasUpperCase = password.contains(RegExp(r'[A-Z]'));
//       _hasNumber = password.contains(RegExp(r'[0-9]'));
//       _hasSpecialChar = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
//     });
//   }

//   // Full name validation with proper error message
//   String? _validateFullName(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Full name is required';
//     }
    
//     if (value.trim().split(' ').length < 2) {
//       return 'Please enter your full name (first & last name)';
//     }
    
//     return null;
//   }

//   // Email validation with proper error message
//   String? _validateEmail(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Email is required';
//     }
    
//     // Comprehensive email pattern validation
//     const emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
//     if (!RegExp(emailPattern).hasMatch(value)) {
//       return 'Please enter a valid email address';
//     }
    
//     return null;
//   }
  
//   // Password validation with comprehensive checks
//   String? _validatePassword(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Password is required';
//     }
    
//     if (!_hasMinLength) {
//       return 'Password must be at least 8 characters';
//     }
    
//     // Only enforce these rules for final validation, not for live checking
//     if (_formKey.currentState?.validate() == true) {
//       if (!_hasUpperCase) {
//         return 'Password must contain at least one uppercase letter';
//       }
      
//       if (!_hasNumber) {
//         return 'Password must contain at least one number';
//       }
      
//       if (!_hasSpecialChar) {
//         return 'Password must contain at least one special character';
//       }
//     }
    
//     return null;
//   }
  
//   // Confirm password validation
//   String? _validateConfirmPassword(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Please confirm your password';
//     }
    
//     if (value != _passwordController.text) {
//       return 'Passwords do not match';
//     }
    
//     return null;
//   }

//   // Placeholder for future API integration
//   Future<void> _registerUser() async {
//     // Validate form first
//     if (!_formKey.currentState!.validate()) {
//       HapticFeedback.vibrate(); // Haptic feedback for validation failure
//       return;
//     }
    
//     // Dismiss keyboard and clear focus
//     FocusScope.of(context).unfocus();

//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       // Simulate network delay - this will be replaced with actual API call later
//       await Future.delayed(const Duration(milliseconds: 1500));
      
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
        
//         // Success feedback
//         HapticFeedback.mediumImpact();
        
//         // Show success message
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Account created successfully!'),
//             backgroundColor: Colors.green,
//             duration: Duration(seconds: 2),
//           ),
//         );
        
//         // Wait briefly then go back to login screen
//         await Future.delayed(const Duration(milliseconds: 1500));
//         if (mounted) {
//           Navigator.pop(context); // Return to login screen
//         }
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//           _errorMessage = 'An unexpected error occurred. Please try again.';
//         });
        
//         // Error feedback
//         HapticFeedback.vibrate();
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Get screen dimensions for responsive sizing
//     final size = MediaQuery.of(context).size;
//     final screenHeight = size.height;
//     final screenWidth = size.width;
    
//     // Calculate responsive sizes
//     final isSmallScreen = screenHeight < 700;
//     final verticalSpacing = isSmallScreen ? 12.0 : 16.0;
//     final logoHeight = isSmallScreen ? screenHeight * 0.10 : 120.0;

//     return GestureDetector(
//       // Dismiss keyboard when tapping outside
//       onTap: () => FocusScope.of(context).unfocus(),
//       child: Scaffold(
//         extendBodyBehindAppBar: true,
//         appBar: AppBar(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           leading: IconButton(
//             icon: Icon(Icons.arrow_back, color: AppColors.primaryBlue),
//             onPressed: () => Navigator.pop(context),
//             tooltip: 'Back', // Added for accessibility
//           ),
//         ),
//         body: Stack(
//           children: [
//             // Background gradient - same as login screen
//             Container(
//               width: double.infinity,
//               height: double.infinity,
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [
//                     Color(0xFFA1C7FF), // 0%
//                     Color(0xFFC4DCFF), // 11%
//                     Color(0xFFDBE7FE), // 23%
//                     Color(0xFFFEF9FC), // 41%
//                     Color(0xFFFFF4FB), // 74%
//                     Color(0xFFFDE8F5), // 100%
//                   ],
//                   stops: [0.0, 0.11, 0.23, 0.41, 0.74, 1.0],
//                 ),
//               ),
//             ),
            
//             // Main content
//             SafeArea(
//               child: Form(
//                 key: _formKey,
//                 child: SingleChildScrollView(
//                   physics: const ClampingScrollPhysics(),
//                   keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//                   child: Padding(
//                     padding: EdgeInsets.symmetric(
//                       horizontal: screenWidth * 0.06,
//                       vertical: screenHeight * 0.02,
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       children: [
//                         SizedBox(height: isSmallScreen ? 5 : screenHeight * 0.01),
                        
//                         // Logo with semantic label for accessibility
//                         Semantics(
//                           label: 'Extratech Oval Logo',
//                           image: true,
//                           child: Image.asset(
//                             'assets/Oval Logo.png',
//                             width: screenWidth * 0.5,
//                             height: logoHeight,
//                             fit: BoxFit.contain,
//                           ),
//                         ),
                        
//                         SizedBox(height: verticalSpacing * 0.8),
                        
//                         // Registration message
//                         Text(
//                           'Create a new account',
//                           style: TextStyle(
//                             color: AppColors.primaryBlue,
//                             fontSize: isSmallScreen ? 18 : 20,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
                        
//                         SizedBox(height: verticalSpacing * 0.5),
                        
//                         // Subtitle
//                         Text(
//                           'Please fill in the information below',
//                           style: TextStyle(
//                             color: Colors.grey.shade700,
//                             fontSize: isSmallScreen ? 13 : 14,
//                           ),
//                         ),
                        
//                         SizedBox(height: verticalSpacing),
                        
//                         // Error message if present
//                         if (_errorMessage != null)
//                           _buildErrorMessage(_errorMessage!),
                        
//                         // Full name field with validation
//                         _buildFullNameField(),
                        
//                         SizedBox(height: verticalSpacing * 0.8),
                        
//                         // Email field with validation
//                         _buildEmailField(),
                        
//                         SizedBox(height: verticalSpacing * 0.8),
                        
//                         // Password field with validation
//                         _buildPasswordField(),
                        
//                         // Password strength indicators
//                         if (_showPasswordRules)
//                           _buildPasswordStrengthIndicators(),
                        
//                         SizedBox(height: verticalSpacing * 0.8),
                        
//                         // Confirm Password field with validation
//                         _buildConfirmPasswordField(),
                        
//                         SizedBox(height: verticalSpacing * 1.5),
                        
//                         // Register button
//                         _buildRegisterButton(),
                        
//                         SizedBox(height: verticalSpacing),
                        
//                         // Already have account text
//                         _buildAlreadyHaveAccountText(isSmallScreen),
                        
//                         SizedBox(height: verticalSpacing),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
            
//             // Loading overlay
//             if (_isLoading)
//               Positioned.fill(
//                 child: Container(
//                   color: Colors.black.withOpacity(0.3),
//                   child: Center(
//                     child: Container(
//                       padding: const EdgeInsets.all(20),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: const CircularProgressIndicator(),
//                     ),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Widget for displaying error messages
//   Widget _buildErrorMessage(String message) {
//     return Container(
//       width: double.infinity,
//       margin: const EdgeInsets.only(bottom: 16),
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//       decoration: BoxDecoration(
//         color: Colors.red.shade50,
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: Colors.red.shade200),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           Icon(Icons.error_outline, size: 20, color: Colors.red.shade700),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               message,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.red.shade700,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Full name field with validation
//   Widget _buildFullNameField() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(6),
//         border: Border.all(color: Colors.grey.shade300),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: TextFormField(
//         controller: _fullNameController,
//         focusNode: _fullNameFocusNode,
//         textCapitalization: TextCapitalization.words,
//         keyboardType: TextInputType.name,
//         textInputAction: TextInputAction.next,
//         onFieldSubmitted: (_) {
//           FocusScope.of(context).requestFocus(_emailFocusNode);
//         },
//         validator: _validateFullName,
//         decoration: InputDecoration(
//           hintText: 'Full Name',
//           hintStyle: TextStyle(color: Colors.grey.shade400),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
//           border: InputBorder.none,
//           errorStyle: TextStyle(
//             color: Colors.red.shade700,
//             fontSize: 12,
//             height: 0.8,
//           ),
//           prefixIcon: Icon(
//             Icons.person_outline,
//             color: Colors.grey.shade500,
//             size: 20,
//           ),
//         ),
//       ),
//     );
//   }

//   // Email field with validation
//   Widget _buildEmailField() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(6),
//         border: Border.all(color: Colors.grey.shade300),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: TextFormField(
//         controller: _emailController,
//         focusNode: _emailFocusNode,
//         keyboardType: TextInputType.emailAddress,
//         textInputAction: TextInputAction.next,
//         autocorrect: false,
//         enableSuggestions: true,
//         onFieldSubmitted: (_) {
//           FocusScope.of(context).requestFocus(_passwordFocusNode);
//         },
//         validator: _validateEmail,
//         decoration: InputDecoration(
//           hintText: 'Email Address',
//           hintStyle: TextStyle(color: Colors.grey.shade400),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
//           border: InputBorder.none,
//           errorStyle: TextStyle(
//             color: Colors.red.shade700,
//             fontSize: 12,
//             height: 0.8,
//           ),
//           prefixIcon: Icon(
//             Icons.email_outlined,
//             color: Colors.grey.shade500,
//             size: 20,
//           ),
//         ),
//       ),
//     );
//   }

//   // Password field with validation
//   Widget _buildPasswordField() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(6),
//         border: Border.all(color: Colors.grey.shade300),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: TextFormField(
//         controller: _passwordController,
//         focusNode: _passwordFocusNode,
//         obscureText: _obscurePassword,
//         textInputAction: TextInputAction.next,
//         autocorrect: false,
//         enableSuggestions: false,
//         validator: _validatePassword,
//         onFieldSubmitted: (_) {
//           FocusScope.of(context).requestFocus(_confirmPasswordFocusNode);
//         },
//         onTap: () {
//           setState(() {
//             _showPasswordRules = true;
//           });
//         },
//         decoration: InputDecoration(
//           hintText: 'Password',
//           hintStyle: TextStyle(color: Colors.grey.shade400),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
//           border: InputBorder.none,
//           errorStyle: TextStyle(
//             color: Colors.red.shade700,
//             fontSize: 12,
//             height: 0.8,
//           ),
//           prefixIcon: Icon(
//             Icons.lock_outline,
//             color: Colors.grey.shade500,
//             size: 20,
//           ),
//           suffixIcon: IconButton(
//             icon: Icon(
//               _obscurePassword ? Icons.visibility_off : Icons.visibility,
//               color: Colors.grey.shade400,
//               semanticLabel: _obscurePassword ? 'Show password' : 'Hide password',
//             ),
//             onPressed: () {
//               setState(() {
//                 _obscurePassword = !_obscurePassword;
//               });
//               HapticFeedback.selectionClick();
//             },
//             padding: EdgeInsets.zero,
//             constraints: const BoxConstraints(),
//             splashRadius: 20,
//           ),
//           suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
//         ),
//       ),
//     );
//   }

//   // Password strength indicators
//   Widget _buildPasswordStrengthIndicators() {
//     return Container(
//       width: double.infinity,
//       margin: const EdgeInsets.only(top: 8),
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.9),
//         borderRadius: BorderRadius.circular(6),
//         border: Border.all(color: Colors.grey.shade300),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'Your password must have:',
//             style: TextStyle(
//               fontSize: 13,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           const SizedBox(height: 8),
//           _buildStrengthIndicator(
//             'At least 8 characters',
//             _hasMinLength,
//           ),
//           _buildStrengthIndicator(
//             'At least one uppercase letter (A-Z)',
//             _hasUpperCase,
//           ),
//           _buildStrengthIndicator(
//             'At least one number (0-9)',
//             _hasNumber,
//           ),
//           _buildStrengthIndicator(
//             'At least one special character (!@#\$%^&*)',
//             _hasSpecialChar,
//           ),
//         ],
//       ),
//     );
//   }

//   // Individual password strength indicator
//   Widget _buildStrengthIndicator(String text, bool isMet) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 4),
//       child: Row(
//         children: [
//           Icon(
//             isMet ? Icons.check_circle : Icons.circle_outlined,
//             color: isMet ? Colors.green : Colors.grey.shade400,
//             size: 16,
//           ),
//           const SizedBox(width: 8),
//           Text(
//             text,
//             style: TextStyle(
//               fontSize: 12,
//               color: isMet ? Colors.green.shade800 : Colors.grey.shade700,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Confirm password field with validation
//   Widget _buildConfirmPasswordField() {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(6),
//         border: Border.all(color: Colors.grey.shade300),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.03),
//             blurRadius: 4,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: TextFormField(
//         controller: _confirmPasswordController,
//         focusNode: _confirmPasswordFocusNode,
//         obscureText: _obscureConfirmPassword,
//         textInputAction: TextInputAction.done,
//         autocorrect: false,
//         enableSuggestions: false,
//         validator: _validateConfirmPassword,
//         onFieldSubmitted: (_) {
//           FocusScope.of(context).unfocus();
//         },
//         onTap: () {
//           setState(() {
//             _showPasswordRules = false;
//           });
//         },
//         decoration: InputDecoration(
//           hintText: 'Confirm Password',
//           hintStyle: TextStyle(color: Colors.grey.shade400),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
//           border: InputBorder.none,
//           errorStyle: TextStyle(
//             color: Colors.red.shade700,
//             fontSize: 12,
//             height: 0.8,
//           ),
//           prefixIcon: Icon(
//             Icons.lock_outline,
//             color: Colors.grey.shade500,
//             size: 20,
//           ),
//           suffixIcon: IconButton(
//             icon: Icon(
//               _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
//               color: Colors.grey.shade400,
//               semanticLabel: _obscureConfirmPassword ? 'Show password' : 'Hide password',
//             ),
//             onPressed: () {
//               setState(() {
//                 _obscureConfirmPassword = !_obscureConfirmPassword;
//               });
//               HapticFeedback.selectionClick();
//             },
//             padding: EdgeInsets.zero,
//             constraints: const BoxConstraints(),
//             splashRadius: 20,
//           ),
//           suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
//         ),
//       ),
//     );
//   }

//   // Register button
//   Widget _buildRegisterButton() {
//     return SizedBox(
//       width: double.infinity,
//       height: 50,
//       child: ElevatedButton(
//         onPressed: _isLoading ? null : _registerUser,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: AppColors.primaryBlue,
//           foregroundColor: Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(8),
//           ),
//           elevation: 0,
//           disabledBackgroundColor: AppColors.primaryBlue.withOpacity(0.5),
//         ),
//         child: const Text(
//           'Create Account',
//           style: TextStyle(
//             fontSize: 16,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//     );
//   }

//   // Already have account text
//   Widget _buildAlreadyHaveAccountText(bool isSmallScreen) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(
//           "Already have an account? ",
//           style: TextStyle(
//             color: Colors.black,
//             fontSize: isSmallScreen ? 12 : 14,
//           ),
//         ),
//         GestureDetector(
//           onTap: () {
//             HapticFeedback.selectionClick();
//             Navigator.pop(context); // Go back to login screen
//           },
//           child: Padding(
//             padding: const EdgeInsets.all(4.0), // Increased tap target
//             child: Text(
//               "Sign in",
//               style: TextStyle(
//                 color: AppColors.accentPink,
//                 fontSize: isSmallScreen ? 12 : 14,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }