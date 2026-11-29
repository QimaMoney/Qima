import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/book_account.dart';
import 'package:qima/models/book_entry.dart';
import 'package:qima/models/reconciliation.dart';
import 'package:qima/services/book_db/book_database.dart';
import 'package:qima/services/book_db/db_records.dart';
import 'package:qima/services/book_store.dart';
import 'package:qima/services/sync/sync_engine.dart';
import 'package:qima/services/sync/sync_report.dart';
import 'package:qima/services/sync/sync_transport.dart';
import 'package:qima/services/sync/sync_wire.dart';
import 'package:qima/services/synced_store.dart';

import 'memory_sync_transport.dart';
import 'sync_support.dart';

int _format(String body) => (jsonDecode(body) as Map<String, dynamic>)['v'] as int;

Record<BalanceSnapshot> _snap(String id, int ms) =>
    rec(BalanceSnapshot(id: id, accountId: 'bank', date: DateTime(2026, 4, 2), amount: 1000), ms);

void main() {
  late Directory root;
  late MemorySyncTransport remote;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('qima_wire_format');
    remote = MemorySyncTransport();
  });

  tearDown(() async {
    await BookDatabase.closeAll();
    BookDatabase.executorOverride = null;
    await root.delete(recursive: true);
  });

  SyncEngine engine(Device d, {required bool snapshots, int reads = SyncWire.version}) => SyncEngine(
        remote: 'main',
        transport: remote,
        database: () async => d.db,
        readsFormat: reads,
        collections: [
          SyncCollection<BookAccount>.of(book.accounts, accountRows()),
          SyncCollection<BookEntry>.of(book.entries, entryRows()),
          if (snapshots) SyncCollection<BalanceSnapshot>.of(book.snapshots, DocumentRecords<BalanceSnapshot>(collection: BookStore.snapshotsKey, filePath: 'x', itemFromJson: BalanceSnapshot.fromJson, prefer: book.snapshots.prefer)),
        ],
      );

  Future<void> putSnapshot(Device d, Record<BalanceSnapshot> r) async {
    final rows = DocumentRecords<BalanceSnapshot>(collection: BookStore.snapshotsKey, filePath: 'x', itemFromJson: BalanceSnapshot.fromJson, prefer: book.snapshots.prefer);
    await rows.prepareIn(d.db);
    await d.db.transaction(() => rows.writeIn(d.db, [r]));
  }

  test('the format of a body is the oldest that carries it, and the same ops give the same text', () {
    const ref = SyncBatchRef(writer: 'w', device: 'a', prev: 0, last: 1);
    final old = [SyncOp('ledger.entries', rec(spend('s1', 100), 1).toJson())];
    final withSnapshot = [...old, SyncOp(BookStore.snapshotsKey, _snap('b1', 2).toJson())];
    expect(_format(SyncBatch(ref, old).body), 1);
    expect(_format(SyncBatch(ref, withSnapshot).body), 2);
    expect(SyncBatch(ref, withSnapshot).body, SyncBatch(ref, withSnapshot).body);
    // Format 1 as it was written before: the envelope, the gzip of the same JSON.
    final text = SyncBatch(ref, old).body;
    expect(text, startsWith('{"v":1,"z":"gzip","data":'));
    expect(SyncWire.decode(text, reads: 1)['ops'], hasLength(1));

    const snapRef = SyncSnapshotRef(writer: 'w', device: 'a', seq: 3);
    expect(_format(SyncSnapshot(snapRef, const {'a': 1}, old).body), 1);
    expect(_format(SyncSnapshot(snapRef, const {'a': 1}, withSnapshot).body), 2);
    expect(_format(SyncSnapshot(snapRef, const {'a': 1}, const []).body), 1);
    // A body of format 2 is refused by a build that reads format 1.
    expect(() => SyncBatch.read(ref, SyncBatch(ref, withSnapshot).body, reads: 1), throwsA(isA<SyncNewerVersion>()));
  });

  test('an older build meets a checked balance: newer version, not damage, nothing of the batch applied; it catches up once it updates', () async {
    final newDevice = await Device.open(root, 'new', remote);
    final oldDevice = await Device.open(root, 'old', remote);
    final fresh = engine(newDevice, snapshots: true);
    final stale = engine(oldDevice, snapshots: false, reads: 1);

    // Before any checked balance, both sides sync as ever, in format 1.
    await newDevice.putEntry(rec(spend('s1', 100), 1));
    await fresh.sync();
    expect(remote.batches.values.map(_format).toSet(), {1});
    expect((await stale.sync()).pull.applied, 1);

    // A balance is saved with another change: that batch is format 2.
    await newDevice.putEntry(rec(spend('s2', 200), 2));
    await putSnapshot(newDevice, _snap('b1', 3));
    await fresh.sync();
    expect(remote.batches.values.map(_format).toSet(), {1, 2});

    final round = await stale.sync();
    expect(round.pull.needsUpdate, isTrue);
    expect(round.pull.problems.map((p) => p.kind), [SyncProblemKind.newerVersion]);
    expect(round.pull.applied, 0);
    expect((await oldDevice.storedEntries()).map((r) => r.item.id), ['s1'], reason: 'nothing of the newer batch is taken');

    // The update arrives: the same remote, an engine that has the collection.
    final updated = engine(oldDevice, snapshots: true);
    final caught = await updated.sync();
    expect(caught.pull.problems, isEmpty);
    expect((await oldDevice.storedEntries()).map((r) => r.item.id).toSet(), {'s1', 's2'});
  });

  test('this build meeting a collection it does not have reports a newer version, a damaged record still unreadable', () async {
    final a = await Device.open(root, 'a', remote);
    final b = await Device.open(root, 'b', remote);
    await putSnapshot(a, _snap('b1', 1));
    await engine(a, snapshots: true).sync();

    final round = await engine(b, snapshots: false).sync();
    expect(round.pull.problems.map((p) => p.kind), [SyncProblemKind.newerVersion]);
    expect(round.pull.applied, 0);

    // A record of a collection it has, but broken, is damage.
    final c = await Device.open(root, 'c', remote);
    final broken = MemorySyncTransport();
    const ref = SyncBatchRef(writer: 'w', device: 'x', prev: 0, last: 1);
    await broken.append(ref, SyncBatch(ref, [const SyncOp('ledger.entries', {'item': 'not a record'})]).body);
    final other = SyncEngine(
      remote: 'main',
      transport: broken,
      database: () async => c.db,
      collections: [SyncCollection<BookEntry>.of(book.entries, entryRows())],
    );
    expect((await other.sync()).pull.problems.map((p) => p.kind), [SyncProblemKind.unreadable]);
  });
}
