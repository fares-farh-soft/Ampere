import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:Ampere/features/history/data/history_repository.dart';
import 'package:Ampere/features/history/domain/history_entry.dart';
import 'package:Ampere/features/history/presentation/cubit/history_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _jan = HistoryEntry(year: 2026, month: 1, kwh: 120, totalPiasters: 9000);
const _feb = HistoryEntry(year: 2026, month: 2, kwh: 180, totalPiasters: 15000);
const _dec25 =
    HistoryEntry(year: 2025, month: 12, kwh: 90, totalPiasters: 6000);

class _InMemoryHistoryRepository implements HistoryRepository {
  _InMemoryHistoryRepository({this.fail = false});

  final bool fail;
  final List<HistoryEntry> _items = [];

  @override
  Future<List<HistoryEntry>> load() async {
    if (fail) throw StateError('boom');
    return List.of(_items);
  }

  @override
  Future<List<HistoryEntry>> save(HistoryEntry entry) async {
    _items
      ..removeWhere((e) => e.id == entry.id)
      ..add(entry);
    return List.of(_items);
  }

  @override
  Future<List<HistoryEntry>> delete(String id) async {
    _items.removeWhere((e) => e.id == id);
    return List.of(_items);
  }
}

void main() {
  group('HistoryEntry', () {
    test('id is zero padded and sortKey is chronological', () {
      expect(_jan.id, '2026-01');
      expect(_dec25.sortKey, lessThan(_jan.sortKey));
    });

    test('survives a JSON round trip', () {
      expect(HistoryEntry.fromJson(_feb.toJson()), _feb);
    });

    test('rejects an invalid month', () {
      expect(
        () => HistoryEntry.fromJson(const {
          'year': 2026,
          'month': 13,
          'kwh': 1,
          'total_piasters': 1,
        }),
        throwsFormatException,
      );
    });
  });

  group('SharedPrefsHistoryRepository', () {
    late SharedPrefsHistoryRepository repository;

    Future<void> init([Map<String, Object> initial = const {}]) async {
      SharedPreferences.setMockInitialValues(initial);
      repository = SharedPrefsHistoryRepository(
        await SharedPreferences.getInstance(),
      );
    }

    test('starts empty', () async {
      await init();
      expect(await repository.load(), isEmpty);
    });

    test('saves entries sorted oldest first', () async {
      await init();
      await repository.save(_feb);
      await repository.save(_dec25);
      final result = await repository.save(_jan);
      expect(result, [_dec25, _jan, _feb]);
      expect(await repository.load(), [_dec25, _jan, _feb]);
    });

    test('saving the same month replaces the entry', () async {
      await init();
      await repository.save(_jan);
      const updated =
          HistoryEntry(year: 2026, month: 1, kwh: 300, totalPiasters: 50000);
      final result = await repository.save(updated);
      expect(result, [updated]);
    });

    test('deletes by id', () async {
      await init();
      await repository.save(_jan);
      await repository.save(_feb);
      expect(await repository.delete(_jan.id), [_feb]);
    });

    test('recovers from corrupt stored data', () async {
      await init({SharedPrefsHistoryRepository.storageKey: 'not json'});
      expect(await repository.load(), isEmpty);
    });

    test('skips only the corrupt entries', () async {
      await init({
        SharedPrefsHistoryRepository.storageKey:
            '[{"year":2026,"month":1,"kwh":120,"total_piasters":9000},'
                '{"year":2026,"month":99}]',
      });
      expect(await repository.load(), [_jan]);
    });
  });

  group('HistoryCubit', () {
    blocTest<HistoryCubit, HistoryState>(
      'load emits ready with the stored entries',
      build: () => HistoryCubit(_InMemoryHistoryRepository()),
      act: (cubit) => cubit.load(),
      expect: () => [
        const HistoryState(status: HistoryStatus.ready),
      ],
    );

    blocTest<HistoryCubit, HistoryState>(
      'save then delete updates the list',
      build: () => HistoryCubit(_InMemoryHistoryRepository()),
      act: (cubit) async {
        await cubit.save(_jan);
        await cubit.delete(_jan.id);
      },
      expect: () => [
        const HistoryState(status: HistoryStatus.ready, entries: [_jan]),
        const HistoryState(status: HistoryStatus.ready),
      ],
    );

    blocTest<HistoryCubit, HistoryState>(
      'emits failure when the repository throws',
      build: () => HistoryCubit(_InMemoryHistoryRepository(fail: true)),
      act: (cubit) => cubit.load(),
      expect: () => [
        const HistoryState(status: HistoryStatus.failure),
      ],
    );
  });
}
