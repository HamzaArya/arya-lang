#!/bin/sh
# Erased generics: aliases, functions, constraints, enums and module contracts.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
compiler=${ARYA_NATIVE_BIN:-$root/.build/independent/arya}
work=$(mktemp -d "$root/.build/generics.XXXXXX")
trap 'rm -rf "$work"' EXIT HUP INT TERM

. "$root/native/tests/sanitizer-options.sh"
. "$root/native/tests/runtime-path.sh"
arya_test_prepare_runtime_path
for mode in optimized reference "$arya_test_second_mode"; do
  set -- --release
  if test "$mode" = reference; then set -- --release --no-data-opt --no-call-opt; fi
  if test "$mode" = debug; then set -- --debug; fi
  if test "$mode" = sanitized; then set -- --debug --sanitize; fi
  "$compiler" build "$root/native/tests/fixtures/generics.arya" -o "$work/$mode" "$@" > "$work/$mode.build.log" 2>&1 || { cat "$work/$mode.build.log" >&2; exit 1; }
  env -i PATH="$arya_test_runtime_path" ARYA_GC_STRESS=1 ASAN_OPTIONS=detect_leaks=0 UBSAN_OPTIONS=halt_on_error=1 "$work/$mode" > "$work/$mode.out" 2> "$work/$mode.err" || { cat "$work/$mode.err" >&2; exit 1; }
  diff -u "$root/native/tests/fixtures/generics.expected" "$work/$mode.out"
done

"$compiler" build "$root/native/tests/fixtures/generics-import.arya" -o "$work/imports" --release > "$work/imports.build.log" 2>&1 || { cat "$work/imports.build.log" >&2; exit 1; }
env -i PATH="$arya_test_runtime_path" ARYA_GC_STRESS=1 "$work/imports" > "$work/imports.out"
diff -u "$root/native/tests/fixtures/generics-import.expected" "$work/imports.out"

reject() {
  printf '%s\n' "$1" > "$work/invalid.arya"
  if "$compiler" check "$work/invalid.arya" > "$work/invalid.log" 2>&1; then cat "$work/invalid.arya" >&2; exit 1; fi
  grep -Fq "$2" "$work/invalid.log" || { cat "$work/invalid.log" >&2; exit 1; }
}

reject 'type Box<T> = {value: T}; const box: Box = {value: 1}' 'requires type arguments'
reject 'type Box<T> = {value: T}; const box: Box<number, string> = {value: 1}' 'expects 1 type argument'
reject 'fn id<T>(value: T): T => value; const value = id<number, string>(1)' 'expects 1 type argument'
reject 'fn id<T>(value: T): T => value; const value = id<number>("wrong")' 'Type mismatch'
reject 'fn make<T>(): T { throw Error("missing") }; const value = make()' 'Cannot infer type argument'
reject 'fn id<T: {id: string}>(value: T): string => value.id; const value = id({name: "wrong"})' 'must satisfy {id: string}'
reject 'type Identified<T: {id: string}> = {value: T}; const value: Identified<{name: string}> = {value: {name: "wrong"}}' 'must satisfy {id: string}'
reject 'type Pair<T, T> = {value: T}' "Duplicate type parameter 'T'"
reject 'enum Result<T> { value(item: T) }; const result: Result<string> = Result.value(7)' 'Type mismatch'
reject 'enum Box<T> { value(item: T) }; const numberBox: Box<number> = Box.value(7); const stringBox: Box<string> = numberBox' 'Type mismatch'

printf '%s\n' 'generics: execution, inference, constraints, imports and static rejection passed'
