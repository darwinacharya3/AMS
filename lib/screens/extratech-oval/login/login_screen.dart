import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ems/core/app_colors.dart';
import 'package:ems/screens/extratech-oval/login/register_screen.dart';
import 'package:ems/screens/extratech-oval/membership/membership_card_oval_screen.dart'; // Updated import
import 'package:ems/services/secure_storage_service.dart';
import 'package:ems/services/Extratech_oval/auth_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ems/Providers/Extratech_oval/membership_oval_providers.dart';
import 'package:ems/widgets/Extratech_0val/Login/login_widget.dart';

/// A professionally implemented login screen for general public users
/// integrated with the backend authentication API.
class ExtratechOvalScreen extends StatefulWidget {
  const ExtratechOvalScreen({Key? key}) : super(key: key);

  @override
  State<ExtratechOvalScreen> createState() => _ExtratechOvalScreenState();
}

class _ExtratechOvalScreenState extends State<ExtratechOvalScreen> with WidgetsBindingObserver {
  // Form and validation
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  
  // State variables
  bool _rememberMe = false;
  bool _obscureText = true;
  bool _isLoading = false;
  String? _errorMessage;
  bool _hasCheckedLoginStatus = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    // Immediately check login status and prevent UI flashing
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkLoginStatusImmediate();
    });
    
    // Set status bar settings
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // When app resumes from background, check login status again
    if (state == AppLifecycleState.resumed) {
      _checkLoginStatusImmediate();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  // Load saved credentials if "Remember Me" was checked previously
  Future<void> _loadSavedCredentials() async {
    try {
      final email = await SecureStorageService.getUserEmail();
      final password = await SecureStorageService.getUserPassword();
      
      if (email != null && password != null && mounted) {
        setState(() {
          _emailController.text = email;
          _passwordController.text = password;
          _rememberMe = true;
        });
      }
    } catch (e) {
      // Silently handle errors without disrupting the UI
    }
  }

  // Immediate check for login status with no delay
  Future<void> _checkLoginStatusImmediate() async {
    if (_hasCheckedLoginStatus) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      final token = await SecureStorageService.getToken();
      
      // Reset form data for clean state
      _resetAllFormData();
      
      // If user is logged in, navigate to general membership card screen immediately
      if (token != null && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const GeneralMembershipCardScreen()),
        );
      } else {
        // Only load credentials if we're staying on the login screen
        await _loadSavedCredentials();
      }
    } catch (e) {
      // Handle error silently
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasCheckedLoginStatus = true;
        });
      }
    }
  }

  // Reset all form data for clean login/logout experience
  void _resetAllFormData() {
    try {
      final container = ProviderContainer();
      
      // Reset personal details
      container.read(firstNameProvider.notifier).state = '';
      container.read(middleNameProvider.notifier).state = '';
      container.read(lastNameProvider.notifier).state = '';
      container.read(dobProvider.notifier).state = '';
      container.read(emailProvider.notifier).state = '';
      container.read(phoneProvider.notifier).state = '';
      container.read(addressProvider.notifier).state = '';
      container.read(selectedCountryIdProvider.notifier).state = null;
      container.read(selectedStateIdProvider.notifier).state = null;
      container.read(selectedGeneralMembershipTypeProvider.notifier).state = null;
      container.read(generalPaidAmountProvider.notifier).state = '';
      
      // Reset uploaded files
      container.read(photoProvider.notifier).state = null;
      container.read(generalPaymentSlipProvider.notifier).state = null;
      container.read(citizenshipFrontProvider.notifier).state = null;
      container.read(citizenshipBackProvider.notifier).state = null;
      container.read(commentsProvider.notifier).state = '';
    } catch (e) {
      // Silently handle any errors in form reset
    }
  }

  // Email validation with proper error message
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    
    // Basic email pattern validation
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    
    return null;
  }
  
  // Password validation with 6-character minimum
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    
    return null;
  }

  // Method to handle sign in with email and password
  Future<void> _signInWithEmailPassword() async {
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
      // Reset form data
      _resetAllFormData();
      
      // Get form values
      final email = _emailController.text.trim();
      final password = _passwordController.text;
      
      // Call the API to authenticate
      final response = await AuthService.login(email, password);
      
      // Extract token and user info from response
      final token = response['token'] ?? '';
      final userInfo = response['user']; // This might contain user details
      
      if (token.isNotEmpty) {
        // Save token
        await SecureStorageService.saveToken(token);
        
        // Save user email (either from response or input)
        if (userInfo != null && userInfo is Map<String, dynamic>) {
          // Save user info from response if available
          final userEmail = userInfo['email'] ?? email;
          await SecureStorageService.saveUserEmail(userEmail);
          
          // You can save additional user details here if needed
          // e.g., name, id, role, etc.
        } else {
          // If no user info in response, save the input email
          await SecureStorageService.saveUserEmail(email);
        }
        
        // Handle "Remember Me"
        if (_rememberMe) {
          await SecureStorageService.saveUserPassword(password);
        } else {
          // Clear saved password if remember me is not checked
          await SecureStorageService.removeUserPassword();
        }

        if (mounted) {
          // Success feedback
          HapticFeedback.lightImpact();
          
          // Show brief success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Signed in successfully'),
              duration: Duration(seconds: 2),
              backgroundColor: Colors.green,
            ),
          );
          
          // Navigate to general membership card screen and pass the response data
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => GeneralMembershipCardScreen(
                initialData: response,
              ),
            ),
          );
        }
      } else {
        throw Exception('Invalid response from server');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString().contains('Exception:') 
              ? e.toString().split('Exception: ')[1] 
              : 'Authentication failed. Please try again.';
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

  // Handle "Forgot Password" tap
  void _handleForgotPassword() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Forgot password feature coming soon')),
    );
  }

  // Navigate to membership card screen for new registration
  void _navigateToMembershipScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Show a loading screen while checking login status initially
    if (!_hasCheckedLoginStatus) {
      return Scaffold(
        body: Container(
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
          child: const Center(
            child: CircularProgressIndicator(
              color: Colors.white,
            ),
          ),
        ),
      );
    }
    
    // Get screen dimensions for responsive sizing
    final size = MediaQuery.of(context).size;
    final screenHeight = size.height;
    final screenWidth = size.width;
    
    // Calculate responsive sizes
    final isSmallScreen = screenHeight < 700;
    final verticalSpacing = isSmallScreen ? 12.0 : 24.0;
    final logoHeight = isSmallScreen ? screenHeight * 0.12 : 140.0;

    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop();
        return false;
      },
      child: GestureDetector(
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
              // Background gradient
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
                          minHeight: screenHeight - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(height: isSmallScreen ? 10 : screenHeight * 0.02),
                            
                            // Logo with semantic label for accessibility
                            Semantics(
                              label: 'Extratech Oval Logo',
                              image: true,
                              child: Image.asset(
                                'assets/Oval Logo.png',
                                width: screenWidth * 0.6,
                                height: logoHeight,
                                fit: BoxFit.contain,
                              ),
                            ),
                            
                            SizedBox(height: verticalSpacing),
                            
                            // Login message
                            Text(
                              'Please, login to continue.',
                              style: TextStyle(
                                color: AppColors.primaryBlue,
                                fontSize: isSmallScreen ? 16 : 18,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            
                            SizedBox(height: verticalSpacing * 0.8),
                            
                            // Error message if present
                            if (_errorMessage != null)
                              LoginWidgets.buildErrorMessage(_errorMessage!),
                            
                            // Email/username field with validation
                            LoginWidgets.buildTextFormField(
                              controller: _emailController,
                              focusNode: _emailFocusNode,
                              hintText: 'Email or Username',
                              prefixIcon: Icons.email_outlined,
                              validator: _validateEmail,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              onFieldSubmitted: (_) {
                                FocusScope.of(context).requestFocus(_passwordFocusNode);
                              },
                            ),
                            
                            SizedBox(height: verticalSpacing * 0.6),
                            
                            // Password field with validation - Fixed keyboard submission
                            LoginWidgets.buildTextFormField(
                              controller: _passwordController,
                              focusNode: _passwordFocusNode,
                              hintText: 'Password',
                              prefixIcon: Icons.lock_outline,
                              validator: _validatePassword,
                              obscureText: _obscureText,
                              toggleObscureText: true,
                              onToggleObscureText: () {
                                setState(() {
                                  _obscureText = !_obscureText;
                                });
                                HapticFeedback.selectionClick();
                              },
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) {
                                // Just unfocus the field, don't trigger login
                                FocusScope.of(context).unfocus();
                              },
                            ),
                            
                            SizedBox(height: verticalSpacing * 0.6),
                            
                            // Remember me & Forgot password
                            LoginWidgets.buildRememberMeAndForgotPassword(
                              rememberMe: _rememberMe,
                              onRememberMeChanged: (value) {
                                setState(() {
                                  _rememberMe = value ?? false;
                                });
                              },
                              onForgotPasswordPressed: _handleForgotPassword,
                              isSmallScreen: isSmallScreen,
                            ),
                            
                            SizedBox(height: verticalSpacing),
                            
                            // Login button
                            LoginWidgets.buildLoginButton(
                              onPressed: _signInWithEmailPassword,
                              isLoading: _isLoading,
                            ),
                            
                            SizedBox(height: verticalSpacing),
                            
                            SizedBox(height: verticalSpacing * 0.5),
                            
                            // Register now - modified to navigate to membership screen
                            LoginWidgets.buildRegisterNowText(
                              onRegisterPressed: _navigateToMembershipScreen,
                              isSmallScreen: isSmallScreen,
                            ),
                            
                            SizedBox(height: verticalSpacing * 0.8),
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
      ),
    );
  }
}











// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:ems/core/app_colors.dart';
// import 'package:ems/screens/extratech-oval/membership/membership_card_oval_screen.dart';
// import 'package:ems/services/secure_storage_service.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:ems/Providers/Extratech_oval/membership_oval_providers.dart';
// import 'package:ems/widgets/Extratech 0val/login_widget.dart';


// class ExtratechOvalScreen extends StatefulWidget {
//   const ExtratechOvalScreen({Key? key}) : super(key: key);

//   @override
//   State<ExtratechOvalScreen> createState() => _ExtratechOvalScreenState();
// }

