import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ems/models/user_detail.dart';
import 'package:ems/models/location_model.dart';
import 'package:ems/src/features/ams/dashboard/presentation/screens/edit_profile_information.dart';

class ProfileInformationWidget extends StatelessWidget {
  final UserDetail userDetail;
  final List<Country> countries;
  final List<StateModel> states;
  final Function? onRefresh;
  static const String baseImageUrl = 'https://extratech.extratechweb.com';
  
  const ProfileInformationWidget({
    super.key,
    required this.userDetail,
    required this.countries,
    required this.states,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildProfileHeader(),
          _buildTimeSlotInfo(),
          _buildActionButtons(context),
          _buildPersonalInformation(),
          _buildResidentialInformation(),
          _buildEmergencyContact(),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundImage: NetworkImage(
              userDetail.image.startsWith('http') 
                  ? userDetail.image
                  : '$baseImageUrl/${userDetail.image.replaceAll(RegExp('^/'), '')}',
            ),
            onBackgroundImageError: (exception, stackTrace) {
              debugPrint('Error loading profile image: $exception');
            },
            child: userDetail.image.isEmpty
                ? const Icon(Icons.person, size: 30, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userDetail.name,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF111213),
                  ),
                ),
                Text(
                  userDetail.etId,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: const Color(0xFFA1A1A1),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeSlotInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '[${userDetail.batchOtherName}]',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF111213),
                  ),
                  softWrap: true,
                ),
              ],
            ),
          ),
          
          Expanded(
            flex: 1,
            child: Container(
              alignment: Alignment.topRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Start | Added On',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF111213),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userDetail.commencementDate,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: const Color(0xFFA1A1A1),
                    ),
                    softWrap: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                // Download Profile functionality to be implemented
              },
              icon: const Icon(Icons.download, color: Color(0xFF205EB5)),
              label: Text(
                'Download Profile',
                style: GoogleFonts.poppins(color: const Color(0xFF205EB5)),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFF205EB5)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context, 
                  MaterialPageRoute(
                    builder: (context) => EditProfileScreen(),
                  ),
                ).then((result) {
                  if (result == true) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile updated successfully')),
                    );
                    
                    if (onRefresh != null) {
                      onRefresh!();
                    }
                  }
                });
              },
              icon: const Icon(Icons.edit, color: Color(0xFF205EB5)),
              label: Text(
                'Edit',
                style: GoogleFonts.poppins(color: const Color(0xFF205EB5)),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFF205EB5)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInformation() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFA1A1A1).withOpacity(0.25),
            spreadRadius: 1,
            blurRadius: 3,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('General Information'),
          _buildSubHeader('Personal Details'),
          _buildInfoRow(Icons.person, 'Name', userDetail.name),
          _buildInfoRow(
            Icons.person_outline, 
            'Gender', 
            userDetail.gender == '1' ? 'Male' : userDetail.gender == '2' ? 'Female' : 'Other'
          ),
          _buildInfoRow(Icons.phone, 'Phone', userDetail.mobileNo),
          _buildInfoRow(Icons.email, 'Email', userDetail.email),
          _buildInfoRow(Icons.calendar_today, 'Date of Birth', userDetail.dob),
          _buildInfoRow(Icons.flag, 'Birth Country', _getCountryName(userDetail.countryOfBirth)),
          _buildInfoRow(Icons.location_city, 'State', _getStateName(userDetail.birthStateId)),
          _buildInfoRow(Icons.home, 'Home Country Address', userDetail.birthResidentialAddress),
        ],
      ),
    );
  }

  Widget _buildResidentialInformation() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFA1A1A1).withOpacity(0.25),
            spreadRadius: 1,
            blurRadius: 3,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Residency Information'),
          _buildSubHeader('Current Address and Visa Details'),
          _buildInfoRow(
            Icons.location_on, 
            'Australian Permanent Resident', 
            userDetail.isAusPermanentResident == '1' ? 'Yes' : 'No'
          ),
          _buildInfoRow(
            Icons.public, 
            'Current Country of Living', 
            _getCountryName(userDetail.countryOfLiving)
          ),
          _buildInfoRow(
            Icons.location_city, 
            'Current State', 
            _getStateName(userDetail.currentStateId)
          ),
          _buildInfoRow(Icons.home, 'Residential Address', userDetail.residentialAddress),
          _buildInfoRow(Icons.local_post_office, 'Postal Code', userDetail.postCode),
          _buildInfoRow(Icons.card_travel, 'Visa Type', userDetail.visaType),
          _buildInfoRow(Icons.badge, 'Passport Number', userDetail.passportNumber),
          _buildInfoRow(Icons.event, 'Passport Expiry Date', userDetail.passportExpiryDate),
        ],
      ),
    );
  }

  Widget _buildEmergencyContact() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFA1A1A1).withOpacity(0.25),
            spreadRadius: 1,
            blurRadius: 3,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader('Emergency Contact'),
          _buildSubHeader('Emergency contact of student'),
          _buildInfoRow(Icons.person, 'Full Name', userDetail.eContactName),
          _buildInfoRow(Icons.family_restroom, 'Relation to Student', userDetail.relation),
          _buildInfoRow(Icons.phone, 'Contact No', userDetail.eContactNo),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF111213)
        ),
      ),
    );
  }

  Widget _buildSubHeader(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 14,
          color: const Color(0xFF205EB5),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF205EB5),
            size: 24,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: const Color(0xFFA1A1A1),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value.isNotEmpty ? value : 'Not provided',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF111213)
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Updated methods to use the API data instead of hardcoded values
// Updated methods to use the API data instead of hardcoded values
String _getCountryName(String countryId) {
  if (countryId.isEmpty) return 'Not provided';
  
  // Parse the countryId to integer for comparison
  int? countryIdInt;
  try {
    countryIdInt = int.parse(countryId);
  } catch (e) {
    debugPrint('Error parsing country ID: $e');
    return 'Invalid Country ID';
  }
  
  // Find matching country by ID
  try {
    final country = countries.firstWhere(
      (country) => country.id == countryIdInt,
      orElse: () => Country(id: 0, name: 'Unknown Country'),
    );
    return country.name;
  } catch (e) {
    debugPrint('Error finding country: $e');
    return 'Unknown Country';
  }
}

