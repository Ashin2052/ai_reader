import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ReadMode { light, dark, sepia }

class ReadModeNotifier extends Notifier<ReadMode> {
  @override
  ReadMode build() => ReadMode.light;

  void setMode(ReadMode mode) => state = mode;
}

final readModeProvider = NotifierProvider<ReadModeNotifier, ReadMode>(
  ReadModeNotifier.new,
);