// class _ExtratechOvalScreenState extends State<ExtratechOvalScreen> {
//   // Form and validation
//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _emailFocusNode = FocusNode();
//   final _passwordFocusNode = FocusNode();
  
//   // State variables
//   bool _rememberMe = false;
//   bool _obscureText = true;
//   bool _isLoading = false;
//   String? _errorMessage;

//   @override
//   void initState() {
//     super.initState();
//     _checkLoginStatus();
//     _loadSavedCredentials();
    
//     // Set status bar settings
//     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//     ));
//   }

//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     _emailFocusNode.dispose();
//     _passwordFocusNode.dispose();
//     super.dispose();
//   }

//   // Load saved credentials if "Remember Me" was checked previously
//   Future<void> _loadSavedCredentials() async {
//     try {
//       final email = await SecureStorageService.getUserEmail();
//       final password = await SecureStorageService.getUserPassword();
      
//       if (email != null && password != null && mounted) {
//         setState(() {
//           _emailController.text = email;
//           _passwordController.text = password;
//           _rememberMe = true;
//         });
//       }
//     } catch (e) {
//       // Silently handle errors without disrupting the UI
//     }
//   }

//   // Check if the user is already logged in
//   Future<void> _checkLoginStatus() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });
    
//     try {
//       final token = await SecureStorageService.getToken();
      
//       // Reset form data for clean state
//       _resetAllFormData();
      
//       // If user is logged in, navigate to membership card screen
//       if (token != null && mounted) {
//         // Add a slight delay to allow the UI to render before navigation
//         Future.delayed(const Duration(milliseconds: 300), () {
//           if (mounted) {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//             );
//           }
//         });
//       }
//     } catch (e) {
//       // Handle error silently
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   // Reset all form data for clean login/logout experience
//   void _resetAllFormData() {
//     try {
//       final container = ProviderContainer();
      
//       // Reset personal details
//       container.read(firstNameProvider.notifier).state = '';
//       container.read(middleNameProvider.notifier).state = '';
//       container.read(lastNameProvider.notifier).state = '';
//       container.read(dobProvider.notifier).state = '';
//       container.read(emailProvider.notifier).state = '';
//       container.read(phoneProvider.notifier).state = '';
//       container.read(addressProvider.notifier).state = '';
//       container.read(selectedCountryIdProvider.notifier).state = null;
//       container.read(selectedStateIdProvider.notifier).state = null;
//       container.read(selectedGeneralMembershipTypeProvider.notifier).state = null;
//       container.read(generalPaidAmountProvider.notifier).state = '';
      
//       // Reset uploaded files
//       container.read(photoProvider.notifier).state = null;
//       container.read(generalPaymentSlipProvider.notifier).state = null;
//       container.read(citizenshipFrontProvider.notifier).state = null;
//       container.read(citizenshipBackProvider.notifier).state = null;
//       container.read(commentsProvider.notifier).state = '';
//     } catch (e) {
//       // Silently handle any errors in form reset
//     }
//   }

//   // Email validation with proper error message
//   String? _validateEmail(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Email is required';
//     }
    
//     // Basic email pattern validation
//     final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
//     if (!emailRegex.hasMatch(value)) {
//       return 'Please enter a valid email address';
//     }
    
//     return null;
//   }
  
//   // Password validation
//   String? _validatePassword(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Password is required';
//     }
    
//     if (value.length < 6) {
//       return 'Password must be at least 6 characters';
//     }
    
//     return null;
//   }

//   // Method to handle sign in with email and password
//   // Currently using a placeholder implementation that will be replaced with actual backend integration
//   Future<void> _signInWithEmailPassword() async {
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
//       // Reset form data
//       _resetAllFormData();
      
//       // Get form values
//       final email = _emailController.text.trim();
//       final password = _passwordController.text;
      
//       // TODO: Replace with actual backend authentication
//       // This is a placeholder implementation
//       await Future.delayed(const Duration(seconds: 1)); // Simulating network request
      
//       // Save user info on successful login
//       await SecureStorageService.saveUserEmail(email);
//       await SecureStorageService.saveToken("placeholder-token");
      
//       // Handle "Remember Me"
//       if (_rememberMe) {
//         await SecureStorageService.saveUserPassword(password);
//       } else {
//         // Clear saved password if remember me is not checked
//         await SecureStorageService.removeUserPassword();
//       }

//       if (mounted) {
//         // Success feedback
//         HapticFeedback.lightImpact();
        
//         // Show brief success message
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Signed in successfully'),
//             duration: Duration(seconds: 2),
//             backgroundColor: Colors.green,
//           ),
//         );
        
//         // Navigate to membership screen
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//           _errorMessage = 'Authentication failed. Please try again.';
//         });
        
//         // Error feedback
//         HapticFeedback.vibrate();
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   // Handle "Forgot Password" tap
//   void _handleForgotPassword() {
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Forgot password feature coming soon')),
//     );
//   }

//   // Navigate to membership card screen for new registration
//   void _navigateToMembershipScreen() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Get screen dimensions for responsive sizing
//     final size = MediaQuery.of(context).size;
//     final screenHeight = size.height;
//     final screenWidth = size.width;
    
//     // Calculate responsive sizes
//     final isSmallScreen = screenHeight < 700;
//     final verticalSpacing = isSmallScreen ? 12.0 : 24.0;
//     final logoHeight = isSmallScreen ? screenHeight * 0.12 : 140.0;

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
//             // Background gradient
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
//                     child: ConstrainedBox(
//                       constraints: BoxConstraints(
//                         minHeight: screenHeight - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           SizedBox(height: isSmallScreen ? 10 : screenHeight * 0.02),
                          
//                           // Logo with semantic label for accessibility
//                           Semantics(
//                             label: 'Extratech Oval Logo',
//                             image: true,
//                             child: Image.asset(
//                               'assets/Oval Logo.png',
//                               width: screenWidth * 0.6,
//                               height: logoHeight,
//                               fit: BoxFit.contain,
//                             ),
//                           ),
                          
//                           SizedBox(height: verticalSpacing),
                          
//                           // Login message
//                           Text(
//                             'Please, login to continue.',
//                             style: TextStyle(
//                               color: AppColors.primaryBlue,
//                               fontSize: isSmallScreen ? 16 : 18,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
                          
//                           SizedBox(height: verticalSpacing * 0.8),
                          
//                           // Error message if present
//                           if (_errorMessage != null)
//                             LoginWidgets.buildErrorMessage(_errorMessage!),
                          
//                           // Email/username field with validation
//                           LoginWidgets.buildTextFormField(
//                             controller: _emailController,
//                             focusNode: _emailFocusNode,
//                             hintText: 'Email or Username',
//                             prefixIcon: Icons.email_outlined,
//                             validator: _validateEmail,
//                             keyboardType: TextInputType.emailAddress,
//                             textInputAction: TextInputAction.next,
//                             onFieldSubmitted: (_) {
//                               FocusScope.of(context).requestFocus(_passwordFocusNode);
//                             },
//                           ),
                          
//                           SizedBox(height: verticalSpacing * 0.6),
                          
//                           // Password field with validation
//                           LoginWidgets.buildTextFormField(
//                             controller: _passwordController,
//                             focusNode: _passwordFocusNode,
//                             hintText: 'Password',
//                             prefixIcon: Icons.lock_outline,
//                             validator: _validatePassword,
//                             obscureText: _obscureText,
//                             toggleObscureText: true,
//                             onToggleObscureText: () {
//                               setState(() {
//                                 _obscureText = !_obscureText;
//                               });
//                               HapticFeedback.selectionClick();
//                             },
//                             textInputAction: TextInputAction.done,
//                             onFieldSubmitted: (_) {
//                               FocusScope.of(context).unfocus();
//                             },
//                           ),
                          
//                           SizedBox(height: verticalSpacing * 0.6),
                          
//                           // Remember me & Forgot password
//                           LoginWidgets.buildRememberMeAndForgotPassword(
//                             rememberMe: _rememberMe,
//                             onRememberMeChanged: (value) {
//                               setState(() {
//                                 _rememberMe = value ?? false;
//                               });
//                             },
//                             onForgotPasswordPressed: _handleForgotPassword,
//                             isSmallScreen: isSmallScreen,
//                           ),
                          
//                           SizedBox(height: verticalSpacing),
                          
//                           // Login button
//                           LoginWidgets.buildLoginButton(
//                             onPressed: _signInWithEmailPassword,
//                             isLoading: _isLoading,
//                           ),
                          
//                           SizedBox(height: verticalSpacing),
                          
//                           // Modified register now section (removed divider and Google login)
//                           SizedBox(height: verticalSpacing * 0.5),
                          
//                           // Register now - modified to navigate to membership screen
//                           LoginWidgets.buildRegisterNowText(
//                             onRegisterPressed: _navigateToMembershipScreen,
//                             isSmallScreen: isSmallScreen,
//                           ),
                          
//                           SizedBox(height: verticalSpacing * 0.8),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
            
//             // Loading overlay
//             if (_isLoading)
//               LoginWidgets.buildLoadingOverlay(),
//           ],
//         ),
//       ),
//     );
//   }
// }
















// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:ems/core/app_colors.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:ems/screens/extratech-oval/membership/membership_card_oval_screen.dart';
// import 'package:ems/services/secure_storage_service.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:ems/Providers/Extratech_oval/membership_oval_providers.dart';
// import 'package:ems/screens/extratech-oval/login/register_screen.dart';
// import 'package:ems/widgets/Extratech 0val/login_widget.dart';


// class ExtratechOvalScreen extends StatefulWidget {
//   const ExtratechOvalScreen({Key? key}) : super(key: key);

//   @override
//   State<ExtratechOvalScreen> createState() => _ExtratechOvalScreenState();
// }

// class _ExtratechOvalScreenState extends State<ExtratechOvalScreen> {
//   // Form and validation
//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _emailFocusNode = FocusNode();
//   final _passwordFocusNode = FocusNode();
  
//   // State variables
//   bool _rememberMe = false;
//   bool _obscureText = true;
//   bool _isLoading = false;
//   String? _errorMessage;
  
//   // Authentication instances
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final GoogleSignIn _googleSignIn = GoogleSignIn();

//   @override
//   void initState() {
//     super.initState();
//     _checkLoginStatus();
//     _loadSavedCredentials();
    
