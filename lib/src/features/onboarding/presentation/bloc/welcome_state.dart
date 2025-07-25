import 'package:equatable/equatable.dart';
import '../../../../../../data/models/event_model.dart';

abstract class WelcomeState extends Equatable {
  const WelcomeState();

  @override
  List<Object?> get props => [];
}

class WelcomeInitial extends WelcomeState {
  const WelcomeInitial();
}

class WelcomeLoading extends WelcomeState {
  const WelcomeLoading();
}

class WelcomeLoaded extends WelcomeState {
  final List<EventModel> events;
  final int currentCarouselPage;
  final bool isCarouselAutoSliding;

  const WelcomeLoaded({
    required this.events,
    this.currentCarouselPage = 0,
    this.isCarouselAutoSliding = true,
  });

  @override
  List<Object?> get props => [events, currentCarouselPage, isCarouselAutoSliding];

  WelcomeLoaded copyWith({
    List<EventModel>? events,
    int? currentCarouselPage,
    bool? isCarouselAutoSliding,
  }) {
    return WelcomeLoaded(
      events: events ?? this.events,
      currentCarouselPage: currentCarouselPage ?? this.currentCarouselPage,
      isCarouselAutoSliding: isCarouselAutoSliding ?? this.isCarouselAutoSliding,
    );
  }
}

class WelcomeError extends WelcomeState {
  final String message;
  final List<EventModel> cachedEvents;
  final int currentCarouselPage;

  const WelcomeError({
    required this.message,
    this.cachedEvents = const [],
    this.currentCarouselPage = 0,
  });

  @override
  List<Object?> get props => [message, cachedEvents, currentCarouselPage];
}