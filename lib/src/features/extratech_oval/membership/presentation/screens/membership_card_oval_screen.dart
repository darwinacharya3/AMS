// lib/src/features/extratech_oval/membership/presentation/screens/membership_card_oval_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ems/src/core/di/dependency_injection.dart';
import 'package:ems/src/features/extratech_oval/membership/presentation/bloc/membership_card/membershipcard_bloc.dart';
import '../bloc/membership_card/membershipcard_event.dart';
import '../bloc/membership_card/membershipcard_state.dart';
import '../widgets/membership_card/membership_card_widget.dart';
import '../widgets/membership_card/pending_application_widget.dart';
import 'package:ems/src/core/constants/app_colors.dart';

/// Main membership screen that displays either an active membership card
/// or a pending application status based on the user's membership state.
class MembershipScreen extends StatelessWidget {
  final Map<String, dynamic>? initialData;
  
  const MembershipScreen({
    Key? key,
    this.initialData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<MembershipBloc>()
        ..add(const LoadMembershipDetails()),
      child: MembershipView(initialData: initialData),
    );
  }
}

/// Alternative constructor name to match the usage in home_screen.dart
class GeneralMembershipCardScreen extends StatelessWidget {
  final Map<String, dynamic>? initialData;
  
  const GeneralMembershipCardScreen({
    Key? key,
    this.initialData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MembershipScreen(initialData: initialData);
  }
}

/// The main view widget that handles the membership UI logic
class MembershipView extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  
  const MembershipView({
    Key? key,
    this.initialData,
  }) : super(key: key);

  @override
  State<MembershipView> createState() => _MembershipViewState();
}

class _MembershipViewState extends State<MembershipView> {
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

  @override
  void initState() {
    super.initState();
    // REMOVED: Don't trigger LoadMembershipDetails here since it's already triggered in BlocProvider
    // The BlocProvider create method already adds the LoadMembershipDetails event
  }

  Future<void> _onRefresh() async {
    if (mounted) {
      context.read<MembershipBloc>().add(const RefreshMembershipData());
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F5F7),
        appBar: _buildAppBar(),
        body: SafeArea(
          child: BlocConsumer<MembershipBloc, MembershipState>(
            listener: _handleBlocStateChanges,
            builder: _buildBlocStateUI,
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFFF5F5F7),
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Text(
        'Membership Card',
        style: GoogleFonts.poppins(
          color: AppColors.primaryBlue,
          fontWeight: FontWeight.w600,
          fontSize: 18,
        ),
      ),
      centerTitle: true,
      leading: IconButton(
        icon: Icon(
          Icons.arrow_back_ios,
          color: AppColors.primaryBlue,
          size: 20,
        ),
        onPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  void _handleBlocStateChanges(BuildContext context, MembershipState state) {
    if (state is MembershipDownloadSuccess) {
      _showSuccessSnackBar(state.message);
    } else if (state is MembershipDownloadError) {
      _showErrorSnackBar(state.message);
    }
  }

  void _showSuccessSnackBar(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        action: SnackBarAction(
          label: 'Retry',
          textColor: Colors.white,
          onPressed: () {
            if (mounted) {
              context.read<MembershipBloc>().add(const DownloadMembershipCard());
            }
          },
        ),
      ),
    );
  }

  Widget _buildBlocStateUI(BuildContext context, MembershipState state) {
    print('🎯 DEBUG: Building UI for state: ${state.runtimeType}');
    
    switch (state.runtimeType) {
      case MembershipLoading:
        return _buildLoadingView();
      case MembershipError:
        return _buildErrorView((state as MembershipError).message);
      case MembershipLoaded:
        return _buildMainContent(state as MembershipLoaded);
      case MembershipDownloading:
        return _buildDownloadingView((state as MembershipDownloading).progress);
      default:
        print('🎯 DEBUG: Unknown state type: ${state.runtimeType}, showing loading');
        return _buildLoadingView();
    }
  }

  Widget _buildLoadingView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text(
            'Loading your membership card...',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadingView(double progress) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(value: progress),
          const SizedBox(height: 16),
          Text(
            'Downloading membership card...',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(progress * 100).toInt()}%',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: Colors.red[700],
              size: 60,
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.red[700],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _onRefresh,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(MembershipLoaded state) {
    print('🎯 DEBUG: Building main content');
    print('🎯 DEBUG: Membership status: ${state.membership.status}');
    print('🎯 DEBUG: Membership isActive: ${state.membership.isActive}');
    print('🎯 DEBUG: Membership membershipCardStatus: ${state.membership.membershipCardStatus}');
    print('🎯 DEBUG: Membership isApproved: ${state.membership.isApproved}');
    print('🎯 DEBUG: Membership hasActiveCard: ${state.membership.hasActiveCard}');
    
    if (state.membership.hasActiveCard) {
      print('🎯 DEBUG: Showing approved membership card');
      return _buildApprovedMembershipCard(state);
    } else {
      print('🎯 DEBUG: Showing pending application view');
      return _buildPendingApplicationView(state);
    }
  }

  Widget _buildApprovedMembershipCard(MembershipLoaded state) {
    return RefreshIndicator(
      key: _refreshIndicatorKey,
      onRefresh: _onRefresh,
      color: AppColors.primaryBlue,
      backgroundColor: Colors.white,
      strokeWidth: 2.5,
      displacement: 40,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MembershipCardWidget(
              membership: state.membership,
              membershipTypes: state.membershipTypes,
              signatureUrl: state.signatureUrl,
              onDownload: () {
                if (mounted) {
                  context.read<MembershipBloc>().add(const DownloadMembershipCard());
                }
              },
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingApplicationView(MembershipLoaded state) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: AppColors.primaryBlue,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: PendingApplicationWidget(
              membership: state.membership,
            ),
          ),
        ),
      ),
    );
  }
}


















// // lib/src/features/extratech_oval/membership/presentation/screens/membership_card_oval_screen.dart
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:ems/src/core/di/dependency_injection.dart';
// import 'package:ems/src/features/extratech_oval/membership/presentation/bloc/membership_card/membershipcard_bloc.dart';
// import '../bloc/membership_card/membershipcard_event.dart';
// import '../bloc/membership_card/membershipcard_state.dart';
// import '../widgets/membership_card/membership_card_widget.dart';
// import '../widgets/membership_card/pending_application_widget.dart';
// import 'package:ems/src/core/constants/app_colors.dart';

// /// Main membership screen that displays either an active membership card
// /// or a pending application status based on the user's membership state.
// class MembershipScreen extends StatelessWidget {
//   final Map<String, dynamic>? initialData;
  
//   const MembershipScreen({
//     Key? key,
//     this.initialData,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (context) => getIt<MembershipBloc>()
//         ..add(const LoadMembershipDetails()),
//       child: MembershipView(initialData: initialData),
//     );
//   }
// }

// /// Alternative constructor name to match the usage in home_screen.dart
// class GeneralMembershipCardScreen extends StatelessWidget {
//   final Map<String, dynamic>? initialData;
  
//   const GeneralMembershipCardScreen({
//     Key? key,
//     this.initialData,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return MembershipScreen(initialData: initialData);
//   }
// }

// /// The main view widget that handles the membership UI logic
// class MembershipView extends StatefulWidget {
//   final Map<String, dynamic>? initialData;
  
//   const MembershipView({
//     Key? key,
//     this.initialData,
//   }) : super(key: key);

//   @override
//   State<MembershipView> createState() => _MembershipViewState();
// }

// class _MembershipViewState extends State<MembershipView> {
//   final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

//   @override
//   void initState() {
//     super.initState();
//     if (widget.initialData != null) {
//       // Process initial data if provided
//       _processInitialData();
//     }
//   }

