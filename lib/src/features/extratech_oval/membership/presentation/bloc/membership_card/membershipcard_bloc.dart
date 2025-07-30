// lib/src/features/extratech_oval/membership/presentation/bloc/membership_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ems/src/core/errors/failures.dart';
import 'package:ems/src/features/extratech_oval/membership/domain/usecases/get_membership_details.dart';
import 'package:ems/src/features/extratech_oval/membership/domain/usecases/download_membership_card.dart' as download_usecase;
import 'package:ems/src/features/extratech_oval/membership/domain/usecases/refresh_membership_data.dart' as refresh_usecase;
import 'package:ems/src/features/extratech_oval/membership/domain/repositories/membership_repository.dart';
import 'package:ems/src/features/extratech_oval/membership/domain/entities/membership_type_entity.dart';
import 'package:ems/src/features/extratech_oval/membership/presentation/bloc/membership_card/membershipcard_event.dart';
import 'package:ems/src/features/extratech_oval/membership/presentation/bloc/membership_card/membershipcard_state.dart';

class MembershipBloc extends Bloc<MembershipEvent, MembershipState> {
  final GetMembershipDetails getMembershipDetails;
  final download_usecase.DownloadMembershipCard downloadMembershipCard;
  final refresh_usecase.RefreshMembershipData refreshMembershipData;
  final MembershipRepository repository;

  // Add a flag to prevent multiple concurrent loads
  bool _isLoadingMembership = false;

  MembershipBloc({
    required this.getMembershipDetails,
    required this.downloadMembershipCard,
    required this.refreshMembershipData,
    required this.repository,
  }) : super(const MembershipInitial()) {
    on<LoadMembershipDetails>(_onLoadMembershipDetails);
    on<RefreshMembershipData>(_onRefreshMembershipData);
    on<DownloadMembershipCard>(_onDownloadMembershipCard);
    on<LoadSignatureImage>(_onLoadSignatureImage);
  }

  Future<void> _onLoadMembershipDetails(
    LoadMembershipDetails event,
    Emitter<MembershipState> emit,
  ) async {
    print('🎯 DEBUG: _onLoadMembershipDetails started');
    
    // Prevent multiple concurrent loads
    if (_isLoadingMembership) {
      print('🎯 DEBUG: Already loading membership, ignoring duplicate request');
      return;
    }
    
    // If already loaded and not an error, don't reload unless forced
    if (state is MembershipLoaded) {
      print('🎯 DEBUG: Membership already loaded, skipping');
      return;
    }
    
    _isLoadingMembership = true;
    
    try {
      if (emit.isDone || isClosed) {
        print('🎯 DEBUG: BLoC is closed or emit is done, returning early');
        return;
      }
      
      emit(const MembershipLoading());
      print('🎯 DEBUG: MembershipLoading state emitted');

      print('🎯 DEBUG: Calling getMembershipDetails...');
      final result = await getMembershipDetails();
      print('🎯 DEBUG: getMembershipDetails completed');
      
      if (emit.isDone || isClosed) {
        print('🎯 DEBUG: BLoC closed after getMembershipDetails, returning');
        return;
      }
      
      await result.fold(
        (failure) async {
          print('🎯 DEBUG: getMembershipDetails failed: ${_getFailureMessage(failure)}');
          if (!emit.isDone && !isClosed) {
            emit(MembershipError(_getFailureMessage(failure)));
          }
        },
        (membership) async {
          print('🎯 DEBUG: Membership loaded successfully');
          print('🎯 DEBUG: Membership ID: ${membership.id}');
          print('🎯 DEBUG: Membership status: ${membership.status}');
          print('🎯 DEBUG: Membership isActive: ${membership.isActive}');
          print('🎯 DEBUG: Membership membershipCardStatus: ${membership.membershipCardStatus}');
          print('🎯 DEBUG: Membership isApproved: ${membership.isApproved}');
          print('🎯 DEBUG: Membership hasActiveCard: ${membership.hasActiveCard}');
          
          await _loadAdditionalDataAndEmit(emit, membership);
        },
      );
    } catch (e, stackTrace) {
      print('🎯 DEBUG: Exception in _onLoadMembershipDetails: $e');
      print('🎯 DEBUG: Stack trace: $stackTrace');
      if (!emit.isDone && !isClosed) {
        emit(MembershipError('Unexpected error: ${e.toString()}'));
      }
    } finally {
      _isLoadingMembership = false;
    }
  }

