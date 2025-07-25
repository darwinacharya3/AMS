// File: lib/src/features/onboarding/presentation/bloc/welcome_bloc.dart

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/events_repository.dart';
import 'welcome_event.dart';
import 'welcome_state.dart';

/// BLoC that manages the welcome screen state including:
/// - Events data loading and refreshing
/// - Carousel auto-sliding functionality
/// - Page change handling
/// - Error and loading states
class WelcomeBloc extends Bloc<WelcomeEvent, WelcomeState> {
  final EventsRepository _eventsRepository;
  
  // Timer for automatic carousel sliding
  Timer? _carouselTimer;
  
  // Configuration constants
  static const Duration _autoSlideInterval = Duration(seconds: 5); // 5 seconds auto-slide
  static const int _totalCarouselPages = 2; // Total number of carousel pages
  static const Duration _userInteractionPause = Duration(seconds: 3); // Pause after user interaction

  WelcomeBloc({
    required EventsRepository eventsRepository,
  })  : _eventsRepository = eventsRepository,
        super(const WelcomeInitial()) {
    
    // Register event handlers
    on<LoadWelcomeData>(_onLoadWelcomeData);
    on<RefreshEvents>(_onRefreshEvents);
    on<CarouselPageChanged>(_onCarouselPageChanged);
    on<StartCarouselAutoSlide>(_onStartCarouselAutoSlide);
    on<StopCarouselAutoSlide>(_onStopCarouselAutoSlide);
    on<PauseCarouselAutoSlide>(_onPauseCarouselAutoSlide);
  }

  /// Handles initial data loading when the welcome screen is first opened
  Future<void> _onLoadWelcomeData(
    LoadWelcomeData event,
    Emitter<WelcomeState> emit,
  ) async {
    // Show loading state
    emit(const WelcomeLoading());
    
    try {
      // Fetch events from repository (currently returns dummy data)
      final events = await _eventsRepository.getCricketMatches();
      
      // Emit loaded state with initial data
      emit(WelcomeLoaded(
        events: events,
        currentCarouselPage: 0,
        isCarouselAutoSliding: true,
      ));
      
      // Start automatic carousel sliding after successful data load
      add(const StartCarouselAutoSlide());
      
    } catch (error) {
      // Emit error state if data loading fails
      emit(WelcomeError(
        message: 'Failed to load events: ${error.toString()}',
        cachedEvents: [], // No cached events on initial load
      ));
    }
  }

  /// Handles refresh request (pull-to-refresh or retry button)
  Future<void> _onRefreshEvents(
    RefreshEvents event,
    Emitter<WelcomeState> emit,
  ) async {
    // Only refresh if we're in a loaded state
    if (state is WelcomeLoaded) {
      final currentState = state as WelcomeLoaded;
      
      try {
        // Fetch fresh data from repository
        final events = await _eventsRepository.getCricketMatches();
        
        // Update state with new events while preserving carousel state
        emit(currentState.copyWith(events: events));
        
      } catch (error) {
        // If refresh fails, show error but keep cached events
        emit(WelcomeError(
          message: 'Failed to refresh events: ${error.toString()}',
          cachedEvents: currentState.events,
          currentCarouselPage: currentState.currentCarouselPage,
        ));
      }
    }
  }

  /// Handles manual carousel page changes (user swipes)
  void _onCarouselPageChanged(
    CarouselPageChanged event,
    Emitter<WelcomeState> emit,
  ) {
    if (state is WelcomeLoaded) {
      final currentState = state as WelcomeLoaded;
      
      // Update the current page
      emit(currentState.copyWith(currentCarouselPage: event.pageIndex));
      
      // If this was a manual change (not from auto-slide), pause auto-sliding briefly
      if (event.isManualChange) {
        add(const PauseCarouselAutoSlide());
      }
    }
  }

  /// Starts the automatic carousel sliding timer
  void _onStartCarouselAutoSlide(
    StartCarouselAutoSlide event,
    Emitter<WelcomeState> emit,
  ) {
    // Stop any existing timer first
    _stopCarouselTimer();
    
    if (state is WelcomeLoaded) {
      final currentState = state as WelcomeLoaded;
      
      // Update state to indicate auto-sliding is active
      emit(currentState.copyWith(isCarouselAutoSliding: true));
      
      // Start the periodic timer for auto-sliding
      _carouselTimer = Timer.periodic(_autoSlideInterval, (timer) {
        if (state is WelcomeLoaded) {
          final currentState = state as WelcomeLoaded;
          
          // Calculate next page (loop back to 0 after last page)
          final nextPage = (currentState.currentCarouselPage + 1) % _totalCarouselPages;
          
          // Trigger page change (not manual, so auto-slide continues)
          add(CarouselPageChanged(pageIndex: nextPage, isManualChange: false));
        }
      });
    }
  }

  /// Stops the automatic carousel sliding
  void _onStopCarouselAutoSlide(
    StopCarouselAutoSlide event,
    Emitter<WelcomeState> emit,
  ) {
    _stopCarouselTimer();
    
    if (state is WelcomeLoaded) {
      final currentState = state as WelcomeLoaded;
      emit(currentState.copyWith(isCarouselAutoSliding: false));
    }
  }

