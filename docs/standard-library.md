# Native standard library

Import a module with `use std "name" as alias`. The Arya 2.1.0 SDK has **29 public modules**, including `result` and `validate.tryParse`. The catalog below matches [the native manifest](../native/manifest.json). Returned client/server/schema objects provide additional methods described by their APIs; this table lists module entry points.

| Task | Modules to start with |
| --- | --- |
| Exact arithmetic, currencies, balanced journals and reports | `decimal`, `money`, `accounting`, `finance` |
| External input and cryptographic operations | `validate`, `security`, `env` |
| Passwords, sessions, MFA and native biometrics | `auth` |
| Errors, structured logs and automated checks | `debug`, `log`, `testing` |
| Files, paths, JSON, CSV and console streams | `fs`, `path`, `json`, `csv`, `io` |
| Collections, ordinary arithmetic, dates and async work | `list`, `math`, `datetime`, `async` |
| HTTP, HTML and optional desktop windows | `web`, `ui`, `desktop` |
| Direct native desktop controls | `gui` |
| Host processes, runtime diagnostics and explicit foreign services | `process`, `runtime`, `python`, `mysql` |

These modules ship with the SDK; they are not npm installations. Python, MySQL and desktop functionality retain their explicit feature dependencies, documented below and in [installation](installing.md).

| Module | Entry points |
| --- | --- |
| `async` | `map`, `each`, `sleep` |
| `decimal` | `from`, `add`, `subtract`, `multiply`, `compare`, `divide`, `quantize`, `toNumber`, `remainder`, `roundingModes`, `values` |
| `datetime` | `date`, `instant`, `zoned`, `fromDate`, `toDate`, `dateAt`, `atOffset` |
| `fs` | `readText`, `writeText`, `exists`, `list`, `readTextSync`, `writeTextSync`, `existsSync`, `listSync`, `appendText`, `readBytes`, `readBytesSync`, `writeBytes`, `writeBytesSync`, `appendBytes`, `appendBytesSync`, `writeTextAtomicSync`, `writeBytesAtomicSync`, `makeDirectory`, `rename`, `remove`, `tempDirectory`, `removeDirectory`, `publish`, `publishDirectory`, `isFile`, `infoSync` |
| `math` | `abs`, `acos`, `acosh`, `asin`, `asinh`, `atan`, `atanh`, `atan2`, `cbrt`, `ceil`, `clz32`, `cos`, `cosh`, `exp`, `expm1`, `floor`, `fround`, `f16round`, `hypot`, `imul`, `log`, `log10`, `log1p`, `log2`, `max`, `min`, `pow`, `random`, `round`, `sign`, `sin`, `sinh`, `sqrt`, `tan`, `tanh`, `trunc`, `E`, `LN10`, `LN2`, `LOG10E`, `LOG2E`, `PI`, `SQRT1_2`, `SQRT2`, `and32`, `or32`, `xor32`, `not32`, `shiftLeft32`, `shiftRight32` |
| `path` | `normalize`, `isAbsolute`, `join`, `resolve`, `relative`, `dirname`, `basename`, `extname`, `format`, `parse`, `toNamespacedPath`, `_makeLong`, `matchesGlob`, `sep`, `delimiter`, `posix`, `win32`, `realPath` |
| `json` | `parse`, `stringify`, `read`, `write` |
| `web` | `serve`, `route`, `response`, `error`, `health`, `shutdown` |
| `mysql` | `connect` |
| `env` | `get`, `require`, `int`, `bool` |
| `result` | `Result`, `map`, `mapError`, `andThen` |
| `validate` | `string`, `number`, `integer`, `boolean`, `enum`, `optional`, `nullable`, `array`, `object`, `check`, `parse`, `tryParse` |
| `log` | `create` |
| `python` | `client`, `call`, `map`, `bind`, `info`, `close`, `stats` |
| `debug` | `assert`, `inspect`, `trace` |
| `list` | `map`, `flatMap`, `filter`, `find`, `reduce`, `groupBy`, `sortBy`, `take`, `unique`, `sum`, `reserve` |
| `security` | `randomToken`, `uuid`, `generateKey`, `hash`, `hashBytes`, `hmac`, `verifyHmac`, `timingSafeEqual`, `hashPassword`, `verifyPassword`, `passwordNeedsUpgrade`, `verifyPasswordAndUpgrade`, `keyring`, `encrypt`, `decrypt` |
| `auth` | `hashPassword`, `verifyPassword`, `verifyPasswordAndUpgrade`, `passwordNeedsUpgrade`, `sessions`, `challenges`, `generateTotpSecret`, `totpCode`, `verifyTotp`, `totpUri`, `pkce`, `recoveryCodes`, `consumeRecoveryCode`, `bearer`, `requireMethods`, `rateLimiter`, `biometricStatus`, `authenticate`, `vault` |
| `testing` | `test`, `suite`, `skip`, `todo`, `before`, `after`, `beforeEach`, `afterEach`, `assert`, `equal`, `notEqual`, `deepEqual`, `notDeepEqual`, `throws`, `rejects`, `fail`, `mock` |
| `ui` | `is`, `not`, `when`, `section`, `divider`, `link`, `code`, `preview`, `badge`, `alert`, `stat`, `avatar`, `textarea`, `slider`, `checkbox`, `radio`, `switch`, `field`, `progress`, `spinner`, `skeleton`, `empty`, `list`, `table`, `breadcrumbs`, `tabs`, `accordion`, `dialog`, `tooltip`, `open`, `close`, `copy`, `theme`, `toast`, `presets`, `keyframes`, `animate`, `pause`, `resume`, `cancel`, `parallel`, `container`, `buttonGroup`, `image`, `descriptionList`, `timeline`, `steps`, `pagination`, `segmented`, `search`, `meter`, `navbar`, `hero`, `features`, `pricing`, `testimonials`, `faq`, `cta`, `footer`, `templates`, `template`, `bind`, `motion`, `element`, `stack`, `row`, `grid`, `card`, `heading`, `text`, `button`, `input`, `label`, `form`, `select`, `set`, `toggle`, `increment`, `request`, `page` |
| `io` | `print`, `readLine`, `write`, `readChunk` |
| `process` | `run`, `exit`, `env`, `cwd`, `executable`, `error`, `onSignal` |
| `runtime` | `clock`, `collect`, `codeUnit`, `keys`, `platform`, `kind`, `sameValue`, `deepEqual`, `freeze`, `context`, `exitCode`, `defer`, `onFinish`, `elapsed`, `fieldGetter`, `error`, `readFrame`, `writeFrame`, `tag`, `hasAccessor`, `errorMatches`, `stringFromCodes`, `randomUUID`, `isRecord`, `jsonParse`, `jsonStringify`, `uriEncode`, `uriDecode` |
| `accounting` | `backendInfo`, `prepareInvoices`, `prepareLedger`, `invoiceBatch`, `ledgerBatch`, `validateTransaction`, `prepareJournal`, `journalBatch`, `trialBalance`, `financialStatements` |
| `gui` | `window`, `platform` |
| `desktop` | `open` |
| `money` | `create`, `add`, `subtract`, `compare`, `format`, `toNumber`, `rescale`, `convert`, `toMinorUnits`, `fromMinorUnits` |
| `finance` | `prepareInvoices`, `invoiceTotals`, `prepareBudgets`, `budgetVariance`, `prepareScores`, `amountScores`, `prepareProduction`, `production`, `allocate`, `straightLine` |
| `csv` | `decoder`, `each` |

