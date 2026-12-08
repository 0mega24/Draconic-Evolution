# Draconic-Evolution

Public fork of Brandon3055's Draconic Evolution for Minecraft 1.12.2 (Forge 14.23.5.2811).

## Build and test

| Verb | Does |
|---|---|
| `make build` | `assemble`: jars in `build/libs`, no checks |
| `make test` | `test` (no JUnit tests yet) |
| `make lint` | `checkstyleMain` (gate, 0 warnings) and `pmdMain` (report only, `build/reports/pmd/main.xml`) |
| `make fmt` / `fmt-check` | `format` / `formatCheck`: google-java-format 1.7, AOSP style |
| `make sync-lint` | Copy mortar's `checkstyle.xml` and `pmd.xml` at `MORTAR_REF` into `config/` |
| `make lint-sync-check` | Fail when `config/` differs from mortar at `MORTAR_REF` |
| `make clean` | `clean` |
| `make quick` | fmt-check, lint-sync-check, `git diff --check` |
| `make check` | Merge gate: quick, then Gradle `build` (compile, jars, Checkstyle, PMD, test) |

- ForgeGradle 2.3 on Gradle 4.10.3, Java 8 only. The Makefile takes JDK 8 from nixpkgs when
  `/usr/lib/jvm/java-8-openjdk` is missing. Do not change the Gradle or ForgeGradle version without the owner
  (decision D6, 2026-12-08): no mortar plugin, mortar-test or mc-harness here.
- Gradle `--offline` when the cache is warm; a fresh machine runs `make <verb> GRADLE_OFFLINE=` once.
- Lint tools: Checkstyle 9.3 (the last for Java 8) and PMD 7.17.0 (as mortar's plugin). Gradle 4.10 knows only
  PMD 6, so `build.gradle` puts `pmd-ant` and `pmd-java` on the `pmd` configuration.
- Lint rules: `config/checkstyle/checkstyle.xml` and `config/pmd/pmd.xml` are copies of mortar's
  (`build-logic/src/main/resources/mortar/`). Do not edit them here: change mortar, set `MORTAR_REF` in the
  Makefile to the new mortar commit and run `make sync-lint`. Needs the mortar checkout at `../mortar` (`MORTAR=`).
- No Checkstyle or PMD baseline (removed in PR #10); do not add one. Vendored `com/intellij/**` and `invtweaks/**`
  are not linted; the `api` source set is not linted.
- CI: `.github/workflows/build.yml` on GitHub runners (formatCheck, then `build`). The owner keeps it as it is.

## Rules for this repo

- Licence: "all rights reserved" (Brandon3055, `LICENSE`). No code from this repo goes into mortar or another
  repo, and no code from mortar goes in here except the lint rule files.
- The repo and every pushed branch are public.
- `.gitignore` ignores everything not listed: add a `!` line for each new top-level file or folder.

## Session start and end

Default.
