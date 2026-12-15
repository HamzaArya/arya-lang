# Arya

Arya is a native programming language with a self-hosted compiler, exact-decimal libraries and application tooling. Source compiles through C11 into executables. The compiler, formatter, checker, language server, test runner and project creator run without Node.js.

## Your first invoice

Three items at `19.95` total `59.85`. Read the price and quantity as decimal text, multiply exactly, then round the invoice total once to two places. Save this as `invoice.arya` or copy the [runnable example](native/examples/learner-review/starter.arya).

```arya
use std "decimal" as decimal

const price = decimal.values.parse(args[0] ?? "19.95")
const quantity = decimal.values.parse(args[1] ?? "3")
const subtotal = decimal.values.multiply(price, quantity)
const total = decimal.values.quantize(subtotal, 2, "half-even")
print("Total: " + decimal.values.format(total))
```

With the [SDK installed](docs/installing.md), run these commands from the directory containing the file. From a source checkout, build with `make native` and use `./bin/arya` in place of `arya`.

```sh
arya run invoice.arya                   # Total: 59.85
arya run invoice.arya -- 19.95 4        # Total: 79.80
arya build invoice.arya -o ./invoice --release
./invoice 9007199254740993.01 3         # Total: 27021597764222979.03
```

## Get Arya

The current native version is **2.0.0 stable**, qualified for macOS ARM64, Linux x64 and Windows x64 with Cygwin. It adds direct native GUI widgets, binary filesystem operations, atomic file replacement and the reviewed compiler, runtime and editor improvements. Published platform support follows the [release qualification record](native/qualification/2.0.0.json).

[Download Arya 2.0.0](https://hamzaarya.com/downloads/arya/) for SDK installers, VSIX packages and native applications. The [stable GitHub release](https://github.com/HamzaArya/arya-lang/releases/tag/v2.0.0) contains the versioned files and checksums; [delivery verification](docs/verification/2.0.0/final-delivery/README.md) records the public download checks.

## Start a project

From a complete source checkout or matching source snapshot:

```sh
make native-sdk
./bin/arya --version
./bin/arya create hello --template cli
./bin/arya run hello/main.arya
./bin/arya build hello/main.arya -o ./hello-app --release
./hello-app
```

An installed SDK provides `arya` directly on PATH. Source builds need POSIX tools, a C11 compiler, C++20 for the full URL library and Perl for OpenSSL configuration. No Node, npm or Python is required for native builds. Compiled applications need their target's system libraries and any explicitly selected feature dependencies.

**Installing on another computer:** use the [installation guide](docs/installing.md). It covers copying a full SDK, verifying checksums, setting PATH, building from source and deploying an application. Separate native builds target macOS, Linux and Windows with Cygwin. Each target must pass its own qualification gates before a release asset is offered; one operating system’s archive cannot run on another.

## Compose records

```arya
const currency = "AFN"
const defaults = {currency, scale: 2}
const field = "rounding"
const settings = {...defaults, [field]: "half-even"}
print(JSON.stringify(settings))
```

Fields evaluate left to right. Keys must be strings, spread accepts records only, and copies are shallow. Existing `let`, `const`, `fn`, `use`, pipelines and async syntax remain valid. Read the [language reference](docs/arya-language.md) for supported forms, typing, examples and differences from JavaScript.

The source checkout also contains an unreleased domain-modeling candidate with named types, immutable enums and exhaustive matching. This syntax is not part of the published 2.0.0 SDK yet; build the compiler from this checkout to use it.

```arya
enum PaymentResult {
  paid(receipt: string)
  declined(reason: string)
}

fn message(result: PaymentResult): string => match result {
  PaymentResult.paid(receipt) => "Paid " + receipt
  PaymentResult.declined(reason) => "Declined: " + reason
}
```

The candidate also supports erased generics with inference and structural constraints: `type Page<T> = {items: T[]}` and `fn first<T>(items: T[]): T | undefined`. Generic aliases, functions and enums work across Arya modules without changing runtime representation. The candidate also checks parsed decimals as `decimal.Decimal` and provides a standard `Result<T, E>` for code such as this [CSV row validator](native/examples/validate-csv.arya).

Use binary64 `number` for ordinary arithmetic and explicit decimal strings/values for exact money. The SDK has [28 public standard modules](docs/standard-library.md), including [accounting](docs/accounting-engine.md), [money/finance/CSV](docs/native-finance-data.md), [authentication and native biometrics](docs/native-auth.md), and [security/debugging](docs/native-security-debugging.md). Templates cover CLI, direct native GUI (`--template native-gui`), web, API, UI and optional macOS WebKit desktop projects. The new `gui` module uses AppKit, GTK 3 or Win32 controls directly.

## Native application collections

The repository includes [six native desktop applications](native-desktop-projects/README.md)
and [six native calculators](native-calculators/README.md), organized by the six
developer tracks. Their AppKit interfaces and compiled Arya engines run without
a browser, Node or Python. The supplied bundles target Apple Silicon macOS 26+;
[application qualification](docs/verification/2.0.0/generation-2/application-release.md) records
their final archive hashes, tests and signing limits.

The earlier [18 CLI, browser GUI and service projects](developer-projects/README.md)
remain available with their individual work reports. The
[2.0.0 release report](docs/native-release-2.0.0.md) connects the reported language
problems to their repairs and verification results.

## Documentation and tools

- [Documentation index](docs/README.md): current guides and versioned evidence.
- [Getting started](docs/getting-started.md): create, check, format, test and build a project.
- [CLI](docs/cli.md) and [SDK](docs/native-sdk.md): command and distribution contracts.
- [Native profile](docs/native-profile.md): memory, libraries, foreign boundaries and limits.
- [Syntax update and verification](docs/native-syntax.md): alpha.3 changes and checks.
- [Contributing](CONTRIBUTING.md): source layout, bootstrap and acceptance gates.

Run `arya lsp --stdio` from a compatible editor. The optional VS Code-compatible adapter is a separate editor-host component built by `make native-editor`; it is excluded from the standalone SDK.

The [Ledger performance report](docs/native-ledger-fastpaths.md) retains the earlier compiler's measured improvements and tradeoffs. Its numbers identify specific binaries and workloads, not a universal speed claim for every later version.

Original Node-profile guides, npm tooling and source remain under [compat/node](compat/node/README.md). Redundant active copies have been removed; historical qualification and benchmark evidence is preserved. Native builds do not use the compatibility implementation. Python interoperability, a native MySQL client and macOS desktop frameworks are explicit optional features.

Arya is licensed under [Apache-2.0](LICENSE). Bundled dependencies retain their terms in [THIRD-PARTY-NOTICES.txt](THIRD-PARTY-NOTICES.txt).