Math uses binary64; use decimal strings and `decimal` / `accounting` for exact financial values. [Accounting](accounting-engine.md) documents prepared batches and line rounding. Filesystem operations provide asynchronous read/write/list/exists entry points and explicit synchronous native tooling helpers. JSON supports reviver/replacer, indentation, toJSON, and asynchronous file read/write.

`fs.readBytes(path)` returns a promise of a native `Buffer`; `readBytesSync` returns it directly. Binary reads preserve every byte, including NUL and invalid UTF-8, and accept files up to 16 MiB (larger files fail with `RangeError`). `writeBytes(path, buffer)` and `appendBytes(path, buffer)` return promises; their `Sync` variants finish before returning. They require an actual `Buffer` (including a `slice`/`subarray` view); invalid inputs fail before opening the destination. Convert text or lists explicitly with `Buffer.from(...)`. Writes are ordinary filesystem writes, not transactional publication: stage and rename when atomic replacement is needed. Filesystem failures retain the OS error code, operation and path. The byte buffer contract is currently checked at runtime, as with the existing global `Buffer` API.

`fs.writeTextAtomicSync(path, text)` and `writeBytesAtomicSync(path, buffer)` replace a complete file using an exclusively created private sibling and an atomic rename. Both accept up to 16 MiB, check the write and close results, and clean up staging files on ordinary failure. Existing symlink targets (including dangling links), directories and special files are rejected with `ARYA_FS_TARGET`; an unrelated `path + ".tmp"` is never touched. The replacement is a new file with owner-only permissions (`0600`). These synchronous operations guarantee atomic visibility on the host filesystem, not power-loss durability (`fsync`), preservation of metadata, or coordination between concurrent writers; use an application lock when multiple writers share a store. Parent directories must already exist.

`path.posix` and `path.win32` provide lexical path profiles; top-level behavior follows the host. Both profiles preserve their own cyclic identity. `realPath` uses the host filesystem. `matchesGlob` uses the native bounded matcher profile.

`mysql.connect` returns bounded-pool `rows`, `one`, `scalar`, `execute`, `transaction`, `ping`, `close` methods. Statements are prepared with positional parameters. Transactions keep their connection/context, reject expired scopes, and propagate failures. DECIMAL/BIGINT remain exact strings. A native MySQL C client SDK is an explicit external dependency.

