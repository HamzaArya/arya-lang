#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
compiler=${ARYA_NATIVE_BIN:-"$root/.build/independent/arya"}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT HUP INT TERM
mkdir -p "$work/project/local" "$work/origin/helper"

cat > "$work/origin/main.arya" <<'ARYA'
use arya "dep:helper" as helper
export fn identity<T>(value: T): T { return helper.identity(value) }
export const release = "old"
export fn first<T>(...items: T[]): T | undefined => helper.first<T>(...items)
export fn maybe<T>(value: T | undefined): T | undefined => helper.maybe(value)
ARYA
printf '%s\n' '{"dependencies":{"helper":{"path":"helper"}}}' > "$work/origin/arya.json"
printf '%s\n' 'export fn identity<T>(value: T): T { return value }
export fn first<T>(...items: T[]): T | undefined => items[0]
export fn maybe<T>(value: T | undefined): T | undefined => value' > "$work/origin/helper/main.arya"
git -C "$work/origin" init -q
git -C "$work/origin" add .
git -C "$work/origin" -c user.name=Arya -c user.email=arya@example.invalid commit -qm initial
old=$(git -C "$work/origin" rev-parse HEAD)
git -C "$work/origin" -c user.name=Arya -c user.email=arya@example.invalid tag -a first -m initial
cat > "$work/project/arya.json" <<JSON
{"dependencies":{"gitdep":{"git":"file://$work/origin","ref":"refs/tags/first"},"local":{"path":"local"}}}
JSON
cat > "$work/project/local/main.arya" <<'ARYA'
export fn merge(input: {amount: number} | {label: string}, key: string): string {
  const combined = {id: 2, ...input}
  const id: number = combined.id
  const amount: number | undefined = combined.amount
  const named = {old: false, [key]: 7, known: "known"}
  const old: boolean | number = named.old
  const field = "other"
  const precise = {value: 1, [field]: "text"}
  const amountAgain: number = precise.value
  const other: string = precise.other
  return named.known
}
ARYA
cat > "$work/project/main.arya" <<'ARYA'
use arya "dep:gitdep" as gitdep
use arya "dep:local" as local

type Result<T, E> = {value: T, error?: E} | {value?: T, error: E}
fn wrap<T>(value: T): Result<T, string> { return {value: value} }
const result: Result<number, string> = wrap(gitdep.identity(42))
const first: number = gitdep.first(42, 43) ?? 0
const maybe: string = gitdep.maybe("ready") ?? ""
if first != 42 or maybe != "ready" { throw Error("Generic return type or execution changed.") }
print(gitdep.release + ":" + str(result.value) + ":" + local.merge({amount: 10}, "extra"))
ARYA
"$compiler" deps sync "$work/project"
grep -q "$old" "$work/project/arya.lock"
"$compiler" check "$work/project/main.arya"
"$compiler" build "$work/project/main.arya" -o "$work/example" --debug
test "$("$work/example")" = "old:42:known"
test "$("$compiler" run "$work/project/main.arya" --debug)" = "old:42:known"
test "$("$compiler" run "$work/project/main.arya" --debug)" = "old:42:known"

# Simulate a fresh checkout after the remote tag moves.
sed 's/"old"/"new"/' "$work/origin/main.arya" > "$work/next"
mv "$work/next" "$work/origin/main.arya"
git -C "$work/origin" add main.arya
git -C "$work/origin" -c user.name=Arya -c user.email=arya@example.invalid commit -qm updated
git -C "$work/origin" tag -f first
new=$(git -C "$work/origin" rev-parse HEAD)
cp "$work/project/arya.lock" "$work/first.lock"
rm -rf "$work/project/.arya"
if "$compiler" check "$work/project/main.arya" > "$work/log" 2>&1; then exit 1; fi
grep -q 'deps sync' "$work/log"
"$compiler" deps sync "$work/project"
cmp "$work/first.lock" "$work/project/arya.lock"
"$compiler" deps update "$work/project"
grep -q "$new" "$work/project/arya.lock"
test "$("$compiler" run "$work/project/main.arya" --debug)" = "new:42:known"
printf '\n# Changed Git cache\n' >> "$work/project/.arya/deps/$new/helper/main.arya"
if "$compiler" check "$work/project/main.arya" > "$work/log" 2>&1; then exit 1; fi
grep -q 'Dependency sources changed: gitdep' "$work/log"
rm -rf "$work/project/.arya/deps/$new"
"$compiler" deps sync "$work/project"

printf '\n# Changed local input\n' >> "$work/project/local/main.arya"
if "$compiler" check "$work/project/main.arya" > "$work/log" 2>&1; then exit 1; fi
grep -q 'Dependency sources changed: local' "$work/log"
"$compiler" deps update "$work/project"
"$compiler" check "$work/project/main.arya"

reject() {
  printf '%s\n' "$1" > "$work/bad.arya"
  if "$compiler" check "$work/bad.arya" > "$work/log" 2>&1; then exit 1; fi
  grep -Fq "$2" "$work/log"
}
reject 'fn wrong<T>(value: T): T { return 1 }' 'Type mismatch'
reject 'fn identity<T>(value: T): T { return value }; const bad: number = identity("text")' 'Type mismatch'
reject 'type Pair<T> = {value: T}; const bad: Pair<number, string> = {value: 2}' 'expects 1 type argument'
reject 'fn test(key: string) { const result = {amount: 1, [key]: "text"}; const bad: number = result.amount }' 'Type mismatch'
reject 'fn test(source: any) { const result = {amount: 1, ...source, currency: "USD"}; const bad: number = result.amount }' 'unknown'

cp -R "$root/native/examples/exact-money" "$work/tutorial"
"$compiler" deps sync "$work/tutorial"
"$compiler" check "$work/tutorial/main.arya"
"$compiler" build "$work/tutorial/main.arya" -o "$work/money-report" --debug
"$work/money-report" < "$work/tutorial/journal.csv" > "$work/out"
diff -u "$work/tutorial/trial-balance.expected.json" "$work/out"

bad_journal() {
  if printf 'transaction,account,currency,debit,credit\n%b\n' "$1" | "$work/money-report" > "$work/out" 2> "$work/log"; then exit 1; fi
  test ! -s "$work/out"
  grep -Fiq "$2" "$work/log"
}
bad_journal 'T,Cash,EUR,1.00,0' 'record 2'
bad_journal 'T,Cash,USD,1.005,0' 'record 2'
bad_journal 'T,Cash,USD,1.00,0\nT,Sales,USD,0,0.50' 'first record 2'
sed 's/"1.0.0"/"2.0.0"/' "$work/tutorial/lib/arya.json" > "$work/version"
mv "$work/version" "$work/tutorial/lib/arya.json"
if "$compiler" deps update "$work/tutorial" > "$work/log" 2>&1; then exit 1; fi
grep -Fq 'must declare version 1.0.0' "$work/log"
printf '%s\n' 'Arya 2.1 locked dependencies, generic inference, record inference and journal import passed'
