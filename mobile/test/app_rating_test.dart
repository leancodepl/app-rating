import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:leancode_app_rating/leancode_app_rating.dart';
import 'package:leancode_app_rating/src/data/contracts/contracts.dart';
import 'package:leancode_app_rating/src/widgets/common/feedback_text_field.dart';
import 'package:leancode_contracts/leancode_contracts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockCqrs() extends Mock implements Cqrs;

void main() {
  late MockCqrs cqrs;
  late AppRating appRating;

  setUpAll(() {
    registerFallbackValue(
      SubmitAppRating(
        rating: 0,
        additionalComment: null,
        platform: PlatformDTO.android,
        systemVersion: '',
        appVersion: '',
        metadata: const {},
      ),
    );
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    cqrs = MockCqrs();
    when(() => cqrs.run(any())).thenAnswer((_) async => const CommandSuccess());
    appRating = AppRating(cqrs: cqrs, appleStoreId: '1', appVersion: '1.2.3');
  });

  Future<void> pumpAndOpen(
    WidgetTester tester,
    void Function(BuildContext context) open,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppRatingLocalizations.localizationsDelegates,
        supportedLocales: AppRatingLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => open(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  List<SubmitAppRating> submittedRatings() =>
      verify(() => cqrs.run(captureAny())).captured.cast<SubmitAppRating>();

  Future<void> tapStar(WidgetTester tester, int rating) async {
    // The stars have no size until their images load, so they can't be tapped.
    await tester.runAsync(() async {
      for (final star in find.byType(Image).evaluate()) {
        await precacheImage((star.widget as Image).image, star);
      }
    });
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Image).at(rating - 1));
    await tester.pumpAndSettle();
  }

  group('showStarDialog', () {
    testWidgets('submits a low rating with a comment', (tester) async {
      await pumpAndOpen(tester, appRating.showStarDialog);
      expect(find.text('Rate us'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      await tapStar(tester, 3);
      await tester.enterText(find.byType(TextField), 'Too slow');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      final command = submittedRatings().single;
      expect(command.rating, 3);
      expect(command.additionalComment, 'Too slow');
      expect(command.appVersion, '1.2.3');
      expect(find.text('Thank you!'), findsOneWidget);
    });

    testWidgets('does not ask for a comment on five stars', (tester) async {
      await pumpAndOpen(tester, appRating.showStarDialog);

      await tapStar(tester, 5);

      expect(find.byType(TextField), findsNothing);
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      expect(submittedRatings().single.rating, 5);
    });

    testWidgets('closes without submitting when dismissed', (tester) async {
      await pumpAndOpen(tester, appRating.showStarDialog);

      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();

      expect(find.text('Rate us'), findsNothing);
      verifyNever(() => cqrs.run(any()));
    });
  });

  testWidgets('shows the comment label only while the field is focused', (
    tester,
  ) async {
    await pumpAndOpen(tester, appRating.showSingleAnswerDialog);
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();

    double labelOpacity() => tester
        .widget<AnimatedOpacity>(
          find
              .descendant(
                of: find.byType(FeedbackTextField),
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        )
        .opacity;

    expect(labelOpacity(), 0);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(labelOpacity(), 1);
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    expect(labelOpacity(), 0);
  });

  group('showSingleAnswerDialog', () {
    testWidgets('asks for a comment on No and submits it', (tester) async {
      await pumpAndOpen(tester, appRating.showSingleAnswerDialog);

      await tester.tap(find.text('No'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Too slow');
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();

      final command = submittedRatings().single;
      expect(command.rating, 1);
      expect(command.additionalComment, 'Too slow');
      expect(find.text('Help us improve'), findsNothing);
    });

    testWidgets('closes without submitting on Remind me later', (tester) async {
      await pumpAndOpen(tester, appRating.showSingleAnswerDialog);

      await tester.tap(find.text('Remind me later'));
      await tester.pumpAndSettle();

      expect(find.text('Are you enjoying this app?'), findsNothing);
      verifyNever(() => cqrs.run(any()));
    });
  });
}