//   void _processInitialData() {
//     // If initial data is provided, you could emit it directly
//     // or validate and then trigger a load
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (mounted) {
//         context.read<MembershipBloc>().add(const LoadMembershipDetails());
//       }
//     });
//   }

//   Future<void> _onRefresh() async {
//     if (mounted) {
//       context.read<MembershipBloc>().add(const RefreshMembershipData());
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         if (Navigator.of(context).canPop()) {
//           Navigator.of(context).pop();
//         }
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF5F5F7),
//         appBar: _buildAppBar(),
//         body: SafeArea(
//           child: BlocConsumer<MembershipBloc, MembershipState>(
//             listener: _handleBlocStateChanges,
//             builder: _buildBlocStateUI,
//           ),
//         ),
//       ),
//     );
//   }

//   PreferredSizeWidget _buildAppBar() {
//     return AppBar(
//       backgroundColor: const Color(0xFFF5F5F7),
//       elevation: 0,
//       automaticallyImplyLeading: false,
//       title: Text(
//         'Membership Card',
//         style: GoogleFonts.poppins(
//           color: AppColors.primaryBlue,
//           fontWeight: FontWeight.w600,
//           fontSize: 18,
//         ),
//       ),
//       centerTitle: true,
//       leading: IconButton(
//         icon: Icon(
//           Icons.arrow_back_ios,
//           color: AppColors.primaryBlue,
//           size: 20,
//         ),
//         onPressed: () {
//           if (Navigator.of(context).canPop()) {
//             Navigator.of(context).pop();
//           }
//         },
//       ),
//     );
//   }

//   void _handleBlocStateChanges(BuildContext context, MembershipState state) {
//     if (state is MembershipDownloadSuccess) {
//       _showSuccessSnackBar(state.message);
//     } else if (state is MembershipDownloadError) {
//       _showErrorSnackBar(state.message);
//     }
//   }

//   void _showSuccessSnackBar(String message) {
//     if (!mounted) return;
    
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             const Icon(Icons.check_circle, color: Colors.white, size: 20),
//             const SizedBox(width: 8),
//             Expanded(child: Text(message)),
//           ],
//         ),
//         backgroundColor: Colors.green.shade700,
//         behavior: SnackBarBehavior.floating,
//         duration: const Duration(seconds: 3),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(8),
//         ),
//       ),
//     );
//   }

//   void _showErrorSnackBar(String message) {
//     if (!mounted) return;
    
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             const Icon(Icons.error_outline, color: Colors.white, size: 20),
//             const SizedBox(width: 8),
//             Expanded(child: Text(message)),
//           ],
//         ),
//         backgroundColor: Colors.red.shade700,
//         behavior: SnackBarBehavior.floating,
//         duration: const Duration(seconds: 4),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(8),
//         ),
//         action: SnackBarAction(
//           label: 'Retry',
//           textColor: Colors.white,
//           onPressed: () {
//             if (mounted) {
//               context.read<MembershipBloc>().add(const DownloadMembershipCard());
//             }
//           },
//         ),
//       ),
//     );
//   }

//   Widget _buildBlocStateUI(BuildContext context, MembershipState state) {
//     switch (state.runtimeType) {
//       case MembershipLoading:
//         return _buildLoadingView();
//       case MembershipError:
//         return _buildErrorView((state as MembershipError).message);
//       case MembershipLoaded:
//         return _buildMainContent(state as MembershipLoaded);
//       case MembershipDownloading:
//         return _buildDownloadingView((state as MembershipDownloading).progress);
//       default:
//         return _buildLoadingView();
//     }
//   }

//   Widget _buildLoadingView() {
//     return const Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           CircularProgressIndicator(),
//           SizedBox(height: 16),
//           Text(
//             'Loading your membership card...',
//             style: TextStyle(
//               fontSize: 16,
//               color: Colors.grey,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDownloadingView(double progress) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           CircularProgressIndicator(value: progress),
//           const SizedBox(height: 16),
//           Text(
//             'Downloading membership card...',
//             style: GoogleFonts.poppins(
//               fontSize: 16,
//               color: Colors.grey,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             '${(progress * 100).toInt()}%',
//             style: GoogleFonts.poppins(
//               fontSize: 14,
//               color: Colors.grey,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildErrorView(String message) {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.error_outline_rounded,
//               color: Colors.red[700],
//               size: 60,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'Something went wrong',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.red[700],
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               message,
//               textAlign: TextAlign.center,
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.grey[800],
//               ),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: _onRefresh,
//               icon: const Icon(Icons.refresh_rounded),
//               label: const Text('Try Again'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.primaryBlue,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildMainContent(MembershipLoaded state) {
//     if (state.membership.hasActiveCard) {
//       return _buildApprovedMembershipCard(state);
//     } else {
//       return _buildPendingApplicationView(state);
//     }
//   }

//   Widget _buildApprovedMembershipCard(MembershipLoaded state) {
//     return RefreshIndicator(
//       key: _refreshIndicatorKey,
//       onRefresh: _onRefresh,
//       color: AppColors.primaryBlue,
//       backgroundColor: Colors.white,
//       strokeWidth: 2.5,
//       displacement: 40,
//       child: SingleChildScrollView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             MembershipCardWidget(
//               membership: state.membership,
//               membershipTypes: state.membershipTypes,
//               signatureUrl: state.signatureUrl,
//               onDownload: () {
//                 if (mounted) {
//                   context.read<MembershipBloc>().add(const DownloadMembershipCard());
//                 }
//               },
//             ),
//             const SizedBox(height: 80),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildPendingApplicationView(MembershipLoaded state) {
//     return RefreshIndicator(
//       onRefresh: _onRefresh,
//       color: AppColors.primaryBlue,
//       child: SingleChildScrollView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         child: Center(
//           child: Padding(
//             padding: const EdgeInsets.all(24.0),
//             child: PendingApplicationWidget(
//               membership: state.membership,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }















// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:ems/core/app_colors.dart';
// import 'package:ems/src/core/services/secure_storage_service.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:ems/src/features/extratech_oval/membership/presentation/widgets/general_membership_card_display.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class GeneralMembershipCardScreen extends ConsumerStatefulWidget {
//   final Map<String, dynamic>? initialData;
  
//   const GeneralMembershipCardScreen({
//     Key? key,
//     this.initialData,
//   }) : super(key: key);

//   @override
//   ConsumerState<GeneralMembershipCardScreen> createState() => _GeneralMembershipCardScreenState();
// }

// class _GeneralMembershipCardScreenState extends ConsumerState<GeneralMembershipCardScreen> {
//   bool _isLoading = true;
//   String? _errorMessage;
//   Map<String, dynamic>? _cardData;
//   List<Map<String, dynamic>>? _membershipTypes;

//   // Storage keys for cache
//   static const String _cachedMembershipDataKey = 'cached_membership_data';
//   static const String _cachedMembershipTypesKey = 'cached_membership_types';

//   // Refresh controller
//   final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

//   @override
//   void initState() {
//     super.initState();
//     _handleData();
//   }

//   void _handleData() async {
//     if (widget.initialData != null) {
//       _processInitialData();
//     } else {
//       await _loadFromCache();
//       _fetchMembershipData();
//     }
//   }
  
//   Future<void> _loadFromCache() async {
//     try {
//       final cachedDataString = await SecureStorageService.getValue(_cachedMembershipDataKey);
//       final cachedTypesString = await SecureStorageService.getValue(_cachedMembershipTypesKey);
      
//       if (cachedDataString != null) {
//         final cachedData = json.decode(cachedDataString);
//         _cardData = Map<String, dynamic>.from(cachedData);
        
//         if (cachedTypesString != null) {
//           final List<dynamic> typesData = json.decode(cachedTypesString);
//           _membershipTypes = typesData.map((item) => Map<String, dynamic>.from(item)).toList();
//         }
        
//         if (mounted) {
//           setState(() {
//             _isLoading = false;
//           });
//         }
//       }
//     } catch (e) {
//       // Silent error - will fallback to API fetch
//     }
//   }
  
//   Future<void> _cacheData() async {
//     try {
//       if (_cardData != null) {
//         await SecureStorageService.saveValue(
//           _cachedMembershipDataKey, 
//           json.encode(_cardData)
//         );
//       }
      
//       if (_membershipTypes != null) {
//         await SecureStorageService.saveValue(
//           _cachedMembershipTypesKey, 
//           json.encode(_membershipTypes)
//         );
//       }
//     } catch (e) {
//       // Silent error - caching is non-critical
//     }
//   }

//   void _processInitialData() async {
//     try {
//       setState(() {
//         _isLoading = true;
//         _errorMessage = null;
//       });
      
//       final data = widget.initialData;
      
//       if (data == null || data.isEmpty) {
//         throw Exception('No membership data available');
//       }
      
//       if (data.containsKey('membershipCard')) {
//         _cardData = Map<String, dynamic>.from(data['membershipCard']);
//         _cardData!['membershipCardStatus'] = data['membershipCardStatus'] ?? "NO";
        
//         if (data.containsKey('qr_code')) {
//           _cardData!['qr_code'] = data['qr_code'];
//         }
//       } else {
//         throw Exception('No membership card data found in the response');
//       }
      
//       if (data.containsKey('membershipTypes') && data['membershipTypes'] is List) {
//         _membershipTypes = List<Map<String, dynamic>>.from(
//           data['membershipTypes'].map((item) => Map<String, dynamic>.from(item))
//         );
//       }
      
//       await _cacheData();
      
//       setState(() {
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Error processing membership data: $e';
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _fetchMembershipData() async {
//     final bool showLoading = _cardData == null;
    
//     if (showLoading && mounted) {
//       setState(() {
//         _isLoading = true;
//         _errorMessage = null;
//       });
//     }

//     try {
//       final token = await SecureStorageService.getToken();
      
//       if (token == null) {
//         throw Exception('Authentication token not found');
//       }
      
//       // Make API request to get membership details - using the correct endpoint
//       final response = await http.get(
//         Uri.parse('https://extratech.extratechweb.com/api/student/membership-detail'),
//         headers: {
//           'Accept': 'application/json',
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//       );
      
//       if (response.statusCode >= 200 && response.statusCode < 300) {
//         final data = json.decode(response.body);
        
//         // Process API response data
//         if (data.containsKey('membershipCard')) {
//           _cardData = Map<String, dynamic>.from(data['membershipCard']);
          
//           // Important: Get the membershipCardStatus from top level
//           if (data.containsKey('membershipCardStatus')) {
//             _cardData!['membershipCardStatus'] = data['membershipCardStatus'];
//           } else {
//             // Fallback: Check status field
//             final bool isApproved = _cardData!['status'] == 1 || _cardData!['status'] == 4;
//             _cardData!['membershipCardStatus'] = isApproved ? "YES" : "NO";
//           }
          
//           // Add QR code to card data if available
//           if (data.containsKey('qr_code')) {
//             _cardData!['qr_code'] = data['qr_code'];
//           }
          
//           // Get membership types if available
//           if (data.containsKey('membershipTypes') && data['membershipTypes'] is List) {
//             _membershipTypes = List<Map<String, dynamic>>.from(
//               data['membershipTypes'].map((item) => Map<String, dynamic>.from(item))
//             );
//           }
          
//           // Cache the data
//           await _cacheData();
//         } else {
//           // If no membershipCard in response, create minimal card data
//           await _createFallbackCardData();
//         }
//       } else {
//         await _createFallbackCardData();
//       }
      
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       await _createFallbackCardData();
      
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   // Create fallback card data with user info from storage
//   Future<void> _createFallbackCardData() async {
//     // Don't create fallback if we already have card data
//     if (_cardData != null) {
//       return;
//     }
    
//     try {
//       // Get user info from storage
//       final email = await SecureStorageService.getUserEmail();
//       final firstName = await SecureStorageService.getUserFirstName() ?? '';
//       final lastName = await SecureStorageService.getUserLastName() ?? '';
//       final name = firstName.isNotEmpty || lastName.isNotEmpty ? 
//           '$firstName $lastName'.trim() : 'Member';
//       final profileImageUrl = await SecureStorageService.getProfileImageUrl();
      
//       // Create minimal card data with NO status by default
//       _cardData = {
//         'email': email,
//         'name': name,
//         'photo_url': profileImageUrl,
//         'status': 0,  // Default to not approved
//         'membershipCardStatus': "NO",  // Default to NO for fallback
//       };
      
//       // Cache this data
//       await _cacheData();
      
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       // If everything fails, create the most basic fallback
//       _cardData = {
//         'email': 'user@example.com',
//         'name': 'Member',
//         'membershipCardStatus': "NO",
//         'status': 0,
//       };
      
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   Future<void> _onRefresh() async {
//     if (widget.initialData != null) {
//       await Future.microtask(() => _processInitialData());
//     } else {
//       await _fetchMembershipData();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.of(context).pop();
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF5F5F7),
//         appBar: AppBar(
//           backgroundColor: const Color(0xFFF5F5F7),
//           elevation: 0,
//           automaticallyImplyLeading: false,
//           title: Text(
//             'Membership Card',
//             style: GoogleFonts.poppins(
//               color: AppColors.primaryBlue,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           centerTitle: true,
//           leading: IconButton(
//             icon: Icon(Icons.arrow_back_ios, color: AppColors.primaryBlue),
//             onPressed: () {
//               Navigator.of(context).pop();
//             },
//           ),
//         ),
//         body: SafeArea(
//           child: _isLoading
//               ? _buildLoadingView()
//               : _errorMessage != null
//                   ? _buildErrorView()
//                   : _buildMainContent(),
//         ),
//       ),
//     );
//   }

//   Widget _buildLoadingView() {
//     return const Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           CircularProgressIndicator(),
//           SizedBox(height: 16),
//           Text('Loading your membership card...')
//         ],
//       ),
//     );
//   }

//   Widget _buildErrorView() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.error_outline_rounded,
//               color: Colors.red[700],
//               size: 60,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'Something went wrong',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.red[700],
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               _errorMessage ?? 'Failed to load membership data',
//               textAlign: TextAlign.center,
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.grey[800],
//               ),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: _onRefresh,
//               icon: const Icon(Icons.refresh_rounded),
//               label: const Text('Try Again'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.primaryBlue,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildMainContent() {
//     // Check if cardData is available
//     if (_cardData == null) {
//       return _buildNoCardDataView();
//     }
    
//     // Check membershipCardStatus - show card only if "YES"
//     final String membershipStatus = _cardData!['membershipCardStatus']?.toString() ?? "NO";
    
//     if (membershipStatus.toUpperCase() == "YES") {
//       // User has approved membership card
//       return _buildApprovedMembershipCard();
//     } else {
//       // User's membership card is pending/not approved
//       return _buildPendingApplicationView();
//     }
//   }
  
//   // Widget for approved membership card
//   Widget _buildApprovedMembershipCard() {
//     return RefreshIndicator(
//       key: _refreshIndicatorKey,
//       onRefresh: _onRefresh,
//       color: AppColors.primaryBlue,
//       backgroundColor: Colors.white,
//       strokeWidth: 2.5,
//       displacement: 40,
//       child: SingleChildScrollView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Use the GeneralMembershipCardDisplay widget for approved cards
//             GeneralMembershipCardDisplay(
//               cardData: _cardData!,
//               membershipTypes: _membershipTypes,
//             ),
            
//             // Add some extra space at the bottom to ensure scrollable
//             const SizedBox(height: 80),
//           ],
//         ),
//       ),
//     );
//   }
  
//   // Widget for pending application view
//   Widget _buildPendingApplicationView() {
//     return RefreshIndicator(
//       onRefresh: _onRefresh,
//       child: SingleChildScrollView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         child: Center(
//           child: Padding(
//             padding: const EdgeInsets.all(24.0),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 const SizedBox(height: 40),
                
//                 // Status icon
//                 Container(
//                   width: 100,
//                   height: 100,
//                   decoration: BoxDecoration(
//                     color: Colors.orange[100],
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(
//                     Icons.hourglass_bottom_rounded,
//                     color: Colors.orange[700],
//                     size: 56,
//                   ),
//                 ),
                
//                 const SizedBox(height: 24),
                
//                 // Status title
//                 Text(
//                   'Application Pending',
//                   style: GoogleFonts.poppins(
//                     fontSize: 24,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.orange[700],
//                   ),
//                 ),
                
//                 const SizedBox(height: 16),
                
//                 // Status description
//                 Text(
//                   'Your membership card application is currently under review. ' +
//                   'You will be notified once it is approved.',
//                   textAlign: TextAlign.center,
//                   style: GoogleFonts.poppins(
//                     fontSize: 16,
//                     color: Colors.grey[800],
//                     height: 1.5,
//                   ),
//                 ),
                
//                 const SizedBox(height: 32),
                
//                 // Application details card
//                 Card(
//                   elevation: 4,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(16),
//                   ),
//                   child: Padding(
//                     padding: const EdgeInsets.all(16.0),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Application Details',
//                           style: GoogleFonts.poppins(
//                             fontSize: 18,
//                             fontWeight: FontWeight.w600,
//                             color: AppColors.primaryBlue,
//                           ),
//                         ),
                        
//                         const SizedBox(height: 16),
                        
//                         // Show application details - FIX: Convert all values to strings
//                         _buildDetailRow('Name', _cardData!['name']?.toString() ?? 'Not provided'),
//                         _buildDetailRow('Email', _cardData!['email']?.toString() ?? 'Not provided'),
//                         _buildDetailRow('Phone', _cardData!['phone']?.toString() ?? 'Not provided'),
//                         _buildDetailRow('Address', _cardData!['address']?.toString() ?? 'Not provided'),
                        
//                         if (_cardData!.containsKey('qr_code_no'))
//                           _buildDetailRow('Reference ID', _cardData!['qr_code_no']?.toString() ?? 'Not available'),
                        
//                         if (_cardData!.containsKey('created_at'))
//                           _buildDetailRow('Submitted on', _formatDate(_cardData!['created_at']?.toString())),
//                       ],
//                     ),
//                   ),
//                 ),
                
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
  
//   // Helper to build detail rows for pending view
//   Widget _buildDetailRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12.0),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(
//             width: 100,
//             child: Text(
//               label + ':',
//               style: GoogleFonts.poppins(
//                 fontWeight: FontWeight.w600,
//                 fontSize: 14,
//                 color: Colors.grey[700],
//               ),
//             ),
//           ),
//           Expanded(
//             child: Text(
//               value,
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.grey[900],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
  
//   // Helper to format dates
//   String _formatDate(String? dateString) {
//     if (dateString == null) return 'Not available';
    
//     try {
//       final date = DateTime.parse(dateString);
//       final day = date.day.toString().padLeft(2, '0');
//       final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
//       final month = months[date.month - 1];
//       final year = date.year.toString();
      
//       return '$day $month $year';
//     } catch (e) {
//       return dateString;
//     }
//   }
  
//   Widget _buildNoCardDataView() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.credit_card_off_rounded,
//               color: Colors.orange[700],
//               size: 60,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'No Membership Card Found',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.orange[700],
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'You currently do not have an active membership card. Please apply for a new card.',
//               textAlign: TextAlign.center,
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.grey[800],
//               ),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: () {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text('Apply for membership feature coming soon'))
//                 );
//               },
//               icon: const Icon(Icons.add_card_rounded),
//               label: const Text('Apply for Membership'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.primaryBlue,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }













// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:ems/core/app_colors.dart';
// // import 'package:ems/screens/extratech-oval/login/login_screen.dart';
// import 'package:ems/services/secure_storage_service.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:ems/widgets/Extratech_0val/Membership_card/general_membership_card_display.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class GeneralMembershipCardScreen extends ConsumerStatefulWidget {
//   // Parameter to directly pass data from login response
//   final Map<String, dynamic>? initialData;
  
//   const GeneralMembershipCardScreen({
//     Key? key,
//     this.initialData,
//   }) : super(key: key);

//   @override
//   ConsumerState<GeneralMembershipCardScreen> createState() => _GeneralMembershipCardScreenState();
// }

// class _GeneralMembershipCardScreenState extends ConsumerState<GeneralMembershipCardScreen> {
//   // State variables
//   bool _isLoading = true;
//   String? _errorMessage;
//   Map<String, dynamic>? _cardData;
//   List<Map<String, dynamic>>? _membershipTypes;

//   // Storage keys for cache
//   static const String _cachedMembershipDataKey = 'cached_membership_data';
//   static const String _cachedMembershipTypesKey = 'cached_membership_types';

//   // Refresh controller
//   final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

//   @override
//   void initState() {
//     super.initState();
    
//     // Process the data or fetch it if not available
//     _handleData();
//   }

//   // Handle data availability
//   void _handleData() async {
//     // If data is directly provided (from fresh login), use it and cache it
//     if (widget.initialData != null) {
//       _processInitialData();
//     } else {
//       // First try to load from cache for immediate display
//       await _loadFromCache();
      
//       // Then fetch from API (for updated data)
//       _fetchMembershipData();
//     }
//   }
  
//   // Load data from cache to provide immediate response
//   Future<void> _loadFromCache() async {
//     try {
//       // Try to get cached membership data
//       final cachedDataString = await SecureStorageService.getValue(_cachedMembershipDataKey);
//       final cachedTypesString = await SecureStorageService.getValue(_cachedMembershipTypesKey);
      
//       if (cachedDataString != null) {
//         final cachedData = json.decode(cachedDataString);
//         _cardData = Map<String, dynamic>.from(cachedData);
        
//         if (cachedTypesString != null) {
//           final List<dynamic> typesData = json.decode(cachedTypesString);
//           _membershipTypes = typesData.map((item) => Map<String, dynamic>.from(item)).toList();
//         }
        
//         // Update UI with cached data immediately
//         if (mounted) {
//           setState(() {
//             _isLoading = false;
//           });
//         }
        
//         debugPrint('Loaded membership data from cache');
//       }
//     } catch (e) {
//       debugPrint('Error loading from cache: $e');
//       // Don't set error state here - we'll try the API next
//     }
//   }
  
//   // Cache the membership data for future use
//   Future<void> _cacheData() async {
//     try {
//       if (_cardData != null) {
//         await SecureStorageService.saveValue(
//           _cachedMembershipDataKey, 
//           json.encode(_cardData)
//         );
//         debugPrint('Cached membership data successfully');
//       }
      
//       if (_membershipTypes != null) {
//         await SecureStorageService.saveValue(
//           _cachedMembershipTypesKey, 
//           json.encode(_membershipTypes)
//         );
//         debugPrint('Cached membership types successfully');
//       }
//     } catch (e) {
//       debugPrint('Error caching data: $e');
//     }
//   }

//   // Process data from login response
//   void _processInitialData() async {
//     try {
//       setState(() {
//         _isLoading = true;
//         _errorMessage = null;
//       });
      
//       final data = widget.initialData;
      
//       if (data == null || data.isEmpty) {
//         throw Exception('No membership data available');
//       }
      
//       // Get the membership card data from login response
//       if (data.containsKey('membershipCard')) {
//         _cardData = Map<String, dynamic>.from(data['membershipCard']);
        
//         // Also store the membershipCardStatus in the card data for easy access
//         _cardData!['membershipCardStatus'] = data['membershipCardStatus'] ?? "NO";
        
//         // Add the QR code to the card data if available at top level
//         if (data.containsKey('qr_code')) {
//           _cardData!['qr_code'] = data['qr_code'];
//           debugPrint('QR code added to card data from initial data');
//         } else {
//           debugPrint('No QR code found in initial data');
//         }
//       } else {
//         throw Exception('No membership card data found in the response');
//       }
      
//       // Get membership types from response
//       if (data.containsKey('membershipTypes') && data['membershipTypes'] is List) {
//         _membershipTypes = List<Map<String, dynamic>>.from(
//           data['membershipTypes'].map((item) => Map<String, dynamic>.from(item))
//         );
//       }
      
//       // Cache the data for future use
//       await _cacheData();
      
//       setState(() {
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Error processing membership data: $e';
//         _isLoading = false;
//       });
//       debugPrint('Error processing membership data: $e');
//     }
//   }

//   // Fetch membership data from API (for auto-login cases)
//   Future<void> _fetchMembershipData() async {
//     // Don't show loading if we already have cached data displayed
//     final bool showLoading = _cardData == null;
    
//     if (showLoading && mounted) {
//       setState(() {
//         _isLoading = true;
//         _errorMessage = null;
//       });
//     }

//     try {
//       // Get the auth token
//       final token = await SecureStorageService.getToken();
      
//       if (token == null) {
//         throw Exception('Authentication token not found');
//       }
      
//       debugPrint('Auth token retrieved: ${token.isNotEmpty ? "exists" : "empty"}');
      
//       // Make API request to get membership details
//       final response = await http.get(
//         Uri.parse('https://extratech.extratechweb.com/api/student-membership'),
//         headers: {
//           'Accept': 'application/json',
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//       );
      
//       debugPrint('Membership API Response Status: ${response.statusCode}');
      
//       if (response.statusCode >= 200 && response.statusCode < 300) {
//         final data = json.decode(response.body);
        
//         // Debug response structure
//         debugPrint('API response keys: ${data.keys.join(", ")}');
        
//         // Process the response data
//         if (data.containsKey('membershipCard')) {
//           _cardData = Map<String, dynamic>.from(data['membershipCard']);
          
//           // FIX: Check the card's status to determine membership status
//           final bool isApproved = _cardData!['status'] == 1 || _cardData!['status'] == 4;
//           _cardData!['membershipCardStatus'] = isApproved ? "YES" : "NO";
          
//           debugPrint('Membership status set to: ${_cardData!['membershipCardStatus']} based on status: ${_cardData!['status']}');
          
//           // Add the QR code to the card data if available at top level
//           if (data.containsKey('qr_code')) {
//             _cardData!['qr_code'] = data['qr_code'];
//             debugPrint('QR code added to card data from API response');
//           } else {
//             debugPrint('No QR code found in API response');
//           }
          
//           if (data.containsKey('membershipTypes') && data['membershipTypes'] is List) {
//             _membershipTypes = List<Map<String, dynamic>>.from(
//               data['membershipTypes'].map((item) => Map<String, dynamic>.from(item))
//             );
//           }
          
//           // Cache the updated data
//           await _cacheData();
          
//           if (mounted) {
//             setState(() {
//               _isLoading = false;
//             });
//           }
//         } else {
//           throw Exception('Invalid data format received from API');
//         }
//       } else {
//         // Handle API error but don't throw if we have cached data
//         debugPrint('API Error: ${response.body}');
        
//         if (_cardData == null) {
//           // If no cached data exists, create minimal card with email
//           final email = await SecureStorageService.getUserEmail();
//           _cardData = {
//             'email': email,
//             'membershipCardStatus': 'NO',
//             'name': 'Member',
//             'status': 0,
//           };
          
//           if (mounted) {
//             setState(() {
//               _isLoading = false;
//             });
//           }
//         } else if (showLoading && mounted) {
//           // Otherwise just finish loading if we were showing the loader
//           setState(() {
//             _isLoading = false;
//           });
//         }
//       }
//     } catch (e) {
//       debugPrint('API Request Error: $e');
      
//       // Only show error if we have no cached data
//       if (_cardData == null) {
//         try {
//           // Create basic profile if API failed and no cache exists
//           final email = await SecureStorageService.getUserEmail();
//           _cardData = {
//             'email': email,
//             'membershipCardStatus': 'NO',
//             'name': 'Member',
//             'status': 0,
//           };
//         } catch (e) {
//           // Only show error if we couldn't even create basic data
//           if (mounted) {
//             setState(() {
//               _errorMessage = 'Error fetching membership data: $e';
//             });
//           }
//         }
//       }
      
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   // Pull to refresh functionality
//   Future<void> _onRefresh() async {
//     if (widget.initialData != null) {
//       await Future.microtask(() => _processInitialData());
//     } else {
//       await _fetchMembershipData();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       // Prevent accidental backs that could break navigation flow
//       onWillPop: () async {
//         Navigator.of(context).pop();
//         return false; // Prevent default back behavior
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF5F5F7),
//         // App bar with updated design - removed logo and right icon, added back button
//         appBar: AppBar(
//           backgroundColor: const Color(0xFFF5F5F7),
//           elevation: 0,
//           automaticallyImplyLeading: false,
//           title: Text(
//             'Membership Card',
//             style: GoogleFonts.poppins(
//               color: AppColors.primaryBlue,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           centerTitle: true, // Center the title text
//           leading: IconButton(
//             icon: Icon(Icons.arrow_back_ios, color: AppColors.primaryBlue),
//             onPressed: () {
//               Navigator.of(context).pop(); // Navigate back to the home screen
//             },
//           ),
//         ),
//         body: SafeArea(
//           child: _isLoading
//               ? _buildLoadingView()
//               : _errorMessage != null
//                   ? _buildErrorView()
//                   : _buildMainContent(),
//         ),
//       ),
//     );
//   }

//   // Loading view
//   Widget _buildLoadingView() {
//     return const Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           CircularProgressIndicator(),
//           SizedBox(height: 16),
//           Text('Loading your membership card...')
//         ],
//       ),
//     );
//   }

//   // Error view
//   Widget _buildErrorView() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.error_outline_rounded,
//               color: Colors.red[700],
//               size: 60,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'Something went wrong',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.red[700],
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               _errorMessage ?? 'Failed to load membership data',
//               textAlign: TextAlign.center,
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.grey[800],
//               ),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: _onRefresh,
//               icon: const Icon(Icons.refresh_rounded),
//               label: const Text('Try Again'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.primaryBlue,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Main content - show the membership card
//   Widget _buildMainContent() {
//     if (_cardData == null) {
//       return _buildNoCardDataView();
//     }
    
//     // Added RefreshIndicator to enable pull-to-refresh functionality
//     return RefreshIndicator(
//       key: _refreshIndicatorKey,
//       onRefresh: _onRefresh,
//       color: AppColors.primaryBlue,
//       backgroundColor: Colors.white,
//       strokeWidth: 2.5,
//       displacement: 40,
//       child: SingleChildScrollView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Use the GeneralMembershipCardDisplay widget
//             GeneralMembershipCardDisplay(
//               cardData: _cardData!,
//               membershipTypes: _membershipTypes,
//             ),
            
//             // Add some extra space at the bottom to ensure scrollable
//             const SizedBox(height: 80),
//           ],
//         ),
//       ),
//     );
//   }
  
//   // No card data view
//   Widget _buildNoCardDataView() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.credit_card_off_rounded,
//               color: Colors.orange[700],
//               size: 60,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'No Membership Card Found',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.orange[700],
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'You currently do not have an active membership card. Please apply for a new card.',
//               textAlign: TextAlign.center,
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.grey[800],
//               ),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: () {
//                 // Navigate to membership application screen
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text('Apply for membership feature coming soon'))
//                 );
//               },
//               icon: const Icon(Icons.add_card_rounded),
//               label: const Text('Apply for Membership'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.primaryBlue,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }













// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:ems/core/app_colors.dart';
// // import 'package:ems/screens/extratech-oval/login/login_screen.dart';
// import 'package:ems/services/secure_storage_service.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:ems/widgets/Extratech_0val/Membership_card/general_membership_card_display.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class GeneralMembershipCardScreen extends ConsumerStatefulWidget {
//   // Parameter to directly pass data from login response
//   final Map<String, dynamic>? initialData;
  
//   const GeneralMembershipCardScreen({
//     Key? key,
//     this.initialData,
//   }) : super(key: key);

//   @override
//   ConsumerState<GeneralMembershipCardScreen> createState() => _GeneralMembershipCardScreenState();
// }

// class _GeneralMembershipCardScreenState extends ConsumerState<GeneralMembershipCardScreen> {
//   // State variables
//   bool _isLoading = true;
//   String? _errorMessage;
//   Map<String, dynamic>? _cardData;
//   List<Map<String, dynamic>>? _membershipTypes;

//   // Storage keys for cache
//   static const String _cachedMembershipDataKey = 'cached_membership_data';
//   static const String _cachedMembershipTypesKey = 'cached_membership_types';

//   // Refresh controller
//   final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

//   @override
//   void initState() {
//     super.initState();
    
//     // Process the data or fetch it if not available
//     _handleData();
//   }

//   // Handle data availability
//   void _handleData() async {
//     // If data is directly provided (from fresh login), use it and cache it
//     if (widget.initialData != null) {
//       _processInitialData();
//     } else {
//       // First try to load from cache for immediate display
//       await _loadFromCache();
      
//       // Then fetch from API (for updated data)
//       _fetchMembershipData();
//     }
//   }
  
//   // Load data from cache to provide immediate response
//   Future<void> _loadFromCache() async {
//     try {
//       // Try to get cached membership data
//       final cachedDataString = await SecureStorageService.getValue(_cachedMembershipDataKey);
//       final cachedTypesString = await SecureStorageService.getValue(_cachedMembershipTypesKey);
      
//       if (cachedDataString != null) {
//         final cachedData = json.decode(cachedDataString);
//         _cardData = Map<String, dynamic>.from(cachedData);
        
//         if (cachedTypesString != null) {
//           final List<dynamic> typesData = json.decode(cachedTypesString);
//           _membershipTypes = typesData.map((item) => Map<String, dynamic>.from(item)).toList();
//         }
        
//         // Update UI with cached data immediately
//         if (mounted) {
//           setState(() {
//             _isLoading = false;
//           });
//         }
        
//         debugPrint('Loaded membership data from cache');
//       }
//     } catch (e) {
//       debugPrint('Error loading from cache: $e');
//       // Don't set error state here - we'll try the API next
//     }
//   }
  
//   // Cache the membership data for future use
//   Future<void> _cacheData() async {
//     try {
//       if (_cardData != null) {
//         await SecureStorageService.saveValue(
//           _cachedMembershipDataKey, 
//           json.encode(_cardData)
//         );
//         debugPrint('Cached membership data successfully');
//       }
      
//       if (_membershipTypes != null) {
//         await SecureStorageService.saveValue(
//           _cachedMembershipTypesKey, 
//           json.encode(_membershipTypes)
//         );
//         debugPrint('Cached membership types successfully');
//       }
//     } catch (e) {
//       debugPrint('Error caching data: $e');
//     }
//   }

//   // Process data from login response
//   void _processInitialData() async {
//     try {
//       setState(() {
//         _isLoading = true;
//         _errorMessage = null;
//       });
      
//       final data = widget.initialData;
      
//       if (data == null || data.isEmpty) {
//         throw Exception('No membership data available');
//       }
      
//       // Get the membership card data from login response
//       if (data.containsKey('membershipCard')) {
//         _cardData = Map<String, dynamic>.from(data['membershipCard']);
        
//         // Also store the membershipCardStatus in the card data for easy access
//         _cardData!['membershipCardStatus'] = data['membershipCardStatus'] ?? "NO";
        
//         // Add the QR code to the card data if available at top level
//         if (data.containsKey('qr_code')) {
//           _cardData!['qr_code'] = data['qr_code'];
//           debugPrint('QR code added to card data from initial data');
//         } else {
//           debugPrint('No QR code found in initial data');
//         }
//       } else {
//         throw Exception('No membership card data found in the response');
//       }
      
//       // Get membership types from response
//       if (data.containsKey('membershipTypes') && data['membershipTypes'] is List) {
//         _membershipTypes = List<Map<String, dynamic>>.from(
//           data['membershipTypes'].map((item) => Map<String, dynamic>.from(item))
//         );
//       }
      
//       // Cache the data for future use
//       await _cacheData();
      
//       setState(() {
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Error processing membership data: $e';
//         _isLoading = false;
//       });
//       debugPrint('Error processing membership data: $e');
//     }
//   }

//   // Fetch membership data from API (for auto-login cases)
//   Future<void> _fetchMembershipData() async {
//     // Don't show loading if we already have cached data displayed
//     final bool showLoading = _cardData == null;
    
//     if (showLoading && mounted) {
//       setState(() {
//         _isLoading = true;
//         _errorMessage = null;
//       });
//     }

//     try {
//       // Get the auth token
//       final token = await SecureStorageService.getToken();
      
//       if (token == null) {
//         throw Exception('Authentication token not found');
//       }
      
//       debugPrint('Auth token retrieved: ${token.isNotEmpty ? "exists" : "empty"}');
      
//       // Make API request to get membership details
//       final response = await http.get(
//         Uri.parse('https://extratech.extratechweb.com/api/auth/general/me'),
//         headers: {
//           'Accept': 'application/json',
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//       );
      
//       debugPrint('Membership API Response Status: ${response.statusCode}');
      
//       if (response.statusCode >= 200 && response.statusCode < 300) {
//         final data = json.decode(response.body);
        
//         // Debug response structure
//         debugPrint('API response keys: ${data.keys.join(", ")}');
        
//         // Process the response data
//         if (data.containsKey('membershipCard')) {
//           _cardData = Map<String, dynamic>.from(data['membershipCard']);
//           _cardData!['membershipCardStatus'] = data['membershipCardStatus'] ?? "NO";
          
//           // FIX: Add the QR code to the card data if available at top level
//           if (data.containsKey('qr_code')) {
//             _cardData!['qr_code'] = data['qr_code'];
//             debugPrint('QR code added to card data from API response');
//           } else {
//             debugPrint('No QR code found in API response');
//           }
          
//           if (data.containsKey('membershipTypes') && data['membershipTypes'] is List) {
//             _membershipTypes = List<Map<String, dynamic>>.from(
//               data['membershipTypes'].map((item) => Map<String, dynamic>.from(item))
//             );
//           }
          
//           // Cache the updated data
//           await _cacheData();
          
//           if (mounted) {
//             setState(() {
//               _isLoading = false;
//             });
//           }
//         } else {
//           throw Exception('Invalid data format received from API');
//         }
//       } else {
//         // Handle API error but don't throw if we have cached data
//         debugPrint('API Error: ${response.body}');
        
//         if (_cardData == null) {
//           // If no cached data exists, create minimal card with email
//           final email = await SecureStorageService.getUserEmail();
//           _cardData = {
//             'email': email,
//             'membershipCardStatus': 'NO',
//             'name': 'Member',
//             'status': 0,
//           };
          
//           if (mounted) {
//             setState(() {
//               _isLoading = false;
//             });
//           }
//         } else if (showLoading && mounted) {
//           // Otherwise just finish loading if we were showing the loader
//           setState(() {
//             _isLoading = false;
//           });
//         }
//       }
//     } catch (e) {
//       debugPrint('API Request Error: $e');
      
//       // Only show error if we have no cached data
//       if (_cardData == null) {
//         try {
//           // Create basic profile if API failed and no cache exists
//           final email = await SecureStorageService.getUserEmail();
//           _cardData = {
//             'email': email,
//             'membershipCardStatus': 'NO',
//             'name': 'Member',
//             'status': 0,
//           };
//         } catch (e) {
//           // Only show error if we couldn't even create basic data
//           if (mounted) {
//             setState(() {
//               _errorMessage = 'Error fetching membership data: $e';
//             });
//           }
//         }
//       }
      
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   // Pull to refresh functionality
//   Future<void> _onRefresh() async {
//     if (widget.initialData != null) {
//       await Future.microtask(() => _processInitialData());
//     } else {
//       await _fetchMembershipData();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       // Prevent accidental backs that could break navigation flow
//       onWillPop: () async {
//         Navigator.of(context).pop();
//         return false; // Prevent default back behavior
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF5F5F7),
//         // App bar with updated design - removed logo and right icon, added back button
//         appBar: AppBar(
//           backgroundColor: const Color(0xFFF5F5F7),
//           elevation: 0,
//           automaticallyImplyLeading: false,
//           title: Text(
//             'Membership Card',
//             style: GoogleFonts.poppins(
//               color: AppColors.primaryBlue,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           centerTitle: true, // Center the title text
//           leading: IconButton(
//             icon: Icon(Icons.arrow_back_ios, color: AppColors.primaryBlue),
//             onPressed: () {
//               Navigator.of(context).pop(); // Navigate back to the home screen
//             },
//           ),
//         ),
//         body: SafeArea(
//           child: _isLoading
//               ? _buildLoadingView()
//               : _errorMessage != null
//                   ? _buildErrorView()
//                   : _buildMainContent(),
//         ),
//       ),
//     );
//   }

