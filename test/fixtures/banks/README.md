# Bank samples

Redacted real bank messages and statement pages, one folder per bank, read by
`test/models/bank_fixtures_test.dart`. Nothing here may carry a real name,
IBAN, account, card or phone number: replace each with made-up ones of the
same shape (`SA00 0000 …`, `**1234`, `TEST CAFE`), and keep the wording,
spacing, punctuation and digits (Arabic-Indic included) exactly as the bank
sent them. The wording is what the templates in `lib/models/bank_profiles.dart`
are written from.

`_synthetic/` holds made-up messages that check the harness itself; it is not
any bank's wording.

## Layout

```
<bank>/                       snb, enbd, sab, rajhi, cib_eg, stc_bank
  sms/
    <name>.txt                one message per file, as received
    expected.json
  pages/
    <name>.json               a statement as DocToken pages, like test/fixtures/statements/
    expected.json
```

`sms/expected.json`:

```json
{
  "sender": "SNB-AlAhli",
  "received": "2026-12-04",
  "messages": {
    "pos_purchase.txt": {"date": "2026-12-03", "amount": -45.50, "currency": "SAR", "description": "TEST CAFE", "card": "1234", "balance": null, "intent": "purchase"},
    "otp.txt": null
  }
}
```

`null` means the message holds no transaction (a code, a notice, a declined
payment) and must give no row. `received` is the day the message arrived, for
messages that carry no year or no date.

`pages/expected.json`:

```json
{"received": "2026-12-04", "statements": {"estatement.json": {"rows": 42}}}
```

Every statement must hold its opening and closing balance: the test checks
that the opening balance and the rows come to the closing one, and that no
row's date or direction was guessed.

The pages JSON is what `tool/reader_bench/stage.sh` records for a PDF
(`<folder>/.bench/pages/<bank>/<file>.json`, its `pages` list), redacted.

## Samples still needed

For each of SNB (AlAhli), Emirates NBD, SAB, CIB Egypt, Al Rajhi and STC Bank,
at least one of each message below, in Arabic and in English where the bank
sends both:

- POS (card) purchase
- Apple Pay purchase, where the device's card number differs from the card's
- ATM withdrawal
- Transfer sent
- Transfer received
- Salary
- Refund or reversal
- Declined payment (no row)
- One-time code (no row)
- Purchase in another currency, with the bank's fee and without
- Instalment or "will be deducted" notice (no row)
- One with Arabic-Indic digits, if the bank sends them

And one statement page per bank (PDF recording, redacted) that shows the
opening and closing balance. The reader bench already has statements for SNB,
ENBD, SAB, CIB and STC Bank; none for Al Rajhi, and no bank messages for any
bank.
