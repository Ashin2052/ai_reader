import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/database/database.dart';
import '../models/highlight.dart';
import '../repositories/highlight_repository.dart';

final highlightRepositoryProvider = Provider<HighlightRepository>(
  (ref) => HighlightRepository(isar),
);

final allHighlightsProvider = FutureProvider.autoDispose<List<Highlight>>((
  ref,
) {
  return ref.watch(highlightRepositoryProvider).getAll();
});
