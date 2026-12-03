import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qima/blocs/app_blocs.dart';
import '../helpers/app_blocs.dart';
import 'package:qima/l10n/app_localizations.dart';
import 'package:qima/screens/export_backup_sheet.dart';
import 'package:qima/services/book_store.dart';
import 'package:qima/services/local_file_store.dart';
import 'package:qima/services/preferences.dart';
import 'package:qima/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A book whose migration of the holdings has not finished.
class _UnfinishedBook extends BookStore {
  @override
  Future<Map<String, Object>> ledgerProblems() async => {'migrated.ledger.holdings': StateError('the holdings could not be folded in')};
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('qima_export_backup_sheet_test');
    LocalFileStore.overrideDirectoryForTesting(tempDir);
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  Future<AppBlocs> populatedCubit({BookStore? book}) async {
    final cubit = AppBlocs(bookStore: book);
    final preferences = await Preferences.create();
    cubit.settings.preferences = preferences;
    await cubit.sync.start(preferences);
    cubit.seed(initialized: true);
    return cubit;
  }

  Widget harness(AppBlocs cubit) {
    return MultiBlocProvider(
      providers: cubit.providers,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: buildTheme(Brightness.dark),
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => ExportBackupSheet.show(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
  }

  Future<AppLocalizations> l10n() => AppLocalizations.delegate.load(const Locale('en'));

  testWidgets('the "Save or share…" button is enabled with no password protection', (tester) async {
    final cubit = await populatedCubit();
    await tester.pumpWidget(harness(cubit));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final strings = await l10n();
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNotNull);
    expect(find.text(strings.backupExportSheetAction), findsOneWidget);
  });

  testWidgets('while the earlier holdings are not in the book, nothing is written and the sheet says why', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final cubit = await populatedCubit(book: _UnfinishedBook());
    await tester.pumpWidget(harness(cubit));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final strings = await l10n();
    await tester.runAsync(() => tester.tap(find.text(strings.backupExportSheetAction)));
    // The backup reads real files: wait for its answer, however long the
    // machine takes, not for a fixed time.
    for (var i = 0; i < 100 && find.text(strings.backupErrorHoldingsUnreadable).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }
    expect(find.text(strings.backupErrorHoldingsUnreadable), findsOneWidget);
    expect(find.text(strings.backupExportSheetFailed), findsNothing);
    expect(find.text(strings.backupExportSheetAction), findsOneWidget, reason: 'the sheet stays open');
    expect(cubit.sync.backupService.lastBackupAt, isNull);
  });

  testWidgets('unprotected warning note is shown when password protection is off', (tester) async {
    final cubit = await populatedCubit();
    await tester.pumpWidget(harness(cubit));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final strings = await l10n();
    expect(find.text(strings.backupExportSheetUnprotectedWarning), findsOneWidget);
  });

  testWidgets('turning on password protection reveals password fields and disables the button', (tester) async {
    final cubit = await populatedCubit();
    await tester.pumpWidget(harness(cubit));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    final strings = await l10n();
    expect(find.text(strings.backupExportSheetPasswordLabel), findsOneWidget);
    expect(find.text(strings.backupExportSheetPasswordConfirmLabel), findsOneWidget);
    expect(find.text(strings.backupExportSheetUnprotectedWarning), findsNothing);

    // Empty password: button must be disabled until a valid password is entered.
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('a password shorter than 8 characters shows an error and keeps the button disabled', (tester) async {
    final cubit = await populatedCubit();
    await tester.pumpWidget(harness(cubit));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'short');
    await tester.pump();

    final strings = await l10n();
    expect(find.text(strings.backupExportSheetPasswordTooShort), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('mismatched password/confirm shows an error and keeps the button disabled', (tester) async {
    final cubit = await populatedCubit();
    await tester.pumpWidget(harness(cubit));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'longenough1');
    await tester.enterText(fields.at(1), 'longenough2');
    await tester.pump();

    final strings = await l10n();
    expect(find.text(strings.backupExportSheetPasswordMismatch), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('a valid matching password of at least 8 characters enables the button', (tester) async {
    final cubit = await populatedCubit();
    await tester.pumpWidget(harness(cubit));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'longenough1');
    await tester.enterText(fields.at(1), 'longenough1');
    await tester.pump();

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNotNull);
  });
}
