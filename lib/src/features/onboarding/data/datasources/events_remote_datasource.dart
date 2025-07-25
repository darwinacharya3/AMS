// File: lib/src/features/onboarding/data/datasources/events_remote_datasource.dart

// import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../../../data/models/event_model.dart';

/// Abstract class defining the contract for events remote data source
/// This ensures we can easily switch between mock and real API implementations
abstract class EventsRemoteDataSource {
  /// Fetch all cricket matches from the API
  Future<List<EventModel>> fetchCricketMatches();
  
  /// Fetch only scheduled/upcoming matches
  Future<List<EventModel>> fetchScheduledMatches();
  
  /// Fetch currently live matches
  Future<List<EventModel>> fetchCurrentMatches();
  
  /// Fetch future matches (beyond current day)
  Future<List<EventModel>> fetchFutureMatches();
}

/// Implementation of EventsRemoteDataSource that will connect to real API
/// Currently returns dummy data but has all the API integration structure ready
class EventsRemoteDataSourceImpl implements EventsRemoteDataSource {
  final http.Client _client;
  final String _baseUrl;
  
  // API timeout configuration
  static const Duration _timeout = Duration(seconds: 30);
  
  EventsRemoteDataSourceImpl({
    required http.Client client,
    required String baseUrl,
  })  : _client = client,
        _baseUrl = baseUrl;

  /// Common headers for all API requests
  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        // Add authentication headers here when ready
        // 'Authorization': 'Bearer $token',
      };

  @override
  Future<List<EventModel>> fetchCricketMatches() async {
    try {
      // TODO: Replace with actual API call when backend is ready
      // Final API endpoint will be: '$_baseUrl/api/cricket-matches'
      
      // Simulate API delay for realistic testing
      await Future.delayed(const Duration(milliseconds: 500));
      
      /* 
      // Uncomment this when API is ready:
      final response = await _client
          .get(
            Uri.parse('$_baseUrl/api/cricket-matches'),
            headers: _headers,
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final List<dynamic> jsonData = responseData['data'] ?? responseData;
        return jsonData.map((json) => EventModel.fromJson(json)).toList();
      } else {
        throw Exception('API Error: ${response.statusCode} - ${response.reasonPhrase}');
      }
      */
      
      // For now, return dummy data
      return EventModel.getDummyEvents();
      
    } catch (e) {
      // Log error for debugging
      print('Error fetching cricket matches: $e');
      
      // Return dummy data as fallback
      // In production, you might want to throw the error instead
      return EventModel.getDummyEvents();
    }
  }

  @override
  Future<List<EventModel>> fetchScheduledMatches() async {
    try {
      // TODO: Replace with actual API call when backend is ready
      // Final API endpoint will be: '$_baseUrl/api/cricket-matches/scheduled'
      
      await Future.delayed(const Duration(milliseconds: 300));
      
      /*
      // Uncomment this when API is ready:
      final response = await _client
          .get(
            Uri.parse('$_baseUrl/api/cricket-matches/scheduled'),
            headers: _headers,
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final List<dynamic> jsonData = responseData['data'] ?? responseData;
        return jsonData.map((json) => EventModel.fromJson(json)).toList();
      } else {
        throw Exception('API Error: ${response.statusCode} - ${response.reasonPhrase}');
      }
      */
      
      // Filter dummy events to show only scheduled ones
      final allEvents = EventModel.getDummyEvents();
      return allEvents.where((event) => event.status == 'Upcoming').toList();
      
    } catch (e) {
      print('Error fetching scheduled matches: $e');
      return EventModel.getDummyEvents().where((event) => event.status == 'Upcoming').toList();
    }
  }

  @override
  Future<List<EventModel>> fetchCurrentMatches() async {
    try {
      // TODO: Replace with actual API call when backend is ready
      // Final API endpoint will be: '$_baseUrl/api/cricket-matches/current'
      
      await Future.delayed(const Duration(milliseconds: 200));
      
      /*
      // Uncomment this when API is ready:
      final response = await _client
          .get(
            Uri.parse('$_baseUrl/api/cricket-matches/current'),
            headers: _headers,
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final List<dynamic> jsonData = responseData['data'] ?? responseData;
        return jsonData.map((json) => EventModel.fromJson(json)).toList();
      } else {
        throw Exception('API Error: ${response.statusCode} - ${response.reasonPhrase}');
      }
      */
      
      // Filter dummy events to show only live ones
      final allEvents = EventModel.getDummyEvents();
      return allEvents.where((event) => event.isLive).toList();
      
    } catch (e) {
      print('Error fetching current matches: $e');
      return EventModel.getDummyEvents().where((event) => event.isLive).toList();
    }
  }

  @override
  Future<List<EventModel>> fetchFutureMatches() async {
    try {
      // TODO: Replace with actual API call when backend is ready
      // Final API endpoint will be: '$_baseUrl/api/cricket-matches/future'
      
      await Future.delayed(const Duration(milliseconds: 400));
      
      /*
      // Uncomment this when API is ready:
      final response = await _client
          .get(
            Uri.parse('$_baseUrl/api/cricket-matches/future'),
            headers: _headers,
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        final List<dynamic> jsonData = responseData['data'] ?? responseData;
        return jsonData.map((json) => EventModel.fromJson(json)).toList();
      } else {
        throw Exception('API Error: ${response.statusCode} - ${response.reasonPhrase}');
      }
      */
      
      // Filter dummy events to show only future ones (beyond today)
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final allEvents = EventModel.getDummyEvents();
      return allEvents.where((event) => event.eventDate.isAfter(tomorrow)).toList();
      
    } catch (e) {
      print('Error fetching future matches: $e');
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      return EventModel.getDummyEvents().where((event) => event.eventDate.isAfter(tomorrow)).toList();
    }
  }
}