//     // Set status bar settings
//     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//     ));
//   }

//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     _emailFocusNode.dispose();
//     _passwordFocusNode.dispose();
//     super.dispose();
//   }

//   // Load saved credentials if "Remember Me" was checked previously
//   Future<void> _loadSavedCredentials() async {
//     try {
//       final email = await SecureStorageService.getUserEmail();
//       final password = await SecureStorageService.getUserPassword();
      
//       if (email != null && password != null && mounted) {
//         setState(() {
//           _emailController.text = email;
//           _passwordController.text = password;
//           _rememberMe = true;
//         });
//       }
//     } catch (e) {
//       // Silently handle errors without disrupting the UI
//     }
//   }

//   // Check if the user is already logged in
//   Future<void> _checkLoginStatus() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });
    
//     try {
//       final token = await SecureStorageService.getToken();
//       final currentUser = _auth.currentUser;
      
//       // Reset form data for clean state
//       _resetAllFormData();
      
//       // If user is logged in, navigate to membership card screen
//       if (token != null && currentUser != null && mounted) {
//         await SecureStorageService.saveUserEmail(currentUser.email ?? '');
        
//         // Add a slight delay to allow the UI to render before navigation
//         Future.delayed(const Duration(milliseconds: 300), () {
//           if (mounted) {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//             );
//           }
//         });
//       }
//     } catch (e) {
//       // Handle error silently
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   // Reset all form data for clean login/logout experience
//   void _resetAllFormData() {
//     try {
//       final container = ProviderContainer();
      
//       // Reset personal details
//       container.read(firstNameProvider.notifier).state = '';
//       container.read(middleNameProvider.notifier).state = '';
//       container.read(lastNameProvider.notifier).state = '';
//       container.read(dobProvider.notifier).state = '';
//       container.read(emailProvider.notifier).state = '';
//       container.read(phoneProvider.notifier).state = '';
//       container.read(addressProvider.notifier).state = '';
//       container.read(selectedCountryIdProvider.notifier).state = null;
//       container.read(selectedStateIdProvider.notifier).state = null;
//       container.read(selectedGeneralMembershipTypeProvider.notifier).state = null;
//       container.read(generalPaidAmountProvider.notifier).state = '';
      
//       // Reset uploaded files
//       container.read(photoProvider.notifier).state = null;
//       container.read(generalPaymentSlipProvider.notifier).state = null;
//       container.read(citizenshipFrontProvider.notifier).state = null;
//       container.read(citizenshipBackProvider.notifier).state = null;
//       container.read(commentsProvider.notifier).state = '';
//     } catch (e) {
//       // Silently handle any errors in form reset
//     }
//   }

//   // Email validation with proper error message
//   String? _validateEmail(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Email is required';
//     }
    
//     // Basic email pattern validation
//     final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
//     if (!emailRegex.hasMatch(value)) {
//       return 'Please enter a valid email address';
//     }
    
//     return null;
//   }
  
//   // Password validation
//   String? _validatePassword(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Password is required';
//     }
    
//     if (value.length < 6) {
//       return 'Password must be at least 6 characters';
//     }
    
//     return null;
//   }

//   // Method to handle sign in with Google
//   Future<void> _signInWithGoogle() async {
//     // Dismiss keyboard and clear focus
//     FocusScope.of(context).unfocus();
    
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       // Sign out first to ensure clean state
//       try {
//         await _googleSignIn.signOut();
//         await _auth.signOut();
//       } catch (signOutError) {
//         // Continue with sign in even if sign out fails
//       }
      
//       // Reset form data
//       _resetAllFormData();
      
//       // Attempt Google sign-in
//       final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
//       // Handle user cancellation
//       if (googleUser == null) {
//         if (mounted) {
//           setState(() {
//             _isLoading = false;
//           });
//         }
//         return;
//       }

//       // Get authentication credentials
//       final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
//       final credential = GoogleAuthProvider.credential(
//         accessToken: googleAuth.accessToken,
//         idToken: googleAuth.idToken,
//       );

//       // Sign in to Firebase with the Google credentials
//       final userCredential = await _auth.signInWithCredential(credential);
      
//       if (userCredential.user != null) {
//         // Save user info to secure storage
//         await SecureStorageService.saveUserEmail(userCredential.user?.email ?? '');
//         await SecureStorageService.saveToken(await userCredential.user?.getIdToken() ?? '');
        
//         if (mounted) {
//           // Success feedback
//           HapticFeedback.lightImpact();
          
//           // Show brief success message
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text('Signed in as ${userCredential.user?.displayName}'),
//               duration: const Duration(seconds: 2),
//               backgroundColor: Colors.green,
//             ),
//           );
          
//           // Navigate to membership screen
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//           );
//         }
//       }
//     } catch (e) {
//       // Handle specific errors
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//           _errorMessage = 'Failed to sign in with Google. Please try again.';
//         });
        
//         // Error feedback
//         HapticFeedback.vibrate();
//       }
//     } finally {
//       if (mounted && _isLoading) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   // Method to handle sign in with email and password
//   Future<void> _signInWithEmailPassword() async {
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
//       // Sign out first to ensure clean state
//       try {
//         await _auth.signOut();
//         if (await _googleSignIn.isSignedIn()) {
//           await _googleSignIn.signOut();
//         }
//       } catch (signOutError) {
//         // Continue with sign in even if sign out fails
//       }
      
//       // Reset form data
//       _resetAllFormData();
      
//       // Attempt sign in with email and password
//       final email = _emailController.text.trim();
//       final password = _passwordController.text;
      
//       final userCredential = await _auth.signInWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
      
//       // Save user info on successful login
//       if (userCredential.user != null) {
//         await SecureStorageService.saveUserEmail(email);
//         await SecureStorageService.saveToken(await userCredential.user?.getIdToken() ?? '');
        
//         // Handle "Remember Me"
//         if (_rememberMe) {
//           await SecureStorageService.saveUserPassword(password);
//         } else {
//           // Clear saved password if remember me is not checked
//           await SecureStorageService.clearCredentials();
//           // Save back the token and email
//           await SecureStorageService.saveToken(await userCredential.user?.getIdToken() ?? '');
//           await SecureStorageService.saveUserEmail(email);
//         }

//         if (mounted) {
//           // Success feedback
//           HapticFeedback.lightImpact();
          
//           // Show brief success message
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('Signed in successfully'),
//               duration: Duration(seconds: 2),
//               backgroundColor: Colors.green,
//             ),
//           );
          
//           // Navigate to membership screen
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//           );
//         }
//       }
//     } on FirebaseAuthException catch (e) {
//       // Handle specific Firebase Auth errors with user-friendly messages
//       String errorMessage;
//       switch (e.code) {
//         case 'user-not-found':
//           errorMessage = 'No account found with this email';
//           break;
//         case 'wrong-password':
//           errorMessage = 'Incorrect password';
//           break;
//         case 'invalid-email':
//           errorMessage = 'Invalid email format';
//           break;
//         case 'user-disabled':
//           errorMessage = 'This account has been disabled';
//           break;
//         case 'too-many-requests':
//           errorMessage = 'Too many login attempts. Please try again later.';
//           break;
//         default:
//           errorMessage = 'Authentication failed. Please try again.';
//       }
      
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//           _errorMessage = errorMessage;
//         });
        
//         // Error feedback
//         HapticFeedback.vibrate();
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

//   // Handle "Forgot Password" tap
//   void _handleForgotPassword() {
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Forgot password feature coming soon')),
//     );
//   }

//   // Navigate to register screen
//   void _navigateToRegister() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => const RegisterScreen()),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Get screen dimensions for responsive sizing
//     final size = MediaQuery.of(context).size;
//     final screenHeight = size.height;
//     final screenWidth = size.width;
    
//     // Calculate responsive sizes
//     final isSmallScreen = screenHeight < 700;
//     final verticalSpacing = isSmallScreen ? 12.0 : 24.0;
//     final logoHeight = isSmallScreen ? screenHeight * 0.12 : 140.0;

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
//             // Background gradient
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
//                     child: ConstrainedBox(
//                       constraints: BoxConstraints(
//                         minHeight: screenHeight - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           SizedBox(height: isSmallScreen ? 10 : screenHeight * 0.02),
                          
//                           // Logo with semantic label for accessibility
//                           Semantics(
//                             label: 'Extratech Oval Logo',
//                             image: true,
//                             child: Image.asset(
//                               'assets/Oval Logo.png',
//                               width: screenWidth * 0.6,
//                               height: logoHeight,
//                               fit: BoxFit.contain,
//                             ),
//                           ),
                          
//                           SizedBox(height: verticalSpacing),
                          
//                           // Login message
//                           Text(
//                             'Please, login to continue.',
//                             style: TextStyle(
//                               color: AppColors.primaryBlue,
//                               fontSize: isSmallScreen ? 16 : 18,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
                          
//                           SizedBox(height: verticalSpacing * 0.8),
                          
//                           // Error message if present
//                           if (_errorMessage != null)
//                             LoginWidgets.buildErrorMessage(_errorMessage!),
                          
//                           // Email/username field with validation
//                           LoginWidgets.buildTextFormField(
//                             controller: _emailController,
//                             focusNode: _emailFocusNode,
//                             hintText: 'Email or Username',
//                             prefixIcon: Icons.email_outlined,
//                             validator: _validateEmail,
//                             keyboardType: TextInputType.emailAddress,
//                             textInputAction: TextInputAction.next,
//                             onFieldSubmitted: (_) {
//                               FocusScope.of(context).requestFocus(_passwordFocusNode);
//                             },
//                           ),
                          
//                           SizedBox(height: verticalSpacing * 0.6),
                          
//                           // Password field with validation
//                           LoginWidgets.buildTextFormField(
//                             controller: _passwordController,
//                             focusNode: _passwordFocusNode,
//                             hintText: 'Password',
//                             prefixIcon: Icons.lock_outline,
//                             validator: _validatePassword,
//                             obscureText: _obscureText,
//                             toggleObscureText: true,
//                             onToggleObscureText: () {
//                               setState(() {
//                                 _obscureText = !_obscureText;
//                               });
//                               HapticFeedback.selectionClick();
//                             },
//                             textInputAction: TextInputAction.done,
//                             onFieldSubmitted: (_) {
//                               FocusScope.of(context).unfocus();
//                             },
//                           ),
                          