String _getStateName(String stateId) {
  if (stateId.isEmpty) return 'Not provided';
  
  // Parse the stateId to integer for comparison
  int? stateIdInt;
  try {
    stateIdInt = int.parse(stateId);
  } catch (e) {
    debugPrint('Error parsing state ID: $e');
    return 'Invalid State ID';
  }
  
  // Find matching state by ID
  try {
    final state = states.firstWhere(
      (state) => state.id == stateIdInt,
      orElse: () => StateModel(id: 0, countryId: 0, stateName: 'Unknown State'),
    );
    return state.stateName;  // Using stateName property
  } catch (e) {
    debugPrint('Error finding state: $e');
    return 'Unknown State';
  }
}
}





















// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:ems/models/user_detail.dart';
// // import 'package:ems/models/edit_user_details.dart';
// import 'package:ems/screens/AMS/home/edit_profile_information.dart';

// class ProfileInformationWidget extends StatelessWidget {
//   final UserDetail userDetail;
//   final Function? onRefresh;
//   static const String baseImageUrl = 'https://extratech.extratechweb.com';
  
//   const ProfileInformationWidget({
//     super.key,
//     required this.userDetail,
//     this.onRefresh,
//   });


//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           _buildProfileHeader(),
//           _buildTimeSlotInfo(),
//           _buildActionButtons(context),
//           _buildPersonalInformation(),
//           _buildResidentialInformation(),
//           _buildEmergencyContact(),
//         ],
//       ),
//     );
//   }