/// Mock implementation for testing purposes
/// Use this during development when you don't want network delays
class EventsRemoteDataSourceMock implements EventsRemoteDataSource {
  @override
  Future<List<EventModel>> fetchCricketMatches() async {
    // Simulate very fast response for testing
    await Future.delayed(const Duration(milliseconds: 100));
    return EventModel.getDummyEvents();
  }

  @override
  Future<List<EventModel>> fetchScheduledMatches() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return EventModel.getDummyEvents().where((event) => event.status == 'Upcoming').toList();
  }

  @override
  Future<List<EventModel>> fetchCurrentMatches() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return EventModel.getDummyEvents().where((event) => event.isLive).toList();
  }

  @override
  Future<List<EventModel>> fetchFutureMatches() async {
    await Future.delayed(const Duration(milliseconds: 50));
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return EventModel.getDummyEvents().where((event) => event.eventDate.isAfter(tomorrow)).toList();
  }
}













// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import '../../../../../../data/models/event_model.dart';

// abstract class EventsRemoteDataSource {
//   Future<List<EventModel>> fetchCricketMatches();
//   Future<List<EventModel>> fetchScheduledMatches();
//   Future<List<EventModel>> fetchCurrentMatches();
//   Future<List<EventModel>> fetchFutureMatches();
// }

// class EventsRemoteDataSourceImpl implements EventsRemoteDataSource {
//   final http.Client _client;
//   final String _baseUrl;

//   EventsRemoteDataSourceImpl({
//     required http.Client client,
//     required String baseUrl,
//   })  : _client = client,
//         _baseUrl = baseUrl;

//   @override
//   Future<List<EventModel>> fetchCricketMatches() async {
//     try {
//       final response = await _client.get(
//         Uri.parse('$_baseUrl/api/cricket-matches'),
//         headers: {'Content-Type': 'application/json'},
//       );

//       if (response.statusCode == 200) {
//         final List<dynamic> jsonData = json.decode(response.body);
//         return jsonData.map((json) => EventModel.fromJson(json)).toList();
//       } else {
//         throw Exception('Failed to load cricket matches: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Network error: $e');
//     }
//   }

//   @override
//   Future<List<EventModel>> fetchScheduledMatches() async {
//     try {
//       final response = await _client.get(
//         Uri.parse('$_baseUrl/api/cricket-matches/scheduled'),
//         headers: {'Content-Type': 'application/json'},
//       );

//       if (response.statusCode == 200) {
//         final List<dynamic> jsonData = json.decode(response.body);
//         return jsonData.map((json) => EventModel.fromJson(json)).toList();
//       } else {
//         throw Exception('Failed to load scheduled matches: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Network error: $e');
//     }
//   }

//   @override
//   Future<List<EventModel>> fetchCurrentMatches() async {
//     try {
//       final response = await _client.get(
//         Uri.parse('$_baseUrl/api/cricket-matches/current'),
//         headers: {'Content-Type': 'application/json'},
//       );

//       if (response.statusCode == 200) {
//         final List<dynamic> jsonData = json.decode(response.body);
//         return jsonData.map((json) => EventModel.fromJson(json)).toList();
//       } else {
//         throw Exception('Failed to load current matches: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Network error: $e');
//     }
//   }

//   @override 
//   Future<List<EventModel>> fetchFutureMatches() async {
//     try {
//       final response = await _client.get(
//         Uri.parse('$_baseUrl/api/cricket-matches/future'),
//         headers: {'Content-Type': 'application/json'},
//       );

//       if (response.statusCode == 200) {
//         final List<dynamic> jsonData = json.decode(response.body);
//         return jsonData.map((json) => EventModel.fromJson(json)).toList();
//       } else {
//         throw Exception('Failed to load future matches: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception('Network error: $e');
//     }
//   }
// }