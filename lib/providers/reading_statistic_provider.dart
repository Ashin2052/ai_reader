import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/reading_statistic.dart';
import '../repositories/reading_statistic_repository.dart';
import '../core/database/database.dart';

final readingStatisticRepositoryProvider = Provider<ReadingStatisticRepository>((ref) {
  return ReadingStatisticRepository(isar);
});

final allReadingStatisticsProvider = FutureProvider<List<ReadingStatistic>>((ref) async {
  final repo = ref.watch(readingStatisticRepositoryProvider);
  return await repo.getAllStatistics();
});
