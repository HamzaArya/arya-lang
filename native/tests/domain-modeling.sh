#!/bin/sh
# Named types, immutable data enums, exhaustive matching and module contracts.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
compiler=${ARYA_NATIVE_BIN:-$root/.build/independent/arya}
work=$(mktemp -d "$root/.build/domain-modeling.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM

. "$root/native/tests/sanitizer-options.sh"
. "$root/native/tests/runtime-path.sh"
arya_test_prepare_runtime_path
for mode in optimized reference "$arya_test_second_mode"; do
  set -- --release
  if test "$mode" = reference; then set -- --release --no-data-opt --no-call-opt; fi
  if test "$mode" = debug; then set -- --debug; fi
  if test "$mode" = sanitized; then set -- --debug --sanitize; fi
  "$compiler" build "$root/native/tests/fixtures/domain-modeling.arya" -o "$work/$mode" "$@" > "$work/$mode.build.log" 2>&1 || { cat "$work/$mode.build.log" >&2; exit 1; }
  env -i PATH="$arya_test_runtime_path" ARYA_GC_STRESS=1 ASAN_OPTIONS=detect_leaks=0 UBSAN_OPTIONS=halt_on_error=1 "$work/$mode" > "$work/$mode.out" 2> "$work/$mode.err" || { cat "$work/$mode.err" >&2; exit 1; }
  diff -u "$root/native/tests/fixtures/domain-modeling.expected" "$work/$mode.out"
done

"$compiler" build "$root/native/tests/fixtures/domain-modeling-import.arya" -o "$work/imports" --release > "$work/imports.build.log" 2>&1 || { cat "$work/imports.build.log" >&2; exit 1; }
env -i PATH="$arya_test_runtime_path" ARYA_GC_STRESS=1 "$work/imports" > "$work/imports.out"
diff -u "$root/native/tests/fixtures/domain-modeling-import.expected" "$work/imports.out"

reject() {
  printf '%s\n' "$1" > "$work/invalid.arya"
  if "$compiler" check "$work/invalid.arya" > "$work/invalid.log" 2>&1; then cat "$work/invalid.arya" >&2; exit 1; fi
  grep -Fq "$2" "$work/invalid.log" || { cat "$work/invalid.log" >&2; exit 1; }
}

reject 'enum Result { ok(value: number); failed(message: string) }; fn show(value: Result): string => match value { Result.ok(number) => str(number) }' 'Match is not exhaustive'
reject 'enum Result { ok(value: number); failed }; const value = Result.ok("wrong")' 'Type mismatch'
reject 'enum Result { ok(value: number); failed }; fn show(value: Result): string => match value { Result.ok => "ok"; Result.failed => "failed" }' 'expects 1 payload binding'
reject 'enum Result { ok(value: number); failed }; fn show(value: Result): string => match value { Result.ok(number, extra) => str(number); Result.failed => "failed" }' 'expects 1 payload binding'
reject 'enum Result { ok(value: number); failed }; fn show(value: Result): string => match value { Result.missing => "missing"; Result.failed => "failed" }' "has no variant 'missing'"
reject 'enum First { ready }; enum Second { ready }; fn show(value: First): string => match value { Second.ready => "ready" }' 'Match pattern belongs to Second, not First'
reject 'enum Result { ok(value); failed }' 'Enum payload fields require a type annotation'
reject 'enum Result { ok(type: string); failed }' 'cannot be named type or tag'
reject 'enum Result { ok; ok }' "Duplicate enum variant 'ok'"
reject 'type Account = {id: string}; const account: Account = {id: 7}' 'Type mismatch: expected Account'

printf '%s\n' 'domain modeling: execution, imports, GC/sanitizers and static rejection passed'
