import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/services/ai_service.dart';
import 'package:mobile/services/storage_service.dart';
import 'package:mobile/providers/browser_provider.dart';
import 'package:mobile/providers/tutor_provider.dart';
import 'package:mobile/providers/library_provider.dart';
import 'package:mobile/providers/settings_provider.dart';
import 'package:mobile/screens/home_browser_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('AppTheme configures Swiss721 font, OLED dark, and plain white light palettes', () {
    expect(AppTheme.fontFamily, 'Swiss721');
    expect(AppTheme.darkTheme.scaffoldBackgroundColor, const Color(0xFF000000));
    expect(AppTheme.lightTheme.scaffoldBackgroundColor, const Color(0xFFFFFFFF));

    expect(BrowserPalette.dark.canvas, const Color(0xFF000000));
    expect(BrowserPalette.dark.fg, const Color(0xFFFFFFFF));

    expect(BrowserPalette.light.canvas, const Color(0xFFFFFFFF));
    expect(BrowserPalette.light.card, const Color(0xFFFFFFFF));
    expect(BrowserPalette.light.fg, const Color(0xFF000000));
  });

  testWidgets('EduAiApp smoke test with demo mode indicators and theme toggle',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final storageService = StorageService();
    final aiService = AiService(demoDelay: Duration.zero);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsProvider(storageService)),
          ChangeNotifierProvider(create: (_) => BrowserProvider(storageService)),
          ChangeNotifierProvider(create: (_) => TutorProvider(aiService)),
          ChangeNotifierProvider(create: (_) => LibraryProvider(storageService)),
        ],
        child: Builder(
          builder: (context) {
            final themeMode = context.watch<SettingsProvider>().themeMode;
            return MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeMode,
              home: const HomeBrowserScreen(),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Search Grid title and Demo Mode elements render
    expect(find.text('Where to learn?'), findsOneWidget);
    expect(find.text('Tutor · Demo'), findsOneWidget);
    expect(find.text('DEMO STUDY LESSONS (OFFLINE READY)'), findsOneWidget);

    // Toggle from OLED Dark mode to Plain White Light mode via TabStripBar button
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
  });
}
