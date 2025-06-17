import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ems/Providers/AMS/edit_profile_provider.dart';
import 'package:ems/utils/responsive_utils.dart';

class SignatureSection extends ConsumerStatefulWidget {
  const SignatureSection({Key? key}) : super(key: key);

  @override
  ConsumerState<SignatureSection> createState() => _SignatureSectionState();
}

class _SignatureSectionState extends ConsumerState<SignatureSection> {
  late TextEditingController _signatureController;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _signatureController = TextEditingController();
    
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
          _signatureController.text = profile.signature;
        });
      }
    });
  }

  void _updateSignature() {
    ref.read(editProfileProvider.notifier).updateSignature(
      _signatureController.text,
    );
  }

  @override
  void dispose() {
    _signatureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsyncValue = ref.watch(editProfileProvider);
    
    return profileAsyncValue.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
      data: (profile) {
        if (profile == null) {
          return const Center(child: Text('No profile data available'));
        }

        final isDesktop = ResponsiveUtils.isDesktop(context);
        final isTablet = ResponsiveUtils.isTablet(context);
        final isEditable = profile.editableFields['signature'] ?? false;

        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: EdgeInsets.all(isDesktop ? 24 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(profile),
                _buildSectionSubtitle("Student's full name as a signature"),
                SizedBox(height: isDesktop ? 24 : 16),
                
                // For desktop/tablet, we can add some additional padding or max width constraints
                if (isDesktop || isTablet)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: isDesktop ? 64 : 32),
                    child: _buildSignatureField(isEditable, profile.signature),
                  )
                else
                  _buildSignatureField(isEditable, profile.signature),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(dynamic profile) {
    return ResponsiveUtils.isDesktop(context)
        ? Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Signature and Acceptance',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // For desktop, we can add a date or additional information
              Text(
                'Date: ${profile.commencementDate}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
            ],
          )
        : Text(
            'Signature and Acceptance',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          );
  }

  Widget _buildSectionSubtitle(String subtitle) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        vertical: ResponsiveUtils.isDesktop(context) ? 12 : 8,
      ),
      child: Text(
        subtitle,
        style: GoogleFonts.poppins(
          fontSize: ResponsiveUtils.isDesktop(context) ? 16 : 14,
          color: const Color.fromARGB(255, 227, 10, 169),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildSignatureField(bool isEditable, String signature) {
    final isMobile = ResponsiveUtils.isMobile(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Signature',
          style: GoogleFonts.poppins(
            fontSize: isMobile ? 16 : 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: isMobile ? 8 : 12),
        // If not editable, display as a text display rather than an input
        isEditable
          ? TextFormField(
              controller: _signatureController,
              readOnly: !isEditable,
              enabled: isEditable,
              onChanged: (_) => _updateSignature(),
              style: TextStyle(
                fontSize: isMobile ? 16 : 18,
                color: Colors.black, // Ensure text is visible
              ),
              decoration: InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12, 
                  vertical: isMobile ? 16 : 20,
                ),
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
                fillColor: Colors.white, // White background for input fields
              ),
              validator: (value) => value!.isEmpty ? 'Signature is required' : null,
            )
          : Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: 12, 
                vertical: isMobile ? 16 : 20,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
                color: Colors.grey[100], // Light gray background for non-editable
              ),
              child: Text(
                signature,
                style: TextStyle(
                  fontSize: isMobile ? 16 : 18,
                  color: Colors.black, // Ensure text is visible
                ),
              ),
            ),
      ],
    );
  }
}














// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:ems/Providers/AMS/edit_profile_provider.dart';
// import 'package:ems/utils/responsive_utils.dart';

// class SignatureSection extends ConsumerStatefulWidget {
//   const SignatureSection({Key? key}) : super(key: key);

//   @override
//   ConsumerState<SignatureSection> createState() => _SignatureSectionState();
// }

// class _SignatureSectionState extends ConsumerState<SignatureSection> {
//   late TextEditingController _signatureController;

