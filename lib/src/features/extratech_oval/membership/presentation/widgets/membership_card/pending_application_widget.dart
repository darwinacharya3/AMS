import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ems/src/features/extratech_oval/membership/domain/entities/membership_entity.dart';
import 'package:ems/src/core/constants/app_colors.dart';

class PendingApplicationWidget extends StatelessWidget {
  final MembershipEntity membership;

  const PendingApplicationWidget({
    super.key,
    required this.membership,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 40),
        
        // Status icon
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.orange[100],
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.hourglass_bottom_rounded,
            color: Colors.orange[700],
            size: 56,
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Status title
        Text(
          'Application Pending',
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Colors.orange[700],
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Status description
        Text(
          'Your membership card application is currently under review. ' +
          'You will be notified once it is approved.',
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 16,
            color: Colors.grey[800],
            height: 1.5,
          ),
        ),
        
        const SizedBox(height: 32),
        
        // Application details card
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Application Details',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryBlue,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                _buildDetailRow('Name', membership.name ?? 'Not provided'),
                _buildDetailRow('Email', membership.email ?? 'Not provided'),
                _buildDetailRow('Phone', membership.phone ?? 'Not provided'),
                _buildDetailRow('Address', membership.address ?? 'Not provided'),
                
                if (membership.qrCodeNo != null)
                  _buildDetailRow('Reference ID', membership.qrCodeNo!),
                
                if (membership.createdAt != null)
                  _buildDetailRow('Submitted on', _formatDate(membership.createdAt)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[900],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null) return 'Not available';
    
    try {
      final date = DateTime.parse(dateString);
      final day = date.day.toString().padLeft(2, '0');
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      final month = months[date.month - 1];
      final year = date.year.toString();
      
      return '$day $month $year';
    } catch (e) {
      return dateString;
    }
  }
}