//   // Loading view
//   Widget _buildLoadingView() {
//     return const Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           CircularProgressIndicator(),
//           SizedBox(height: 16),
//           Text('Loading your membership card...')
//         ],
//       ),
//     );
//   }

//   // Error view
//   Widget _buildErrorView() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.error_outline_rounded,
//               color: Colors.red[700],
//               size: 60,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'Something went wrong',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.red[700],
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               _errorMessage ?? 'Failed to load membership data',
//               textAlign: TextAlign.center,
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.grey[800],
//               ),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: _onRefresh,
//               icon: const Icon(Icons.refresh_rounded),
//               label: const Text('Try Again'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.primaryBlue,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Main content - show the membership card
//   Widget _buildMainContent() {
//     if (_cardData == null) {
//       return _buildNoCardDataView();
//     }
    
//     // Added RefreshIndicator to enable pull-to-refresh functionality
//     return RefreshIndicator(
//       key: _refreshIndicatorKey,
//       onRefresh: _onRefresh,
//       color: AppColors.primaryBlue,
//       backgroundColor: Colors.white,
//       strokeWidth: 2.5,
//       displacement: 40,
//       child: SingleChildScrollView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Use the GeneralMembershipCardDisplay widget
//             GeneralMembershipCardDisplay(
//               cardData: _cardData!,
//               membershipTypes: _membershipTypes,
//             ),
            
