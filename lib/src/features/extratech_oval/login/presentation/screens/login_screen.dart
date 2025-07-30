// lib/src/features/extratech_oval/login/presentation/screens/login_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ems/src/core/constants/app_colors.dart';
import 'package:ems/src/features/extratech_oval/login/presentation/screens/register_screen.dart';
import 'package:ems/src/features/extratech_oval/home/presentation/screens/home_screen.dart';
import 'package:ems/src/features/extratech_oval/login/presentation/widgets/login_widget.dart';
import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_event.dart';
import '../bloc/auth/auth_state.dart';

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
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    // Set status bar settings
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));

    // Check authentication status when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthBloc>().add(const AuthCheckRequested());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // When app resumes from background, check login status again
    if (state == AppLifecycleState.resumed) {
      context.read<AuthBloc>().add(const AuthCheckRequested());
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

  void _loadSavedCredentials(String email, String password) {
    if (mounted) {
      setState(() {
        _emailController.text = email;
        _passwordController.text = password;
        _rememberMe = true;
      });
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
  void _signInWithEmailPassword() {
    // Validate form first
    if (!_formKey.currentState!.validate()) {
      HapticFeedback.vibrate();
      return;
    }
    
    // Dismiss keyboard and clear focus
    FocusScope.of(context).unfocus();

    // Get form values
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    
    // Trigger login event
    context.read<AuthBloc>().add(
      AuthLoginRequested(
        email: email,
        password: password,
        rememberMe: _rememberMe,
      ),
    );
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

  void _clearError() {
    context.read<AuthBloc>().add(const AuthClearError());
  }

  @override
  Widget build(BuildContext context) {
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
              tooltip: 'Back',
            ),
          ),
          body: BlocConsumer<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is AuthAuthenticated) {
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
                
                // Navigate to HomeScreen
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HomeScreen(),
                  ),
                );
              } else if (state is AuthError) {
                // Error feedback
                HapticFeedback.vibrate();
              } else if (state is AuthUnauthenticated && state.savedCredentials != null && !_hasInitialized) {
                // Load saved credentials
                final credentials = state.savedCredentials!;
                _loadSavedCredentials(credentials.email, credentials.password);
                _hasInitialized = true;
              }
            },
            builder: (context, state) {
              // Show loading screen while checking initial auth status
              if (state is AuthLoading && !_hasInitialized) {
                return _buildLoadingScreen();
              }

              return _buildMainContent(state);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingScreen() {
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

  Widget _buildMainContent(AuthState state) {
    // Get screen dimensions for responsive sizing
    final size = MediaQuery.of(context).size;
    final screenHeight = size.height;
    final screenWidth = size.width;
    
    // Calculate responsive sizes
    final isSmallScreen = screenHeight < 700;
    final verticalSpacing = isSmallScreen ? 12.0 : 24.0;
    final logoHeight = isSmallScreen ? screenHeight * 0.12 : 140.0;

    final isLoading = state is AuthLoading;
    final errorMessage = state is AuthError ? state.message : null;

    return Stack(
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
                          'assets/logo/Oval Logo.png',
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
                      if (errorMessage != null)
                        GestureDetector(
                          onTap: _clearError,
                          child: LoginWidgets.buildErrorMessage(errorMessage),
                        ),
                      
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
                      
                      // Password field with validation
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
                        isLoading: isLoading,
                      ),
                      
                      SizedBox(height: verticalSpacing),
                      
                      SizedBox(height: verticalSpacing * 0.5),
                      
                      // Register now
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
        if (isLoading)
          LoginWidgets.buildLoadingOverlay(),
      ],
    );
  }
}


















// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:ems/core/app_colors.dart';
// import 'package:ems/src/features/extratech_oval/login/presentation/screens/register_screen.dart';
// import 'package:ems/src/features/extratech_oval/home/presentation/screens/home_screen.dart'; 
// import 'package:ems/services/secure_storage_service.dart';
// import 'package:ems/services/Extratech_oval/auth_service.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:ems/src/features/extratech_oval/providers/membership_oval_providers.dart';
// import 'package:ems/src/features/extratech_oval/login/presentation/widgets/login_widget.dart';

// class ExtratechOvalScreen extends StatefulWidget {
//   const ExtratechOvalScreen({Key? key}) : super(key: key);

