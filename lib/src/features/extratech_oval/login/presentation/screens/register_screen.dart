import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ems/src/core/di/dependency_injection.dart';
import 'package:ems/src/features/extratech_oval/membership/presentation/bloc/membership_register/membership_bloc.dart';
import 'package:ems/src/features/extratech_oval/membership/presentation/bloc/membership_register/membership_event.dart';
import 'package:ems/src/features/extratech_oval/membership/presentation/widgets/membership_register/membership_oval_form_widget.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Light gray color matching the app's theme in screenshots
  final Color _backgroundColor = const Color(0xFFF5F5F7);
  
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<MembershipBloc>()
        ..add(const MembershipEvent.loadInitialData()),
      child: Scaffold(
        backgroundColor: _backgroundColor, // Use consistent background color
        appBar: AppBar(
          backgroundColor: _backgroundColor, // Match the scaffold background color
          elevation: 0, // Remove shadow for seamless look
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.of(context).pop(),
          ),
          centerTitle: true,
        ),
        body: Container(
          color: _backgroundColor, // Ensure container background also matches
          child: const SafeArea(
            child: MembershipFormContainer(),
          ),
        ),
      ),
    );
  }
}












// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// // import 'package:google_fonts/google_fonts.dart';
// import 'package:ems/src/features/extratech_oval/membership/presentation/widgets/membership_oval_form_widget.dart';

// class RegisterScreen extends ConsumerStatefulWidget {
//   const RegisterScreen({super.key});

//   @override
//   ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
// }

// class _RegisterScreenState extends ConsumerState<RegisterScreen> {
//   // Light gray color matching the app's theme in screenshots
//   final Color _backgroundColor = const Color(0xFFF5F5F7);
  
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: _backgroundColor, // Use consistent background color
//       appBar: AppBar(
//         backgroundColor: _backgroundColor, // Match the scaffold background color
//         elevation: 0, // Remove shadow for seamless look
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.black),
//           onPressed: () => Navigator.of(context).pop(),
//         ),
//         // title: Text(
//         //   'Register Membership',
//         //   style: GoogleFonts.poppins(
//         //     color: Colors.black,
//         //     fontWeight: FontWeight.w500,
//         //     fontSize: 18,
//         //   ),
//         // ),
//         centerTitle: true,
//       ),
//       body: Container(
//         color: _backgroundColor, // Ensure container background also matches
//         child: const SafeArea(
//           child: MembershipFormContainer(),
//         ),
//       ),
//     );
//   }
// }


