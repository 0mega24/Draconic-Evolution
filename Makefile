# Draconic-Evolution (ForgeGradle 2.3, Java 8). `make` or `make help` lists the targets.
SHELL := bash
.SHELLFLAGS := -euo pipefail -c
.DELETE_ON_ERROR:
.DEFAULT_GOAL := help
.SUFFIXES:
MAKEFLAGS += --warn-undefined-variables --no-builtin-rules --no-print-directory

# Every build and test runs at low CPU and IO priority, so the desktop stays usable while
# worktrees build. LOWPRIO=0 turns it off (benchmarks).
LOWPRIO ?= 1
ifeq ($(LOWPRIO),1)
$(shell renice -n 19 -p $$PPID >/dev/null 2>&1; ionice -c 3 -p $$PPID >/dev/null 2>&1)
endif

# Gradle 4.10 and ForgeGradle 2.3 run only on Java 8. A machine with no system JDK 8 (the dev VMs)
# takes it from nixpkgs.
JDK8 ?= /usr/lib/jvm/java-8-openjdk
ifeq ($(wildcard $(JDK8)/bin/java),)
JDK8 := $(shell nix build --no-link --print-out-paths nixpkgs\#jdk8)/lib/openjdk
endif
JAVA_HOME ?= $(JDK8)
export JAVA_HOME
# --offline only when the Gradle cache is warm; a fresh machine sets GRADLE_OFFLINE= once.
GRADLE_OFFLINE ?= --offline
GRADLE ?= ./gradlew $(GRADLE_OFFLINE) --console=plain
# The lint rules are copies of mortar's at a pinned commit; mortar sits next to this repo.
MORTAR ?= ../mortar
MORTAR_REF ?= ec7fb6e85742b03b3c17ef3f2f5abaca58d2c0c2
MORTAR_LINT := build-logic/src/main/resources/mortar
LINT_TOOLS := checkstyle pmd

.PHONY: help
help: ## Show this help
	@awk 'BEGIN {FS = ":.*##"} /^[a-zA-Z0-9_-]+:.*##/ {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2} /^##@/ {printf "\n\033[1m%s\033[0m\n", substr($$0, 5)}' $(MAKEFILE_LIST)

##@ Build
.PHONY: build clean
build: ## Jars in build/libs, no checks
	$(GRADLE) assemble

clean: ## Remove build output
	$(GRADLE) clean

##@ Quality
.PHONY: fmt fmt-check lint sync-lint lint-sync-check
fmt: ## Rewrite Java sources (google-java-format, AOSP)
	$(GRADLE) format

fmt-check: ## Fail on unformatted Java sources
	$(GRADLE) formatCheck

lint: ## Checkstyle (gate) and PMD (report only, build/reports/pmd)
	$(GRADLE) checkstyleMain pmdMain

sync-lint: ## Copy mortar's checkstyle.xml and pmd.xml at MORTAR_REF into config/
	for t in $(LINT_TOOLS); do git -C $(MORTAR) show $(MORTAR_REF):$(MORTAR_LINT)/$$t.xml > config/$$t/$$t.xml; done

lint-sync-check: ## Fail when config/ differs from mortar's lint rules at MORTAR_REF
	for t in $(LINT_TOOLS); do git -C $(MORTAR) show $(MORTAR_REF):$(MORTAR_LINT)/$$t.xml | diff - config/$$t/$$t.xml; done
	@echo "lint-sync-check: config/ equals mortar $(MORTAR_REF)"

##@ Tests
.PHONY: test
test: ## JUnit tests (none yet)
	$(GRADLE) test

##@ Gates
.PHONY: quick check
quick: fmt-check lint-sync-check ## No-compile checks
	@git diff --check

check: quick ## Merge gate: Gradle build (compile, jars, Checkstyle, PMD, tests)
	$(GRADLE) build
