# Build an exact-money report

Build a native CLI that reads a journal from standard input and prints a JSON report. The project uses the CSV, decimal and money modules from the SDK and locks a local helper package in `arya.lock`.

## Run the sample

Open the [example project](../native/examples/exact-money/arya.json) directory with Arya 2.1.0, Git and a C11 toolchain available on your PATH. In a source checkout it is `native/examples/exact-money`. In a packaged SDK it is `examples/exact-money`.

```sh
arya deps sync
arya check main.arya
arya build main.arya -o ./money-report --release
./money-report < journal.csv
```

```json
{"currency":"USD","scale":2,"rounding":"half-even","rows":4,"accounts":[{"account":"Sales","total":"0.21"},{"account":"Fees, online","total":"2.34"},{"account":"Large","total":"9007199254740993.00"}]}
```

## Read and validate the input

The [main module](../native/examples/exact-money/main.arya) feeds bounded chunks from stdin into `csv.each`. The decoder handles quoted fields such as `"Fees, online"` and preserves amounts as strings. The consumer checks the header and validates the account, currency and amount of every record before the report is printed.

The [local helper](../native/examples/exact-money/lib/main.arya) validates each amount with `decimal.from` and returns a typed `Result<string, string>`. Its generic `add` function carries the amount type through the accumulator and the callback.

## Add exactly, then round

The example accepts USD and sets scale 2 with half-even rounding explicitly. Each account accumulates exact decimal strings with `decimal.add`. The final call to `money.create` applies the rounding policy once to each account total. Two sales of `0.105` therefore produce `0.21`. Rounding each input first would produce `0.20`, which is a different accounting policy.

The large amount in the sample exceeds binary64's safe integer range. Its total is emitted as decimal text so a downstream JSON parser can preserve every digit. To see validation in action, change one currency to EUR or one amount to `oops` and rerun the executable. It reports the record and exits before printing a report.

## Share a reproducible checkout

Commit the manifest, lockfile and local helper alongside the app. A teammate runs `arya deps sync` after checkout to verify the helper against the lockfile. Run `arya deps update` after intentionally changing a dependency, then commit the new lockfile with the change. The same workflow applies to [Git dependencies](project-dependencies.md).