//   @override
//   State<ExtratechOvalScreen> createState() => _ExtratechOvalScreenState();
// }

// class _ExtratechOvalScreenState extends State<ExtratechOvalScreen> with WidgetsBindingObserver {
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
//   bool _hasCheckedLoginStatus = false;

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
    
//     // Immediately check login status and prevent UI flashing
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _checkLoginStatusImmediate();
//     });
    
//     // Set status bar settings
//     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//     ));
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     // When app resumes from background, check login status again
//     if (state == AppLifecycleState.resumed) {
//       _checkLoginStatusImmediate();
//     }
//   }

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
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

//   // Immediate check for login status with no delay
//   Future<void> _checkLoginStatusImmediate() async {
//     if (_hasCheckedLoginStatus) return;
    
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });
    
//     try {
//       final token = await SecureStorageService.getToken();
      
//       // Reset form data for clean state
//       _resetAllFormData();
      
//       // If user is logged in, navigate to HomeScreen immediately
//       if (token != null && mounted) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => const HomeScreen()),
//         );
//       } else {
//         // Only load credentials if we're staying on the login screen
//         await _loadSavedCredentials();
//       }
//     } catch (e) {
//       // Handle error silently
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//           _hasCheckedLoginStatus = true;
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
  
//   // Password validation with 6-character minimum
//   String? _validatePassword(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Password is required';
//     }
    
//     if (value.length < 6) {
//       return 'Password must be at least 6 characters';
//     }
    
//     return null;
//   }

// // Method to handle sign in with email and password
// Future<void> _signInWithEmailPassword() async {
//   // Validate form first
//   if (!_formKey.currentState!.validate()) {
//     HapticFeedback.vibrate();
//     return;
//   }
  
//   // Dismiss keyboard and clear focus
//   FocusScope.of(context).unfocus();

//   setState(() {
//     _isLoading = true;
//     _errorMessage = null;
//   });

//   try {
//     // Reset form data
//     _resetAllFormData();
    
//     // Get form values
//     final email = _emailController.text.trim();
//     final password = _passwordController.text;
    
//     // Call the API to authenticate
//     final response = await AuthService.login(email, password);
    
//     // // Debug log full response for troubleshooting
//     // debugPrint('===== API RESPONSE DEBUG =====');
//     // debugPrint('Response keys: ${response.keys.toList()}');
    
//     // Extract token
//     final token = response['token'] ?? '';
    
//     if (token.isNotEmpty) {
//       // Save token
//       await SecureStorageService.saveToken(token);
      
//       // Process membershipCard data
//       if (response['membershipCard'] != null && response['membershipCard'] is Map<String, dynamic>) {
//         final membershipCard = response['membershipCard'] as Map<String, dynamic>;
        
//         // Debug - print all fields for verification
//         // debugPrint('MembershipCard fields: ${membershipCard.keys.toList()}');
        
//         // Save user ID
//         if (membershipCard['user_id'] != null) {
//           await SecureStorageService.saveUserId(membershipCard['user_id'].toString());
//         }
        
//         // Save email from response or use login email
//         final userEmail = membershipCard['email'] ?? email;
//         await SecureStorageService.saveUserEmail(userEmail);
        
//         // CRITICAL: Save first name and last name with debug output
//         if (membershipCard['first_name'] != null) {
//           final firstName = membershipCard['first_name'].toString();
//           // debugPrint('Saving first_name: "$firstName"');
//           await SecureStorageService.saveUserFirstName(firstName);
//         }
        
//         if (membershipCard['last_name'] != null) {
//           final lastName = membershipCard['last_name'].toString();
//           // debugPrint('Saving last_name: "$lastName"');
//           await SecureStorageService.saveUserLastName(lastName);
//         }
        
//         // Save display name (combined name)
//         if (membershipCard['name'] != null) {
//           final fullName = membershipCard['name'].toString();
//           // debugPrint('Saving display_name: "$fullName"');
//           await SecureStorageService.saveDisplayName(fullName);
//         }
        
