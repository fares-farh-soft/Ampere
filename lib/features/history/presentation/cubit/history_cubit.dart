import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/history_repository.dart';
import '../../domain/history_entry.dart';

enum HistoryStatus { loading, ready, failure }

class HistoryState extends Equatable {
  const HistoryState({
    this.status = HistoryStatus.loading,
    this.entries = const [],
  });

  final HistoryStatus status;

  /// Oldest first.
  final List<HistoryEntry> entries;

  @override
  List<Object?> get props => [status, entries];
}

class HistoryCubit extends Cubit<HistoryState> {
  HistoryCubit(this._repository) : super(const HistoryState());

  final HistoryRepository _repository;

  Future<void> load() => _run(_repository.load);

  Future<void> save(HistoryEntry entry) => _run(() => _repository.save(entry));

  Future<void> delete(String id) => _run(() => _repository.delete(id));

  Future<void> _run(Future<List<HistoryEntry>> Function() action) async {
    try {
      final entries = await action();
      if (isClosed) return;
      emit(HistoryState(status: HistoryStatus.ready, entries: entries));
    } on Object {
      if (isClosed) return;
      emit(HistoryState(status: HistoryStatus.failure, entries: state.entries));
    }
  }
}
