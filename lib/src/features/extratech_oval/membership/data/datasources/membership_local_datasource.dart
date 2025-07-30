// lib/src/features/extratech_oval/membership/data/datasources/membership_local_datasource.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/membership_model.dart';
import '../models/membership_type_model.dart';
import '../../domain/entities/membership_type_entity.dart';

abstract class MembershipLocalDataSource {
  Future<MembershipModel?> getCachedMembershipDetails();
  Future<void> cacheMembershipDetails(MembershipModel membership);
  Future<List<MembershipTypeEntity>?> getCachedMembershipTypes();
  Future<void> cacheMembershipTypes(List<MembershipTypeModel> types);
  Future<String?> getCachedSignatureUrl();
  Future<void> cacheSignatureUrl(String url);
  Future<void> clearCache();
}

class MembershipLocalDataSourceImpl implements MembershipLocalDataSource {
  static const String _membershipKey = 'cached_membership_details';
  static const String _membershipTypesKey = 'cached_membership_types';
  static const String _signatureUrlKey = 'cached_signature_url';
  static const String _cacheTimestampKey = 'membership_cache_timestamp';
  
  // Cache validity duration (1 hour)
  static const Duration _cacheValidity = Duration(hours: 1);

  @override
  Future<MembershipModel?> getCachedMembershipDetails() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Check cache validity
      final timestampString = prefs.getString(_cacheTimestampKey);
      if (timestampString != null) {
        final timestamp = DateTime.parse(timestampString);
        final now = DateTime.now();
        if (now.difference(timestamp) > _cacheValidity) {
          // Cache expired, clear it
          await _clearExpiredCache(prefs);
          return null;
        }
      }
      
      final membershipJson = prefs.getString(_membershipKey);
      if (membershipJson != null) {
        final Map<String, dynamic> membershipMap = json.decode(membershipJson);
        return MembershipModel.fromJson(membershipMap);
      }
      return null;
    } catch (e) {
      print('Error getting cached membership: $e');
      return null;
    }
  }

  @override
  Future<void> cacheMembershipDetails(MembershipModel membership) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final membershipJson = json.encode(membership.toJson());
      await prefs.setString(_membershipKey, membershipJson);
      await prefs.setString(_cacheTimestampKey, DateTime.now().toIso8601String());
      print('✅ Membership details cached successfully');
    } catch (e) {
      print('Error caching membership: $e');
    }
  }

  @override
  Future<List<MembershipTypeEntity>?> getCachedMembershipTypes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final typesJson = prefs.getString(_membershipTypesKey);
      if (typesJson != null) {
        final List<dynamic> typesList = json.decode(typesJson);
        return typesList
            .map((json) => MembershipTypeModel.fromJson(json))
            .cast<MembershipTypeEntity>()
            .toList();
      }
      return null;
    } catch (e) {
      print('Error getting cached membership types: $e');
      return null;
    }
  }

  @override
  Future<void> cacheMembershipTypes(List<MembershipTypeModel> types) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final typesJson = json.encode(types.map((type) => type.toJson()).toList());
      await prefs.setString(_membershipTypesKey, typesJson);
      print('✅ Membership types cached successfully');
    } catch (e) {
      print('Error caching membership types: $e');
    }
  }

  @override
  Future<String?> getCachedSignatureUrl() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_signatureUrlKey);
    } catch (e) {
      print('Error getting cached signature URL: $e');
      return null;
    }
  }

  @override
  Future<void> cacheSignatureUrl(String url) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_signatureUrlKey, url);
      print('✅ Signature URL cached successfully');
    } catch (e) {
      print('Error caching signature URL: $e');
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_membershipKey);
      await prefs.remove(_membershipTypesKey);
      await prefs.remove(_signatureUrlKey);
      await prefs.remove(_cacheTimestampKey);
      print('✅ Membership cache cleared successfully');
    } catch (e) {
      print('Error clearing cache: $e');
    }
  }

  Future<void> _clearExpiredCache(SharedPreferences prefs) async {
    try {
      await prefs.remove(_membershipKey);
      await prefs.remove(_membershipTypesKey);
      await prefs.remove(_cacheTimestampKey);
      print('🧹 Expired cache cleared');
    } catch (e) {
      print('Error clearing expired cache: $e');
    }
  }
}


















// // data/datasources/membership_local_datasource.dart
// import 'dart:convert';
// import '../models/membership_model.dart';
// import '../models/membership_type_model.dart';
// import 'package:ems/src/core/constants/cache_keys.dart';
// import 'package:ems/src/core/services/secure_storage_service.dart';

// abstract class MembershipLocalDataSource {
//   Future<MembershipModel?> getCachedMembershipDetails();
//   Future<void> cacheMembershipDetails(MembershipModel membership);
//   Future<List<MembershipTypeModel>?> getCachedMembershipTypes();
//   Future<void> cacheMembershipTypes(List<MembershipTypeModel> types);
//   Future<String?> getCachedSignatureUrl();
//   Future<void> cacheSignatureUrl(String url);
// }

// class MembershipLocalDataSourceImpl implements MembershipLocalDataSource {
//   @override
//   Future<MembershipModel?> getCachedMembershipDetails() async {
//     try {
//       final cachedDataString = await SecureStorageService.getValue(CacheKeys.membershipData);
//       if (cachedDataString != null) {
//         final cachedData = json.decode(cachedDataString);
//         return MembershipModel.fromJson(cachedData);
//       }
//       return null;
//     } catch (e) {
//       return null;
//     }
//   }

//   @override
//   Future<void> cacheMembershipDetails(MembershipModel membership) async {
//     try {
//       await SecureStorageService.saveValue(
//         CacheKeys.membershipData,
//         json.encode(membership.toJson()),
//       );
//     } catch (e) {
//       // Silent error - caching is non-critical
//     }
//   }

//   @override
//   Future<List<MembershipTypeModel>?> getCachedMembershipTypes() async {
//     try {
//       final cachedTypesString = await SecureStorageService.getValue(CacheKeys.membershipTypes);
//       if (cachedTypesString != null) {
//         final List<dynamic> typesData = json.decode(cachedTypesString);
//         return typesData.map((item) => MembershipTypeModel.fromJson(item)).toList();
//       }
//       return null;
//     } catch (e) {
//       return null;
//     }
//   }

//   @override
//   Future<void> cacheMembershipTypes(List<MembershipTypeModel> types) async {
//     try {
//       await SecureStorageService.saveValue(
//         CacheKeys.membershipTypes,
//         json.encode(types.map((type) => type.toJson()).toList()),
//       );
//     } catch (e) {
//       // Silent error - caching is non-critical
//     }
//   }

//   @override
//   Future<String?> getCachedSignatureUrl() async {
//     try {
//       return await SecureStorageService.getValue(CacheKeys.signatureImage);
//     } catch (e) {
//       return null;
//     }
//   }

//   @override
//   Future<void> cacheSignatureUrl(String url) async {
//     try {
//       await SecureStorageService.saveValue(CacheKeys.signatureImage, url);
//     } catch (e) {
//       // Silent error - caching is non-critical
//     }
//   }
// }