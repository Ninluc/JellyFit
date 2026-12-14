import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jellyfit/main.dart';

void useMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('starts on the sample track list', (tester) async {
    useMobileViewport(tester);
    await tester.pumpWidget(const JellyFitApp());

    expect(find.text('Your music'), findsOneWidget);
    expect(find.text('4 example tracks'), findsOneWidget);
    expect(find.text('SAMPLE DATA'), findsOneWidget);
    expect(find.text('Back In Black'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
  });

  testWidgets('header navigates between track list and settings', (
    tester,
  ) async {
    useMobileViewport(tester);
    await tester.pumpWidget(const JellyFitApp());

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Jellyfin'), findsOneWidget);
    expect(find.text('EXAMPLE SETTINGS'), findsOneWidget);
    expect(find.text('https://jellyfin.example'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('500 tracks (example)'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('500 tracks (example)'), findsOneWidget);

    await tester.tap(find.byTooltip('Track list'));
    await tester.pumpAndSettle();

    expect(find.text('Your music'), findsOneWidget);
  });

  testWidgets('mini-player opens the now-playing preview', (tester) async {
    useMobileViewport(tester);
    await tester.pumpWidget(const JellyFitApp());

    await tester.tap(find.byKey(const ValueKey('open-now-playing')));
    await tester.pumpAndSettle();

    expect(find.text('ARTWORK PREVIEW'), findsOneWidget);
    expect(find.text('Highway to Hell'), findsOneWidget);
    expect(find.text('PREVIEW'), findsOneWidget);
    expect(find.byTooltip('Demo pause control'), findsOneWidget);
    expect(find.byTooltip('Track list'), findsOneWidget);
  });

  testWidgets('player controls clearly remain demo-only', (tester) async {
    useMobileViewport(tester);
    await tester.pumpWidget(const JellyFitApp());
    await tester.tap(find.byKey(const ValueKey('open-now-playing')));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Demo pause control'));
    await tester.pumpAndSettle();

    expect(
      find.text('Demo control only — audio playback is not connected.'),
      findsOneWidget,
    );
  });
}
