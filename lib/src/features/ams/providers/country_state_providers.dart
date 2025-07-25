import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ems/services/edit_profile_service.dart';
import 'package:ems/src/features/ams/application/edit_profile_provider.dart';

// Country state notifier for safe state updates
class SelectedCountryNotifier extends StateNotifier<String> {
  SelectedCountryNotifier() : super('');
  
  void setCountry(String countryId) {
    if (countryId.isEmpty) return;
    debugPrint('Setting selected country to: $countryId');
    state = countryId;
  }
}

// State notifier for selected birth state
class SelectedBirthStateNotifier extends StateNotifier<String> {
  SelectedBirthStateNotifier() : super('');
  
  void setState(String stateId) {
    if (stateId.isEmpty) return;
    debugPrint('Setting selected birth state to: $stateId');
    state = stateId;
  }
}

// State notifier for selected current state
class SelectedCurrentStateNotifier extends StateNotifier<String> {
  SelectedCurrentStateNotifier() : super('');
  
  void setState(String stateId) {
    if (stateId.isEmpty) return;
    debugPrint('Setting selected current state to: $stateId');
    state = stateId;
  }
}

// Provider for birth country (separate from residence country)
final birthCountryProvider = StateProvider<String>((ref) => '');

// Provider for country and state data
final countryStateProvider = FutureProvider<CountryStateResponse>((ref) async {
  final profileService = ref.watch(profileServiceProvider);
  
  debugPrint('Fetching country-state data...');
  
  try {
    // Fetch countries and states from the API
    final response = await profileService.getCountryStateList();
    
    // Log what we received
    final countryCount = response.countries.length;
    final countryWithStatesCount = response.statesByCountry.length;
    
    debugPrint('Received $countryCount countries from API');
    debugPrint('Received state mappings for $countryWithStatesCount countries');
    
    return response;
  } catch (e, stackTrace) {
    // Using stackTrace in debug print to provide more context
    debugPrint('Error fetching country-state data: $e');
    debugPrint('Stack trace: $stackTrace');
    // Rethrow to let AsyncValue handle the error state
    throw e;
  }
});

// Provider for selected country for residence
final selectedCountryNotifierProvider = StateNotifierProvider<SelectedCountryNotifier, String>((ref) {
  return SelectedCountryNotifier();
});

// Provider for selected birth state
final selectedBirthStateProvider = StateNotifierProvider<SelectedBirthStateNotifier, String>((ref) {
  return SelectedBirthStateNotifier();
});

// Provider for selected current state
final selectedCurrentStateProvider = StateNotifierProvider<SelectedCurrentStateNotifier, String>((ref) {
  return SelectedCurrentStateNotifier();
});

// Provider for states based on selected country (for birthplace)
final birthStatesProvider = Provider<Map<String, String>>((ref) {
  final countryStateDataAsyncValue = ref.watch(countryStateProvider);
  final birthCountry = ref.watch(birthCountryProvider);
  
  return countryStateDataAsyncValue.when(
    data: (data) {
      if (birthCountry.isEmpty || !data.statesByCountry.containsKey(birthCountry)) {
        return {};
      }
      return data.statesByCountry[birthCountry] ?? {};
    },
    loading: () => {}, // Empty map while loading
    error: (error, stackTrace) {
      // Using stackTrace in debug print
      debugPrint('Error in birthStatesProvider: $error');
      debugPrint('Stack trace: $stackTrace');
      return {}; // Empty map on error
    },
  );
});

// Provider for states based on selected country for residence
final currentStatesProvider = Provider<Map<String, String>>((ref) {
  final countryStateDataAsyncValue = ref.watch(countryStateProvider);
  final selectedCountry = ref.watch(selectedCountryNotifierProvider);
  
  return countryStateDataAsyncValue.when(
    data: (data) {
      // Return states for the selected country, or empty map if no country selected
      // or if no states exist for the selected country
      if (selectedCountry.isEmpty || !data.statesByCountry.containsKey(selectedCountry)) {
        return {};
      }
      return data.statesByCountry[selectedCountry] ?? {};
    },
    loading: () => {}, // Empty map while loading
    error: (error, stackTrace) {
      // Using stackTrace in debug print
      debugPrint('Error in currentStatesProvider: $error');
      debugPrint('Stack trace: $stackTrace');
      return {}; // Empty map on error
    },
  );
});

// Static education levels provider
final educationLevelsProvider = Provider<List<String>>((ref) {
  // Return static education levels
  return [
    'SLC/SEE',
    'High School',
    'Bachelor\'s Degree',
    'Master\'s Degree',
    'Ph.D',
    'Diploma',
    'Certificate',
    'Other',
  ];
});

// Static visa types provider (not editable by students)
final visaTypesProvider = Provider<List<String>>((ref) {
  // Return static visa types
  return [
    'Student',
    'Tourist',
    'Business',
    'Work',
    'Permanent Resident',
    'None',
  ];
});