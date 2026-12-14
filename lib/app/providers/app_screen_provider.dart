import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_screen.dart';

final appScreenProvider = NotifierProvider<AppScreenNotifier, AppScreen>(
  AppScreenNotifier.new,
);

class AppScreenNotifier extends Notifier<AppScreen> {
  @override
  AppScreen build() => AppScreen.library;

  void show(AppScreen screen) {
    state = screen;
  }
}
