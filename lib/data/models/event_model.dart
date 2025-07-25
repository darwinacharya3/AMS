// File: lib/data/models/event_model.dart

class EventModel {
  final String id;
  final String title;
  final String venue;
  final DateTime eventDate;
  final String timeRemaining;
  
  EventModel({
    required this.id,
    required this.title,
    required this.venue,
    required this.eventDate,
    required this.timeRemaining,
  });
  
  /// Mock data generation for development purposes
  /// This will be replaced with actual API data once the backend is ready
  static List<EventModel> getDummyEvents() {
    return [
      EventModel(
        id: '1',
        title: "PM Cup Men's National Cricket...",
        venue: "Extratech Oval International Cricket Stadium",
        eventDate: DateTime.now().add(const Duration(days: 2)),
        timeRemaining: "2 Days left",
      ),
      EventModel(
        id: '2',
        title: "Gandaki vs Koshi Men's PM Cup",
        venue: "Friday, 03-12-2081",
        eventDate: DateTime.now().add(const Duration(hours: 8)),
        timeRemaining: "8 Hours left",
      ),
      EventModel(
        id: '3',
        title: "Women's National Cricket Tournament",
        venue: "Extratech Oval International Cricket Stadium",
        eventDate: DateTime.now().add(const Duration(hours: 24)),
        timeRemaining: "1 Day left",
      ),
      EventModel(
        id: '4',
        title: "Youth Cricket Championship",
        venue: "National Sports Complex",
        eventDate: DateTime.now().add(const Duration(hours: 72)),
        timeRemaining: "3 Days left",
      ),
    ];
  }
  
  /// Factory method for API integration
  /// This will be used when the actual API endpoints are ready
  /// Expected API response format:
  /// {
  ///   "id": "string",
  ///   "title": "string", 
  ///   "venue": "string",
  ///   "event_date": "ISO8601 string",
  ///   "time_remaining": "string"
  /// }
  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Untitled Event',
      venue: json['venue']?.toString() ?? 'TBD',
      eventDate: json['event_date'] != null 
          ? DateTime.parse(json['event_date']) 
          : DateTime.now(),
      timeRemaining: json['time_remaining']?.toString() ?? 'TBD',
    );
  }
  
  /// Convert model to JSON for API requests
  /// This will be used when sending data to the backend
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'venue': venue,
      'event_date': eventDate.toIso8601String(),
      'time_remaining': timeRemaining,
    };
  }
  
  /// Helper method to check if event is live/active
  bool get isLive {
    final now = DateTime.now();
    final eventStart = eventDate.subtract(const Duration(hours: 2));
    final eventEnd = eventDate.add(const Duration(hours: 6));
    return now.isAfter(eventStart) && now.isBefore(eventEnd);
  }
  
  /// Helper method to get event status
  String get status {
    final now = DateTime.now();
    if (now.isBefore(eventDate)) {
      return 'Upcoming';
    } else if (isLive) {
      return 'Live';
    } else {
      return 'Completed';
    }
  }
  
  @override
  String toString() {
    return 'EventModel(id: $id, title: $title, venue: $venue, eventDate: $eventDate, timeRemaining: $timeRemaining)';
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EventModel &&
        other.id == id &&
        other.title == title &&
        other.venue == venue &&
        other.eventDate == eventDate &&
        other.timeRemaining == timeRemaining;
  }
  
  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        venue.hashCode ^
        eventDate.hashCode ^
        timeRemaining.hashCode;
  }
}













// class EventModel {
//   final String id;
//   final String title;
//   final String venue;
//   final DateTime eventDate;
//   final String timeRemaining;
  
//   EventModel({
//     required this.id,
//     required this.title,
//     required this.venue,
//     required this.eventDate,
//     required this.timeRemaining,
//   });
  
//   // Mock data generation
//   static List<EventModel> getDummyEvents() {
//     return [
//       EventModel(
//         id: '1',
//         title: "PM Cup Men's National Cricket...",
//         venue: "Extratech Oval International Cricket Stadium",
//         eventDate: DateTime.now().add(Duration(days: 2)),
//         timeRemaining: "2 Days left",
//       ),
//       EventModel(
//         id: '2',
//         title: "Gandaki vs Koshi Men's PM Cup",
//         venue: "Friday, 03-12-2081",
//         eventDate: DateTime.now().add(Duration(hours: 8)),
//         timeRemaining: "8 Hours left",
//       ),
//       EventModel(
//         id: '3',
//         title: "Gandaki vs Koshi Men's PM Cup",
//         venue: "Friday, 03-12-2081",
//         eventDate: DateTime.now().add(Duration(hours: 8)),
//         timeRemaining: "8 Hours left",
//       ),
//     ];
//   }
  
//   // This method will help when we integrate with real API
//   factory EventModel.fromJson(Map<String, dynamic> json) {
//     return EventModel(
//       id: json['id'],
//       title: json['title'],
//       venue: json['venue'],
//       eventDate: DateTime.parse(json['event_date']),
//       timeRemaining: json['time_remaining'] ?? '',
//     );
//   }
  
//   Map<String, dynamic> toJson() {
//     return {
//       'id': id,
//       'title': title,
//       'venue': venue,
//       'event_date': eventDate.toIso8601String(),
//       'time_remaining': timeRemaining,
//     };
//   }
// }