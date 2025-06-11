import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ems/services/AMS/logo_signature_services.dart';

// Service provider
final settingsServiceProvider = Provider((ref) => SettingsService());

// Card UI state providers
final cardSvgContentProvider = StateProvider.autoDispose<String?>((ref) => null);
final cardMembershipTypeProvider = StateProvider.autoDispose<String?>((ref) => 'Member');
final cardLogoImageBytesProvider = StateProvider.autoDispose<Uint8List?>((ref) => null);
final memberIconBytesProvider = StateProvider.autoDispose<Uint8List?>((ref) => null);
final emailIconBytesProvider = StateProvider.autoDispose<Uint8List?>((ref) => null);
final isDownloadingProvider = StateProvider.autoDispose<bool>((ref) => false);

// Signature provider with async loader
final signatureImageProvider = FutureProvider.autoDispose((ref) async {
  final settingsService = ref.read(settingsServiceProvider);
  return await settingsService.getAssetBySlug('membership-signature');
});

// All settings provider (if needed elsewhere)
final allSettingsProvider = FutureProvider.autoDispose((ref) async {
  final settingsService = ref.read(settingsServiceProvider);
  return await settingsService.getSettings();
});