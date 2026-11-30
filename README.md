# LocalCommander for Homebrew

[![Homebrew validation](https://github.com/Arcix3122/homebrew-localcommander/actions/workflows/homebrew.yml/badge.svg)](https://github.com/Arcix3122/homebrew-localcommander/actions/workflows/homebrew.yml)

Install the open-source [LocalCommander MCP client](https://github.com/Arcix3122/localcommander-mcp)
with Homebrew on macOS or Linux.

**Status: published and validated on macOS and Linux.**
The [successful validation run](https://github.com/Arcix3122/homebrew-localcommander/actions/runs/46427071256)
completed on 2026-11-30 for formula commit
[`0faddcd`](https://github.com/Arcix3122/homebrew-localcommander/commit/0faddcdb3488fd530bce48aab5346bf8f46fb7dd).
Both platforms passed installation, functional tests, strict online audit and style.

## Install

```sh
brew install arcix3122/localcommander/localcommander
localcommander --version
localcommander setup
```

This installs the MCP client. You also need a LocalCommander account and an
online, paired device. Install and pair the separate device agent at
[localcommander.com.pl/connect](https://localcommander.com.pl/connect).

Installing the formula does not sign in, modify AI client settings, or start a
background service. Run setup yourself and choose Claude Desktop, Claude Code,
Cursor or Codex. Preview a setup first with:

```sh
localcommander setup --client cursor --dry-run
```

The CLI runs on the Homebrew host. Device capabilities depend on the separate
agent; this formula is not a native macOS device-control application.

## Package integrity and dependencies

Version `0.1.0` comes from the versioned GitHub release asset. Both source inputs
were downloaded from their public URLs without authentication and verified:

| Input | SHA-256 |
| --- | --- |
| `localcommander-0.1.0.tgz` | `0b75a8c4e5f9e2cbcd1ee83632a07c8ade06aa6c5832809261f0b024cbf11a7d` |
| `package-lock.json` at tag `v0.1.0` | `e2ac6159604ee859fd338e465cf2f8158b1c855b052e8107e6f98b204931b76c` |

The formula depends on Homebrew's `node`; the client requires Node.js 22.12 or
later. Its npm dependencies are installed under the formula's private `libexec`
prefix using Homebrew's standard npm helper, with lifecycle scripts disabled.

The separate, checksummed release lockfile is staged as `npm-shrinkwrap.json`
and included in the build copy's package allowlist. This preserves the release
dependency graph during installation. The source release tarball is unchanged.

For Claude Desktop, the Homebrew build generates configuration pointing to
Homebrew's absolute Node path and the installed client under its stable `opt`
path. Starting that bridge does not download another client through `npx`.
Other supported AI clients retain their native remote MCP configuration.

## Validation

The initial successful run used GitHub-hosted runners with Homebrew `7.0.18`
and the Homebrew `node` formula `26.13.1_4`:

| Runner | Observed environment | Install | Functional test | Audit | Style |
| --- | --- | --- | --- | --- | --- |
| `macos-latest` | macOS 26.7.2, arm64 | Passed | Passed | Passed | Passed |
| `ubuntu-latest` | Ubuntu 26.04.1 LTS, x86_64 | Passed | Passed | Passed | Passed |

This run did not cover Intel macOS or ARM Linux.

The GitHub Actions workflow runs on macOS and Linux and performs:

1. Installation from the source release and locked dependencies.
2. Functional tests of `--version` and generated Cursor/Claude Desktop config.
3. Checks of the installed transport dependency and local configuration paths.
4. Homebrew strict audit and formula style checks.

Functional tests do not sign in, connect to a paired device, or execute device
tools. A green Homebrew workflow verifies this installation and offline CLI
scope; it does not certify the full OAuth/device workflow.

To repeat the checks on a supported Homebrew host:

```sh
brew install --build-from-source arcix3122/localcommander/localcommander
brew test --verbose arcix3122/localcommander/localcommander
brew audit --strict --online --formula arcix3122/localcommander/localcommander
brew style arcix3122/localcommander/localcommander
```

## License and support

The formula and this client are MIT licensed. That license does not change the
terms of the LocalCommander service or device agents. This is an upstream tap,
not a package reviewed or endorsed by `homebrew/core` maintainers.

- [Client documentation](https://github.com/Arcix3122/localcommander-mcp#readme)
- [Report a packaging problem](https://github.com/Arcix3122/homebrew-localcommander/issues)
- [Homebrew Node.js formula guidance](https://docs.brew.sh/Language-Specific-Formulae#nodejs)
- [Homebrew setup action](https://github.com/Homebrew/actions/tree/main/setup-homebrew)
