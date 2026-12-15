# Project dependencies

Arya resolves dependencies from `arya.json` and `arya.lock`. The manifest may include the name, entry and target produced by `arya create`. Add a `dependencies` object to declare packages.

```json
{
  "name": "ledger",
  "entry": "main.arya",
  "target": "native",
  "dependencies": {
    "reports": { "path": "./packages/reports", "version": "1.0.0" },
    "rules": {
      "git": "https://github.com/example/ledger-rules.git",
      "ref": "refs/tags/v1.0.0",
      "entry": "src/main.arya"
    }
  }
}
```

```arya
use arya "dep:reports" as reports
use arya "dep:rules" as rules
```

A package defaults to `main.arya` at its root. Set `entry` to a relative source file to override it. Local paths are relative to the declaring manifest. An optional `version` pins the exact `version` string declared by the dependency package in its own `arya.json`. Git dependencies may also declare an exact version. Git accepts HTTPS, SSH and absolute file URLs. A Git ref defaults to `HEAD`. A package can declare its own dependencies in its manifest. A local dependency declared within a Git checkout stays within that checkout.

## Lock and install

Run `arya deps sync` in the project to create the lockfile on first use. Commit `arya.json` and `arya.lock` and include any local package source in the checkout. A subsequent sync fetches missing Git packages at their locked commits. The Git server must still make those commits available.

`arya deps update` resolves the current refs again and records intentional manifest or source changes. Each Git dependency records its resolved commit. Each local dependency records a fingerprint of its Arya source and manifest. The same fingerprint also checks cached Git source. Git packages are stored in the project's `.arya/deps` directory.

The dependency workflow requires Git. Local dependencies and already installed Git commits work offline. Ordinary standalone Arya builds keep their existing toolchain requirements. Once the packages are installed, `check`, `build`, `run` and the language server use the local lock and cache. Relative imports stay within their package. Dependency inputs are regular source files, with Git submodules left out of the checkout.

See the [exact-money tutorial](exact-money-tutorial.md) for a complete project that uses a local package.
