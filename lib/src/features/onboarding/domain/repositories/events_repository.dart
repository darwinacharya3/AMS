import '../../../../../../data/models/event_model.dart';

abstract class EventsRepository {
  Future<List<EventModel>> getCricketMatches();
  Future<List<EventModel>> getScheduledMatches();
  Future<List<EventModel>> getCurrentMatches();
  Future<List<EventModel>> getFutureMatches();
}