`python.client` provides `call`, `map`, `bind`, `info`, `close` and `stats`, with bounded queues, deadlines, cancellation and structured Python exceptions. Direct `use python` imports use the same explicit native bridge. An interpreter is needed only when invoking Python work.

The native web server provides HTTP/1 routing, responses, validation, health checks, static confinement, deadlines and graceful shutdown. `ui` builds validated HTML and browser assets; it has no Node backend. `desktop.open` uses macOS AppKit/WebKit only when imported.

For an API-only executable, use `web.serve(port, routes, {html: false, assets: false})`. This configuration does not resolve or require a static root, so a compiled service keeps working after relocation or removal of its original source directory. Enabling HTML or assets retains source-relative defaults and canonical filesystem confinement; deployed static sites can supply an absolute `root`.

The [native profile](native-profile.md) defines foreign/host compatibility boundaries, memory behavior, platforms and resource limits. The [SDK guide](native-sdk.md) explains linking and optional dependencies. Detailed historical source-profile guides are retained at [compat/node/docs](../compat/node/docs/README.md); native implementations and acceptance fixtures are under `native/runtime`, `native/libraries` and `native/tests`.

`decimal.values` holds immutable parsed decimals between operations and formats only at explicit output boundaries. `money` checks currency/scale/rounding compatibility. `finance` supplies opt-in batch/allocation policies. `csv` decodes bounded incremental records and waits for consumers before pulling another chunk. These APIs do not migrate existing application policies.

`decimal.remainder(dividend, divisor)` returns the exact remainder as a canonical decimal string. It computes `dividend - truncate(dividend / divisor) * divisor`, so a nonzero result has the dividend's sign: `remainder("-7", "3")` is `"-1"`, and `remainder("5.5", "2")` is `"1.5"`. Division by zero raises `ARYA_DECIMAL_ZERO`; invalid or missing decimal operands raise `ARYA_DECIMAL_INPUT`. No rounding argument is needed. The ordinary finite plain-decimal input/output limits apply (at most 1024 characters, no exponent/grouping notation); zero is normalized to `"0"`. `decimal.values.remainder(left, right)` accepts immutable parsed decimals and returns a new parsed value without changing either operand. Integer GCD and fraction reduction can use the same operation directly.

`decimal.quantize(value, places, rounding)` and `decimal.divide(left, right, places, rounding)` require an explicit supported rounding mode, as do their `decimal.values` equivalents. Typed code rejects omitted arguments. Unannotated code remains dynamic; a missing/invalid mode raises `ARYA_DECIMAL_ROUNDING`, while missing/invalid places raises `ARYA_DECIMAL_PLACES`. The checker accepts inferred option records for `web.serve`, `web.health`, and `web.shutdown` because these library operations read their input fields without assigning them; invalid field types remain errors.

Logger objects expose `enabled(level)` so callers can guard expensive trace payload construction. Inspection supports `maxObjectKeys` as well as depth and array limits. See [native security and debugging](native-security-debugging.md) for validation, redaction, diagnostic budgets and tests.

The [authentication guide](native-auth.md) documents opaque sessions, one-use challenges, TOTP/recovery replay handling, PKCE, attempt limits and native macOS biometrics/Keychain storage. Session stores and limiters are process-local. Other hosts explicitly report unavailable local authentication; passwords, sessions and MFA retain their native crypto implementation.

`math.and32`, `or32`, `xor32`, `not32`, `shiftLeft32` and `shiftRight32` operate on exact unsigned 32-bit integers (0–4294967295). Shift counts are integers 0–31. Left shifts wrap to 32 bits; right shifts fill with zero. Invalid types, fractional/out-of-range operands, missing arguments and invalid shift counts throw. These explicit functions supply bit operations without adding implicit integer coercion or new source operators.


## Validating input with Result

In Arya 2.1.0, `validate.tryParse(schema, input)` returns a `result.Result<T, validate.ValidationIssue[]>`. The checker infers `T` from the schema. Each issue has a `code`, a `message`, and a `path` of field names and list indices. A mismatch produces the error variant. Configuration errors such as an invalid schema still throw. The [CSV example](../native/examples/validate-csv.arya) handles both outcomes for each row.

```arya
use std "validate" as validate
use std "result" as result

const quantity: validate.Schema<number> = validate.integer({coerce: true, min: 1})
const checked = validate.tryParse(quantity, "3")
print(match checked {
  result.Result.ok(count) => str(count) + " items"
  result.Result.error(issues) => str(issues.length) + " validation issues"
})
```

Import `std "result"` to use the same enum for your own operations. Construct a success with `result.Result.ok(value)` or a failure with `result.Result.error(reason)`.

`result.map(input, transform)` transforms a success and carries any failure through. `result.mapError(input, transform)` transforms a failure and carries any success through. `result.andThen(input, next)` calls the next Result-producing operation on success. The result carries the union of the two possible failure types. Each helper calls its callback only for the applicable variant and infers the callback parameter from that variant. The [journal importer](exact-money-tutorial.md#follow-an-import) composes row validation, amount validation and posting construction.