  Future<void> _loadAdditionalDataAndEmit(
    Emitter<MembershipState> emit,
    dynamic membership,
  ) async {
    try {
      print('🎯 DEBUG: Loading additional data...');
      
      // Load additional data in parallel for better performance
      final List<dynamic> results = await Future.wait([
        repository.getMembershipTypes().then((result) => {'type': 'membershipTypes', 'result': result}),
        repository.getSignatureImageUrl().then((result) => {'type': 'signature', 'result': result}),
      ]);
      
      if (emit.isDone || isClosed) {
        print('🎯 DEBUG: BLoC closed after loading additional data, returning');
        return;
      }
      
      // Process results
      List<MembershipTypeEntity> membershipTypes = [];
      String? signatureUrl;
      
      for (final resultMap in results) {
        final type = resultMap['type'] as String;
        final result = resultMap['result'];
        
        if (type == 'membershipTypes') {
          result.fold(
            (failure) {
              print('🎯 DEBUG: Failed to load membership types: ${_getFailureMessage(failure)}');
            },
            (types) {
              membershipTypes = types as List<MembershipTypeEntity>;
              print('🎯 DEBUG: Membership types loaded: ${types.length} types');
            },
          );
        } else if (type == 'signature') {
          result.fold(
            (failure) {
              print('🎯 DEBUG: Failed to load signature: ${_getFailureMessage(failure)}');
            },
            (url) {
              signatureUrl = url as String;
              print('🎯 DEBUG: Signature URL loaded: $url');
            },
          );
        }
      }
      
      // Final check before emitting
      if (emit.isDone || isClosed) {
        print('🎯 DEBUG: BLoC closed before final emit, returning');
        return;
      }
      
      print('🎯 DEBUG: About to emit MembershipLoaded state');
      print('🎯 DEBUG: Membership types count: ${membershipTypes.length}');
      print('🎯 DEBUG: Signature URL: $signatureUrl');
      
      final loadedState = MembershipLoaded(
        membership: membership,
        membershipTypes: membershipTypes,
        signatureUrl: signatureUrl,
      );
      
      emit(loadedState);
      print('🎯 DEBUG: MembershipLoaded state emitted successfully');
      print('🎯 DEBUG: Current state: ${state.runtimeType}');
      
    } catch (e, stackTrace) {
      print('🎯 DEBUG: Exception in _loadAdditionalDataAndEmit: $e');
      print('🎯 DEBUG: Stack trace: $stackTrace');
      if (!emit.isDone && !isClosed) {
        emit(MembershipError('Failed to load additional data: ${e.toString()}'));
      }
    }
  }

  Future<void> _onRefreshMembershipData(
    RefreshMembershipData event,
    Emitter<MembershipState> emit,
  ) async {
    // Don't prevent refresh even if loading
    _isLoadingMembership = false;
    
    try {
      // Keep current state if available during refresh
      final currentState = state;
      if (currentState is! MembershipLoading) {
        emit(const MembershipLoading());
      }
      
      final result = await refreshMembershipData();
      
      if (emit.isDone || isClosed) return;
      
      await result.fold(
        (failure) async {
          if (!emit.isDone && !isClosed) {
            emit(MembershipError(_getFailureMessage(failure)));
          }
        },
        (membership) async {
          await _loadAdditionalDataAndEmit(emit, membership);
        },
      );
    } catch (e) {
      if (!emit.isDone && !isClosed) {
        emit(MembershipError('Unexpected error during refresh: ${e.toString()}'));
      }
    }
  }

  Future<void> _onDownloadMembershipCard(
    DownloadMembershipCard event,
    Emitter<MembershipState> emit,
  ) async {
    if (state is! MembershipLoaded || emit.isDone || isClosed) return;

    final currentState = state as MembershipLoaded;
    emit(const MembershipDownloading(0.0));

    try {
      final result = await downloadMembershipCard(currentState.membership);
      
      if (emit.isDone || isClosed) return;
      
      result.fold(
        (failure) {
          if (!emit.isDone && !isClosed) {
            emit(MembershipDownloadError(_getFailureMessage(failure)));
            _returnToLoadedState(emit, currentState);
          }
        },
        (message) {
          if (!emit.isDone && !isClosed) {
            emit(MembershipDownloadSuccess(message));
            _returnToLoadedStateWithDelay(emit, currentState);
          }
        },
      );
    } catch (e) {
      if (!emit.isDone && !isClosed) {
        emit(MembershipDownloadError('Download failed: ${e.toString()}'));
        _returnToLoadedState(emit, currentState);
      }
    }
  }

  Future<void> _onLoadSignatureImage(
    LoadSignatureImage event,
    Emitter<MembershipState> emit,
  ) async {
    if (state is! MembershipLoaded || emit.isDone || isClosed) return;

    final currentState = state as MembershipLoaded;
    
    try {
      final result = await repository.getSignatureImageUrl();
      
      if (emit.isDone || isClosed) return;
      
      result.fold(
        (failure) {
          print('Failed to load signature: ${_getFailureMessage(failure)}');
        },
        (signatureUrl) {
          if (!emit.isDone && !isClosed) {
            emit(MembershipLoaded(
              membership: currentState.membership,
              membershipTypes: currentState.membershipTypes,
              signatureUrl: signatureUrl,
            ));
          }
        },
      );
    } catch (e) {
      print('Error loading signature: ${e.toString()}');
    }
  }

  void _returnToLoadedState(Emitter<MembershipState> emit, MembershipLoaded state) {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!emit.isDone && !isClosed) {
        emit(state);
      }
    });
  }

  void _returnToLoadedStateWithDelay(Emitter<MembershipState> emit, MembershipLoaded state) {
    Future.delayed(const Duration(seconds: 2), () {
      if (!emit.isDone && !isClosed) {
        emit(state);
      }
    });
  }

  String _getFailureMessage(Failure failure) {
    switch (failure.runtimeType) {
      case ServerFailure:
        return (failure as ServerFailure).message;
      case NetworkFailure:
        return 'Please check your internet connection and try again';
      case UnauthorizedFailure:
        return 'Authentication required. Please login again.';
      case CacheFailure:
        return (failure as CacheFailure).message;
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }
}