//   @override
//   void initState() {
//     super.initState();
//     _signatureController = TextEditingController();
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     _initController();
//   }

//   void _initController() {
//     ref.read(editProfileProvider).whenData((profile) {
//       if (profile != null) {
//         _signatureController.text = profile.signature;
//       }
//     });
//   }

//   void _updateSignature() {
//     ref.read(editProfileProvider.notifier).updateSignature(
//       _signatureController.text,
//     );
//   }

//   @override
//   void dispose() {
//     _signatureController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final profileAsyncValue = ref.watch(editProfileProvider);
    
//     return profileAsyncValue.when(
//       loading: () => const Center(child: CircularProgressIndicator()),
//       error: (err, stack) => Center(child: Text('Error: $err')),
//       data: (profile) {
//         if (profile == null) {
//           return const Center(child: Text('No profile data available'));
//         }

//         final isDesktop = ResponsiveUtils.isDesktop(context);
//         final isTablet = ResponsiveUtils.isTablet(context);
//         final isEditable = profile.editableFields['signature'] ?? false;

//         return Card(
//           elevation: 2,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           child: Padding(
//             padding: EdgeInsets.all(isDesktop ? 24 : 16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 _buildHeader(profile),
//                 _buildSectionSubtitle("Student's full name as a signature"),
//                 SizedBox(height: isDesktop ? 24 : 16),
                
//                 // For desktop/tablet, we can add some additional padding or max width constraints
//                 if (isDesktop || isTablet)
//                   Padding(
//                     padding: EdgeInsets.symmetric(horizontal: isDesktop ? 64 : 32),
//                     child: _buildSignatureField(isEditable),
//                   )
//                 else
//                   _buildSignatureField(isEditable),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildHeader(dynamic profile) {
//     return ResponsiveUtils.isDesktop(context)
//         ? Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Signature and Acceptance',
//                 style: GoogleFonts.poppins(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               // For desktop, we can add a date or additional information
//               Text(
//                 'Date: ${profile.commencementDate}',
//                 style: GoogleFonts.poppins(
//                   fontSize: 14,
//                   color: Colors.grey[700],
//                 ),
//               ),
//             ],
//           )
//         : Text(
//             'Signature and Acceptance',
//             style: GoogleFonts.poppins(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//             ),
//           );
//   }

//   Widget _buildSectionSubtitle(String subtitle) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.symmetric(
//         vertical: ResponsiveUtils.isDesktop(context) ? 12 : 8,
//       ),
//       child: Text(
//         subtitle,
//         style: GoogleFonts.poppins(
//           fontSize: ResponsiveUtils.isDesktop(context) ? 16 : 14,
//           color: const Color.fromARGB(255, 227, 10, 169),
//           fontWeight: FontWeight.w500,
//         ),
//       ),
//     );
//   }

//   Widget _buildSignatureField(bool isEditable) {
//     final isMobile = ResponsiveUtils.isMobile(context);
    
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Signature',
//           style: GoogleFonts.poppins(
//             fontSize: isMobile ? 16 : 18,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         SizedBox(height: isMobile ? 8 : 12),
//         TextFormField(
//           controller: _signatureController,
//           readOnly: !isEditable,
//           enabled: isEditable,
//           onChanged: (_) => _updateSignature(),
//           style: TextStyle(
//             fontSize: isMobile ? 16 : 18,
//           ),
//           decoration: InputDecoration(
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: 12, 
//               vertical: isMobile ? 16 : 20,
//             ),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(color: Colors.grey[300]!),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(color: Colors.grey[300]!),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: Color.fromARGB(255, 227, 10, 169)),
//             ),
//             errorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: Colors.red),
//             ),
//             filled: true,
//             fillColor: isEditable ? Colors.white : Colors.grey[100], // Grey background for non-editable fields
//           ),
//           validator: (value) => value!.isEmpty ? 'Signature is required' : null,
//         ),
//       ],
//     );
//   }
// }













// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:ems/models/edit_user_details.dart';
// import 'package:ems/utils/responsive_utils.dart';

