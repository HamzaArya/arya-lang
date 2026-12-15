#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
compiler=${ARYA_NATIVE_BIN:-$root/.build/independent/arya}
work=$(mktemp -d "$root/.build/decimal-result.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM

reject() {
  printf '%s\n' "$1" > "$work/invalid.arya"
  if "$compiler" check "$work/invalid.arya" > "$work/check.log" 2>&1; then
    cat "$work/invalid.arya" >&2
    exit 1
  fi
  grep -F "$2" "$work/check.log" > /dev/null || { cat "$work/check.log" >&2; exit 1; }
}

reject 'use std "decimal" as d
const price = d.values.parse("19.95")
print(d.values.add(price, 2))' 'd.values.parse("2")'
grep -F '3:27' "$work/check.log" > /dev/null || { cat "$work/check.log" >&2; exit 1; }
reject 'use std "decimal" as d
const units = 2
d.values.multiply(d.values.parse("19.95"), units)' 'd.values.parse("2")'
reject 'use std "decimal" as d
const add = d.values.add
add?.(d.values.parse("1"), 2)' 'd.values.parse("2")'
reject 'use std "decimal" as d
2 |> d.values.format()' 'd.values.parse("2")'
reject 'use std "decimal" as d
const n: d.Decimal<string> = d.values.parse("1")' 'does not accept type arguments'
reject 'use std "decimal" as d
const p: d.Decimal = d.values.parse("1")
const add = d.values.add
add(p, 9007199254740993)' 'd.values.parse("9007199254740993")'
reject 'use std "decimal" as d
const p: d.Decimal = "1.00"' 'Expected a parsed decimal'
reject 'use std "decimal" as d
const s: string = d.values.parse("1")' 'Type mismatch'
reject 'use std "decimal" as d
const p: d.Decimal = d.values.parse("1")
print(p.amount)' 'opaque'
reject 'use std "money" as money
const m = money.create("1", {currency: "AFN", scale: 2, rounding: "half-even"})
const wrong: string = m.amount' 'Type mismatch'
reject 'use std "result" as r
use std "validate" as v
const got = v.tryParse(v.integer(), 1)
print(match got { r.Result.ok(num) => num })' 'not exhaustive'
reject 'use std "result" as r
use std "validate" as v
const got = v.tryParse(v.integer(), 1)
const text: string = match got { r.Result.ok(n) => n; r.Result.error(e) => "error" }' 'Type mismatch'
reject 'use std "result" as r
use std "validate" as v
const got = v.tryParse(v.integer(), 1)
print(match got { r.Result.ok(n) => n; r.Result.error(e) => e[0]?.typo })' "no field 'typo'"
reject 'use std "validate" as v
v.tryParse<string>(v.number(), 1)' 'Type mismatch'

. "$root/native/tests/sanitizer-options.sh"
set -- --debug
if test "$arya_test_second_mode" = sanitized; then set -- --debug --sanitize; fi
"$compiler" build "$root/native/tests/fixtures/validation-result.arya" -o "$work/validation" "$@"
env ARYA_GC_STRESS=1 ASAN_OPTIONS=detect_leaks=0 UBSAN_OPTIONS=halt_on_error=1 "$work/validation"
"$compiler" build "$root/native/examples/validate-csv.arya" -o "$work/csv" --release
"$work/csv" > "$work/csv.out"
printf '%s\n' 'Paper, A4 x 3' 'quantity: Expected a safe integer.' > "$work/csv.expected"
diff -u "$work/csv.expected" "$work/csv.out"
"$compiler" build "$root/native/examples/learner-review/starter.arya" -o "$work/invoice" --release
test "$("$work/invoice")" = "Total: 59.85"
test "$("$work/invoice" 19.95 4)" = "Total: 79.80"
test "$("$work/invoice" 9007199254740993.01 3)" = "Total: 27021597764222979.03"
test "$("$work/invoice" 1.005 1)" = "Total: 1.00"
test "$("$work/invoice" 1.015 1)" = "Total: 1.02"
printf '%s\n' 'decimal contracts, typed validation, CSV and invoice passed'