//         // Save profile image URL with debug output
//         if (membershipCard['photo_url'] != null) {
//           final photoUrl = membershipCard['photo_url'].toString();
//           // debugPrint('Saving profile_image_url: "$photoUrl"');
//           await SecureStorageService.saveProfileImageUrl(photoUrl);
//         }
//       } else {
//         // debugPrint('WARNING: membershipCard data not found in response');
//         // If no membershipCard in response, save the input email
//         await SecureStorageService.saveUserEmail(email);
//       }
      
//       // Handle "Remember Me"
//       if (_rememberMe) {
//         await SecureStorageService.saveUserPassword(password);
//       } else {
//         // Clear saved password if remember me is not checked
//         await SecureStorageService.removeUserPassword();
//       }
      
//       // Print all stored values to verify they're saved correctly
//       await SecureStorageService.debugPrintAllStoredValues();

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
        
//         // Navigate to HomeScreen
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (context) => const HomeScreen(),
//           ),
//         );
//       }
//     } else {
//       throw Exception('Invalid response from server');
//     }
//   } catch (e) {
//     if (mounted) {
//       setState(() {
//         _isLoading = false;
//         _errorMessage = e.toString().contains('Exception:') 
//             ? e.toString().split('Exception: ')[1] 
//             : 'Authentication failed. Please try again.';
//       });
      
//       // Error feedback
//       HapticFeedback.vibrate();
//     }
//   } finally {
//     if (mounted) {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
// }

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
//       MaterialPageRoute(builder: (context) => const RegisterScreen()),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Show a loading screen while checking login status initially
//     if (!_hasCheckedLoginStatus) {
//       return Scaffold(
//         body: Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//               colors: [
//                 Color(0xFFA1C7FF), // 0%
//                 Color(0xFFC4DCFF), // 11%
//                 Color(0xFFDBE7FE), // 23%
//                 Color(0xFFFEF9FC), // 41%
//                 Color(0xFFFFF4FB), // 74%
//                 Color(0xFFFDE8F5), // 100%
//               ],
//               stops: [0.0, 0.11, 0.23, 0.41, 0.74, 1.0],
//             ),
//           ),
//           child: const Center(
//             child: CircularProgressIndicator(
//               color: Colors.white,
//             ),
//           ),
//         ),
//       );
//     }
    
//     // Get screen dimensions for responsive sizing
//     final size = MediaQuery.of(context).size;
//     final screenHeight = size.height;
//     final screenWidth = size.width;
    
//     // Calculate responsive sizes
//     final isSmallScreen = screenHeight < 700;
//     final verticalSpacing = isSmallScreen ? 12.0 : 24.0;
//     final logoHeight = isSmallScreen ? screenHeight * 0.12 : 140.0;

//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.of(context).pop();
//         return false;
//       },
//       child: GestureDetector(
//         // Dismiss keyboard when tapping outside
//         onTap: () => FocusScope.of(context).unfocus(),
//         child: Scaffold(
//           extendBodyBehindAppBar: true,
//           appBar: AppBar(
//             backgroundColor: Colors.transparent,
//             elevation: 0,
//             leading: IconButton(
//               icon: Icon(Icons.arrow_back, color: AppColors.primaryBlue),
//               onPressed: () => Navigator.pop(context),
//               tooltip: 'Back', // Added for accessibility
//             ),
//           ),
//           body: Stack(
//             children: [
//               // Background gradient
//               Container(
//                 width: double.infinity,
//                 height: double.infinity,
//                 decoration: const BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topCenter,
//                     end: Alignment.bottomCenter,
//                     colors: [
//                       Color(0xFFA1C7FF), // 0%
//                       Color(0xFFC4DCFF), // 11%
//                       Color(0xFFDBE7FE), // 23%
//                       Color(0xFFFEF9FC), // 41%
//                       Color(0xFFFFF4FB), // 74%
//                       Color(0xFFFDE8F5), // 100%
//                     ],
//                     stops: [0.0, 0.11, 0.23, 0.41, 0.74, 1.0],
//                   ),
//                 ),
//               ),
              
//               // Main content
//               SafeArea(
//                 child: Form(
//                   key: _formKey,
//                   child: SingleChildScrollView(
//                     physics: const ClampingScrollPhysics(),
//                     keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
//                     child: Padding(
//                       padding: EdgeInsets.symmetric(
//                         horizontal: screenWidth * 0.06,
//                         vertical: screenHeight * 0.02,
//                       ),
//                       child: ConstrainedBox(
//                         constraints: BoxConstraints(
//                           minHeight: screenHeight - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           children: [
//                             SizedBox(height: isSmallScreen ? 10 : screenHeight * 0.02),
                            
