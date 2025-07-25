// File: lib/src/features/onboarding/presentation/bloc/welcome_event.dart

import 'package:equatable/equatable.dart';

/// Base class for all welcome screen events
/// Using Equatable for easy comparison and testing
abstract class WelcomeEvent extends Equatable {
  const WelcomeEvent();

  @override
  List<Object?> get props => [];
}

/// Event triggered when the welcome screen is first loaded
/// This initiates the loading of events data and starts auto-slide
class LoadWelcomeData extends WelcomeEvent {
  const LoadWelcomeData();
}

/// Event triggered when user pulls to refresh or hits retry button
/// This reloads the events data while preserving other state
class RefreshEvents extends WelcomeEvent {
  const RefreshEvents();
}

/// Event triggered when carousel page changes
/// Can be either manual (user swipe) or automatic (timer-based)
class CarouselPageChanged extends WelcomeEvent {
  final int pageIndex;
  final bool isManualChange;
  
  const CarouselPageChanged({
    required this.pageIndex,
    this.isManualChange = true, // Default to manual change
  });
  
  @override
  List<Object?> get props => [pageIndex, isManualChange];
}

/// Event to start automatic carousel sliding
/// This begins the 5-second timer for auto-advancing slides
class StartCarouselAutoSlide extends WelcomeEvent {
  const StartCarouselAutoSlide();
}

/// Event to stop automatic carousel sliding
/// This cancels the auto-slide timer (used when navigating away)
class StopCarouselAutoSlide extends WelcomeEvent {
  const StopCarouselAutoSlide();
}

/// Event to temporarily pause auto-sliding after user interaction
/// This stops auto-slide for a few seconds then resumes automatically
class PauseCarouselAutoSlide extends WelcomeEvent {
  const PauseCarouselAutoSlide();
}

/// Event triggered when user navigates to AMS screen
/// This can be used to pause auto-slide during navigation
class NavigateToAMS extends WelcomeEvent {
  const NavigateToAMS();
}

/// Event triggered when user navigates to Extratech Oval screen
/// This can be used to pause auto-slide during navigation
class NavigateToExtratechOval extends WelcomeEvent {
  const NavigateToExtratechOval();
}

/// Event triggered when app comes back to foreground
/// This can resume auto-sliding if it was paused
class AppResumed extends WelcomeEvent {
  const AppResumed();
}

/// Event triggered when app goes to background
/// This should pause auto-sliding to save battery
class AppPaused extends WelcomeEvent {
  const AppPaused();
}














// import 'package:equatable/equatable.dart';

// abstract class WelcomeEvent extends Equatable {
//   const WelcomeEvent();

//   @override
//   List<Object?> get props => [];
// }

// class LoadWelcomeData extends WelcomeEvent {
//   const LoadWelcomeData();
// }

// class RefreshEvents extends WelcomeEvent {
//   const RefreshEvents();
// }

// class CarouselPageChanged extends WelcomeEvent {
//   final int pageIndex;
  
//   const CarouselPageChanged({required this.pageIndex});
  
//   @override
//   List<Object?> get props => [pageIndex];
// }

// class StartCarouselAutoSlide extends WelcomeEvent {
//   const StartCarouselAutoSlide();
// }

// class StopCarouselAutoSlide extends WelcomeEvent {
//   const StopCarouselAutoSlide();
// }