// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:ems/services/Extratech_oval/general_membership_card.dart';
// import 'dart:convert';

// /// Provider that fetches and holds the raw general membership data
// final generalMembershipDataProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
//   return await GeneralMembershipService.getMembershipData();
// });

// /// Provider for general membership card (extracted from the raw data)
// final generalMembershipCardProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((ref) {
//   final dataAsyncValue = ref.watch(generalMembershipDataProvider);
  
//   return dataAsyncValue.when(
//     data: (data) {
//       if (data.containsKey('membershipCard') && data['membershipCard'] != null) {
//         final card = Map<String, dynamic>.from(data['membershipCard']);
        
//         // Important: Add QR code to card data if available
//         if (data.containsKey('qr_code')) {
//           card['qr_code'] = data['qr_code'];
//         }
        
//         // Also add membership card status
//         if (data.containsKey('membershipCardStatus')) {
//           card['membershipCardStatus'] = data['membershipCardStatus'];
//         }
        
//         return card;
//       }
//       return null;
//     },
//     loading: () => null,
//     error: (_, __) => null,
//   );
// });

// /// Provider for general membership types list
// final generalMembershipTypesProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) {
//   final dataAsyncValue = ref.watch(generalMembershipDataProvider);
  
//   return dataAsyncValue.when(
//     data: (data) {
//       if (data.containsKey('membershipTypes')) {
//         return List<Map<String, dynamic>>.from(
//           data['membershipTypes'].map((item) => Map<String, dynamic>.from(item))
//         );
//       }
//       return [];
//     },
//     loading: () => [],
//     error: (_, __) => [],
//   );
// });

// /// Provider for the QR code data
// final generalQrCodeProvider = Provider.autoDispose<String?>((ref) {
//   final dataAsyncValue = ref.watch(generalMembershipDataProvider);
  
//   return dataAsyncValue.whenData((data) {
//     if (data.containsKey('qr_code')) {
//       return data['qr_code'] as String?;
//     }
//     return null;
//   }).value;
// });

// // Local state for the card display
// final generalCardSvgContentProvider = StateProvider.autoDispose<String?>((ref) {
//   final qrCode = ref.watch(generalQrCodeProvider);
  
//   if (qrCode != null && qrCode.startsWith('data:image/svg+xml;base64,')) {
//     try {
//       final base64String = qrCode.split('base64,')[1].trim();
//       final bytes = base64Decode(base64String);
//       final svgString = utf8.decode(bytes);
      
//       // Basic validation
//       if (svgString.contains('<svg') && svgString.contains('</svg>')) {
//         return svgString;
//       }
//     } catch (e) {
//       // Handle error silently to avoid provider crashes
//     }
//   }
  
//   return null;
// });