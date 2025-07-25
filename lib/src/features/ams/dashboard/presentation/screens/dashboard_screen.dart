import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:ems/src/features/ams/presentation/widgets/custom_widgets/custom_app_bar.dart';
import 'package:ems/src/features/ams/presentation/widgets/custom_widgets/dashboard_drawer.dart';
import 'package:ems/src/features/ams/presentation/widgets/custom_widgets/custom_navigation.dart';
import 'package:ems/models/user_detail.dart';
import 'package:ems/models/location_model.dart';
import 'package:ems/services/secure_storage_service.dart';
import 'package:ems/src/features/ams/presentation/widgets/dashboard_widgets/profile_information_widget.dart';
import 'package:ems/src/features/ams/presentation/widgets/dashboard_widgets/resident_information_widget.dart';
import 'package:ems/src/features/ams/presentation/widgets/dashboard_widgets/emergency_contact_widget.dart';
import 'package:ems/src/features/ams/presentation/widgets/dashboard_widgets/passport_copies_widget.dart';
import 'package:ems/src/features/ams/presentation/widgets/dashboard_widgets/terms_and_condition_widget.dart';

class DashboardScreen extends StatefulWidget {
  // Add parameter to accept initial user data from login
  final Map<String, dynamic>? initialUserData;
  
  const DashboardScreen({this.initialUserData, super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with WidgetsBindingObserver {
  String _selectedItem = 'General';
  DateTime? _lastBackPressed;
  UserDetail? _userDetail;
  bool _isLoading = true;
  String? _error;
  List<Country> _countries = [];
  List<StateModel> _states = [];
  bool _needsRefresh = false;
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    
    // Process initial data if available, otherwise load from storage/API
    if (widget.initialUserData != null) {
      _processInitialData();
    } else {
      _loadData();
    }
  }
  
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkIfNeedsRefresh();
    }
  }