//                             // Logo with semantic label for accessibility
//                             Semantics(
//                               label: 'Extratech Oval Logo',
//                               image: true,
//                               child: Image.asset(
//                                 'assets/logo/Oval Logo.png',
//                                 width: screenWidth * 0.6,
//                                 height: logoHeight,
//                                 fit: BoxFit.contain,
//                               ),
//                             ),
                            
//                             SizedBox(height: verticalSpacing),
                            
//                             // Login message
//                             Text(
//                               'Please, login to continue.',
//                               style: TextStyle(
//                                 color: AppColors.primaryBlue,
//                                 fontSize: isSmallScreen ? 16 : 18,
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
                            
//                             SizedBox(height: verticalSpacing * 0.8),
                            
//                             // Error message if present
//                             if (_errorMessage != null)
//                               LoginWidgets.buildErrorMessage(_errorMessage!),
                            
//                             // Email/username field with validation
//                             LoginWidgets.buildTextFormField(
//                               controller: _emailController,
//                               focusNode: _emailFocusNode,
//                               hintText: 'Email or Username',
//                               prefixIcon: Icons.email_outlined,
//                               validator: _validateEmail,
//                               keyboardType: TextInputType.emailAddress,
//                               textInputAction: TextInputAction.next,
//                               onFieldSubmitted: (_) {
//                                 FocusScope.of(context).requestFocus(_passwordFocusNode);
//                               },
//                             ),
                            
//                             SizedBox(height: verticalSpacing * 0.6),
                            
//                             // Password field with validation - Fixed keyboard submission
//                             LoginWidgets.buildTextFormField(
//                               controller: _passwordController,
//                               focusNode: _passwordFocusNode,
//                               hintText: 'Password',
//                               prefixIcon: Icons.lock_outline,
//                               validator: _validatePassword,
//                               obscureText: _obscureText,
//                               toggleObscureText: true,
//                               onToggleObscureText: () {
//                                 setState(() {
//                                   _obscureText = !_obscureText;
//                                 });
//                                 HapticFeedback.selectionClick();
//                               },
//                               textInputAction: TextInputAction.done,
//                               onFieldSubmitted: (_) {
//                                 // Just unfocus the field, don't trigger login
//                                 FocusScope.of(context).unfocus();
//                               },
//                             ),
                            
//                             SizedBox(height: verticalSpacing * 0.6),
                            
//                             // Remember me & Forgot password
//                             LoginWidgets.buildRememberMeAndForgotPassword(
//                               rememberMe: _rememberMe,
//                               onRememberMeChanged: (value) {
//                                 setState(() {
//                                   _rememberMe = value ?? false;
//                                 });
//                               },
//                               onForgotPasswordPressed: _handleForgotPassword,
//                               isSmallScreen: isSmallScreen,
//                             ),
                            
//                             SizedBox(height: verticalSpacing),
                            
//                             // Login button
//                             LoginWidgets.buildLoginButton(
//                               onPressed: _signInWithEmailPassword,
//                               isLoading: _isLoading,
//                             ),
                            
//                             SizedBox(height: verticalSpacing),
                            
//                             SizedBox(height: verticalSpacing * 0.5),
                            
//                             // Register now - modified to navigate to membership screen
//                             LoginWidgets.buildRegisterNowText(
//                               onRegisterPressed: _navigateToMembershipScreen,
//                               isSmallScreen: isSmallScreen,
//                             ),
                            
//                             SizedBox(height: verticalSpacing * 0.8),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
              
//               // Loading overlay
//               if (_isLoading)
//                 LoginWidgets.buildLoadingOverlay(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }













// // import 'package:flutter/material.dart';
// // import 'package:flutter/services.dart';
// // import 'package:ems/core/app_colors.dart';
// // import 'package:ems/screens/extratech-oval/login/register_screen.dart';
// // import 'package:ems/screens/extratech-oval/home/home_screen.dart'; // Added HomeScreen import
// // import 'package:ems/services/secure_storage_service.dart';
// // import 'package:ems/services/Extratech_oval/auth_service.dart';
// // import 'package:flutter_riverpod/flutter_riverpod.dart';
// // import 'package:ems/Providers/Extratech_oval/membership_oval_providers.dart';
// // import 'package:ems/widgets/Extratech_0val/Login/login_widget.dart';