//             // Add some extra space at the bottom to ensure scrollable
//             const SizedBox(height: 80),
//           ],
//         ),
//       ),
//     );
//   }
  
//   // No card data view
//   Widget _buildNoCardDataView() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.credit_card_off_rounded,
//               color: Colors.orange[700],
//               size: 60,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'No Membership Card Found',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.orange[700],
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'You currently do not have an active membership card. Please apply for a new card.',
//               textAlign: TextAlign.center,
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.grey[800],
//               ),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: () {
//                 // Navigate to membership application screen
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text('Apply for membership feature coming soon'))
//                 );
//               },
//               icon: const Icon(Icons.add_card_rounded),
//               label: const Text('Apply for Membership'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.primaryBlue,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }













// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:ems/core/app_colors.dart';
// import 'package:ems/screens/extratech-oval/login/login_screen.dart';
// import 'package:ems/services/secure_storage_service.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:ems/widgets/Extratech_0val/Membership_card/general_membership_card_display.dart';
// // import 'package:ems/screens/extratech-oval/login/change_password_screen.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class GeneralMembershipCardScreen extends ConsumerStatefulWidget {
//   // Parameter to directly pass data from login response
//   final Map<String, dynamic>? initialData;
  
//   const GeneralMembershipCardScreen({
//     Key? key,
//     this.initialData,
//   }) : super(key: key);