//                           SizedBox(height: verticalSpacing * 0.6),
                          
//                           // Remember me & Forgot password
//                           LoginWidgets.buildRememberMeAndForgotPassword(
//                             rememberMe: _rememberMe,
//                             onRememberMeChanged: (value) {
//                               setState(() {
//                                 _rememberMe = value ?? false;
//                               });
//                             },
//                             onForgotPasswordPressed: _handleForgotPassword,
//                             isSmallScreen: isSmallScreen,
//                           ),
                          
//                           SizedBox(height: verticalSpacing),
                          
//                           // Login button
//                           LoginWidgets.buildLoginButton(
//                             onPressed: _signInWithEmailPassword,
//                             isLoading: _isLoading,
//                           ),
                          
//                           SizedBox(height: verticalSpacing),
                          
//                           // Divider
//                           LoginWidgets.buildOrLoginWithDivider(),
                          
//                           SizedBox(height: verticalSpacing),
                          
//                           // Google login button
//                           LoginWidgets.buildGoogleLoginButton(
//                             onPressed: _signInWithGoogle,
//                             isLoading: _isLoading,
//                           ),
                          
//                           SizedBox(height: verticalSpacing),
                          
//                           // Register now
//                           LoginWidgets.buildRegisterNowText(
//                             onRegisterPressed: _navigateToRegister,
//                             isSmallScreen: isSmallScreen,
//                           ),
                          
//                           SizedBox(height: verticalSpacing * 0.8),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
            
//             // Loading overlay
//             if (_isLoading)
//               LoginWidgets.buildLoadingOverlay(),
//           ],
//         ),
//       ),
//     );
//   }
// }








// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:ems/core/app_colors.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:ems/screens/extratech-oval/membership/membership_card_oval_screen.dart';
// import 'package:ems/services/secure_storage_service.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:ems/Providers/Extratech_oval/membership_oval_providers.dart';
// import 'package:ems/screens/extratech-oval/login/register_screen.dart';

// /// A professionally implemented login screen for general public users
// /// with Firebase authentication, form validation, and accessibility features.
// class ExtratechOvalScreen extends StatefulWidget {
//   const ExtratechOvalScreen({Key? key}) : super(key: key);

//   @override
//   State<ExtratechOvalScreen> createState() => _ExtratechOvalScreenState();
// }

// class _ExtratechOvalScreenState extends State<ExtratechOvalScreen> {
//   // Form and validation
//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _emailFocusNode = FocusNode();
//   final _passwordFocusNode = FocusNode();
  
//   // State variables
//   bool _rememberMe = false;
//   bool _obscureText = true;
//   bool _isLoading = false;
//   String? _errorMessage;
  
//   // Authentication instances
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final GoogleSignIn _googleSignIn = GoogleSignIn();

//   @override
//   void initState() {
//     super.initState();
//     _checkLoginStatus();
//     _loadSavedCredentials();
    
//     // Set status bar settings
//     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//     ));
//   }

//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     _emailFocusNode.dispose();
//     _passwordFocusNode.dispose();
//     super.dispose();
//   }

//   // Load saved credentials if "Remember Me" was checked previously
//   Future<void> _loadSavedCredentials() async {
//     try {
//       final email = await SecureStorageService.getUserEmail();
//       final password = await SecureStorageService.getUserPassword();
      
//       if (email != null && password != null && mounted) {
//         setState(() {
//           _emailController.text = email;
//           _passwordController.text = password;
//           _rememberMe = true;
//         });
//       }
//     } catch (e) {
//       // Silently handle errors without disrupting the UI
//     }
//   }

//   // Check if the user is already logged in
//   Future<void> _checkLoginStatus() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });
    
//     try {
//       final token = await SecureStorageService.getToken();
//       final currentUser = _auth.currentUser;
      
//       // Reset form data for clean state
//       _resetAllFormData();
      
//       // If user is logged in, navigate to membership card screen
//       if (token != null && currentUser != null && mounted) {
//         await SecureStorageService.saveUserEmail(currentUser.email ?? '');
        
//         // Add a slight delay to allow the UI to render before navigation
//         Future.delayed(const Duration(milliseconds: 300), () {
//           if (mounted) {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//             );
//           }
//         });
//       }
//     } catch (e) {
//       // Handle error silently
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   // Reset all form data for clean login/logout experience
//   void _resetAllFormData() {
//     try {
//       final container = ProviderContainer();
      
//       // Reset personal details
//       container.read(firstNameProvider.notifier).state = '';
//       container.read(middleNameProvider.notifier).state = '';
//       container.read(lastNameProvider.notifier).state = '';
//       container.read(dobProvider.notifier).state = '';
//       container.read(emailProvider.notifier).state = '';
//       container.read(phoneProvider.notifier).state = '';
//       container.read(addressProvider.notifier).state = '';
//       container.read(selectedCountryIdProvider.notifier).state = null;
//       container.read(selectedStateIdProvider.notifier).state = null;
//       container.read(selectedGeneralMembershipTypeProvider.notifier).state = null;
//       container.read(generalPaidAmountProvider.notifier).state = '';
      
//       // Reset uploaded files
//       container.read(photoProvider.notifier).state = null;
//       container.read(generalPaymentSlipProvider.notifier).state = null;
//       container.read(citizenshipFrontProvider.notifier).state = null;
//       container.read(citizenshipBackProvider.notifier).state = null;
//       container.read(commentsProvider.notifier).state = '';
//     } catch (e) {
//       // Silently handle any errors in form reset
//     }
//   }

//   // Email validation with proper error message
//   String? _validateEmail(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Email is required';
//     }
    
//     // Basic email pattern validation
//     final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
//     if (!emailRegex.hasMatch(value)) {
//       return 'Please enter a valid email address';
//     }
    
//     return null;
//   }
  
//   // Password validation
//   String? _validatePassword(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Password is required';
//     }
    
//     if (value.length < 6) {
//       return 'Password must be at least 6 characters';
//     }
    
//     return null;
//   }

//   // Method to handle sign in with Google
//   Future<void> _signInWithGoogle() async {
//     // Dismiss keyboard and clear focus
//     FocusScope.of(context).unfocus();
    
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       // Sign out first to ensure clean state
//       try {
//         await _googleSignIn.signOut();
//         await _auth.signOut();
//       } catch (signOutError) {
//         // Continue with sign in even if sign out fails
//       }
      
//       // Reset form data
//       _resetAllFormData();
      
//       // Attempt Google sign-in
//       final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
//       // Handle user cancellation
//       if (googleUser == null) {
//         if (mounted) {
//           setState(() {
//             _isLoading = false;
//           });
//         }
//         return;
//       }

//       // Get authentication credentials
//       final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
//       final credential = GoogleAuthProvider.credential(
//         accessToken: googleAuth.accessToken,
//         idToken: googleAuth.idToken,
//       );

//       // Sign in to Firebase with the Google credentials
//       final userCredential = await _auth.signInWithCredential(credential);
      
//       if (userCredential.user != null) {
//         // Save user info to secure storage
//         await SecureStorageService.saveUserEmail(userCredential.user?.email ?? '');
//         await SecureStorageService.saveToken(await userCredential.user?.getIdToken() ?? '');
        
//         if (mounted) {
//           // Success feedback
//           HapticFeedback.lightImpact();
          
//           // Show brief success message
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text('Signed in as ${userCredential.user?.displayName}'),
//               duration: const Duration(seconds: 2),
//               backgroundColor: Colors.green,
//             ),
//           );
          
//           // Navigate to membership screen
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//           );
//         }
//       }
//     } catch (e) {
//       // Handle specific errors
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//           _errorMessage = 'Failed to sign in with Google. Please try again.';
//         });
        
//         // Error feedback
//         HapticFeedback.vibrate();
//       }
//     } finally {
//       if (mounted && _isLoading) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   // Method to handle sign in with email and password
//   Future<void> _signInWithEmailPassword() async {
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
//       // Sign out first to ensure clean state
//       try {
//         await _auth.signOut();
//         if (await _googleSignIn.isSignedIn()) {
//           await _googleSignIn.signOut();
//         }
//       } catch (signOutError) {
//         // Continue with sign in even if sign out fails
//       }
      
//       // Reset form data
//       _resetAllFormData();
      
//       // Attempt sign in with email and password
//       final email = _emailController.text.trim();
//       final password = _passwordController.text;
      
//       final userCredential = await _auth.signInWithEmailAndPassword(
//         email: email,
//         password: password,
//       );
      
//       // Save user info on successful login
//       if (userCredential.user != null) {
//         await SecureStorageService.saveUserEmail(email);
//         await SecureStorageService.saveToken(await userCredential.user?.getIdToken() ?? '');
        
//         // Handle "Remember Me"
//         if (_rememberMe) {
//           await SecureStorageService.saveUserPassword(password);
//         } else {
//           // Clear saved password if remember me is not checked
//           await SecureStorageService.clearCredentials();
//           // Save back the token and email
//           await SecureStorageService.saveToken(await userCredential.user?.getIdToken() ?? '');
//           await SecureStorageService.saveUserEmail(email);
//         }

//         if (mounted) {
//           // Success feedback
//           HapticFeedback.lightImpact();
          
//           // Show brief success message
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('Signed in successfully'),
//               duration: Duration(seconds: 2),
//               backgroundColor: Colors.green,
//             ),
//           );
          
//           // Navigate to membership screen
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//           );
//         }
//       }
//     } on FirebaseAuthException catch (e) {
//       // Handle specific Firebase Auth errors with user-friendly messages
//       String errorMessage;
//       switch (e.code) {
//         case 'user-not-found':
//           errorMessage = 'No account found with this email';
//           break;
//         case 'wrong-password':
//           errorMessage = 'Incorrect password';
//           break;
//         case 'invalid-email':
//           errorMessage = 'Invalid email format';
//           break;
//         case 'user-disabled':
//           errorMessage = 'This account has been disabled';
//           break;
//         case 'too-many-requests':
//           errorMessage = 'Too many login attempts. Please try again later.';
//           break;
//         default:
//           errorMessage = 'Authentication failed. Please try again.';
//       }
      
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//           _errorMessage = errorMessage;
//         });
        