// // class ExtratechOvalScreen extends StatefulWidget {
// //   const ExtratechOvalScreen({Key? key}) : super(key: key);

// //   @override
// //   State<ExtratechOvalScreen> createState() => _ExtratechOvalScreenState();
// // }

// // class _ExtratechOvalScreenState extends State<ExtratechOvalScreen> with WidgetsBindingObserver {
// //   // Form and validation
// //   final _formKey = GlobalKey<FormState>();
// //   final _emailController = TextEditingController();
// //   final _passwordController = TextEditingController();
// //   final _emailFocusNode = FocusNode();
// //   final _passwordFocusNode = FocusNode();
  
// //   // State variables
// //   bool _rememberMe = false;
// //   bool _obscureText = true;
// //   bool _isLoading = false;
// //   String? _errorMessage;
// //   bool _hasCheckedLoginStatus = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     WidgetsBinding.instance.addObserver(this);
    
// //     // Immediately check login status and prevent UI flashing
// //     WidgetsBinding.instance.addPostFrameCallback((_) {
// //       _checkLoginStatusImmediate();
// //     });
    
// //     // Set status bar settings
// //     SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
// //       statusBarColor: Colors.transparent,
// //       statusBarIconBrightness: Brightness.dark,
// //     ));
// //   }

// //   @override
// //   void didChangeAppLifecycleState(AppLifecycleState state) {
// //     // When app resumes from background, check login status again
// //     if (state == AppLifecycleState.resumed) {
// //       _checkLoginStatusImmediate();
// //     }
// //   }

// //   @override
// //   void dispose() {
// //     WidgetsBinding.instance.removeObserver(this);
// //     _emailController.dispose();
// //     _passwordController.dispose();
// //     _emailFocusNode.dispose();
// //     _passwordFocusNode.dispose();
// //     super.dispose();
// //   }

// //   // Load saved credentials if "Remember Me" was checked previously
// //   Future<void> _loadSavedCredentials() async {
// //     try {
// //       final email = await SecureStorageService.getUserEmail();
// //       final password = await SecureStorageService.getUserPassword();
      
// //       if (email != null && password != null && mounted) {
// //         setState(() {
// //           _emailController.text = email;
// //           _passwordController.text = password;
// //           _rememberMe = true;
// //         });
// //       }
// //     } catch (e) {
// //       // Silently handle errors without disrupting the UI
// //     }
// //   }

// //   // Immediate check for login status with no delay
// //   Future<void> _checkLoginStatusImmediate() async {
// //     if (_hasCheckedLoginStatus) return;
    
// //     setState(() {
// //       _isLoading = true;
// //       _errorMessage = null;
// //     });
    
// //     try {
// //       final token = await SecureStorageService.getToken();
      
// //       // Reset form data for clean state
// //       _resetAllFormData();
      
// //       // If user is logged in, navigate to HomeScreen immediately
// //       if (token != null && mounted) {
// //         Navigator.pushReplacement(
// //           context,
// //           MaterialPageRoute(builder: (context) => const HomeScreen()),
// //         );
// //       } else {
// //         // Only load credentials if we're staying on the login screen
// //         await _loadSavedCredentials();
// //       }
// //     } catch (e) {
// //       // Handle error silently
// //     } finally {
// //       if (mounted) {
// //         setState(() {
// //           _isLoading = false;
// //           _hasCheckedLoginStatus = true;
// //         });
// //       }
// //     }
// //   }

// //   // Reset all form data for clean login/logout experience
// //   void _resetAllFormData() {
// //     try {
// //       final container = ProviderContainer();
      
// //       // Reset personal details
// //       container.read(firstNameProvider.notifier).state = '';
// //       container.read(middleNameProvider.notifier).state = '';
// //       container.read(lastNameProvider.notifier).state = '';
// //       container.read(dobProvider.notifier).state = '';
// //       container.read(emailProvider.notifier).state = '';
// //       container.read(phoneProvider.notifier).state = '';
// //       container.read(addressProvider.notifier).state = '';
// //       container.read(selectedCountryIdProvider.notifier).state = null;
// //       container.read(selectedStateIdProvider.notifier).state = null;
// //       container.read(selectedGeneralMembershipTypeProvider.notifier).state = null;
// //       container.read(generalPaidAmountProvider.notifier).state = '';
      