//   @override
//   ConsumerState<GeneralMembershipCardScreen> createState() => _GeneralMembershipCardScreenState();
// }

// class _GeneralMembershipCardScreenState extends ConsumerState<GeneralMembershipCardScreen> {
//   // State variables
//   bool _isLoading = true;
//   String? _errorMessage;
//   Map<String, dynamic>? _cardData;
//   List<Map<String, dynamic>>? _membershipTypes;

//   // Storage keys for cache
//   static const String _cachedMembershipDataKey = 'cached_membership_data';
//   static const String _cachedMembershipTypesKey = 'cached_membership_types';

//   // Refresh controller
//   final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

//   @override
//   void initState() {
//     super.initState();
    
//     // Process the data or fetch it if not available
//     _handleData();
//   }

//   // Handle data availability
//   void _handleData() async {
//     // If data is directly provided (from fresh login), use it and cache it
//     if (widget.initialData != null) {
//       _processInitialData();
//     } else {
//       // First try to load from cache for immediate display
//       await _loadFromCache();
      
//       // Then fetch from API (for updated data)
//       _fetchMembershipData();
//     }
//   }
  
//   // Load data from cache to provide immediate response
//   Future<void> _loadFromCache() async {
//     try {
//       // Try to get cached membership data
//       final cachedDataString = await SecureStorageService.getValue(_cachedMembershipDataKey);
//       final cachedTypesString = await SecureStorageService.getValue(_cachedMembershipTypesKey);
      
