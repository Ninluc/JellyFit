import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jellyfit/app/jellyfit_app.dart';

void useMobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget buildApp({Locale? locale}) {
  return ProviderScope(child: JellyFitApp(locale: locale));
}

void main() {
  testWidgets('starts on the sample library with movement-friendly controls', (
    tester,
  ) async {
    useMobileViewport(tester);
    await tester.pumpWidget(buildApp());

    expect(find.text('Your music'), findsOneWidget);
    expect(find.text('Sample library · 4 tracks'), findsOneWidget);
    expect(find.text('Highway to Hell'), findsWidgets);

    final pauseButton = tester.getSize(
      find.byKey(const ValueKey('mini-player-pause')),
    );
    expect(pauseButton.width, greaterThanOrEqualTo(88));
    expect(pauseButton.height, greaterThanOrEqualTo(88));

    await tester.tap(find.byTooltip('Pause'));
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('header navigates between library and settings', (tester) async {
    useMobileViewport(tester);
    await tester.pumpWidget(buildApp());

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Jellyfin'), findsOneWidget);
    expect(
      find.text('Enter the full address, including http:// or https://.'),
      findsOneWidget,
    );
    expect(
      find.text('Find or create an API key in Jellyfin Dashboard → API Keys.'),
      findsOneWidget,
    );
    expect(
      find.text(
        'In Jellyfin Dashboard → Users, select your account and copy its user ID.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Music library'));
    await tester.pumpAndSettle();

    expect(find.text('Your music'), findsOneWidget);
  });

  testWidgets('mini-player and song rows open the now-playing screen', (
    tester,
  ) async {
    useMobileViewport(tester);
    await tester.pumpWidget(buildApp());

    await tester.tap(find.byKey(const ValueKey('open-now-playing')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('now-playing-screen')), findsOneWidget);
    expect(find.text('Highway to Hell'), findsOneWidget);
    expect(find.byTooltip('Pause'), findsOneWidget);
    expect(find.byTooltip('Previous track'), findsOneWidget);
    expect(find.byTooltip('Next track'), findsOneWidget);

    await tester.tap(find.byTooltip('Music library'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('song-Back In Black')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('now-playing-screen')), findsOneWidget);
    expect(find.text('Back In Black'), findsOneWidget);
  });

  testWidgets('settings labels and key guidance are localized in French', (
    tester,
  ) async {
    useMobileViewport(tester);
    await tester.pumpWidget(buildApp(locale: const Locale('fr')));
    await tester.tap(find.byTooltip('Paramètres'));
    await tester.pumpAndSettle();

    expect(find.text('Serveur Jellyfin'), findsWidgets);
    expect(
      find.text('Saisissez l’adresse complète, avec http:// ou https://.'),
      findsOneWidget,
    );
    expect(find.textContaining('Tableau de bord Jellyfin'), findsWidgets);
  });
}
