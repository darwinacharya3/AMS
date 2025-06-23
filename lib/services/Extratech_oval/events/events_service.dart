// import 'package:flutter/material.dart';
import 'package:ems/models/events/event_model.dart';

// Abstract interface for event services
abstract class EventsService {
  Future<List<BannerSlide>> getBannerSlides();
  Future<List<Event>> getAllEvents();
  Future<List<Event>> getEventsByCategory(String category);
}

// Mock implementation for development
class MockEventsService implements EventsService {
  @override
  Future<List<BannerSlide>> getBannerSlides() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));
    
    return [
      BannerSlide(
        id: '1',
        imageUrl: 'assets/images/Slider.png',
        redirectUrl: null,
      ),
      // Add more mock slides as needed
    ];
  }

  @override
  Future<List<Event>> getAllEvents() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 1000));
    
    // Return combined list of all events
 

    return [
      ..._getMockGames(),
      ..._getMockConcerts(),
      ..._getMockWorkshops(),
    ];
  }

  @override
  Future<List<Event>> getEventsByCategory(String category) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 1000));
    
    switch (category.toLowerCase()) {
      case 'games':
        return _getMockGames();
      case 'concerts':
        return _getMockConcerts();
      case 'workshops':
        return _getMockWorkshops();
      default:
        return await getAllEvents();
    }
  }

  // Helper methods to generate mock data
  List<Event> _getMockGames() {
    return [
      Event(
        id: '1',
        title: "Women's U19 Asia Cup Malaysia 2024",
        imageUrl: 'assets/images/cricket1.png',
        date: DateTime(2025, 6, 6),
        time: '10:00 AM',
        location: 'Bayuemas Cricket Oval Klang, Malaysia',
        venue: 'Bayuemas Cricket Oval',
        minPrice: 1000,
        maxPrice: 5000,
        category: 'Games',
      ),
      Event(
        id: '2',
        title: "NPL 2024 (Nepal Premier League)",
        imageUrl: 'assets/images/cricket2.png',
        date: DateTime(2025, 6, 8),
        time: '10:15 AM',
        location: 'Bayuemas Cricket Oval Klang, Malaysia',
        venue: 'Bayuemas Cricket Oval',
        minPrice: 500,
        maxPrice: 2500,
        category: 'Games',
      ),
      // Add more mock game events
    ];
  }

  List<Event> _getMockConcerts() {
    return [
      Event(
        id: '3',
        title: "Summer Music Festival",
        imageUrl: 'assets/images/cricket1.png', // Replace with concert image
        date: DateTime(2025, 7, 15),
        time: '6:00 PM',
        location: 'Central Park, Kathmandu',
        venue: 'Open Air Stage',
        minPrice: 1500,
        maxPrice: 3000,
        category: 'Concerts',
      ),
      // Add more mock concert events
    ];
  }

  List<Event> _getMockWorkshops() {
    return [
      Event(
        id: '4',
        title: "Flutter Development Masterclass",
        imageUrl: 'assets/images/cricket2.png', // Replace with workshop image
        date: DateTime(2025, 6, 20),
        time: '9:00 AM',
        location: 'Tech Hub, Kathmandu',
        venue: 'Conference Hall',
        minPrice: 2000,
        maxPrice: 2000,
        category: 'Workshops',
      ),
      // Add more mock workshop events
    ];
  }
}

/* 
// API Implementation (Commented for future use)
class ApiEventsService implements EventsService {
  final String baseUrl = 'https://api.example.com';
  
  @override
  Future<List<BannerSlide>> getBannerSlides() async {
    final response = await http.get(Uri.parse('$baseUrl/banners'));
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => BannerSlide.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load banner slides');
    }
  }
  
  @override
  Future<List<Event>> getAllEvents() async {
    final response = await http.get(Uri.parse('$baseUrl/events'));
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Event.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load events');
    }
  }
  
  @override
  Future<List<Event>> getEventsByCategory(String category) async {
    final response = await http.get(
      Uri.parse('$baseUrl/events?category=$category')
    );
    
    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((json) => Event.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load $category events');
    }
  }
}
*/

// Service provider
class EventsServiceProvider {
  static EventsService getService() {
    // Return mock service for now
    return MockEventsService();
    
    // When ready for API integration, uncomment:
    // return ApiEventsService();
  }
}