//       if (cachedDataString != null) {
//         final cachedData = json.decode(cachedDataString);
//         _cardData = Map<String, dynamic>.from(cachedData);
        
//         if (cachedTypesString != null) {
//           final List<dynamic> typesData = json.decode(cachedTypesString);
//           _membershipTypes = typesData.map((item) => Map<String, dynamic>.from(item)).toList();
//         }
        
//         // Update UI with cached data immediately
//         if (mounted) {
//           setState(() {
//             _isLoading = false;
//           });
//         }
        
//         debugPrint('Loaded membership data from cache');
//       }
//     } catch (e) {
//       debugPrint('Error loading from cache: $e');
//       // Don't set error state here - we'll try the API next
//     }
//   }
  
//   // Cache the membership data for future use
//   Future<void> _cacheData() async {
//     try {
//       if (_cardData != null) {
//         await SecureStorageService.saveValue(
//           _cachedMembershipDataKey, 
//           json.encode(_cardData)
//         );
//         debugPrint('Cached membership data successfully');
//       }
      
//       if (_membershipTypes != null) {
//         await SecureStorageService.saveValue(
//           _cachedMembershipTypesKey, 
//           json.encode(_membershipTypes)
//         );
//         debugPrint('Cached membership types successfully');
//       }
//     } catch (e) {
//       debugPrint('Error caching data: $e');
//     }
//   }

//   // Process data from login response
//   void _processInitialData() async {
//     try {
//       setState(() {
//         _isLoading = true;
//         _errorMessage = null;
//       });
      
//       final data = widget.initialData;
      
//       if (data == null || data.isEmpty) {
//         throw Exception('No membership data available');
//       }
      
//       // Get the membership card data from login response
//       if (data.containsKey('membershipCard')) {
//         _cardData = Map<String, dynamic>.from(data['membershipCard']);
        
//         // Also store the membershipCardStatus in the card data for easy access
//         _cardData!['membershipCardStatus'] = data['membershipCardStatus'] ?? "NO";
        
//         // Add the QR code to the card data if available at top level
//         if (data.containsKey('qr_code')) {
//           _cardData!['qr_code'] = data['qr_code'];
//           debugPrint('QR code added to card data from initial data');
//         } else {
//           debugPrint('No QR code found in initial data');
//         }
//       } else {
//         throw Exception('No membership card data found in the response');
//       }
      
//       // Get membership types from response
//       if (data.containsKey('membershipTypes') && data['membershipTypes'] is List) {
//         _membershipTypes = List<Map<String, dynamic>>.from(
//           data['membershipTypes'].map((item) => Map<String, dynamic>.from(item))
//         );
//       }
      
//       // Cache the data for future use
//       await _cacheData();
      
//       setState(() {
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Error processing membership data: $e';
//         _isLoading = false;
//       });
//       debugPrint('Error processing membership data: $e');
//     }
//   }

//   // Fetch membership data from API (for auto-login cases)
//   Future<void> _fetchMembershipData() async {
//     // Don't show loading if we already have cached data displayed
//     final bool showLoading = _cardData == null;
    
//     if (showLoading && mounted) {
//       setState(() {
//         _isLoading = true;
//         _errorMessage = null;
//       });
//     }

//     try {
//       // Get the auth token
//       final token = await SecureStorageService.getToken();
      
//       if (token == null) {
//         throw Exception('Authentication token not found');
//       }
      
//       debugPrint('Auth token retrieved: ${token.isNotEmpty ? "exists" : "empty"}');
      
//       // Make API request to get membership details
//       final response = await http.get(
//         Uri.parse('https://extratech.extratechweb.com/api/auth/general/me'),
//         headers: {
//           'Accept': 'application/json',
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//       );
      
//       debugPrint('Membership API Response Status: ${response.statusCode}');
      
//       if (response.statusCode >= 200 && response.statusCode < 300) {
//         final data = json.decode(response.body);
        
//         // Debug response structure
//         debugPrint('API response keys: ${data.keys.join(", ")}');
        
//         // Process the response data
//         if (data.containsKey('membershipCard')) {
//           _cardData = Map<String, dynamic>.from(data['membershipCard']);
//           _cardData!['membershipCardStatus'] = data['membershipCardStatus'] ?? "NO";
          
//           // FIX: Add the QR code to the card data if available at top level
//           if (data.containsKey('qr_code')) {
//             _cardData!['qr_code'] = data['qr_code'];
//             debugPrint('QR code added to card data from API response');
//           } else {
//             debugPrint('No QR code found in API response');
//           }
          
//           if (data.containsKey('membershipTypes') && data['membershipTypes'] is List) {
//             _membershipTypes = List<Map<String, dynamic>>.from(
//               data['membershipTypes'].map((item) => Map<String, dynamic>.from(item))
//             );
//           }
          
//           // Cache the updated data
//           await _cacheData();
          
//           if (mounted) {
//             setState(() {
//               _isLoading = false;
//             });
//           }
//         } else {
//           throw Exception('Invalid data format received from API');
//         }
//       } else {
//         // Handle API error but don't throw if we have cached data
//         debugPrint('API Error: ${response.body}');
        
//         if (_cardData == null) {
//           // If no cached data exists, create minimal card with email
//           final email = await SecureStorageService.getUserEmail();
//           _cardData = {
//             'email': email,
//             'membershipCardStatus': 'NO',
//             'name': 'Member',
//             'status': 0,
//           };
          