  // New method to check and refresh if needed when returning to this screen
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkIfNeedsRefresh();
  }
  
  void _checkIfNeedsRefresh() async {
    // Get last update timestamp from storage
    final lastProfileUpdateTime = await SecureStorageService.getLastProfileUpdateTime();
    final lastLoadTime = await SecureStorageService.getLastDashboardLoadTime();
    
    // If profile was updated after dashboard was last loaded, refresh
    if (lastProfileUpdateTime != null && lastLoadTime != null) {
      if (DateTime.parse(lastProfileUpdateTime).isAfter(DateTime.parse(lastLoadTime))) {
        _loadData();
      }
    }
    
    // Always refresh if flag is set
    if (_needsRefresh) {
      _needsRefresh = false;
      _loadData();
    }
  }
  
  // Set refresh flag when returning from edit profile
  void _markForRefresh() {
    _needsRefresh = true;
  }
  
  // New method to process data passed from login screen
  void _processInitialData() {
    try {
      setState(() {
        _userDetail = UserDetail.fromJson(widget.initialUserData!);
        
        // Parse countries and states if they're included in the response
        _countries = (widget.initialUserData!['countries'] as List?)
            ?.map((country) => Country.fromJson(country))
            .toList() ?? [];
            
        _states = (widget.initialUserData!['states'] as List?)
            ?.map((state) => StateModel.fromJson(state))
            .toList() ?? [];
            
        _isLoading = false;
      });
      
      // Save load time
      SecureStorageService.saveLastDashboardLoadTime(DateTime.now().toIso8601String());
    } catch (e) {
      debugPrint('Error processing initial data: $e');
      _loadData(); // Fall back to loading data from storage/API
    }
  }

  // Modified to use token-based API call if possible
  Future<void> _loadData() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      debugPrint('Refreshing dashboard data...');

      // Get token and email from secure storage
      final authToken = await SecureStorageService.getToken();
      final email = await SecureStorageService.getUserEmail();
      
      debugPrint('Retrieved email from storage: $email');
      debugPrint('Auth token exists: ${authToken != null}');

      // First try token-based authentication if available
      if (authToken != null) {
        // Let's directly use the profile endpoint for dashboard since we need complete profile data
        final endpoint = 'https://extratech.extratechweb.com/api/get/student-profile';
        
        try {
          debugPrint('Fetching profile from: $endpoint');
          
          final response = await http.get(
            Uri.parse(endpoint),
            headers: {
              'Authorization': 'Bearer $authToken',
              'Accept': 'application/json',
            },
          );
          
          debugPrint('API Response Status (getUserProfile): ${response.statusCode}');
          
          if (response.statusCode == 200) {
            final Map<String, dynamic> data = json.decode(response.body);
            debugPrint('Response keys: ${data.keys.toList()}');
            
            if (data.containsKey('user') && data['user'] != null) {
              final userData = data['user'];
              debugPrint('Found user data: ${userData['name']} (ID: ${userData['student_id']})');
              
              if (mounted) {
                setState(() {
                  _userDetail = UserDetail.fromJson(data);
                  
                  // Parse countries and states if they're included in the response
                  _countries = (data['countries'] as List?)
                      ?.map((country) => Country.fromJson(country))
                      .toList() ?? [];
                      
                  _states = (data['states'] as List?)
                      ?.map((state) => StateModel.fromJson(state))
                      .toList() ?? [];
                      
                  _isLoading = false;
                });
                
                // Save load time
                SecureStorageService.saveLastDashboardLoadTime(DateTime.now().toIso8601String());
                return; // Successfully loaded data with token
              }
            }
          }
        } catch (e) {
          debugPrint('Error with profile endpoint: $e');
        }}
        
      // If token-based requests failed, try login API if password is available
      final password = await SecureStorageService.getUserPassword();
      
      if (email != null && password != null) {
        // Use the login endpoint since that provides user details
        final loginUrl = 'https://extratech.extratechweb.com/api/auth/login';
        debugPrint('Falling back to login API request: $loginUrl');

        final loginResponse = await http.post(
          Uri.parse(loginUrl),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: json.encode({
            'email': email,
            'password': password
          }),
        );
        
        debugPrint('Login API Response Status Code: ${loginResponse.statusCode}');
        
        if (loginResponse.statusCode == 200) {
          final Map<String, dynamic> data = json.decode(loginResponse.body);
          
          // Save the new token to secure storage
          if (data.containsKey('token') && data['token'] != null) {
            await SecureStorageService.saveToken(data['token']);
            debugPrint('New token saved to secure storage');
          }
          
          if (mounted) {
            setState(() {
              _userDetail = UserDetail.fromJson(data);
              
              // Parse countries and states if they're included in the response
              _countries = (data['countries'] as List?)
                  ?.map((country) => Country.fromJson(country))
                  .toList() ?? [];
                  
              _states = (data['states'] as List?)
                  ?.map((state) => StateModel.fromJson(state))
                  .toList() ?? [];
                  
              _isLoading = false;
            });
            
            // Save load time
            SecureStorageService.saveLastDashboardLoadTime(DateTime.now().toIso8601String());
          }
          return; // Successfully loaded data with login
        } 
      }
      
      // If we reach here, both approaches failed
      throw Exception('Unable to authenticate. Please log in again.');
    } catch (e) {
      debugPrint('Error in _loadData: $e');
      if (mounted) {
        setState(() {
          // Provide more specific error message based on the exception
          if (e.toString().contains('not found') || 
              e.toString().contains('Unable to authenticate')) {
            _error = 'Your login session has expired. Please log in again.';
          } else {
            _error = 'Unable to load your information. Please try again later.';
          }
          _isLoading = false;
        });
      }
    }
  }

  Future<bool> _onWillPop() async {
    if (_lastBackPressed == null ||
        DateTime.now().difference(_lastBackPressed!) > const Duration(seconds: 2)) {
      _lastBackPressed = DateTime.now();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Press back again to exit'),
          duration: Duration(seconds: 2),
        ),
      );
      return false;
    }
    return true;
  }

  void _onItemSelected(String item) {
    setState(() {
      _selectedItem = item;
    });
    if (item == 'Logout') {
      SecureStorageService.clearCredentials().then((_) {
        if(mounted){
          CustomNavigation.navigateToScreen(item, context);
        }
      });
    } else if (item == 'Edit Profile') {
      // Mark dashboard for refresh when returning from Edit Profile
      _markForRefresh();
      CustomNavigation.navigateToScreen(item, context);
    } else {
      CustomNavigation.navigateToScreen(item, context);
    }
  }

  void _handleRetry() {
    // Clear error and try again
    setState(() {
      _error = null;
    });
    _loadData();
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color.fromARGB(255, 227, 10, 169),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'Something went wrong',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: _handleRetry,
                    icon: const Icon(Icons.refresh),
                    label: Text(
                      'Retry',
                      style: GoogleFonts.poppins(),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color.fromARGB(255, 227, 10, 169),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                  if (_error!.contains('login')) ...[
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () {
                        // Navigate to login screen
                        CustomNavigation.navigateToScreen('Login', context);
                      },
                      icon: const Icon(Icons.login),
                      label: Text(
                        'Login',
                        style: GoogleFonts.poppins(),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      );
    }

    // Make sure user details are available before rendering widgets
    if (_userDetail == null) {
      return Center(
        child: Text(
          'No user information available.',
          style: GoogleFonts.poppins(
            fontSize: 16,
          ),
        ),
      );
    }

    // Use ListView with RefreshIndicator for pull-to-refresh functionality
    return RefreshIndicator(
      onRefresh: _loadData,
      color: const Color.fromARGB(255, 227, 10, 169),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          ProfileInformationWidget(
            userDetail: _userDetail!,
            countries: _countries,
            states: _states,
            onRefresh: _loadData,
          ),
          ResidentialInformationWidget(
            userDetail: _userDetail!,
            countries: _countries,
            states: _states,
          ),
          EmergencyContactWidget(
            userDetail: _userDetail!,
          ),
          PassportCopiesWidget(
            userDetail: _userDetail,
          ),
          TermsAndConditionWidget(
            userDetail: _userDetail
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop){
        if (didPop) return;
        _onWillPop;
      },
      
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: CustomAppBar(
          title: _selectedItem,
          // icon: Icons.person,
          showBackButton: false,
        ),
        endDrawer: DashboardDrawer(
          selectedItem: _selectedItem, 
          onItemSelected: _onItemSelected,
        ),
        body: SafeArea(
          child: _buildContent(),
        ),
        // FloatingActionButton removed - using only pull-to-refresh
      ),
    );
  }
}














// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:ems/widgets/AMS/custom_widgets/custom_app_bar.dart';
// import 'package:ems/widgets/AMS/custom_widgets/dashboard_drawer.dart';
// import 'package:ems/widgets/AMS/custom_widgets/custom_navigation.dart';
// import 'package:ems/models/user_detail.dart';
// import 'package:ems/models/location_model.dart';
// import 'package:ems/services/secure_storage_service.dart';
// import 'package:ems/widgets/AMS/dashboard_widgets/profile_information_widget.dart';
// import 'package:ems/widgets/AMS/dashboard_widgets/resident_information_widget.dart';
// import 'package:ems/widgets/AMS/dashboard_widgets/emergency_contact_widget.dart';
// import 'package:ems/widgets/AMS/dashboard_widgets/passport_copies_widget.dart';
// import 'package:ems/widgets/AMS/dashboard_widgets/terms_and_condition_widget.dart';

// class DashboardScreen extends StatefulWidget {
//   // Add parameter to accept initial user data from login
//   final Map<String, dynamic>? initialUserData;
  
//   const DashboardScreen({this.initialUserData, super.key});

//   @override
//   State<DashboardScreen> createState() => _DashboardScreenState();
// }

// class _DashboardScreenState extends State<DashboardScreen> with WidgetsBindingObserver {
//   String _selectedItem = 'General';
//   DateTime? _lastBackPressed;
//   UserDetail? _userDetail;
//   bool _isLoading = true;
//   String? _error;
//   List<Country> _countries = [];
//   List<StateModel> _states = [];
//   bool _needsRefresh = false;
  
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
    
//     // Process initial data if available, otherwise load from storage/API
//     if (widget.initialUserData != null) {
//       _processInitialData();
//     } else {
//       _loadData();
//     }
//   }
  
//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }
  
//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     if (state == AppLifecycleState.resumed) {
//       _checkIfNeedsRefresh();
//     }
//   }

//   // New method to check and refresh if needed when returning to this screen
//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     _checkIfNeedsRefresh();
//   }
  
//   void _checkIfNeedsRefresh() async {
//     // Get last update timestamp from storage
//     final lastProfileUpdateTime = await SecureStorageService.getLastProfileUpdateTime();
//     final lastLoadTime = await SecureStorageService.getLastDashboardLoadTime();
    
//     // If profile was updated after dashboard was last loaded, refresh
//     if (lastProfileUpdateTime != null && lastLoadTime != null) {
//       if (DateTime.parse(lastProfileUpdateTime).isAfter(DateTime.parse(lastLoadTime))) {
//         _loadData();
//       }
//     }
    
//     // Always refresh if flag is set
//     if (_needsRefresh) {
//       _needsRefresh = false;
//       _loadData();
//     }
//   }
  
//   // Set refresh flag when returning from edit profile
//   void _markForRefresh() {
//     _needsRefresh = true;
//   }
  
//   // New method to process data passed from login screen
//   void _processInitialData() {
//     try {
//       setState(() {
//         _userDetail = UserDetail.fromJson(widget.initialUserData!);
        
//         // Parse countries and states if they're included in the response
//         _countries = (widget.initialUserData!['countries'] as List?)
//             ?.map((country) => Country.fromJson(country))
//             .toList() ?? [];
            