  /// Temporarily pauses auto-sliding after user interaction
  void _onPauseCarouselAutoSlide(
    PauseCarouselAutoSlide event,
    Emitter<WelcomeState> emit,
  ) {
    // Stop current auto-sliding
    add(const StopCarouselAutoSlide());
    
    // Resume auto-sliding after a pause
    Timer(_userInteractionPause, () {
      if (!isClosed) {
        add(const StartCarouselAutoSlide());
      }
    });
  }

  /// Helper method to stop and dispose of the carousel timer
  void _stopCarouselTimer() {
    _carouselTimer?.cancel();
    _carouselTimer = null;
  }

  /// Clean up resources when BLoC is disposed
  @override
  Future<void> close() {
    _stopCarouselTimer();
    return super.close();
  }
}










// import 'dart:async';
// import 'package:flutter_bloc/flutter_bloc.dart';
// // import '../../../../../../data/models/event_model.dart';
// import '../../domain/repositories/events_repository.dart';
// import 'welcome_event.dart';
// import 'welcome_state.dart';

// class WelcomeBloc extends Bloc<WelcomeEvent, WelcomeState> {
//   final EventsRepository _eventsRepository;
//   Timer? _carouselTimer;
//   static const Duration _autoSlideInterval = Duration(seconds: 5);
//   static const int _totalCarouselPages = 2;

//   WelcomeBloc({
//     required EventsRepository eventsRepository,
//   })  : _eventsRepository = eventsRepository,
//         super(const WelcomeInitial()) {
    
//     on<LoadWelcomeData>(_onLoadWelcomeData);
//     on<RefreshEvents>(_onRefreshEvents);
//     on<CarouselPageChanged>(_onCarouselPageChanged);
//     on<StartCarouselAutoSlide>(_onStartCarouselAutoSlide);
//     on<StopCarouselAutoSlide>(_onStopCarouselAutoSlide);
//   }

//   Future<void> _onLoadWelcomeData(
//     LoadWelcomeData event,
//     Emitter<WelcomeState> emit,
//   ) async {
//     emit(const WelcomeLoading());
    
//     try {
//       final events = await _eventsRepository.getCricketMatches();
//       emit(WelcomeLoaded(
//         events: events,
//         currentCarouselPage: 0,
//         isCarouselAutoSliding: true,
//       ));
      
//       // Start auto-slide after loading
//       add(const StartCarouselAutoSlide());
      
//     } catch (error) {
//       emit(WelcomeError(
//         message: 'Failed to load events: ${error.toString()}',
//         cachedEvents: [],
//       ));
//     }
//   }

//   Future<void> _onRefreshEvents(
//     RefreshEvents event,
//     Emitter<WelcomeState> emit,
//   ) async {
//     if (state is WelcomeLoaded) {
//       final currentState = state as WelcomeLoaded;
      
//       try {
//         final events = await _eventsRepository.getCricketMatches();
//         emit(currentState.copyWith(events: events));
//       } catch (error) {
//         emit(WelcomeError(
//           message: 'Failed to refresh events: ${error.toString()}',
//           cachedEvents: currentState.events,
//           currentCarouselPage: currentState.currentCarouselPage,
//         ));
//       }
//     }
//   }

//   void _onCarouselPageChanged(
//     CarouselPageChanged event,
//     Emitter<WelcomeState> emit,
//   ) {
//     if (state is WelcomeLoaded) {
//       final currentState = state as WelcomeLoaded;
//       emit(currentState.copyWith(currentCarouselPage: event.pageIndex));
//     }
//   }

//   void _onStartCarouselAutoSlide(
//     StartCarouselAutoSlide event,
//     Emitter<WelcomeState> emit,
//   ) {
//     _stopCarouselTimer();
    
//     if (state is WelcomeLoaded) {
//       final currentState = state as WelcomeLoaded;
//       emit(currentState.copyWith(isCarouselAutoSliding: true));
      
//       _carouselTimer = Timer.periodic(_autoSlideInterval, (timer) {
//         if (state is WelcomeLoaded) {
//           final currentState = state as WelcomeLoaded;
//           final nextPage = (currentState.currentCarouselPage + 1) % _totalCarouselPages;
//           add(CarouselPageChanged(pageIndex: nextPage));
//         }
//       });
//     }
//   }

//   void _onStopCarouselAutoSlide(
//     StopCarouselAutoSlide event,
//     Emitter<WelcomeState> emit,
//   ) {
//     _stopCarouselTimer();
    
//     if (state is WelcomeLoaded) {
//       final currentState = state as WelcomeLoaded;
//       emit(currentState.copyWith(isCarouselAutoSliding: false));
//     }
//   }

//   void _stopCarouselTimer() {
//     _carouselTimer?.cancel();
//     _carouselTimer = null;
//   }

//   @override
//   Future<void> close() {
//     _stopCarouselTimer();
//     return super.close();
//   }
// }