// //       // Reset uploaded files
// //       container.read(photoProvider.notifier).state = null;
// //       container.read(generalPaymentSlipProvider.notifier).state = null;
// //       container.read(citizenshipFrontProvider.notifier).state = null;
// //       container.read(citizenshipBackProvider.notifier).state = null;
// //       container.read(commentsProvider.notifier).state = '';
// //     } catch (e) {
// //       // Silently handle any errors in form reset
// //     }
// //   }

// //   // Email validation with proper error message
// //   String? _validateEmail(String? value) {
// //     if (value == null || value.isEmpty) {
// //       return 'Email is required';
// //     }
    
// //     // Basic email pattern validation
// //     final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
// //     if (!emailRegex.hasMatch(value)) {
// //       return 'Please enter a valid email address';
// //     }
    
// //     return null;
// //   }
  
// //   // Password validation with 6-character minimum
// //   String? _validatePassword(String? value) {
// //     if (value == null || value.isEmpty) {
// //       return 'Password is required';
// //     }
    
// //     if (value.length < 6) {
// //       return 'Password must be at least 6 characters';
// //     }
    
// //     return null;
// //   }

// //   // Method to handle sign in with email and password
// //   Future<void> _signInWithEmailPassword() async {
// //     // Validate form first
// //     if (!_formKey.currentState!.validate()) {
// //       HapticFeedback.vibrate(); // Haptic feedback for validation failure
// //       return;
// //     }
    
// //     // Dismiss keyboard and clear focus
// //     FocusScope.of(context).unfocus();

// //     setState(() {
// //       _isLoading = true;
// //       _errorMessage = null;
// //     });

// //     try {
// //       // Reset form data
// //       _resetAllFormData();
      
// //       // Get form values
// //       final email = _emailController.text.trim();
// //       final password = _passwordController.text;
      
// //       // Call the API to authenticate
// //       final response = await AuthService.login(email, password);
      
// //       // Extract token and user info from response
// //       final token = response['token'] ?? '';
// //       final userInfo = response['user']; // This might contain user details
      
// //       if (token.isNotEmpty) {
// //         // Save token
// //         await SecureStorageService.saveToken(token);
        
// //         // Save user email (either from response or input)
// //         if (userInfo != null && userInfo is Map<String, dynamic>) {
// //           // Save user info from response if available
// //           final userEmail = userInfo['email'] ?? email;
// //           await SecureStorageService.saveUserEmail(userEmail);
          
// //           // we can save additional user details here if needed
// //           // e.g., name, id, role, etc.
// //         } else {
// //           // If no user info in response, save the input email
// //           await SecureStorageService.saveUserEmail(email);
// //         }
        
// //         // Handle "Remember Me"
// //         if (_rememberMe) {
// //           await SecureStorageService.saveUserPassword(password);
// //         } else {
// //           // Clear saved password if remember me is not checked
// //           await SecureStorageService.removeUserPassword();
// //         }

// //         if (mounted) {
// //           // Success feedback
// //           HapticFeedback.lightImpact();
          
// //           // Show brief success message
// //           ScaffoldMessenger.of(context).showSnackBar(
// //             const SnackBar(
// //               content: Text('Signed in successfully'),
// //               duration: Duration(seconds: 2),
// //               backgroundColor: Colors.green,
// //             ),
// //           );
          
// //           // Navigate to HomeScreen and pass the response data
// //           Navigator.pushReplacement(
// //             context,
// //             MaterialPageRoute(
// //               builder: (context) => const HomeScreen(),
// //             ),
// //           );
// //         }
// //       } else {
// //         throw Exception('Invalid response from server');
// //       }
// //     } catch (e) {
// //       if (mounted) {
// //         setState(() {
// //           _isLoading = false;
// //           _errorMessage = e.toString().contains('Exception:') 
// //               ? e.toString().split('Exception: ')[1] 
// //               : 'Authentication failed. Please try again.';
// //         });
        