//         _states = (widget.initialUserData!['states'] as List?)
//             ?.map((state) => StateModel.fromJson(state))
//             .toList() ?? [];
            
//         _isLoading = false;
//       });
      
//       // Save load time
//       SecureStorageService.saveLastDashboardLoadTime(DateTime.now().toIso8601String());
//     } catch (e) {
//       debugPrint('Error processing initial data: $e');
//       _loadData(); // Fall back to loading data from storage/API
//     }
//   }

//   // Modified to use token-based API call if possible
//   Future<void> _loadData() async {
//     try {
//       setState(() {
//         _isLoading = true;
//         _error = null;
//       });

//       debugPrint('Refreshing dashboard data...');

//       // Get token and email from secure storage
//       final authToken = await SecureStorageService.getToken();
//       final email = await SecureStorageService.getUserEmail();
      
//       debugPrint('Retrieved email from storage: $email');
//       debugPrint('Auth token exists: ${authToken != null}');

//       // First try token-based authentication if available
//       if (authToken != null) {
//         // Let's directly use the profile endpoint for dashboard since we need complete profile data
//         final endpoint = 'https://extratech.extratechweb.com/api/get/student-profile';
        
//         try {
//           debugPrint('Fetching profile from: $endpoint');
          
//           final response = await http.get(
//             Uri.parse(endpoint),
//             headers: {
//               'Authorization': 'Bearer $authToken',
//               'Accept': 'application/json',
//             },
//           );
          
//           debugPrint('API Response Status (getUserProfile): ${response.statusCode}');
          
//           if (response.statusCode == 200) {
//             final Map<String, dynamic> data = json.decode(response.body);
//             debugPrint('Response keys: ${data.keys.toList()}');
            
//             if (data.containsKey('user') && data['user'] != null) {
//               final userData = data['user'];
//               debugPrint('Found user data: ${userData['name']} (ID: ${userData['student_id']})');
              
//               if (mounted) {
//                 setState(() {
//                   _userDetail = UserDetail.fromJson(data);
                  
//                   // Parse countries and states if they're included in the response
//                   _countries = (data['countries'] as List?)
//                       ?.map((country) => Country.fromJson(country))
//                       .toList() ?? [];
                      
//                   _states = (data['states'] as List?)
//                       ?.map((state) => StateModel.fromJson(state))
//                       .toList() ?? [];
                      
//                   _isLoading = false;
//                 });
                
//                 // Save load time
//                 SecureStorageService.saveLastDashboardLoadTime(DateTime.now().toIso8601String());
//                 return; // Successfully loaded data with token
//               }
//             }
//           }
//         } catch (e) {
//           debugPrint('Error with profile endpoint: $e');
//         }}
        
//       // If token-based requests failed, try login API if password is available
//       final password = await SecureStorageService.getUserPassword();
      
//       if (email != null && password != null) {
//         // Use the login endpoint since that provides user details
//         final loginUrl = 'https://extratech.extratechweb.com/api/auth/login';
//         debugPrint('Falling back to login API request: $loginUrl');

//         final loginResponse = await http.post(
//           Uri.parse(loginUrl),
//           headers: {
//             'Content-Type': 'application/json',
//             'Accept': 'application/json',
//           },
//           body: json.encode({
//             'email': email,
//             'password': password
//           }),
//         );
        
//         debugPrint('Login API Response Status Code: ${loginResponse.statusCode}');
        
//         if (loginResponse.statusCode == 200) {
//           final Map<String, dynamic> data = json.decode(loginResponse.body);
          
//           // Save the new token to secure storage
//           if (data.containsKey('token') && data['token'] != null) {
//             await SecureStorageService.saveToken(data['token']);
//             debugPrint('New token saved to secure storage');
//           }
          
//           if (mounted) {
//             setState(() {
//               _userDetail = UserDetail.fromJson(data);
              
//               // Parse countries and states if they're included in the response
//               _countries = (data['countries'] as List?)
//                   ?.map((country) => Country.fromJson(country))
//                   .toList() ?? [];
                  
//               _states = (data['states'] as List?)
//                   ?.map((state) => StateModel.fromJson(state))
//                   .toList() ?? [];
                  
//               _isLoading = false;
//             });
            
//             // Save load time
//             SecureStorageService.saveLastDashboardLoadTime(DateTime.now().toIso8601String());
//           }
//           return; // Successfully loaded data with login
//         } 
//       }
      
