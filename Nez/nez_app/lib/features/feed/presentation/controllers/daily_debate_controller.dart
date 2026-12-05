import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../shared/services/api_client.dart';
import '../../data/feed_provider.dart';

class DailyDebateState {
  DailyDebateState({
    this.userVote,
  });

  final String? userVote;

  DailyDebateState copyWith({
    String? userVote,
  }) {
    return DailyDebateState(
      userVote: userVote ?? this.userVote,
    );
  }
}

class DailyDebateController extends StateNotifier<DailyDebateState> {
  DailyDebateController(this._dio, this._divideId, String? initialVote) 
      : super(DailyDebateState(userVote: initialVote));
      
  final Dio _dio;
  final int _divideId;

  Future<bool> vote(String side) async {
    if (state.userVote != null) {
      return false;
    }
    state = state.copyWith(userVote: side);
    await _submitVote(side);
    return true;
  }

  Future<void> changeVote(String newSide) async {
    final oldVote = state.userVote;
    if (oldVote == null || oldVote == newSide) return;
    
    state = state.copyWith(userVote: newSide);
    await _submitVote(newSide);
  }
  
  Future<void> _submitVote(String side) async {
    if (_divideId == 0) return;
    try {
      await _dio.post('/feed/divide/$_divideId/vote', data: {'stance': side});
    } catch (e) {
      // In a real app we'd handle error UI. For now it's optimistic.
    }
  }
}

final dailyDebateControllerProvider =
    StateNotifierProvider.autoDispose<DailyDebateController, DailyDebateState>(
      (ref) {
        final client = ref.watch(apiClientProvider).client;
        final divideAsync = ref.watch(dailyDivideProvider);
        
        final initialVote = divideAsync.valueOrNull?.userStance;
        final divideId = divideAsync.valueOrNull?.id ?? 0;
        
        return DailyDebateController(client, divideId, initialVote);
      },
    );