// class SignatureSection extends StatefulWidget {
//   final EditUserDetail edituserDetail;
//   final Function(String signature) onSave;

//   const SignatureSection({
//     Key? key,
//     required this.edituserDetail,
//     required this.onSave,
//   }) : super(key: key);

//   @override
//   State<SignatureSection> createState() => _SignatureSectionState();
// }

// class _SignatureSectionState extends State<SignatureSection> {
//   late TextEditingController _signatureController;
//   late bool _isSignatureEditable;

//   @override
//   void initState() {
//     super.initState();
//     _signatureController = TextEditingController(text: widget.edituserDetail.signature);
//     _isSignatureEditable = widget.edituserDetail.editableFields['signature'] ?? false;
    
//     // Add listener to save data when signature changes
//     if (_isSignatureEditable) {
//       _signatureController.addListener(_saveData);
//     }
//   }
  
//   void _saveData() {
//     widget.onSave(_signatureController.text);
//   }

//   @override
//   void dispose() {
//     if (_isSignatureEditable) {
//       _signatureController.removeListener(_saveData);
//     }
//     _signatureController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDesktop = ResponsiveUtils.isDesktop(context);
//     final isTablet = ResponsiveUtils.isTablet(context);

//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: EdgeInsets.all(isDesktop ? 24 : 16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             _buildHeader(),
//             _buildSectionSubtitle("Student's full name as a signature"),
//             SizedBox(height: isDesktop ? 24 : 16),
            