//       // If we reach here, both approaches failed
//       throw Exception('Unable to authenticate. Please log in again.');
//     } catch (e) {
//       debugPrint('Error in _loadData: $e');
//       if (mounted) {
//         setState(() {
//           // Provide more specific error message based on the exception
//           if (e.toString().contains('not found') || 
//               e.toString().contains('Unable to authenticate')) {
//             _error = 'Your login session has expired. Please log in again.';
//           } else {
//             _error = 'Unable to load your information. Please try again later.';
//           }
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   Future<bool> _onWillPop() async {
//     if (_lastBackPressed == null ||
//         DateTime.now().difference(_lastBackPressed!) > const Duration(seconds: 2)) {
//       _lastBackPressed = DateTime.now();
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Press back again to exit'),
//           duration: Duration(seconds: 2),
//         ),
//       );
//       return false;
//     }
//     return true;
//   }

//   void _onItemSelected(String item) {
//     setState(() {
//       _selectedItem = item;
//     });
//     if (item == 'Logout') {
//       SecureStorageService.clearCredentials().then((_) {
//         if(mounted){
//           CustomNavigation.navigateToScreen(item, context);
//         }
//       });
//     } else if (item == 'Edit Profile') {
//       // Mark dashboard for refresh when returning from Edit Profile
//       _markForRefresh();
//       CustomNavigation.navigateToScreen(item, context);
//     } else {
//       CustomNavigation.navigateToScreen(item, context);
//     }
//   }

//   void _handleRetry() {
//     // Clear error and try again
//     setState(() {
//       _error = null;
//     });
//     _loadData();
//   }

//   Widget _buildContent() {
//     if (_isLoading) {
//       return const Center(
//         child: CircularProgressIndicator(
//           color: Color.fromARGB(255, 227, 10, 169),
//         ),
//       );
//     }

//     if (_error != null) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Icon(
//                 Icons.error_outline,
//                 color: Colors.red,
//                 size: 48,
//               ),
//               const SizedBox(height: 16),
//               Text(
//                 'Something went wrong',
//                 style: GoogleFonts.poppins(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 _error!,
//                 textAlign: TextAlign.center,
//                 style: GoogleFonts.poppins(
//                   color: Colors.red,
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   ElevatedButton.icon(
//                     onPressed: _handleRetry,
//                     icon: const Icon(Icons.refresh),
//                     label: Text(
//                       'Retry',
//                       style: GoogleFonts.poppins(),
//                     ),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color.fromARGB(255, 227, 10, 169),
//                       foregroundColor: Colors.white,
//                       padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                     ),
//                   ),
//                   if (_error!.contains('login')) ...[
//                     const SizedBox(width: 12),
//                     ElevatedButton.icon(
//                       onPressed: () {
//                         // Navigate to login screen
//                         CustomNavigation.navigateToScreen('Login', context);
//                       },
//                       icon: const Icon(Icons.login),
//                       label: Text(
//                         'Login',
//                         style: GoogleFonts.poppins(),
//                       ),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.blue,
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     // Make sure user details are available before rendering widgets
//     if (_userDetail == null) {
//       return Center(
//         child: Text(
//           'No user information available.',
//           style: GoogleFonts.poppins(
//             fontSize: 16,
//           ),
//         ),
//       );
//     }

//     // Use ListView with RefreshIndicator for pull-to-refresh functionality
//     return RefreshIndicator(
//       onRefresh: _loadData,
//       color: const Color.fromARGB(255, 227, 10, 169),
//       child: ListView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         children: [
//           ProfileInformationWidget(
//             userDetail: _userDetail!,
//           ),
//           ResidentialInformationWidget(
//             userDetail: _userDetail!,
//             countries: _countries,
//             states: _states,
//           ),
//           EmergencyContactWidget(
//             userDetail: _userDetail!,
//           ),
//           PassportCopiesWidget(
//             userDetail: _userDetail,
//           ),
//           TermsAndConditionWidget(
//             userDetail: _userDetail
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return PopScope(
//       canPop: false,
//       onPopInvoked: (didPop){
//         if (didPop) return;
//         _onWillPop;
//       },
      
//       child: Scaffold(
//         backgroundColor: Colors.grey[50],
//         appBar: CustomAppBar(
//           title: _selectedItem,
//           // icon: Icons.person,
//           showBackButton: false,
//         ),
//         endDrawer: DashboardDrawer(
//           selectedItem: _selectedItem, 
//           onItemSelected: _onItemSelected,
//         ),
//         body: SafeArea(
//           child: _buildContent(),
//         ),
//         // FloatingActionButton removed - using only pull-to-refresh
//       ),
//     );
//   }
// }















