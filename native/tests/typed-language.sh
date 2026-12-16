#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
compiler=${ARYA_NATIVE_BIN:-$root/.build/independent/arya}
work=$(mktemp -d "$root/.build/typed-language.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM

. "$root/native/tests/sanitizer-options.sh"
. "$root/native/tests/runtime-path.sh"
arya_test_prepare_runtime_path
for mode in optimized reference "$arya_test_second_mode"; do
  set -- --release
  if test "$mode" = reference; then set -- --release --no-data-opt --no-call-opt; fi
  if test "$mode" = debug; then set -- --debug; fi
  if test "$mode" = sanitized; then set -- --debug --sanitize; fi
  "$compiler" build "$root/native/tests/fixtures/typed-language.arya" -o "$work/$mode" "$@" > "$work/log" 2>&1 || { cat "$work/log" >&2; exit 1; }
  env -i PATH="$arya_test_runtime_path" ARYA_GC_STRESS=1 ASAN_OPTIONS=detect_leaks=0 UBSAN_OPTIONS=halt_on_error=1 "$work/$mode"
done

reject() {
  printf '%s\n' "$1" > "$work/bad.arya"
  if "$compiler" check "$work/bad.arya" > "$work/log" 2>&1; then cat "$work/bad.arya" >&2; exit 1; fi
  grep -Fq "$2" "$work/log" || { cat "$work/log" >&2; exit 1; }
}

reject 'const amounts = new Map<string, number>(); amounts.set("sale", "five")' 'expected number, received string'
reject 'const amounts = new Map<string, number>(); amounts.get(1)' 'expected string, received number'
reject 'const amounts = new Map<string, number>(); const total: number = amounts.get("sale")' 'number | undefined'
reject 'const amounts: Map<string, number> = new Map([[3, "sale"]])' 'Type mismatch'
reject 'const amounts = new Map<string, number>(); const widened: Map<string, number | string> = amounts' 'Type mismatch'
reject 'const amounts = new Map<string>()' 'expects 2 type argument(s)'
reject 'const amounts = new Map<"<", number>(); amounts.set(">", 5)' 'expected "<", received ">"'
reject 'use std "list" as list; list.map([{amount: 1}], fn(row) => row.ammount)' "Record has no field 'ammount'"
reject 'const rows: {amount: number}[] = [{amount: 1}]; rows.map(fn(row) => row.missing)' "Record has no field 'missing'"
reject 'use std "result" as result; result.map(result.Result.ok({amount: 1}), fn(row) => row.missing)' "Record has no field 'missing'"
reject 'use std "result" as result; result.andThen(result.Result.ok(5), fn(value) => str(value))' 'Cannot infer type argument(s)'
reject 'type Currency = "USD" | "EUR"; const currency: Currency = "GBP"' 'received "GBP"'

for method in add subtract compare; do
  reject "use std \"money\" as money
const usd = money.create(\"1\", {currency: \"USD\", scale: 2, rounding: \"half-even\"})
const eur = money.create(\"1\", {currency: \"EUR\", scale: 2, rounding: \"half-even\"})
usd |> money.$method(eur)" 'Money currencies differ'
done

reject 'use std "money" as money; const wrong: money.Money<"EUR"> = money.create("1", {currency: "USD", scale: 2, rounding: "half-even"})' 'Type mismatch'