//   Widget _buildProfileHeader() {
//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 30,
//             backgroundImage: NetworkImage(
//               userDetail.image.startsWith('http') 
//                   ? userDetail.image
//                   : '$baseImageUrl/${userDetail.image.replaceAll(RegExp('^/'), '')}',
//             ),
//             onBackgroundImageError: (exception, stackTrace) {
//               debugPrint('Error loading profile image: $exception');
//             },
//             child: userDetail.image.isEmpty
//                 ? const Icon(Icons.person, size: 30, color: Colors.white)
//                 : null,
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   userDetail.name,
//                   style: GoogleFonts.poppins(
//                     fontSize: 18,
//                     fontWeight: FontWeight.w600,
//                     color: const Color(0xFF111213),
//                   ),
//                 ),
//                 Text(
//                   userDetail.etId,
//                   style: GoogleFonts.poppins(
//                     fontSize: 14,
//                     color: const Color(0xFFA1A1A1),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTimeSlotInfo() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Expanded(
//             flex: 1,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   '[${userDetail.batchOtherName}]',
//                   style: GoogleFonts.poppins(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w500,
//                     color: const Color(0xFF111213),
//                   ),
//                   softWrap: true,
//                 ),
//               ],
//             ),
//           ),
          
//           Expanded(
//             flex: 1,
//             child: Container(
//               alignment: Alignment.topRight,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.end,
//                 children: [
//                   Text(
//                     'Start | Added On',
//                     style: GoogleFonts.poppins(
//                       fontSize: 14,
//                       fontWeight: FontWeight.w500,
//                       color: const Color(0xFF111213),
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     userDetail.commencementDate,
//                     style: GoogleFonts.poppins(
//                       fontSize: 14,
//                       color: const Color(0xFFA1A1A1),
//                     ),
//                     softWrap: true,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildActionButtons(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Expanded(
//             child: ElevatedButton.icon(
//               onPressed: () {
//                 // Download Profile functionality to be implemented
//               },
//               icon: const Icon(Icons.download, color: Color(0xFF205EB5)),
//               label: Text(
//                 'Download Profile',
//                 style: GoogleFonts.poppins(color: const Color(0xFF205EB5)),
//               ),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.white,
//                 side: const BorderSide(color: Color(0xFF205EB5)),
//                 padding: const EdgeInsets.symmetric(vertical: 12),
//               ),
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: ElevatedButton.icon(
//               onPressed: () {
//                 // Convert UserDetail to EditUserDetail before navigation
//                 // final editUserDetail = _convertToEditUserDetail(userDetail);
                
//                 // Navigate to the EditProfileScreen
//                 Navigator.push(
//                   context, 
//                   MaterialPageRoute(
//                     builder: (context) => EditProfileScreen(),
//                   ),
//                 ).then((result) {
//                   if (result == true) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(content: Text('Profile updated successfully')),
//                     );
                    
//                     if (onRefresh != null) {
//                       onRefresh!();
//                     }
//                   }
//                 });
//               },
//               icon: const Icon(Icons.edit, color: Color(0xFF205EB5)),
//               label: Text(
//                 'Edit',
//                 style: GoogleFonts.poppins(color: const Color(0xFF205EB5)),
//               ),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.white,
//                 side: const BorderSide(color: Color(0xFF205EB5)),
//                 padding: const EdgeInsets.symmetric(vertical: 12),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildPersonalInformation() {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0xFFA1A1A1).withOpacity(0.25),
//             spreadRadius: 1,
//             blurRadius: 3,
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildSectionHeader('General Information'),
//           _buildSubHeader('Personal Details'),
//           _buildInfoRow(Icons.person, 'Name', userDetail.name),
//           _buildInfoRow(
//             Icons.person_outline, 
//             'Gender', 
//             userDetail.gender == '1' ? 'Male' : userDetail.gender == '2' ? 'Female' : 'Other'
//           ),
//           _buildInfoRow(Icons.phone, 'Phone', userDetail.mobileNo),
//           _buildInfoRow(Icons.email, 'Email', userDetail.email),
//           _buildInfoRow(Icons.calendar_today, 'Date of Birth', userDetail.dob),
//           _buildInfoRow(Icons.flag, 'Birth Country', _getCountryName(userDetail.countryOfBirth)),
//           _buildInfoRow(Icons.location_city, 'State', _getStateName(userDetail.birthStateId)),
//           _buildInfoRow(Icons.home, 'Home Country Address', userDetail.birthResidentialAddress),
//           // Removed highestEducation row since it's not available in UserDetail
//         ],
//       ),
//     );
//   }

//   Widget _buildResidentialInformation() {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0xFFA1A1A1).withOpacity(0.25),
//             spreadRadius: 1,
//             blurRadius: 3,
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildSectionHeader('Residency Information'),
//           _buildSubHeader('Current Address and Visa Details'),
//           _buildInfoRow(
//             Icons.location_on, 
//             'Australian Permanent Resident', 
//             userDetail.isAusPermanentResident == '1' ? 'Yes' : 'No'
//           ),
//           _buildInfoRow(
//             Icons.public, 
//             'Current Country of Living', 
//             _getCountryName(userDetail.countryOfLiving)
//           ),
//           _buildInfoRow(
//             Icons.location_city, 
//             'Current State', 
//             _getStateName(userDetail.currentStateId)
//           ),
//           _buildInfoRow(Icons.home, 'Residential Address', userDetail.residentialAddress),
//           _buildInfoRow(Icons.local_post_office, 'Postal Code', userDetail.postCode),
//           _buildInfoRow(Icons.card_travel, 'Visa Type', userDetail.visaType),
//           _buildInfoRow(Icons.badge, 'Passport Number', userDetail.passportNumber),
//           _buildInfoRow(Icons.event, 'Passport Expiry Date', userDetail.passportExpiryDate),
//         ],
//       ),
//     );
//   }

//   Widget _buildEmergencyContact() {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0xFFA1A1A1).withOpacity(0.25),
//             spreadRadius: 1,
//             blurRadius: 3,
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _buildSectionHeader('Emergency Contact'),
//           _buildSubHeader('Emergency contact of student'),
//           _buildInfoRow(Icons.person, 'Full Name', userDetail.eContactName),
//           _buildInfoRow(Icons.family_restroom, 'Relation to Student', userDetail.relation),
//           _buildInfoRow(Icons.phone, 'Contact No', userDetail.eContactNo),
//         ],
//       ),
//     );
//   }

//   Widget _buildSectionHeader(String title) {
//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Text(
//         title,
//         style: GoogleFonts.poppins(
//           fontSize: 18,
//           fontWeight: FontWeight.bold,
//           color: const Color(0xFF111213)
//         ),
//       ),
//     );
//   }

//   Widget _buildSubHeader(String title) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(horizontal: 8),
//       child: Text(
//         title,
//         style: GoogleFonts.poppins(
//           fontSize: 14,
//           color: const Color(0xFF205EB5),
//           fontWeight: FontWeight.w500,
//         ),
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
//       child: Row(
//         children: [
//           Icon(
//             icon,
//             color: const Color(0xFF205EB5),
//             size: 24,
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: GoogleFonts.poppins(
//                     fontSize: 14,
//                     color: const Color(0xFFA1A1A1),
//                   ),
//                 ),
//                 const SizedBox(height: 1),
//                 Text(
//                   value.isNotEmpty ? value : 'Not provided',
//                   style: GoogleFonts.poppins(
//                     fontSize: 16,
//                     fontWeight: FontWeight.w500,
//                     color: const Color(0xFF111213)
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // Helper methods to convert IDs to names
//   String _getCountryName(String countryId) {
//     Map<String, String> countryMap = {
//       '157': 'Nepal',
//       '239': 'Australia',
//       '103': 'India',
//       '234': 'United States',
//       '235': 'United Kingdom',
//     };
//     return countryMap[countryId] ?? 'Unknown Country';
//   }

//   String _getStateName(String stateId) {
//     Map<String, String> stateMap = {
//       '3': 'Bagmati',
//       '20': 'New South Wales',
//       '21': 'Victoria',
//       '22': 'Queensland',
//       '23': 'Western Australia',
//     };
//     return stateMap[stateId] ?? 'Unknown State';
//   }
// }














