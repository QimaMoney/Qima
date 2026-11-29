import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/book_entry.dart';
import 'package:qima/models/reconciliation.dart';
import 'package:qima/services/book_db/book_database.dart';
import 'package:qima/services/book_store.dart';
import 'package:qima/services/local_file_store.dart';

import '../sync/sync_support.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('qima_snapshots_upgrade');
    LocalFileStore.overrideDirectoryForTesting(dir);
  });

  tearDown(() async {
    await BookDatabase.closeAll();
    await dir.delete(recursive: true);
  });

  test('a book made before checked balances opens as it was, keeps the same schema, and takes balances as rows of its own collection', () async {
    // The book of this build before checked balances: accounts and entries
    // only, in a database at the schema version it still has.
    final before = BookStore();
    await before.loadAccounts();
    await before.accounts.upsert(account('acct.bank', 'Bank'));
    await before.entries.upsert(spend('s1', 100).copyWith(business: true, doubts: const {EntryDoubt.sign}));
    var db = await BookDatabase.open();
    final version = (await db.customSelect('PRAGMA user_version').getSingle()).data.values.first;
    final tables = {for (final r in await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'table'").get()) r.data['name'] as String};
    expect(await db.customSelect("SELECT 1 FROM documents WHERE collection = 'ledger.snapshots'").get(), isEmpty);
    await BookDatabase.closeAll();

    // The new build: nothing to migrate, the checked balances start empty.
    final after = BookStore();
    expect(await after.snapshots.load(), isEmpty);
    expect((await after.entries.load()).single.business, isTrue);
    expect((await after.entries.load()).single.doubts, {EntryDoubt.sign});
    await after.snapshots.upsert(BalanceSnapshot(id: 'b1', accountId: 'acct.bank', date: DateTime(2026, 4, 2), amount: 4200));
    await BookDatabase.closeAll();

    db = await BookDatabase.open();
    expect((await db.customSelect('PRAGMA user_version').getSingle()).data.values.first, version);
    expect({for (final r in await db.customSelect("SELECT name FROM sqlite_master WHERE type = 'table'").get()) r.data['name'] as String}, tables);
    expect((await db.customSelect("SELECT id FROM documents WHERE collection = 'ledger.snapshots'").get()).map((r) => r.data['id']), ['b1']);
    expect((await db.customSelect("SELECT count(*) AS n FROM changes WHERE collection = 'ledger.snapshots' AND op = 'put'").getSingle()).data['n'], 1);
    expect((await BookStore().snapshots.load()).single.amount, 4200);
    // The entry's new keys are in the row's own record, not lost.
    final extra = (await db.customSelect("SELECT extra FROM entries WHERE id = 's1'").getSingle()).data['extra'] as String;
    expect(extra, allOf(contains('business'), contains('ask')));
  });
}