// //         // Error feedback
// //         HapticFeedback.vibrate();
// //       }
// //     } finally {
// //       if (mounted) {
// //         setState(() {
// //           _isLoading = false;
// //         });
// //       }
// //     }
// //   }

// //   // Handle "Forgot Password" tap
// //   void _handleForgotPassword() {
// //     ScaffoldMessenger.of(context).showSnackBar(
// //       const SnackBar(content: Text('Forgot password feature coming soon')),
// //     );
// //   }

// //   // Navigate to membership card screen for new registration
// //   void _navigateToMembershipScreen() {
// //     Navigator.push(
// //       context,
// //       MaterialPageRoute(builder: (context) => const RegisterScreen()),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     // Show a loading screen while checking login status initially
// //     if (!_hasCheckedLoginStatus) {
// //       return Scaffold(
// //         body: Container(
// //           decoration: const BoxDecoration(
// //             gradient: LinearGradient(
// //               begin: Alignment.topCenter,
// //               end: Alignment.bottomCenter,
// //               colors: [
// //                 Color(0xFFA1C7FF), // 0%
// //                 Color(0xFFC4DCFF), // 11%
// //                 Color(0xFFDBE7FE), // 23%
// //                 Color(0xFFFEF9FC), // 41%
// //                 Color(0xFFFFF4FB), // 74%
// //                 Color(0xFFFDE8F5), // 100%
// //               ],
// //               stops: [0.0, 0.11, 0.23, 0.41, 0.74, 1.0],
// //             ),
// //           ),
// //           child: const Center(
// //             child: CircularProgressIndicator(
// //               color: Colors.white,
// //             ),
// //           ),
// //         ),
// //       );
// //     }
    
// //     // Get screen dimensions for responsive sizing
// //     final size = MediaQuery.of(context).size;
// //     final screenHeight = size.height;
// //     final screenWidth = size.width;
    
// //     // Calculate responsive sizes
// //     final isSmallScreen = screenHeight < 700;
// //     final verticalSpacing = isSmallScreen ? 12.0 : 24.0;
// //     final logoHeight = isSmallScreen ? screenHeight * 0.12 : 140.0;

// //     return WillPopScope(
// //       onWillPop: () async {
// //         Navigator.of(context).pop();
// //         return false;
// //       },
// //       child: GestureDetector(
// //         // Dismiss keyboard when tapping outside
// //         onTap: () => FocusScope.of(context).unfocus(),
// //         child: Scaffold(
// //           extendBodyBehindAppBar: true,
// //           appBar: AppBar(
// //             backgroundColor: Colors.transparent,
// //             elevation: 0,
// //             leading: IconButton(
// //               icon: Icon(Icons.arrow_back, color: AppColors.primaryBlue),
// //               onPressed: () => Navigator.pop(context),
// //               tooltip: 'Back', // Added for accessibility
// //             ),
// //           ),
// //           body: Stack(
// //             children: [
// //               // Background gradient
// //               Container(
// //                 width: double.infinity,
// //                 height: double.infinity,
// //                 decoration: const BoxDecoration(
// //                   gradient: LinearGradient(
// //                     begin: Alignment.topCenter,
// //                     end: Alignment.bottomCenter,
// //                     colors: [
// //                       Color(0xFFA1C7FF), // 0%
// //                       Color(0xFFC4DCFF), // 11%
// //                       Color(0xFFDBE7FE), // 23%
// //                       Color(0xFFFEF9FC), // 41%
// //                       Color(0xFFFFF4FB), // 74%
// //                       Color(0xFFFDE8F5), // 100%
// //                     ],
// //                     stops: [0.0, 0.11, 0.23, 0.41, 0.74, 1.0],
// //                   ),
// //                 ),
// //               ),
              
// //               // Main content
// //               SafeArea(
// //                 child: Form(
// //                   key: _formKey,
// //                   child: SingleChildScrollView(
// //                     physics: const ClampingScrollPhysics(),
// //                     keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
// //                     child: Padding(
// //                       padding: EdgeInsets.symmetric(
// //                         horizontal: screenWidth * 0.06,
// //                         vertical: screenHeight * 0.02,
// //                       ),
// //                       child: ConstrainedBox(
// //                         constraints: BoxConstraints(
// //                           minHeight: screenHeight - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
// //                         ),
// //                         child: Column(
// //                           crossAxisAlignment: CrossAxisAlignment.center,
// //                           children: [
// //                             SizedBox(height: isSmallScreen ? 10 : screenHeight * 0.02),
                            