//           if (mounted) {
//             setState(() {
//               _isLoading = false;
//             });
//           }
//         } else if (showLoading && mounted) {
//           // Otherwise just finish loading if we were showing the loader
//           setState(() {
//             _isLoading = false;
//           });
//         }
//       }
//     } catch (e) {
//       debugPrint('API Request Error: $e');
      
//       // Only show error if we have no cached data
//       if (_cardData == null) {
//         try {
//           // Create basic profile if API failed and no cache exists
//           final email = await SecureStorageService.getUserEmail();
//           _cardData = {
//             'email': email,
//             'membershipCardStatus': 'NO',
//             'name': 'Member',
//             'status': 0,
//           };
//         } catch (e) {
//           // Only show error if we couldn't even create basic data
//           if (mounted) {
//             setState(() {
//               _errorMessage = 'Error fetching membership data: $e';
//             });
//           }
//         }
//       }
      
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }


//   // Pull to refresh functionality
//   Future<void> _onRefresh() async {
//     if (widget.initialData != null) {
//       await Future.microtask(() => _processInitialData());
//     } else {
//       await _fetchMembershipData();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       // Prevent accidental backs that could break navigation flow
//       onWillPop: () async {
//         // Navigate to login screen with replacement to handle back navigation properly
//         Navigator.of(context).pushReplacement(
//           MaterialPageRoute(builder: (context) => const ExtratechOvalScreen())
//         );
//         return false; // Prevent default back behavior
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF5F5F7),
//         // App bar with updated design - removed logo and right icon, added back button
//         appBar: AppBar(
//           backgroundColor: const Color(0xFFF5F5F7),
//           elevation: 0,
//           automaticallyImplyLeading: false,
//           title: Text(
//             'Membership Card',
//             style: GoogleFonts.poppins(
//               color: AppColors.primaryBlue,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           centerTitle: true, // Center the title text
//           leading: IconButton(
//             icon: Icon(Icons.arrow_back_ios, color: AppColors.primaryBlue),
//             onPressed: () {
//               Navigator.of(context).pop(); // Navigate back to the home screen
//             },
//           ),
//         ),
//         body: SafeArea(
//           child: _isLoading
//               ? _buildLoadingView()
//               : _errorMessage != null
//                   ? _buildErrorView()
//                   : _buildMainContent(),
//         ),
//       ),
//     );
//   }

//   // Loading view
//   Widget _buildLoadingView() {
//     return const Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           CircularProgressIndicator(),
//           SizedBox(height: 16),
//           Text('Loading your membership card...')
//         ],
//       ),
//     );
//   }

//   // Error view
//   Widget _buildErrorView() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.error_outline_rounded,
//               color: Colors.red[700],
//               size: 60,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'Something went wrong',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.red[700],
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               _errorMessage ?? 'Failed to load membership data',
//               textAlign: TextAlign.center,
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.grey[800],
//               ),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: _onRefresh,
//               icon: const Icon(Icons.refresh_rounded),
//               label: const Text('Try Again'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.primaryBlue,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Main content - show the membership card
//   Widget _buildMainContent() {
//     if (_cardData == null) {
//       return _buildNoCardDataView();
//     }
    
//     // Added RefreshIndicator to enable pull-to-refresh functionality
//     return RefreshIndicator(
//       key: _refreshIndicatorKey,
//       onRefresh: _onRefresh,
//       color: AppColors.primaryBlue,
//       backgroundColor: Colors.white,
//       strokeWidth: 2.5,
//       displacement: 40,
//       child: SingleChildScrollView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Use the GeneralMembershipCardDisplay widget
//             GeneralMembershipCardDisplay(
//               cardData: _cardData!,
//               membershipTypes: _membershipTypes,
//             ),
            
//             // Add some extra space at the bottom to ensure scrollable
//             const SizedBox(height: 80),
//           ],
//         ),
//       ),
//     );
//   }
  
//   // No card data view
//   Widget _buildNoCardDataView() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.credit_card_off_rounded,
//               color: Colors.orange[700],
//               size: 60,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'No Membership Card Found',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.orange[700],
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'You currently do not have an active membership card. Please apply for a new card.',
//               textAlign: TextAlign.center,
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.grey[800],
//               ),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: () {
//                 // Navigate to membership application screen
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text('Apply for membership feature coming soon'))
//                 );
//               },
//               icon: const Icon(Icons.add_card_rounded),
//               label: const Text('Apply for Membership'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.primaryBlue,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


















// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:ems/core/app_colors.dart';
// import 'package:ems/screens/extratech-oval/login/login_screen.dart';
// import 'package:ems/services/secure_storage_service.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:ems/widgets/Extratech_0val/Membership_card/general_membership_card_display.dart';
// import 'package:ems/screens/extratech-oval/login/change_password_screen.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';

// class GeneralMembershipCardScreen extends ConsumerStatefulWidget {
//   // Parameter to directly pass data from login response
//   final Map<String, dynamic>? initialData;
  
//   const GeneralMembershipCardScreen({
//     Key? key,
//     this.initialData,
//   }) : super(key: key);

//   @override
//   ConsumerState<GeneralMembershipCardScreen> createState() => _GeneralMembershipCardScreenState();
// }

// class _GeneralMembershipCardScreenState extends ConsumerState<GeneralMembershipCardScreen> {
//   // State variables
//   bool _isLoading = true;
//   String? _errorMessage;
//   Map<String, dynamic>? _cardData;
//   List<Map<String, dynamic>>? _membershipTypes;

//   // Storage keys for cache
//   static const String _cachedMembershipDataKey = 'cached_membership_data';
//   static const String _cachedMembershipTypesKey = 'cached_membership_types';

//   // Refresh controller
//   final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey = GlobalKey<RefreshIndicatorState>();

//   @override
//   void initState() {
//     super.initState();
    
//     // Process the data or fetch it if not available
//     _handleData();
//   }

//   // Handle data availability
//   void _handleData() async {
//     // If data is directly provided (from fresh login), use it and cache it
//     if (widget.initialData != null) {
//       _processInitialData();
//     } else {
//       // First try to load from cache for immediate display
//       await _loadFromCache();
      
//       // Then fetch from API (for updated data)
//       _fetchMembershipData();
//     }
//   }
  
//   // Load data from cache to provide immediate response
//   Future<void> _loadFromCache() async {
//     try {
//       // Try to get cached membership data
//       final cachedDataString = await SecureStorageService.getValue(_cachedMembershipDataKey);
//       final cachedTypesString = await SecureStorageService.getValue(_cachedMembershipTypesKey);
      
//       if (cachedDataString != null) {
//         final cachedData = json.decode(cachedDataString);
//         _cardData = Map<String, dynamic>.from(cachedData);
        
//         if (cachedTypesString != null) {
//           final List<dynamic> typesData = json.decode(cachedTypesString);
//           _membershipTypes = typesData.map((item) => Map<String, dynamic>.from(item)).toList();
//         }
        
//         // Update UI with cached data immediately
//         if (mounted) {
//           setState(() {
//             _isLoading = false;
//           });
//         }
        
//         debugPrint('Loaded membership data from cache');
//       }
//     } catch (e) {
//       debugPrint('Error loading from cache: $e');
//       // Don't set error state here - we'll try the API next
//     }
//   }
  
//   // Cache the membership data for future use
//   Future<void> _cacheData() async {
//     try {
//       if (_cardData != null) {
//         await SecureStorageService.saveValue(
//           _cachedMembershipDataKey, 
//           json.encode(_cardData)
//         );
//         debugPrint('Cached membership data successfully');
//       }
      
//       if (_membershipTypes != null) {
//         await SecureStorageService.saveValue(
//           _cachedMembershipTypesKey, 
//           json.encode(_membershipTypes)
//         );
//         debugPrint('Cached membership types successfully');
//       }
//     } catch (e) {
//       debugPrint('Error caching data: $e');
//     }
//   }

//   // Process data from login response
//   void _processInitialData() async {
//     try {
//       setState(() {
//         _isLoading = true;
//         _errorMessage = null;
//       });
      
//       final data = widget.initialData;
      
//       if (data == null || data.isEmpty) {
//         throw Exception('No membership data available');
//       }
      
//       // Get the membership card data from login response
//       if (data.containsKey('membershipCard')) {
//         _cardData = Map<String, dynamic>.from(data['membershipCard']);
        
//         // Also store the membershipCardStatus in the card data for easy access
//         _cardData!['membershipCardStatus'] = data['membershipCardStatus'] ?? "NO";
        
//         // Add the QR code to the card data if available at top level
//         if (data.containsKey('qr_code')) {
//           _cardData!['qr_code'] = data['qr_code'];
//           debugPrint('QR code added to card data from initial data');
//         } else {
//           debugPrint('No QR code found in initial data');
//         }
//       } else {
//         throw Exception('No membership card data found in the response');
//       }
      
//       // Get membership types from response
//       if (data.containsKey('membershipTypes') && data['membershipTypes'] is List) {
//         _membershipTypes = List<Map<String, dynamic>>.from(
//           data['membershipTypes'].map((item) => Map<String, dynamic>.from(item))
//         );
//       }
      
//       // Cache the data for future use
//       await _cacheData();
      
//       setState(() {
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _errorMessage = 'Error processing membership data: $e';
//         _isLoading = false;
//       });
//       debugPrint('Error processing membership data: $e');
//     }
//   }

//   // Fetch membership data from API (for auto-login cases)
//   Future<void> _fetchMembershipData() async {
//     // Don't show loading if we already have cached data displayed
//     final bool showLoading = _cardData == null;
    
//     if (showLoading && mounted) {
//       setState(() {
//         _isLoading = true;
//         _errorMessage = null;
//       });
//     }