//         // Error feedback
//         HapticFeedback.vibrate();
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
//     final verticalSpacing = isSmallScreen ? 12.0 : 24.0;
//     final logoHeight = isSmallScreen ? screenHeight * 0.12 : 140.0;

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
//             // Background gradient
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
//                     child: ConstrainedBox(
//                       constraints: BoxConstraints(
//                         minHeight: screenHeight - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.center,
//                         children: [
//                           SizedBox(height: isSmallScreen ? 10 : screenHeight * 0.02),
                          
//                           // Logo with semantic label for accessibility
//                           Semantics(
//                             label: 'Extratech Oval Logo',
//                             image: true,
//                             child: Image.asset(
//                               'assets/Oval Logo.png',
//                               width: screenWidth * 0.6,
//                               height: logoHeight,
//                               fit: BoxFit.contain,
//                             ),
//                           ),
                          
//                           SizedBox(height: verticalSpacing),
                          
//                           // Login message
//                           Text(
//                             'Please, login to continue.',
//                             style: TextStyle(
//                               color: AppColors.primaryBlue,
//                               fontSize: isSmallScreen ? 16 : 18,
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
                          
//                           SizedBox(height: verticalSpacing * 0.8),
                          
//                           // Error message if present
//                           if (_errorMessage != null)
//                             _buildErrorMessage(_errorMessage!),
                          
//                           // Email/username field with validation
//                           _buildEmailField(),
                          
//                           SizedBox(height: verticalSpacing * 0.6),
                          
//                           // Password field with validation
//                           _buildPasswordField(),
                          
//                           SizedBox(height: verticalSpacing * 0.6),
                          
//                           // Remember me & Forgot password
//                           _buildRememberMeAndForgotPassword(isSmallScreen),
                          
//                           SizedBox(height: verticalSpacing),
                          
//                           // Login button
//                           _buildLoginButton(),
                          
//                           SizedBox(height: verticalSpacing),
                          
//                           // Divider
//                           _buildOrLoginWithDivider(),
                          
//                           SizedBox(height: verticalSpacing),
                          
//                           // Google login button
//                           _buildGoogleLoginButton(),
                          
//                           SizedBox(height: verticalSpacing),
                          
//                           // Register now
//                           _buildRegisterNowText(isSmallScreen),
                          
//                           SizedBox(height: verticalSpacing * 0.8),
//                         ],
//                       ),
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
//           hintText: 'Email or Username',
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
//         obscureText: _obscureText,
//         textInputAction: TextInputAction.done,
//         autocorrect: false,
//         enableSuggestions: false,
//         validator: _validatePassword,
//         onFieldSubmitted: (_) {
//           // Just dismiss the keyboard and don't auto-submit
//           FocusScope.of(context).unfocus();
//         },
//         decoration: InputDecoration(
//           hintText: 'Password',
//           hintStyle: TextStyle(color: Colors.grey.shade400),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
//           border: InputBorder.none,
//           prefixIcon: Icon(
//             Icons.lock_outline,
//             color: Colors.grey.shade500,
//             size: 20,
//           ),
//           suffixIcon: IconButton(
//             icon: Icon(
//               _obscureText ? Icons.visibility_off : Icons.visibility,
//               color: Colors.grey.shade400,
//               semanticLabel: _obscureText ? 'Show password' : 'Hide password',
//             ),
//             onPressed: () {
//               setState(() {
//                 _obscureText = !_obscureText;
//               });
//               HapticFeedback.selectionClick();
//             },
//             padding: EdgeInsets.zero,
//             constraints: const BoxConstraints(),
//             splashRadius: 20,
//           ),
//           suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
//           errorStyle: TextStyle(
//             color: Colors.red.shade700,
//             fontSize: 12,
//             height: 0.8,
//           ),
//         ),
//       ),
//     );
//   }

//   // Remember me and forgot password row
//   Widget _buildRememberMeAndForgotPassword(bool isSmallScreen) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         // Remember me checkbox with improved accessibility
//         MergeSemantics(
//           child: Row(
//             children: [
//               Transform.scale(
//                 scale: isSmallScreen ? 0.9 : 1.0,
//                 child: SizedBox(
//                   width: 24,
//                   height: 24,
//                   child: Checkbox(
//                     value: _rememberMe,
//                     onChanged: (value) {
//                       HapticFeedback.selectionClick();
//                       setState(() {
//                         _rememberMe = value ?? false;
//                       });
//                     },
//                     activeColor: AppColors.primaryBlue,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               GestureDetector(
//                 onTap: () {
//                   HapticFeedback.selectionClick();
//                   setState(() {
//                     _rememberMe = !_rememberMe;
//                   });
//                 },
//                 child: Text(
//                   'Remember me',
//                   style: TextStyle(
//                     color: Colors.black,
//                     fontSize: isSmallScreen ? 12 : 14,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
        
//         // Forgot password link
//         TextButton(
//           onPressed: () {
//             HapticFeedback.selectionClick();
//             // To be implemented
//             ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text('Forgot password feature coming soon')),
//             );
//           },
//           style: TextButton.styleFrom(
//             padding: EdgeInsets.zero,
//             minimumSize: Size.zero,
//             tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//           ),
//           child: Text(
//             'Forgot password',
//             style: TextStyle(
//               color: Colors.black,
//               fontSize: isSmallScreen ? 12 : 14,
//               decoration: TextDecoration.underline,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // Login button
//   Widget _buildLoginButton() {
//     return SizedBox(
//       width: double.infinity,
//       height: 50,
//       child: ElevatedButton(
//         onPressed: _isLoading ? null : _signInWithEmailPassword,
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
//           'Login',
//           style: TextStyle(
//             fontSize: 16,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//     );
//   }

//   // Or login with divider
//   Widget _buildOrLoginWithDivider() {
//     return Row(
//       children: [
//         Expanded(child: Divider(color: Colors.grey.shade400, thickness: 1)),
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           child: Text(
//             'or Login with',
//             style: TextStyle(
//               color: Colors.grey.shade600,
//               fontSize: 14,
//             ),
//           ),
//         ),
//         Expanded(child: Divider(color: Colors.grey.shade400, thickness: 1)),
//       ],
//     );
//   }

//   // Google login button
//   Widget _buildGoogleLoginButton() {
//     return Semantics(
//       button: true,
//       label: 'Sign in with Google',
//       child: InkWell(
//         onTap: _isLoading ? null : _signInWithGoogle,
//         borderRadius: BorderRadius.circular(25),
//         child: Container(
//           width: 50,
//           height: 50,
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(25),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.05),
//                 blurRadius: 8,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: Center(
//             child: Image.asset(
//               'assets/google_icon.png',
//               width: 24,
//               height: 24,
//               semanticLabel: 'Google logo',
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   // Register now text with navigation to register screen
//   Widget _buildRegisterNowText(bool isSmallScreen) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(
//           "Don't have an account? ",
//           style: TextStyle(
//             color: Colors.black,
//             fontSize: isSmallScreen ? 12 : 14,
//           ),
//         ),
//         GestureDetector(
//           onTap: () {
//             HapticFeedback.selectionClick();
//             // Navigate to registration screen
//             Navigator.push(
//               context,
//               MaterialPageRoute(builder: (context) => const RegisterScreen()),
//             );
//           },
//           child: Padding(
//             padding: const EdgeInsets.all(4.0), // Increased tap target
//             child: Text(
//               "Register now!",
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






















// import 'package:flutter/material.dart';
// import 'package:ems/core/app_colors.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:ems/screens/extratech-oval/membership/membership_card_oval_screen.dart';
// import 'package:ems/services/secure_storage_service.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:ems/Providers/Extratech_oval/membership_oval_providers.dart';

// class ExtratechOvalScreen extends StatefulWidget {
//   const ExtratechOvalScreen({Key? key}) : super(key: key);

//   @override
//   _ExtratechOvalScreenState createState() => _ExtratechOvalScreenState();
// }

// class _ExtratechOvalScreenState extends State<ExtratechOvalScreen> {
//   final _usernameController = TextEditingController();
//   final _passwordController = TextEditingController();
//   bool _rememberMe = false;
//   bool _obscureText = true;
//   bool _isLoading = false;

//   @override
//   void initState() {
//     super.initState();
//     // Check if user is already logged in
//     _checkLoginStatus();
//   }

//   // Reset all form data for clean login/logout experience
//   void _resetAllFormData() {
//     // Get ProviderContainer to access providers
//     final container = ProviderContainer();
    
//     // Reset personal details
//     container.read(firstNameProvider.notifier).state = '';
//     container.read(middleNameProvider.notifier).state = '';
//     container.read(lastNameProvider.notifier).state = '';
//     container.read(dobProvider.notifier).state = '';
//     container.read(emailProvider.notifier).state = '';
//     container.read(phoneProvider.notifier).state = '';
//     container.read(addressProvider.notifier).state = '';
//     container.read(selectedCountryIdProvider.notifier).state = null;
//     container.read(selectedStateIdProvider.notifier).state = null;
//     container.read(selectedGeneralMembershipTypeProvider.notifier).state = null;
//     container.read(generalPaidAmountProvider.notifier).state = '';
    
//     // Reset uploaded files
//     container.read(photoProvider.notifier).state = null;
//     container.read(generalPaymentSlipProvider.notifier).state = null;
//     container.read(citizenshipFrontProvider.notifier).state = null;
//     container.read(citizenshipBackProvider.notifier).state = null;
//     container.read(commentsProvider.notifier).state = '';
    
//     debugPrint('All form data has been completely reset during authentication');
//   }

//   Future<void> _checkLoginStatus() async {
//     setState(() {
//       _isLoading = true;
//     });
    
//     try {
//       final token = await SecureStorageService.getToken();
//       final currentUser = FirebaseAuth.instance.currentUser;
      
//       // Reset previous form data anyway to ensure clean state
//       _resetAllFormData();
      
//       // If user is logged in, navigate to membership card screen
//       if (token != null && currentUser != null && mounted) {
//         // Save user email for later use
//         await SecureStorageService.saveUserEmail(currentUser.email ?? '');
        
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//         );
//       }
//     } catch (e) {
//       debugPrint('Error checking login status: $e');
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   @override
//   void dispose() {
//     _usernameController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }

//   // Method to handle Google Sign-In with proper sign out first
//   Future<void> _signInWithGoogle() async {
//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       final GoogleSignIn googleSignIn = GoogleSignIn();
      
//       // Sign out first to ensure we get the account picker dialog
//       try {
//         await googleSignIn.signOut();
//         await FirebaseAuth.instance.signOut();
//         debugPrint('Signed out from previous sessions');
//       } catch (signOutError) {
//         debugPrint('Error signing out before sign in: $signOutError');
//         // Continue with sign in even if sign out fails
//       }
      
//       // Reset all form data to ensure clean state
//       _resetAllFormData();
      
//       final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

//       if (googleUser == null) {
//         debugPrint('Google Sign-In cancelled by user');
//         setState(() {
//           _isLoading = false;
//         });
//         return;
//       }

//       debugPrint('Signed in with Google as: ${googleUser.email}');
//       final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
//       final credential = GoogleAuthProvider.credential(
//         accessToken: googleAuth.accessToken,
//         idToken: googleAuth.idToken,
//       );

//       final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      
//       // Save user info to secure storage
//       if (userCredential.user != null) {
//         await SecureStorageService.saveUserEmail(userCredential.user?.email ?? '');
//         // Save token for authentication checks
//         await SecureStorageService.saveToken(await userCredential.user?.getIdToken() ?? '');
//         debugPrint('User credentials saved to secure storage');
//       }

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Signed in as ${userCredential.user?.displayName}')),
//         );
        
//         // Navigate to MembershipCardScreen on successful sign in
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//         );
//       }
//     } catch (e) {
//       debugPrint('Error during Google sign-in: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to sign in with Google: ${e.toString()}')),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   Future<void> _signInWithEmailPassword() async {
//     if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please enter email and password')),
//       );
//       return;
//     }

//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       // Sign out first to ensure clean state
//       try {
//         await FirebaseAuth.instance.signOut();
//         final GoogleSignIn googleSignIn = GoogleSignIn();
//         if (await googleSignIn.isSignedIn()) {
//           await googleSignIn.signOut();
//         }
//       } catch (signOutError) {
//         debugPrint('Error signing out before email sign in: $signOutError');
//         // Continue with sign in even if sign out fails
//       }
      
//       // Reset all form data to ensure clean state
//       _resetAllFormData();
      
//       final UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
//         email: _usernameController.text.trim(),
//         password: _passwordController.text,
//       );
      
//       // Save user info to secure storage
//       if (userCredential.user != null) {
//         await SecureStorageService.saveUserEmail(userCredential.user?.email ?? '');
//         // Save token for authentication checks
//         await SecureStorageService.saveToken(await userCredential.user?.getIdToken() ?? '');
        
//         // Save password if remember me is checked
//         if (_rememberMe) {
//           await SecureStorageService.saveUserPassword(_passwordController.text);
//         }
//       }

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Signed in successfully')),
//         );
        
//         // Navigate to MembershipCardScreen on successful sign in
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//         );
//       }
//     } on FirebaseAuthException catch (e) {
//       String errorMessage = 'An error occurred';
//       if (e.code == 'user-not-found') {
//         errorMessage = 'No user found with this email';
//       } else if (e.code == 'wrong-password') {
//         errorMessage = 'Wrong password';
//       } else if (e.code == 'invalid-email') {
//         errorMessage = 'Invalid email format';
//       }

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(errorMessage)),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error: ${e.toString()}')),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Get screen dimensions
//     final size = MediaQuery.of(context).size;
//     final screenHeight = size.height;
//     final screenWidth = size.width;
    
//     // Calculate responsive sizes
//     final isSmallScreen = screenHeight < 700;
//     final verticalSpacing = isSmallScreen ? 12.0 : 24.0;
//     final logoHeight = isSmallScreen ? screenHeight * 0.12 : 139.0;
    
//     // Set status bar color
//     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//     ));

//     return Scaffold(
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: AppColors.primaryBlue),
//           onPressed: () {
//             Navigator.pop(context);
//           },
//         ),
//       ),
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [
//               Color(0xFFA1C7FF), // 0%
//               Color(0xFFC4DCFF), // 11%
//               Color(0xFFDBE7FE), // 23%
//               Color(0xFFFEF9FC), // 41%
//               Color(0xFFFFF4FB), // 74%
//               Color(0xFFFDE8F5), // 100%
//             ],
//             stops: [0.0, 0.11, 0.23, 0.41, 0.74, 1.0],
//           ),
//         ),
//         child: SafeArea(
//           child: SingleChildScrollView(
//             physics: const ClampingScrollPhysics(),
//             child: Padding(
//               padding: EdgeInsets.symmetric(
//                 horizontal: screenWidth * 0.06, // Responsive padding
//                 vertical: screenHeight * 0.02,
//               ),
//               child: ConstrainedBox(
//                 constraints: BoxConstraints(
//                   minHeight: screenHeight - (MediaQuery.of(context).padding.top + MediaQuery.of(context).padding.bottom),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     SizedBox(height: isSmallScreen ? 10 : screenHeight * 0.02),
                    
//                     // Logo
//                     Image.asset(
//                       'assets/Oval Logo.png',
//                       width: screenWidth * 0.6,
//                       height: logoHeight,
//                       fit: BoxFit.contain,
//                     ),
                    
//                     SizedBox(height: verticalSpacing),
                    
//                     // Login message
//                     Text(
//                       'Please, login to continue.',
//                       style: TextStyle(
//                         color: AppColors.primaryBlue,
//                         fontSize: isSmallScreen ? 16 : 18,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
                    
//                     SizedBox(height: verticalSpacing * 0.8),
                    
//                     // Username/email field
//                     buildTextField('Email or Username', _usernameController),
                    
//                     SizedBox(height: verticalSpacing * 0.6),
                    
//                     // Password field
//                     buildPasswordField(),
                    
//                     SizedBox(height: verticalSpacing * 0.6),
                    
//                     // Remember me & Forgot password
//                     buildRememberMeAndForgotPassword(isSmallScreen),
                    
//                     SizedBox(height: verticalSpacing),
                    
//                     // Login button
//                     buildLoginButton(),
                    
//                     SizedBox(height: verticalSpacing),
                    
//                     // Divider
//                     buildOrLoginWithDivider(),
                    
//                     SizedBox(height: verticalSpacing),
                    
//                     // Google login button
//                     buildGoogleLoginButton(),
                    
//                     SizedBox(height: verticalSpacing),
                    
//                     // Register now
//                     buildRegisterNowText(isSmallScreen),
                    
//                     SizedBox(height: verticalSpacing * 0.8),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget buildTextField(String hintText, TextEditingController controller) {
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
//       child: TextField(
//         controller: controller,
//         keyboardType: TextInputType.emailAddress,
//         decoration: InputDecoration(
//           hintText: hintText,
//           hintStyle: TextStyle(color: Colors.grey.shade400),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
//           border: InputBorder.none,
//         ),
//       ),
//     );
//   }

//   Widget buildPasswordField() {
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
//       child: TextField(
//         controller: _passwordController,
//         obscureText: _obscureText,
//         decoration: InputDecoration(
//           hintText: 'Password',
//           hintStyle: TextStyle(color: Colors.grey.shade400),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
//           border: InputBorder.none,
//           suffixIcon: IconButton(
//             icon: Icon(
//               _obscureText ? Icons.visibility_off : Icons.visibility,
//               color: Colors.grey.shade400,
//             ),
//             onPressed: () {
//               setState(() {
//                 _obscureText = !_obscureText;
//               });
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

//   Widget buildRememberMeAndForgotPassword(bool isSmallScreen) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         // Remember me checkbox
//         Row(
//           children: [
//             Transform.scale(
//               scale: isSmallScreen ? 0.9 : 1.0,
//               child: SizedBox(
//                 width: 24,
//                 height: 24,
//                 child: Checkbox(
//                   value: _rememberMe,
//                   onChanged: (value) {
//                     setState(() {
//                       _rememberMe = value!;
//                     });
//                   },
//                   activeColor: AppColors.primaryBlue,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(width: 8),
//             Text(
//               'Remember me',
//               style: TextStyle(
//                 color: Colors.black,
//                 fontSize: isSmallScreen ? 12 : 14,
//               ),
//             ),
//           ],
//         ),
        
//         // Forgot password link
//         TextButton(
//           onPressed: () {
//             // Handle forgot password
//           },
//           style: TextButton.styleFrom(
//             padding: EdgeInsets.zero,
//             minimumSize: Size.zero,
//             tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//           ),
//           child: Text(
//             'Forgot password',
//             style: TextStyle(
//               color: Colors.black,
//               fontSize: isSmallScreen ? 12 : 14,
//               decoration: TextDecoration.underline,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget buildLoginButton() {
//     return SizedBox(
//       width: double.infinity,
//       height: 50,
//       child: ElevatedButton(
//         onPressed: _isLoading ? null : _signInWithEmailPassword,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: const Color(0xFF205EB5),
//           foregroundColor: Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(8),
//           ),
//           elevation: 0,
//           disabledBackgroundColor: const Color(0xFF205EB5).withOpacity(0.5),
//         ),
//         child: _isLoading
//             ? const SizedBox(
//                 width: 24,
//                 height: 24,
//                 child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
//               )
//             : const Text(
//                 'Login',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//       ),
//     );
//   }

//   Widget buildOrLoginWithDivider() {
//     return Row(
//       children: [
//         Expanded(child: Divider(color: Colors.grey.shade400, thickness: 1)),
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           child: Text(
//             'or Login with',
//             style: TextStyle(
//               color: Colors.grey.shade600,
//               fontSize: 14,
//             ),
//           ),
//         ),
//         Expanded(child: Divider(color: Colors.grey.shade400, thickness: 1)),
//       ],
//     );
//   }

//   Widget buildGoogleLoginButton() {
//     return InkWell(
//       onTap: _isLoading ? null : _signInWithGoogle,
//       borderRadius: BorderRadius.circular(25),
//       child: Container(
//         width: 50,
//         height: 50,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(25),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Center(
//           child: Image.asset(
//             'assets/google_icon.png',
//             width: 24,
//             height: 24,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget buildRegisterNowText(bool isSmallScreen) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(
//           "Don't have an account? ",
//           style: TextStyle(
//             color: Colors.black,
//             fontSize: isSmallScreen ? 12 : 14,
//           ),
//         ),
//         GestureDetector(
//           onTap: () {
//             // Navigate to registration
//           },
//           child: Text(
//             "Register now!",
//             style: TextStyle(
//               color: Colors.pink,
//               fontSize: isSmallScreen ? 12 : 14,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }












// import 'package:flutter/material.dart';
// import 'package:ems/core/app_colors.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:ems/screens/extratech-oval/membership/membership_card_oval_screen.dart';
// import 'package:ems/services/secure_storage_service.dart';
// import 'package:flutter/services.dart';

// class ExtratechOvalScreen extends StatefulWidget {
//   const ExtratechOvalScreen({Key? key}) : super(key: key);

//   @override
//   _ExtratechOvalScreenState createState() => _ExtratechOvalScreenState();
// }

// class _ExtratechOvalScreenState extends State<ExtratechOvalScreen> {
//   final _usernameController = TextEditingController();
//   final _passwordController = TextEditingController();
//   bool _rememberMe = false;
//   bool _obscureText = true;
//   bool _isLoading = false;

//   @override
//   void initState() {
//     super.initState();
//     // Check if user is already logged in
//     _checkLoginStatus();
//   }

//   Future<void> _checkLoginStatus() async {
//     final token = await SecureStorageService.getToken();
//     final currentUser = FirebaseAuth.instance.currentUser;
    
//     // If user is logged in, navigate to membership card screen
//     if (token != null && currentUser != null && mounted) {
//       // Save user email for later use
//       await SecureStorageService.saveUserEmail(currentUser.email ?? '');
      
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//       );
//     }
//   }

//   @override
//   void dispose() {
//     _usernameController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }

//   // Method to handle Google Sign-In
//   Future<void> _signInWithGoogle() async {
//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       final GoogleSignIn googleSignIn = GoogleSignIn();
//       final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

//       if (googleUser == null) {
//         setState(() {
//           _isLoading = false;
//         });
//         return;
//       }

//       final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
//       final credential = GoogleAuthProvider.credential(
//         accessToken: googleAuth.accessToken,
//         idToken: googleAuth.idToken,
//       );

//       final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      
//       // Save user info to secure storage
//       if (userCredential.user != null) {
//         await SecureStorageService.saveUserEmail(userCredential.user?.email ?? '');
//         // Save token for authentication checks
//         await SecureStorageService.saveToken(await userCredential.user?.getIdToken() ?? '');
//       }

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Signed in as ${userCredential.user?.displayName}')),
//         );
        
//         // Navigate to MembershipCardScreen on successful sign in
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to sign in with Google: ${e.toString()}')),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   Future<void> _signInWithEmailPassword() async {
//     if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please enter email and password')),
//       );
//       return;
//     }

//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       final UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
//         email: _usernameController.text.trim(),
//         password: _passwordController.text,
//       );
      
//       // Save user info to secure storage
//       if (userCredential.user != null) {
//         await SecureStorageService.saveUserEmail(userCredential.user?.email ?? '');
//         // Save token for authentication checks
//         await SecureStorageService.saveToken(await userCredential.user?.getIdToken() ?? '');
//       }

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Signed in successfully')),
//         );
        
//         // Navigate to MembershipCardScreen on successful sign in
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//         );
//       }
//     } on FirebaseAuthException catch (e) {
//       String errorMessage = 'An error occurred';
//       if (e.code == 'user-not-found') {
//         errorMessage = 'No user found with this email';
//       } else if (e.code == 'wrong-password') {
//         errorMessage = 'Wrong password';
//       } else if (e.code == 'invalid-email') {
//         errorMessage = 'Invalid email format';
//       }

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(errorMessage)),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error: ${e.toString()}')),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Get screen dimensions
//     final size = MediaQuery.of(context).size;
//     final screenHeight = size.height;
//     final screenWidth = size.width;
    
//     // Calculate responsive sizes
//     final isSmallScreen = screenHeight < 700;
//     final verticalSpacing = isSmallScreen ? 12.0 : 24.0;
//     final logoHeight = isSmallScreen ? screenHeight * 0.12 : 139.0;
    
//     // Set status bar color
//     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//     ));

//     return Scaffold(
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: AppColors.primaryBlue),
//           onPressed: () {
//             Navigator.pop(context);
//           },
//         ),
//       ),
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [
//               Color(0xFFA1C7FF), // 0%
//               Color(0xFFC4DCFF), // 11%
//               Color(0xFFDBE7FE), // 23%
//               Color(0xFFFEF9FC), // 41%
//               Color(0xFFFFF4FB), // 74%
//               Color(0xFFFDE8F5), // 100%
//             ],
//             stops: [0.0, 0.11, 0.23, 0.41, 0.74, 1.0],
//           ),
//         ),
//         child: SafeArea(
//           child: SingleChildScrollView(
//             physics: const ClampingScrollPhysics(),
//             child: Padding(
//               padding: EdgeInsets.symmetric(
//                 horizontal: screenWidth * 0.06, // Responsive padding
//                 vertical: screenHeight * 0.02,
//               ),
//               child: ConstrainedBox(
//                 constraints: BoxConstraints(
//                   minHeight: screenHeight - (MediaQuery.of(context).padding.top + MediaQuery.of(context).padding.bottom),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     SizedBox(height: isSmallScreen ? 10 : screenHeight * 0.02),
                    
//                     // Logo
//                     Image.asset(
//                       'assets/Oval Logo.png',
//                       width: screenWidth * 0.6,
//                       height: logoHeight,
//                       fit: BoxFit.contain,
//                     ),
                    
//                     SizedBox(height: verticalSpacing),
                    
//                     // Login message
//                     Text(
//                       'Please, login to continue.',
//                       style: TextStyle(
//                         color: AppColors.primaryBlue,
//                         fontSize: isSmallScreen ? 16 : 18,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
                    
//                     SizedBox(height: verticalSpacing * 0.8),
                    
//                     // Username/email field
//                     buildTextField('Email or Username', _usernameController),
                    
//                     SizedBox(height: verticalSpacing * 0.6),
                    
//                     // Password field
//                     buildPasswordField(),
                    
//                     SizedBox(height: verticalSpacing * 0.6),
                    
//                     // Remember me & Forgot password
//                     buildRememberMeAndForgotPassword(isSmallScreen),
                    
//                     SizedBox(height: verticalSpacing),
                    
//                     // Login button
//                     buildLoginButton(),
                    
//                     SizedBox(height: verticalSpacing),
                    
//                     // Divider
//                     buildOrLoginWithDivider(),
                    
//                     SizedBox(height: verticalSpacing),
                    
//                     // Google login button
//                     buildGoogleLoginButton(),
                    
//                     SizedBox(height: verticalSpacing),
                    
//                     // Register now
//                     buildRegisterNowText(isSmallScreen),
                    
//                     SizedBox(height: verticalSpacing * 0.8),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget buildTextField(String hintText, TextEditingController controller) {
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
//       child: TextField(
//         controller: controller,
//         keyboardType: TextInputType.emailAddress,
//         decoration: InputDecoration(
//           hintText: hintText,
//           hintStyle: TextStyle(color: Colors.grey.shade400),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
//           border: InputBorder.none,
//         ),
//       ),
//     );
//   }

//   Widget buildPasswordField() {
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
//       child: TextField(
//         controller: _passwordController,
//         obscureText: _obscureText,
//         decoration: InputDecoration(
//           hintText: 'Password',
//           hintStyle: TextStyle(color: Colors.grey.shade400),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
//           border: InputBorder.none,
//           suffixIcon: IconButton(
//             icon: Icon(
//               _obscureText ? Icons.visibility_off : Icons.visibility,
//               color: Colors.grey.shade400,
//             ),
//             onPressed: () {
//               setState(() {
//                 _obscureText = !_obscureText;
//               });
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

//   Widget buildRememberMeAndForgotPassword(bool isSmallScreen) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         // Remember me checkbox
//         Row(
//           children: [
//             Transform.scale(
//               scale: isSmallScreen ? 0.9 : 1.0,
//               child: SizedBox(
//                 width: 24,
//                 height: 24,
//                 child: Checkbox(
//                   value: _rememberMe,
//                   onChanged: (value) {
//                     setState(() {
//                       _rememberMe = value!;
//                     });
//                   },
//                   activeColor: AppColors.primaryBlue,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(width: 8),
//             Text(
//               'Remember me',
//               style: TextStyle(
//                 color: Colors.black,
//                 fontSize: isSmallScreen ? 12 : 14,
//               ),
//             ),
//           ],
//         ),
        
//         // Forgot password link
//         TextButton(
//           onPressed: () {
//             // Handle forgot password
//           },
//           style: TextButton.styleFrom(
//             padding: EdgeInsets.zero,
//             minimumSize: Size.zero,
//             tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//           ),
//           child: Text(
//             'Forgot password',
//             style: TextStyle(
//               color: Colors.black,
//               fontSize: isSmallScreen ? 12 : 14,
//               decoration: TextDecoration.underline,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget buildLoginButton() {
//     return SizedBox(
//       width: double.infinity,
//       height: 50,
//       child: ElevatedButton(
//         onPressed: _isLoading ? null : _signInWithEmailPassword,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: const Color(0xFF205EB5),
//           foregroundColor: Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(8),
//           ),
//           elevation: 0,
//           disabledBackgroundColor: const Color(0xFF205EB5).withOpacity(0.5),
//         ),
//         child: _isLoading
//             ? const SizedBox(
//                 width: 24,
//                 height: 24,
//                 child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
//               )
//             : const Text(
//                 'Login',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//       ),
//     );
//   }

//   Widget buildOrLoginWithDivider() {
//     return Row(
//       children: [
//         Expanded(child: Divider(color: Colors.grey.shade400, thickness: 1)),
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           child: Text(
//             'or Login with',
//             style: TextStyle(
//               color: Colors.grey.shade600,
//               fontSize: 14,
//             ),
//           ),
//         ),
//         Expanded(child: Divider(color: Colors.grey.shade400, thickness: 1)),
//       ],
//     );
//   }

//   Widget buildGoogleLoginButton() {
//     return InkWell(
//       onTap: _isLoading ? null : _signInWithGoogle,
//       borderRadius: BorderRadius.circular(25),
//       child: Container(
//         width: 50,
//         height: 50,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(25),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Center(
//           child: Image.asset(
//             'assets/google_icon.png',
//             width: 24,
//             height: 24,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget buildRegisterNowText(bool isSmallScreen) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(
//           "Don't have an account? ",
//           style: TextStyle(
//             color: Colors.black,
//             fontSize: isSmallScreen ? 12 : 14,
//           ),
//         ),
//         GestureDetector(
//           onTap: () {
//             // Navigate to registration
//           },
//           child: Text(
//             "Register now!",
//             style: TextStyle(
//               color: Colors.pink,
//               fontSize: isSmallScreen ? 12 : 14,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }













// import 'package:flutter/material.dart';
// import 'package:ems/core/app_colors.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:ems/screens/extratech-oval/membership/membership_card_oval_screen.dart';
// import 'package:flutter/services.dart';

// class ExtratechOvalScreen extends StatefulWidget {
//   const ExtratechOvalScreen({Key? key}) : super(key: key);

//   @override
//   _ExtratechOvalScreenState createState() => _ExtratechOvalScreenState();
// }

// class _ExtratechOvalScreenState extends State<ExtratechOvalScreen> {
//   final _usernameController = TextEditingController();
//   final _passwordController = TextEditingController();
//   bool _rememberMe = false;
//   bool _obscureText = true;
//   bool _isLoading = false;

//   @override
//   void dispose() {
//     _usernameController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }

//   // Method to handle Google Sign-In
//   Future<void> _signInWithGoogle() async {
//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       final GoogleSignIn googleSignIn = GoogleSignIn();
//       final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

//       if (googleUser == null) {
//         setState(() {
//           _isLoading = false;
//         });
//         return;
//       }

//       final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
//       final credential = GoogleAuthProvider.credential(
//         accessToken: googleAuth.accessToken,
//         idToken: googleAuth.idToken,
//       );

//       final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Signed in as ${userCredential.user?.displayName}')),
//         );
        
//         // Navigate to MembershipCardScreen on successful sign in
//         // Navigator.pushReplacement(
//         //   context,
//         //   MaterialPageRoute(builder: (context) => const MembershipScreen(userEmail: "acharyadarwin@gmail.com")),
//         // );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to sign in with Google: ${e.toString()}')),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   Future<void> _signInWithEmailPassword() async {
//     if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Please enter email and password')),
//       );
//       return;
//     }

//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       await FirebaseAuth.instance.signInWithEmailAndPassword(
//         email: _usernameController.text.trim(),
//         password: _passwordController.text,
//       );

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Signed in successfully')),
//         );
        
//         // Navigate to MembershipCardScreen on successful sign in
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => const GeneralMembershipScreen()),
//         );
//       }
//     } on FirebaseAuthException catch (e) {
//       String errorMessage = 'An error occurred';
//       if (e.code == 'user-not-found') {
//         errorMessage = 'No user found with this email';
//       } else if (e.code == 'wrong-password') {
//         errorMessage = 'Wrong password';
//       } else if (e.code == 'invalid-email') {
//         errorMessage = 'Invalid email format';
//       }

//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(errorMessage)),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error: ${e.toString()}')),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Get screen dimensions
//     final size = MediaQuery.of(context).size;
//     final screenHeight = size.height;
//     final screenWidth = size.width;
    
//     // Calculate responsive sizes
//     final isSmallScreen = screenHeight < 700;
//     final verticalSpacing = isSmallScreen ? 12.0 : 24.0;
//     final logoHeight = isSmallScreen ? screenHeight * 0.12 : 139.0;
    
//     // Set status bar color
//     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//     ));

//     return Scaffold(
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: AppColors.primaryBlue),
//           onPressed: () {
//             Navigator.pop(context);
//           },
//         ),
//       ),
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [
//               Color(0xFFA1C7FF), // 0%
//               Color(0xFFC4DCFF), // 11%
//               Color(0xFFDBE7FE), // 23%
//               Color(0xFFFEF9FC), // 41%
//               Color(0xFFFFF4FB), // 74%
//               Color(0xFFFDE8F5), // 100%
//             ],
//             stops: [0.0, 0.11, 0.23, 0.41, 0.74, 1.0],
//           ),
//         ),
//         child: SafeArea(
//           child: SingleChildScrollView(
//             physics: const ClampingScrollPhysics(),
//             child: Padding(
//               padding: EdgeInsets.symmetric(
//                 horizontal: screenWidth * 0.06, // Responsive padding
//                 vertical: screenHeight * 0.02,
//               ),
//               child: ConstrainedBox(
//                 constraints: BoxConstraints(
//                   minHeight: screenHeight - (MediaQuery.of(context).padding.top + MediaQuery.of(context).padding.bottom),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     SizedBox(height: isSmallScreen ? 10 : screenHeight * 0.02),
                    
//                     // Logo
//                     Image.asset(
//                       'assets/Oval Logo.png',
//                       width: screenWidth * 0.6,
//                       height: logoHeight,
//                       fit: BoxFit.contain,
//                     ),
                    
//                     SizedBox(height: verticalSpacing),
                    
//                     // Login message
//                     Text(
//                       'Please, login to continue.',
//                       style: TextStyle(
//                         color: AppColors.primaryBlue,
//                         fontSize: isSmallScreen ? 16 : 18,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
                    
//                     SizedBox(height: verticalSpacing * 0.8),
                    
//                     // Username/email field
//                     buildTextField('Email or Username', _usernameController),
                    
//                     SizedBox(height: verticalSpacing * 0.6),
                    
//                     // Password field
//                     buildPasswordField(),
                    
//                     SizedBox(height: verticalSpacing * 0.6),
                    
//                     // Remember me & Forgot password
//                     buildRememberMeAndForgotPassword(isSmallScreen),
                    
//                     SizedBox(height: verticalSpacing),
                    
//                     // Login button
//                     buildLoginButton(),
                    
//                     SizedBox(height: verticalSpacing),
                    
//                     // Divider
//                     buildOrLoginWithDivider(),
                    
//                     SizedBox(height: verticalSpacing),
                    
//                     // Google login button
//                     buildGoogleLoginButton(),
                    
//                     SizedBox(height: verticalSpacing),
                    
//                     // Register now
//                     buildRegisterNowText(isSmallScreen),
                    
//                     SizedBox(height: verticalSpacing * 0.8),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget buildTextField(String hintText, TextEditingController controller) {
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
//       child: TextField(
//         controller: controller,
//         keyboardType: TextInputType.emailAddress,
//         decoration: InputDecoration(
//           hintText: hintText,
//           hintStyle: TextStyle(color: Colors.grey.shade400),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
//           border: InputBorder.none,
//         ),
//       ),
//     );
//   }

//   Widget buildPasswordField() {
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
//       child: TextField(
//         controller: _passwordController,
//         obscureText: _obscureText,
//         decoration: InputDecoration(
//           hintText: 'Password',
//           hintStyle: TextStyle(color: Colors.grey.shade400),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
//           border: InputBorder.none,
//           suffixIcon: IconButton(
//             icon: Icon(
//               _obscureText ? Icons.visibility_off : Icons.visibility,
//               color: Colors.grey.shade400,
//             ),
//             onPressed: () {
//               setState(() {
//                 _obscureText = !_obscureText;
//               });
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

//   Widget buildRememberMeAndForgotPassword(bool isSmallScreen) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         // Remember me checkbox
//         Row(
//           children: [
//             Transform.scale(
//               scale: isSmallScreen ? 0.9 : 1.0,
//               child: SizedBox(
//                 width: 24,
//                 height: 24,
//                 child: Checkbox(
//                   value: _rememberMe,
//                   onChanged: (value) {
//                     setState(() {
//                       _rememberMe = value!;
//                     });
//                   },
//                   activeColor: AppColors.primaryBlue,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(width: 8),
//             Text(
//               'Remember me',
//               style: TextStyle(
//                 color: Colors.black,
//                 fontSize: isSmallScreen ? 12 : 14,
//               ),
//             ),
//           ],
//         ),
        
//         // Forgot password link
//         TextButton(
//           onPressed: () {
//             // Handle forgot password
//           },
//           style: TextButton.styleFrom(
//             padding: EdgeInsets.zero,
//             minimumSize: Size.zero,
//             tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//           ),
//           child: Text(
//             'Forgot password',
//             style: TextStyle(
//               color: Colors.black,
//               fontSize: isSmallScreen ? 12 : 14,
//               decoration: TextDecoration.underline,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget buildLoginButton() {
//     return SizedBox(
//       width: double.infinity,
//       height: 50,
//       child: ElevatedButton(
//         onPressed: _isLoading ? null : _signInWithEmailPassword,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: const Color(0xFF205EB5),
//           foregroundColor: Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(8),
//           ),
//           elevation: 0,
//           disabledBackgroundColor: const Color(0xFF205EB5).withOpacity(0.5),
//         ),
//         child: _isLoading
//             ? const SizedBox(
//                 width: 24,
//                 height: 24,
//                 child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
//               )
//             : const Text(
//                 'Login',
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//       ),
//     );
//   }

//   Widget buildOrLoginWithDivider() {
//     return Row(
//       children: [
//         Expanded(child: Divider(color: Colors.grey.shade400, thickness: 1)),
//         Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           child: Text(
//             'or Login with',
//             style: TextStyle(
//               color: Colors.grey.shade600,
//               fontSize: 14,
//             ),
//           ),
//         ),
//         Expanded(child: Divider(color: Colors.grey.shade400, thickness: 1)),
//       ],
//     );
//   }

//   Widget buildGoogleLoginButton() {
//     return InkWell(
//       onTap: _isLoading ? null : _signInWithGoogle,
//       borderRadius: BorderRadius.circular(25),
//       child: Container(
//         width: 50,
//         height: 50,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(25),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Center(
//           child: Image.asset(
//             'assets/google_icon.png',
//             width: 24,
//             height: 24,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget buildRegisterNowText(bool isSmallScreen) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(
//           "Don't have an account? ",
//           style: TextStyle(
//             color: Colors.black,
//             fontSize: isSmallScreen ? 12 : 14,
//           ),
//         ),
//         GestureDetector(
//           onTap: () {
//             // Navigate to registration
//           },
//           child: Text(
//             "Register now!",
//             style: TextStyle(
//               color: Colors.pink,
//               fontSize: isSmallScreen ? 12 : 14,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
