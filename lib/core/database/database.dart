import 'dart:io';

import 'package:flutter/services.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../models/book.dart';
import '../../models/bookmark.dart';
import '../../models/conversation.dart';
import '../../models/highlight.dart';
import '../../models/note.dart';
import '../../models/reading_progress.dart';
import '../../models/reading_statistic.dart';
import '../../models/summary.dart';

late Isar isar;
bool _isDatabaseInitialized = false;

Future<void> initDatabase() async {
  if (_isDatabaseInitialized) return;

  final directory = await _databaseDirectory();
  isar = await Isar.open([
    BookSchema,
    ReadingProgressSchema,
    NoteSchema,
    HighlightSchema,
    BookmarkSchema,
    ConversationSchema,
    SummarySchema,
    ReadingStatisticSchema,
  ], directory: directory.path);
  _isDatabaseInitialized = true;
}

Future<Directory> _databaseDirectory() async {
  try {
    return await getApplicationDocumentsDirectory();
  } on MissingPluginException {
    // Flutter widget tests do not register the path_provider platform plugin.
    return Directory.systemTemp;
  }
}