//     try {
//       // Get the auth token
//       final token = await SecureStorageService.getToken();
      
//       if (token == null) {
//         throw Exception('Authentication token not found');
//       }
      
//       debugPrint('Auth token retrieved: ${token.isNotEmpty ? "exists" : "empty"}');
      
//       // Make API request to get membership details
//       final response = await http.get(
//         Uri.parse('https://extratech.extratechweb.com/api/auth/general/me'),
//         headers: {
//           'Accept': 'application/json',
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//       );
      
//       debugPrint('Membership API Response Status: ${response.statusCode}');
      
//       if (response.statusCode >= 200 && response.statusCode < 300) {
//         final data = json.decode(response.body);
        
//         // Debug response structure
//         debugPrint('API response keys: ${data.keys.join(", ")}');
        
//         // Process the response data
//         if (data.containsKey('membershipCard')) {
//           _cardData = Map<String, dynamic>.from(data['membershipCard']);
//           _cardData!['membershipCardStatus'] = data['membershipCardStatus'] ?? "NO";
          
//           // FIX: Add the QR code to the card data if available at top level
//           if (data.containsKey('qr_code')) {
//             _cardData!['qr_code'] = data['qr_code'];
//             debugPrint('QR code added to card data from API response');
//           } else {
//             debugPrint('No QR code found in API response');
//           }
          
//           if (data.containsKey('membershipTypes') && data['membershipTypes'] is List) {
//             _membershipTypes = List<Map<String, dynamic>>.from(
//               data['membershipTypes'].map((item) => Map<String, dynamic>.from(item))
//             );
//           }
          
//           // Cache the updated data
//           await _cacheData();
          
//           if (mounted) {
//             setState(() {
//               _isLoading = false;
//             });
//           }
//         } else {
//           throw Exception('Invalid data format received from API');
//         }
//       } else {
//         // Handle API error but don't throw if we have cached data
//         debugPrint('API Error: ${response.body}');
        
//         if (_cardData == null) {
//           // If no cached data exists, create minimal card with email
//           final email = await SecureStorageService.getUserEmail();
//           _cardData = {
//             'email': email,
//             'membershipCardStatus': 'NO',
//             'name': 'Member',
//             'status': 0,
//           };
          
//           if (mounted) {
//             setState(() {
//               _isLoading = false;
//             });
//           }
//         } else if (showLoading && mounted) {
//           // Otherwise just finish loading if we were showing the loader
//           setState(() {
//             _isLoading = false;
//           });
//         }
//       }
//     } catch (e) {
//       debugPrint('API Request Error: $e');
      
//       // Only show error if we have no cached data
//       if (_cardData == null) {
//         try {
//           // Create basic profile if API failed and no cache exists
//           final email = await SecureStorageService.getUserEmail();
//           _cardData = {
//             'email': email,
//             'membershipCardStatus': 'NO',
//             'name': 'Member',
//             'status': 0,
//           };
//         } catch (e) {
//           // Only show error if we couldn't even create basic data
//           if (mounted) {
//             setState(() {
//               _errorMessage = 'Error fetching membership data: $e';
//             });
//           }
//         }
//       }
      
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   // Handle logout function
//   Future<void> _handleLogout(BuildContext context) async {
//     // Show confirmation dialog before logout
//     final shouldLogout = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text(
//           'Logout',
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w600,
//             color: AppColors.primaryBlue,
//           ),
//         ),
//         content: Text(
//           'Are you sure you want to logout?',
//           style: GoogleFonts.poppins(),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(false),
//             child: Text(
//               'Cancel',
//               style: GoogleFonts.poppins(color: Colors.grey[700]),
//             ),
//           ),
//           ElevatedButton(
//             onPressed: () => Navigator.of(context).pop(true),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red[700],
//               foregroundColor: Colors.white,
//             ),
//             child: Text(
//               'Logout',
//               style: GoogleFonts.poppins(),
//             ),
//           ),
//         ],
//       ),
//     ) ?? false;

//     if (!shouldLogout) return;
    
//     // Show loading dialog
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) => const Center(
//         child: CircularProgressIndicator(),
//       ),
//     );
    
//     try {
//       // Clear all credentials including token, email, password AND cache
//       await SecureStorageService.clearCredentials(keepEmail: false);
//       await SecureStorageService.removeValue(_cachedMembershipDataKey);
//       await SecureStorageService.removeValue(_cachedMembershipTypesKey);
      
//       // Add a small delay to ensure everything is cleared
//       await Future.delayed(const Duration(milliseconds: 500));
      
//       // Close the loading dialog
//       Navigator.of(context).pop();
      
//       // Use pushReplacement instead of pushAndRemoveUntil to preserve navigation stack
//       Navigator.of(context).pushReplacement(
//         MaterialPageRoute(builder: (context) => const ExtratechOvalScreen()),
//       );
//     } catch (e) {
//       // Close loading dialog in case of error
//       Navigator.of(context).pop();
      
//       // Show error message
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Error logging out: ${e.toString()}'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   // Pull to refresh functionality
//   Future<void> _onRefresh() async {
//     if (widget.initialData != null) {
//       await Future.microtask(() => _processInitialData());
//     } else {
//       await _fetchMembershipData();
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       // Prevent accidental backs that could break navigation flow
//       onWillPop: () async {
//         // Navigate to login screen with replacement to handle back navigation properly
//         Navigator.of(context).pushReplacement(
//           MaterialPageRoute(builder: (context) => const ExtratechOvalScreen())
//         );
//         return false; // Prevent default back behavior
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF5F5F7),
//         // App bar with menu icon
//         appBar: AppBar(
//           backgroundColor: const Color(0xFFF5F5F7),
//           elevation: 0,
//           automaticallyImplyLeading: false,
//           title: Row(
//             children: [
//               Image.asset(
//                 'assets/Oval Logo.png',
//                 height: 28,
//                 fit: BoxFit.contain,
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 'Membership Card',
//                 style: GoogleFonts.poppins(
//                   color: AppColors.primaryBlue,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ],
//           ),
//           actions: [
//             // Add user menu with logout option
//             PopupMenuButton<String>(
//               icon: Icon(Icons.person_4_rounded, color: AppColors.primaryBlue, size: 28),
//               offset: const Offset(0, 50),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),

//               onSelected: (value) async {
//                 if (value == 'logout') {
//                   // Logout action
//                   await _handleLogout(context);
//                 } else if (value == 'change_password') {
//                   // Navigate to change password screen
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => const ChangePasswordScreen(),
//                     ),
//                   );
//                 }
//               },
                         
//               itemBuilder: (context) => [
//                 // Style the popup menu items
//                 PopupMenuItem<String>(
//                   value: 'change_password',
//                   child: Row(
//                     children: [
//                       Icon(Icons.lock_reset_outlined, color: AppColors.primaryBlue, size: 20),
//                       const SizedBox(width: 12),
//                       Text(
//                         'Change Password',
//                         style: GoogleFonts.poppins(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 PopupMenuItem<String>(
//                   value: 'logout',
//                   child: Row(
//                     children: [
//                       Icon(Icons.logout_rounded, color: Colors.red[700], size: 20),
//                       const SizedBox(width: 12),
//                       Text(
//                         'Logout',
//                         style: GoogleFonts.poppins(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w500,
//                           color: Colors.red[700],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(width: 10),
//           ],
//         ),
//         body: SafeArea(
//           child: _isLoading
//               ? _buildLoadingView()
//               : _errorMessage != null
//                   ? _buildErrorView()
//                   : _buildMainContent(),
//         ),
//       ),
//     );
//   }

//   // Loading view
//   Widget _buildLoadingView() {
//     return const Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           CircularProgressIndicator(),
//           SizedBox(height: 16),
//           Text('Loading your membership card...')
//         ],
//       ),
//     );
//   }

//   // Error view
//   Widget _buildErrorView() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.error_outline_rounded,
//               color: Colors.red[700],
//               size: 60,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'Something went wrong',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.red[700],
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               _errorMessage ?? 'Failed to load membership data',
//               textAlign: TextAlign.center,
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.grey[800],
//               ),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: _onRefresh,
//               icon: const Icon(Icons.refresh_rounded),
//               label: const Text('Try Again'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.primaryBlue,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Main content - show the membership card
//   Widget _buildMainContent() {
//     if (_cardData == null) {
//       return _buildNoCardDataView();
//     }
    
//     // Added RefreshIndicator to enable pull-to-refresh functionality
//     return RefreshIndicator(
//       key: _refreshIndicatorKey,
//       onRefresh: _onRefresh,
//       color: AppColors.primaryBlue,
//       backgroundColor: Colors.white,
//       strokeWidth: 2.5,
//       displacement: 40,
//       child: SingleChildScrollView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Use the GeneralMembershipCardDisplay widget
//             GeneralMembershipCardDisplay(
//               cardData: _cardData!,
//               membershipTypes: _membershipTypes,
//             ),
            
//             // Add some extra space at the bottom to ensure scrollable
//             const SizedBox(height: 80),
//           ],
//         ),
//       ),
//     );
//   }
  
//   // No card data view
//   Widget _buildNoCardDataView() {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.all(24.0),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.credit_card_off_rounded,
//               color: Colors.orange[700],
//               size: 60,
//             ),
//             const SizedBox(height: 16),
//             Text(
//               'No Membership Card Found',
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.orange[700],
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'You currently do not have an active membership card. Please apply for a new card.',
//               textAlign: TextAlign.center,
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: Colors.grey[800],
//               ),
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: () {
//                 // Navigate to membership application screen
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text('Apply for membership feature coming soon'))
//                 );
//               },
//               icon: const Icon(Icons.add_card_rounded),
//               label: const Text('Apply for Membership'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.primaryBlue,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }










