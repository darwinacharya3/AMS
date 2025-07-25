import '../../domain/repositories/events_repository.dart';
import '../../../../../../data/models/event_model.dart';
import '../datasources/events_remote_datasource.dart';

class EventsRepositoryImpl implements EventsRepository {
  final EventsRemoteDataSource _remoteDataSource;

  EventsRepositoryImpl({
    required EventsRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  @override
  Future<List<EventModel>> getCricketMatches() async {
    try {
      return await _remoteDataSource.fetchCricketMatches();
    } catch (e) {
      // Handle error, maybe return cached data
      throw Exception('Failed to fetch cricket matches: $e');
    }
  }

  @override
  Future<List<EventModel>> getScheduledMatches() async {
    try {
      return await _remoteDataSource.fetchScheduledMatches();
    } catch (e) {
      throw Exception('Failed to fetch scheduled matches: $e');
    }
  }

  @override
  Future<List<EventModel>> getCurrentMatches() async {
    try {
      return await _remoteDataSource.fetchCurrentMatches();
    } catch (e) {
      throw Exception('Failed to fetch current matches: $e');
    }
  }

  @override
  Future<List<EventModel>> getFutureMatches() async {
    try {
      return await _remoteDataSource.fetchFutureMatches();
    } catch (e) {
      throw Exception('Failed to fetch future matches: $e');
    }
  }
}