// //                             // Logo with semantic label for accessibility
// //                             Semantics(
// //                               label: 'Extratech Oval Logo',
// //                               image: true,
// //                               child: Image.asset(
// //                                 'assets/Oval Logo.png',
// //                                 width: screenWidth * 0.6,
// //                                 height: logoHeight,
// //                                 fit: BoxFit.contain,
// //                               ),
// //                             ),
                            
// //                             SizedBox(height: verticalSpacing),
                            
// //                             // Login message
// //                             Text(
// //                               'Please, login to continue.',
// //                               style: TextStyle(
// //                                 color: AppColors.primaryBlue,
// //                                 fontSize: isSmallScreen ? 16 : 18,
// //                                 fontWeight: FontWeight.w500,
// //                               ),
// //                             ),
                            
// //                             SizedBox(height: verticalSpacing * 0.8),
                            
// //                             // Error message if present
// //                             if (_errorMessage != null)
// //                               LoginWidgets.buildErrorMessage(_errorMessage!),
                            
// //                             // Email/username field with validation
// //                             LoginWidgets.buildTextFormField(
// //                               controller: _emailController,
// //                               focusNode: _emailFocusNode,
// //                               hintText: 'Email or Username',
// //                               prefixIcon: Icons.email_outlined,
// //                               validator: _validateEmail,
// //                               keyboardType: TextInputType.emailAddress,
// //                               textInputAction: TextInputAction.next,
// //                               onFieldSubmitted: (_) {
// //                                 FocusScope.of(context).requestFocus(_passwordFocusNode);
// //                               },
// //                             ),
                            
// //                             SizedBox(height: verticalSpacing * 0.6),
                            
// //                             // Password field with validation - Fixed keyboard submission
// //                             LoginWidgets.buildTextFormField(
// //                               controller: _passwordController,
// //                               focusNode: _passwordFocusNode,
// //                               hintText: 'Password',
// //                               prefixIcon: Icons.lock_outline,
// //                               validator: _validatePassword,
// //                               obscureText: _obscureText,
// //                               toggleObscureText: true,
// //                               onToggleObscureText: () {
// //                                 setState(() {
// //                                   _obscureText = !_obscureText;
// //                                 });
// //                                 HapticFeedback.selectionClick();
// //                               },
// //                               textInputAction: TextInputAction.done,
// //                               onFieldSubmitted: (_) {
// //                                 // Just unfocus the field, don't trigger login
// //                                 FocusScope.of(context).unfocus();
// //                               },
// //                             ),
                            
// //                             SizedBox(height: verticalSpacing * 0.6),
                            
// //                             // Remember me & Forgot password
// //                             LoginWidgets.buildRememberMeAndForgotPassword(
// //                               rememberMe: _rememberMe,
// //                               onRememberMeChanged: (value) {
// //                                 setState(() {
// //                                   _rememberMe = value ?? false;
// //                                 });
// //                               },
// //                               onForgotPasswordPressed: _handleForgotPassword,
// //                               isSmallScreen: isSmallScreen,
// //                             ),
                            
// //                             SizedBox(height: verticalSpacing),
                            
// //                             // Login button
// //                             LoginWidgets.buildLoginButton(
// //                               onPressed: _signInWithEmailPassword,
// //                               isLoading: _isLoading,
// //                             ),
                            
// //                             SizedBox(height: verticalSpacing),
                            
// //                             SizedBox(height: verticalSpacing * 0.5),
                            
// //                             // Register now - modified to navigate to membership screen
// //                             LoginWidgets.buildRegisterNowText(
// //                               onRegisterPressed: _navigateToMembershipScreen,
// //                               isSmallScreen: isSmallScreen,
// //                             ),
                            
// //                             SizedBox(height: verticalSpacing * 0.8),
// //                           ],
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //               ),
              
// //               // Loading overlay
// //               if (_isLoading)
// //                 LoginWidgets.buildLoadingOverlay(),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }