import 'dart:convert';

import 'package:equatable/equatable.dart';

/// On-disk shape of a Qima backup file (spec Phase 6). Versioned so a future
/// format change can still read an older file (or refuse a newer one it
/// doesn't understand) rather than guessing.
///
/// Two payload shapes share this envelope:
/// - Plain: `payload` is [BackupPayload.toJson] directly.
/// - Encrypted: `payload` is [EncryptedPayload.toJson] — the plain payload,
///   AES-256-GCM-encrypted under a key derived from the user's password via
///   PBKDF2-HMAC-SHA256.
class BackupEnvelope extends Equatable {
  static const String formatMagic = 'qima-backup';

  /// Bumped only when the envelope/payload shape changes in a way an older
  /// app couldn't read. [BackupCodec] refuses to import a file whose
  /// [version] is greater than this.
  ///
  /// 2 (v3): holdings are a transaction ledger (`transactions`). A 2.x app
  /// refuses these rather than restoring the lots alone and silently
  /// dropping every sale.
  ///
  /// 3 (v5): the money ledger (`book`). A 4.x app refuses these rather than
  /// restoring the holdings alone and silently dropping every account.
  ///
  /// 4 (v5): trades are entries of the book (`book.entries`, quantity lines and
  /// all); there is no `holdings` or `transactions` list. Files of versions 1
  /// to 3 are still restored.
  static const int currentVersion = 4;

  /// The first version whose payload is the ledger alone (see
  /// [BackupPayload.isLedger]); older files list their trades apart from the
  /// book.
  static const int ledgerVersion = 4;

  final String format;
  final int version;
  final DateTime createdAt;
  final BackupAppInfo app;
  final bool encrypted;

  /// Either a [BackupPayload.toJson] map (plain) or an
  /// [EncryptedPayload.toJson] map (encrypted) — callers branch on
  /// [encrypted] to know which.
  final Map<String, dynamic> payload;

  const BackupEnvelope({
    required this.format,
    required this.version,
    required this.createdAt,
    required this.app,
    required this.encrypted,
    required this.payload,
  });

  Map<String, dynamic> toJson() => {
        'format': format,
        'version': version,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'app': app.toJson(),
        'encrypted': encrypted,
        'payload': payload,
      };

  /// Throws [FormatException] for anything structurally wrong — the caller
  /// (`BackupCodec`) turns that into a typed [BackupError].
  factory BackupEnvelope.fromJson(Map<String, dynamic> json) {
    final format = json['format'];
    if (format is! String || format != formatMagic) {
      throw const FormatException('not a Qima backup file');
    }
    final version = json['version'];
    if (version is! int) {
      throw const FormatException('missing backup version');
    }
    final createdAtRaw = json['createdAt'];
    if (createdAtRaw is! String) {
      throw const FormatException('missing createdAt');
    }
    final createdAt = DateTime.tryParse(createdAtRaw);
    if (createdAt == null) {
      throw const FormatException('invalid createdAt');
    }
    final appJson = json['app'];
    if (appJson is! Map<String, dynamic>) {
      throw const FormatException('missing app info');
    }
    final encrypted = json['encrypted'];
    if (encrypted is! bool) {
      throw const FormatException('missing encrypted flag');
    }
    final payload = json['payload'];
    if (payload is! Map<String, dynamic>) {
      throw const FormatException('missing payload');
    }
    return BackupEnvelope(
      format: format,
      version: version,
      createdAt: createdAt,
      app: BackupAppInfo.fromJson(appJson),
      encrypted: encrypted,
      payload: payload,
    );
  }

  @override
  List<Object?> get props => [format, version, createdAt, app, encrypted, payload];
}

class BackupAppInfo extends Equatable {
  final String version;
  final String build;

  const BackupAppInfo({required this.version, required this.build});

  Map<String, dynamic> toJson() => {'version': version, 'build': build};

  factory BackupAppInfo.fromJson(Map<String, dynamic> json) {
    final version = json['version'];
    final build = json['build'];
    if (version is! String || build is! String) {
      throw const FormatException('invalid app info');
    }
    return BackupAppInfo(version: version, build: build);
  }

  @override
  List<Object?> get props => [version, build];
}

/// Settings included in a backup (spec Phase 6): only the ones that are
/// meaningfully "the user's data" across devices. Deliberately excludes
/// hideBalances, appLockEnabled, deliverAlertsOnThisDevice and alert runtime
/// state — all device-local by design (see `Preferences`).
class BackupSettings extends Equatable {
  final String baseCurrency;
  final String appLanguage;
  final String appearance;
  final String preferredChartRange;
  final int widgetRefreshInterval;

  /// `ZakatSettings.toJson()` (v3). Optional: backups written before zakat
  /// existed have none, and restoring one of those leaves the current zakat
  /// settings untouched.
  final Map<String, dynamic>? zakat;

  /// The inflation country (v5.2), an ISO 3166-1 alpha-3 code, or an empty
  /// string for "follow the base currency". Null in backups written before
  /// it existed: restoring one of those leaves the current choice alone.
  final String? inflationCountry;

  const BackupSettings({
    required this.baseCurrency,
    required this.appLanguage,
    required this.appearance,
    required this.preferredChartRange,
    required this.widgetRefreshInterval,
    this.zakat,
    this.inflationCountry,
  });

  Map<String, dynamic> toJson() => {
        'baseCurrency': baseCurrency,
        'appLanguage': appLanguage,
        'appearance': appearance,
        'preferredChartRange': preferredChartRange,
        'widgetRefreshInterval': widgetRefreshInterval,
        if (zakat != null) 'zakat': zakat,
        if (inflationCountry != null) 'inflationCountry': inflationCountry,
      };

  factory BackupSettings.fromJson(Map<String, dynamic> json) {
    final baseCurrency = json['baseCurrency'];
    final appLanguage = json['appLanguage'];
    final appearance = json['appearance'];
    final preferredChartRange = json['preferredChartRange'];
    final widgetRefreshInterval = json['widgetRefreshInterval'];
    final zakat = json['zakat'];
    final inflationCountry = json['inflationCountry'];
    if (baseCurrency is! String ||
        appLanguage is! String ||
        appearance is! String ||
        preferredChartRange is! String ||
        widgetRefreshInterval is! int) {
      throw const FormatException('invalid settings');
    }
    return BackupSettings(
      baseCurrency: baseCurrency,
      appLanguage: appLanguage,
      appearance: appearance,
      preferredChartRange: preferredChartRange,
      widgetRefreshInterval: widgetRefreshInterval,
      zakat: zakat is Map<String, dynamic> ? zakat : null,
      inflationCountry: inflationCountry is String ? inflationCountry : null,
    );
  }

  @override
  List<Object?> get props => [baseCurrency, appLanguage, appearance, preferredChartRange, widgetRefreshInterval, zakat, inflationCountry];
}

/// The plain (unencrypted) payload contents — raw `SyncedStore` records for
/// every user collection plus [BackupSettings]. Kept as raw
/// `List<Map<String, dynamic>>` (rather than typed `Record<T>` lists) since
/// this model has no generic type parameter to decode against; callers
/// (`BackupService`) do the typed decode/merge via `SyncedStore.importRecords`.
///
/// Two shapes exist. A version-4 payload (what is written now, see
/// [isLedger]) has the book with every trade in it as an entry, and neither
/// [holdings] nor [transactions]. An older one lists the trades apart:
/// [transactions] (version 3), or only the lots in [holdings] (versions 1
/// and 2), with the cash each trade moved as a `holding_trade` entry in
/// [book] when it has one.
class BackupPayload extends Equatable {
  final List<Map<String, dynamic>> watchcards;

  /// Lot records (`holdings.records`) of a version-1 or version-2 file; empty
  /// in a newer one.
  final List<Map<String, dynamic>> holdings;

  /// The trades of a version-3 file. Null in a version-4 file, and in a file
  /// from before the ledger, whose lots are restored as buys instead.
  final List<Map<String, dynamic>>? transactions;
  final List<Map<String, dynamic>> customInstruments;
  final List<Map<String, dynamic>> alerts;
  final BackupSettings settings;

  /// The money ledger: raw records per collection, keyed `accounts`,
  /// `entries`, `recurring`, `settings` and, since checked balances, `snapshots`. Null in a backup written before
  /// it existed; restoring one of those leaves the money entries untouched.
  final Map<String, List<Map<String, dynamic>>>? book;

  const BackupPayload({
    required this.watchcards,
    this.holdings = const [],
    this.transactions,
    required this.customInstruments,
    required this.alerts,
    required this.settings,
    this.book,
  });

  /// Whether this is the version-4 shape: the book holds everything, trades
  /// included, and nothing is listed apart from it.
  bool get isLedger => book != null && transactions == null && holdings.isEmpty;

  Map<String, dynamic> toJson() => {
        'watchcards': watchcards,
        if (holdings.isNotEmpty) 'holdings': holdings,
        if (transactions != null) 'transactions': transactions,
        'customInstruments': customInstruments,
        'alerts': alerts,
        'settings': settings.toJson(),
        if (book != null) 'book': book,
      };

  /// [version] is the envelope's. From [BackupEnvelope.ledgerVersion] on, the
  /// book is required and a `holdings` or `transactions` list is not read;
  /// before it, `holdings` is required, and a file with a book but no
  /// `transactions` is read as having no trades listed apart (so it is not
  /// mistaken for a version-4 file).
  factory BackupPayload.fromJson(Map<String, dynamic> json, {int version = BackupEnvelope.currentVersion}) {
    List<Map<String, dynamic>> listOf(String key) {
      final raw = json[key];
      if (raw is! List) throw FormatException('invalid $key');
      return raw.map((e) {
        if (e is! Map<String, dynamic>) throw FormatException('invalid $key entry');
        return e;
      }).toList();
    }

    final settingsJson = json['settings'];
    if (settingsJson is! Map<String, dynamic>) {
      throw const FormatException('missing settings');
    }

    final book = _bookOf(json['book']);
    final ledger = version >= BackupEnvelope.ledgerVersion;
    if (ledger && book == null) throw const FormatException('missing book');

    return BackupPayload(
      watchcards: listOf('watchcards'),
      holdings: ledger ? const [] : listOf('holdings'),
      transactions: ledger
          ? null
          : json.containsKey('transactions')
              ? listOf('transactions')
              : book != null
                  ? const []
                  : null,
      customInstruments: listOf('customInstruments'),
      alerts: listOf('alerts'),
      settings: BackupSettings.fromJson(settingsJson),
      book: book,
    );
  }

  static Map<String, List<Map<String, dynamic>>>? _bookOf(Object? raw) {
    if (raw == null) return null;
    if (raw is! Map<String, dynamic>) throw const FormatException('invalid book');
    return {
      for (final e in raw.entries)
        e.key: [
          for (final r in (e.value is List ? e.value as List : throw FormatException('invalid book.${e.key}')))
            r is Map<String, dynamic> ? r : throw FormatException('invalid book.${e.key} entry'),
        ],
    };
  }

  @override
  List<Object?> get props => [watchcards, holdings, transactions, customInstruments, alerts, settings, book];
}

/// Envelope `payload` shape when `encrypted: true` — the [BackupPayload]
/// JSON, AES-256-GCM-encrypted under a PBKDF2-HMAC-SHA256-derived key.
class EncryptedPayload extends Equatable {
  static const String kdfName = 'pbkdf2-hmac-sha256';
  static const String cipherName = 'aes-256-gcm';
  static const int kdfIterations = 600000;
  static const int saltLength = 16;
  static const int nonceLength = 12;

  final int kdfIterationsUsed;
  final List<int> salt;
  final List<int> nonce;

  /// Ciphertext bytes with the GCM authentication tag appended (the
  /// `cryptography` package's convention: `SecretBox.concatenation()`).
  final List<int> ciphertext;

  const EncryptedPayload({
    required this.kdfIterationsUsed,
    required this.salt,
    required this.nonce,
    required this.ciphertext,
  });

  Map<String, dynamic> toJson() => {
        'kdf': {
          'name': kdfName,
          'iterations': kdfIterationsUsed,
          'salt': _b64(salt),
        },
        'cipher': {
          'name': cipherName,
          'nonce': _b64(nonce),
        },
        'ciphertext': _b64(ciphertext),
      };

  factory EncryptedPayload.fromJson(Map<String, dynamic> json) {
    final kdf = json['kdf'];
    final cipher = json['cipher'];
    final ciphertext = json['ciphertext'];
    if (kdf is! Map<String, dynamic> || cipher is! Map<String, dynamic> || ciphertext is! String) {
      throw const FormatException('invalid encrypted payload');
    }
    final kdfName = kdf['name'];
    final iterations = kdf['iterations'];
    final salt = kdf['salt'];
    if (kdfName is! String || kdfName != EncryptedPayload.kdfName || iterations is! int || salt is! String) {
      throw const FormatException('unsupported KDF');
    }
    final cipherNameValue = cipher['name'];
    final nonce = cipher['nonce'];
    if (cipherNameValue is! String || cipherNameValue != EncryptedPayload.cipherName || nonce is! String) {
      throw const FormatException('unsupported cipher');
    }
    return EncryptedPayload(
      kdfIterationsUsed: iterations,
      salt: _unb64(salt),
      nonce: _unb64(nonce),
      ciphertext: _unb64(ciphertext),
    );
  }

  @override
  List<Object?> get props => [kdfIterationsUsed, salt, nonce, ciphertext];
}

String _b64(List<int> bytes) => base64.encode(bytes);

List<int> _unb64(String value) {
  try {
    return base64.decode(value);
  } on FormatException {
    throw const FormatException('invalid base64');
  }
}
