import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ems/src/features/ams/application/membership_card_providers.dart';

class MembershipForm extends ConsumerWidget {
  final List<Map<String, dynamic>> membershipTypes;
  final String? description;

  const MembershipForm({
    super.key, 
    required this.membershipTypes,
    this.description,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch form state from providers
    final selectedMembershipTypeId = ref.watch(selectedMembershipTypeProvider);
    final paidAmount = ref.watch(paidAmountProvider);
    final paymentSlip = ref.watch(paymentSlipProvider);
    final remarks = ref.watch(remarksProvider);
    final isLoading = ref.watch(formSubmissionLoadingProvider);
    
    // Get the submit function
    final submitForm = ref.read(submitMembershipFormProvider);
    
    final formKey = GlobalKey<FormState>();
    final picker = ImagePicker();
    
    // Hardcoded description for now - we'll replace this with API data when available
    final String membershipDescription = 
      'This Membership Card is issued by Extratech Oval International Cricket Stadium to all the candidates of Extratech with a minimum fee of \$100 for 10 Years. The candidates holding this card will have free access to all national and international games held in Extratech Oval International Cricket Stadium. Apply Today for Membership!';
    
    // Get screen dimensions for responsive sizing
    final size = MediaQuery.of(context).size;
    final screenWidth = size.width;
    final screenHeight = size.height;
    
    // Define responsive measurements
    final double titleFontSize = screenWidth * 0.045;  // 4.5% of screen width
    final double bodyFontSize = screenWidth * 0.035;   // 3.5% of screen width
    final double labelFontSize = screenWidth * 0.04;   // 4% of screen width
    final double hintFontSize = screenWidth * 0.035;   // 3.5% of screen width
    final double buttonFontSize = screenWidth * 0.04;  // 4% of screen width
    
    final double verticalSpacing = screenHeight * 0.02;     // 2% of screen height
    final double smallVerticalSpacing = screenHeight * 0.01; // 1% of screen height
    final double horizontalPadding = screenWidth * 0.04;    // 4% of screen width
    
    final double inputFieldHeight = screenHeight * 0.06;     // 6% of screen height
    final double buttonHeight = screenHeight * 0.055;        // 5.5% of screen height

    Future<void> getPaymentSlip(ImageSource source) async {
      try {
        final XFile? photo = await picker.pickImage(
          source: source,
          imageQuality: 80,
        );

        if (photo != null) {
          ref.read(paymentSlipProvider.notifier).state = File(photo.path);
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error selecting image: $e')),
          );
        }
      }
    }

    void updatePaidAmount(int typeId) {
      final selectedType = membershipTypes.firstWhere(
        (element) => element['id'] == typeId,
        orElse: () => {'amount': 0, 'type': 'Unknown'},
      );
      
      // Safe to call outside lifecycle methods like initState
      ref.read(paidAmountProvider.notifier).state = selectedType['amount'].toString();
    }

    void handleSubmit() async {
      if (formKey.currentState!.validate()) {
        if (paymentSlip == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please upload payment slip'),
            ),
          );
          return;
        }
        
        try {
          final formData = {
            'card_type_id': selectedMembershipTypeId.toString(),
            'amount': paidAmount,
            'payment_slip': paymentSlip,
            'remarks': remarks,
          };
          
          final success = await submitForm(formData);
          
          if (success && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Membership application submitted successfully!',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.green,
              ),
            );
          }
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    }

    return Container(
      width: double.infinity,
      color: const Color(0xFFFFFFFF),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Student Membership Registration title
          SizedBox(
            width: screenWidth * 0.75,
            child: Text(
              'Student Membership Registration',
              style: GoogleFonts.poppins(
                fontSize: titleFontSize,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF205EB5),
              ),
            ),
          ),
          
          // Divider
          Container(
            margin: EdgeInsets.symmetric(vertical: smallVerticalSpacing),
            width: double.infinity,
            height: 1,
            color: const Color(0xFFEEEEEE),
          ),
          
          // Description text area - Using hardcoded description for now
          Container(
            width: screenWidth * 0.9,
            margin: EdgeInsets.only(bottom: verticalSpacing),
            child: Text(
              description ?? membershipDescription,
              style: GoogleFonts.poppins(
                fontSize: bodyFontSize,
                color: Colors.black87,
              ),
            ),
          ),
          
          // Form area
          Container(
            width: screenWidth,
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Membership Type
                  Text(
                    'Membership Type',
                    style: GoogleFonts.poppins(
                      fontSize: labelFontSize,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: smallVerticalSpacing),
                  Container(
                    height: inputFieldHeight,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: DropdownButtonFormField<int>(
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                        border: InputBorder.none,
                      ),
                      hint: Text(
                        'Select Membership', 
                        style: GoogleFonts.poppins(fontSize: hintFontSize)
                      ),
                      value: selectedMembershipTypeId,
                      isExpanded: true,
                      icon: Icon(Icons.arrow_drop_down, size: screenWidth * 0.06),
                      itemHeight: screenHeight * 0.07,
                      validator: (value) {
                        if (value == null) {
                          return 'Please select a membership type';
                        }
                        return null;
                      },
                      items: membershipTypes.map((type) {
                        return DropdownMenuItem<int>(
                          value: type['id'],
                          child: Text(
                            '${type['type']} - ${type['currency']} ${type['amount']}',
                            style: GoogleFonts.poppins(fontSize: bodyFontSize),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          ref.read(selectedMembershipTypeProvider.notifier).state = value;
                          updatePaidAmount(value);
                        }
                      },
                    ),
                  ),
                  SizedBox(height: verticalSpacing),
                  
                  // Paid Amount
                  Text(
                    'Paid Amount',
                    style: GoogleFonts.poppins(
                      fontSize: labelFontSize,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: smallVerticalSpacing),
                  SizedBox(
                    height: inputFieldHeight,
                    child: TextFormField(
                      initialValue: paidAmount,
                      onChanged: (value) => ref.read(paidAmountProvider.notifier).state = value,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding, 
                          vertical: smallVerticalSpacing
                        ),
                        hintText: 'Enter the paid amount',
                        hintStyle: GoogleFonts.poppins(
                          color: Colors.grey,
                          fontSize: hintFontSize
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.poppins(fontSize: bodyFontSize),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter paid amount';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter a valid amount';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(height: verticalSpacing),
                  
                  // Payment Slip
                  Text(
                    'Payment Slip',
                    style: GoogleFonts.poppins(
                      fontSize: labelFontSize,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: smallVerticalSpacing),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    height: inputFieldHeight,
                    child: Row(
                      children: [
                        // Choose File Button
                        Expanded(
                          child: Material(
                            color: Colors.grey.shade200,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(3),
                              bottomLeft: Radius.circular(3),
                            ),
                            child: InkWell(
                              onTap: () => getPaymentSlip(ImageSource.gallery),
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: smallVerticalSpacing),
                                child: Text(
                                  'Choose File',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: bodyFontSize,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Upload Payment Slip Button
                        Expanded(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => getPaymentSlip(ImageSource.camera),
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: smallVerticalSpacing),
                                child: Text(
                                  'Upload Payment Slip',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    fontSize: bodyFontSize,
                                    color: Colors.black87,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Show selected file name or preview
                  if (paymentSlip != null)
                    Container(
                      padding: EdgeInsets.only(top: smallVerticalSpacing),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: screenWidth * 0.04),
                          SizedBox(width: screenWidth * 0.02),
                          Expanded(
                            child: Text(
                              'File selected: ${paymentSlip.path.split('/').last}',
                              style: GoogleFonts.poppins(
                                fontSize: screenWidth * 0.03,
                                color: Colors.green,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.close, size: screenWidth * 0.04),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () {
                              ref.read(paymentSlipProvider.notifier).state = null;
                            },
                          ),
                        ],
                      ),
                    ),
                  SizedBox(height: verticalSpacing),
                  
                  // Remarks
                  Text(
                    'Remarks',
                    style: GoogleFonts.poppins(
                      fontSize: labelFontSize,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: smallVerticalSpacing),
                  SizedBox(
                    height: screenHeight * 0.12, // Taller for remarks field
                    child: TextFormField(
                      initialValue: remarks,
                      onChanged: (value) => ref.read(remarksProvider.notifier).state = value,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding, 
                          vertical: verticalSpacing
                        ),
                        hintText: 'Leave your message here...',
                        hintStyle: GoogleFonts.poppins(
                          color: Colors.grey,
                          fontSize: hintFontSize
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(4),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      style: GoogleFonts.poppins(fontSize: bodyFontSize),
                      maxLines: 3,
                    ),
                  ),
                  SizedBox(height: verticalSpacing * 1.2),
                  
                  // Register Now Button
                  SizedBox(
                    width: double.infinity,
                    height: buttonHeight,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF205EB5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: isLoading
                          ? SizedBox(
                              width: screenWidth * 0.05,
                              height: screenWidth * 0.05,
                              child: const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : Text(
                              'Register Now!',
                              style: GoogleFonts.poppins(
                                fontSize: buttonFontSize,
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  SizedBox(height: verticalSpacing),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}