//             // For desktop/tablet, we can add some additional padding or max width constraints
//             if (isDesktop || isTablet)
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: isDesktop ? 64 : 32),
//                 child: _buildTextField(
//                   label: 'Signature',
//                   controller: _signatureController,
//                   validator: (value) => value!.isEmpty ? 'Signature is required' : null,
//                 ),
//               )
//             else
//               _buildTextField(
//                 label: 'Signature',
//                 controller: _signatureController,
//                 validator: (value) => value!.isEmpty ? 'Signature is required' : null,
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader() {
//     return ResponsiveUtils.isDesktop(context)
//         ? Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Signature and Acceptance',
//                 style: GoogleFonts.poppins(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               // For desktop, we can add a date or additional information
//               Text(
//                 'Date: ${widget.edituserDetail.commencementDate}',
//                 style: GoogleFonts.poppins(
//                   fontSize: 14,
//                   color: Colors.grey[700],
//                 ),
//               ),
//             ],
//           )
//         : Text(
//             'Signature and Acceptance',
//             style: GoogleFonts.poppins(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//             ),
//           );
//   }

//   Widget _buildSectionSubtitle(String subtitle) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.symmetric(
//         vertical: ResponsiveUtils.isDesktop(context) ? 12 : 8,
//       ),
//       child: Text(
//         subtitle,
//         style: GoogleFonts.poppins(
//           fontSize: ResponsiveUtils.isDesktop(context) ? 16 : 14,
//           color: const Color.fromARGB(255, 227, 10, 169),
//           fontWeight: FontWeight.w500,
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required String label, 
//     required TextEditingController controller,
//     String? Function(String?)? validator,
//   }) {
//     final isMobile = ResponsiveUtils.isMobile(context);
    
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: GoogleFonts.poppins(
//             fontSize: isMobile ? 16 : 18,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         SizedBox(height: isMobile ? 8 : 12),
//         TextFormField(
//           controller: controller,
//           readOnly: !_isSignatureEditable,
//           enabled: _isSignatureEditable,
//           style: TextStyle(
//             fontSize: isMobile ? 16 : 18,
//           ),
//           decoration: InputDecoration(
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: 12, 
//               vertical: isMobile ? 16 : 20,
//             ),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(color: Colors.grey[300]!),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(color: Colors.grey[300]!),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: Color.fromARGB(255, 227, 10, 169)),
//             ),
//             errorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: Colors.red),
//             ),
//             filled: true,
//             fillColor: _isSignatureEditable ? Colors.white : Colors.grey[100], // Grey background for non-editable fields
//           ),
//           validator: validator,
//         ),
//       ],
//     );
//   }
// }













// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:ems/models/edit_user_details.dart';
// import 'package:ems/utils/responsive_utils.dart';

// class SignatureSection extends StatefulWidget {
//   final EditUserDetail edituserDetail;
//   final Function(String signature) onSave;

//   const SignatureSection({
//     Key? key,
//     required this.edituserDetail,
//     required this.onSave,
//   }) : super(key: key);

//   @override
//   State<SignatureSection> createState() => _SignatureSectionState();
// }

// class _SignatureSectionState extends State<SignatureSection> {
//   late TextEditingController _signatureController;

//   @override
//   void initState() {
//     super.initState();
//     _signatureController = TextEditingController(text: widget.edituserDetail.signature);
//   }

//   @override
//   void dispose() {
//     _signatureController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDesktop = ResponsiveUtils.isDesktop(context);
//     final isTablet = ResponsiveUtils.isTablet(context);

//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: EdgeInsets.all(isDesktop ? 24 : 16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             _buildHeader(),
//             _buildSectionSubtitle("Student's full name as a signature"),
//             SizedBox(height: isDesktop ? 24 : 16),
            
//             // For desktop/tablet, we can add some additional padding or max width constraints
//             if (isDesktop || isTablet)
//               Padding(
//                 padding: EdgeInsets.symmetric(horizontal: isDesktop ? 64 : 32),
//                 child: _buildTextField(
//                   label: 'Signature',
//                   controller: _signatureController,
//                   validator: (value) => value!.isEmpty ? 'Signature is required' : null,
//                 ),
//               )
//             else
//               _buildTextField(
//                 label: 'Signature',
//                 controller: _signatureController,
//                 validator: (value) => value!.isEmpty ? 'Signature is required' : null,
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader() {
//     return ResponsiveUtils.isDesktop(context)
//         ? Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Signature and Acceptance',
//                 style: GoogleFonts.poppins(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               // For desktop, we can add a date or additional information
//               Text(
//                 'Date: ${widget.edituserDetail.commencementDate}',
//                 style: GoogleFonts.poppins(
//                   fontSize: 14,
//                   color: Colors.grey[700],
//                 ),
//               ),
//             ],
//           )
//         : Text(
//             'Signature and Acceptance',
//             style: GoogleFonts.poppins(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//             ),
//           );
//   }

//   Widget _buildSectionSubtitle(String subtitle) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.symmetric(
//         vertical: ResponsiveUtils.isDesktop(context) ? 12 : 8,
//       ),
//       child: Text(
//         subtitle,
//         style: GoogleFonts.poppins(
//           fontSize: ResponsiveUtils.isDesktop(context) ? 16 : 14,
//           color: const Color.fromARGB(255, 227, 10, 169),
//           fontWeight: FontWeight.w500,
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required String label, 
//     required TextEditingController controller,
//     String? Function(String?)? validator,
//   }) {
//     final isMobile = ResponsiveUtils.isMobile(context);
    
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: GoogleFonts.poppins(
//             fontSize: isMobile ? 16 : 18,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         SizedBox(height: isMobile ? 8 : 12),
//         TextFormField(
//           controller: controller,
//           onChanged: (value) {
//             widget.onSave(value);
//           },
//           style: TextStyle(
//             fontSize: isMobile ? 16 : 18,
//           ),
//           decoration: InputDecoration(
//             contentPadding: EdgeInsets.symmetric(
//               horizontal: 12, 
//               vertical: isMobile ? 16 : 20,
//             ),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(color: Colors.grey[300]!),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: BorderSide(color: Colors.grey[300]!),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: Color.fromARGB(255, 227, 10, 169)),
//             ),
//             errorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(8),
//               borderSide: const BorderSide(color: Colors.red),
//             ),
//             filled: true,
//             fillColor: Colors.white,
//           ),
//           validator: validator,
//         ),
//       ],
//     );
//   }
// }