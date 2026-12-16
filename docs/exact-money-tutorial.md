# Import a journal and produce a trial balance

Build Arya from this checkout to turn a CSV journal into an exact trial balance.
The example uses a local package for row and amount validation, checks each
transaction for balanced postings, and prints the report as JSON.

## Run the sample

Open the [example project](../native/examples/exact-money/arya.json) directory
with Arya, Git and a C11 toolchain available on PATH. It is
`native/examples/exact-money` in a source checkout and `examples/exact-money`
in an installed SDK. Copy the project to a writable directory first if you
installed it in a shared location.

```sh
arya deps sync
arya check main.arya
arya build main.arya -o ./money-report --release
./money-report < journal.csv
./money-report < journal.csv | diff -u trial-balance.expected.json -
```

The [sample journal](../native/examples/exact-money/journal.csv) includes a fee
with a quoted account name and an amount whose minor-unit value exceeds
binary64's safe integer range. Its [expected report](../native/examples/exact-money/trial-balance.expected.json)
has six postings, with exact debit and credit totals of `90071992547510.18` USD.

## Follow an import

1. [The CLI](../native/examples/exact-money/main.arya) reads bounded chunks from
   standard input and checks the header and column count.
2. [The local package](../native/examples/exact-money/lib/main.arya) uses
   `validate.tryParse` to check each row, including its literal USD currency.
   `result.andThen` validates amounts and `result.map` builds a posting. The CLI
   matches the resulting success or failure once and reports bad fields with
   their CSV record number. A quoted multiline field counts as one record.
3. A typed map groups postings by transaction ID. Accounting rejects imbalanced
   transactions and reports their first record. Amounts must be nonnegative
   decimal text with at most two fractional digits. The trial balance retains
   exact decimal strings and is printed only after the entire journal passes.

Change one currency to EUR or one debit to `1.005` and run the executable
again. It exits with a record-specific error and no JSON report. Changing only
one side of a transaction produces an imbalance error.

## Share the project

Commit the manifest, lockfile and package source alongside the app. A teammate
can run `arya deps sync` offline to verify a local package against its pinned
version and content fingerprint. Run `arya deps update` after an intentional
package change, then commit the updated lockfile. See [project dependencies](project-dependencies.md)
for local packages, locked Git commits and cache behavior.
