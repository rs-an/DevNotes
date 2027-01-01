#!/bin/zsh
set -euo pipefail
PROJECT_DIR="${0:A:h:h}"
cd "$PROJECT_DIR"
export SDKROOT="$(xcrun --show-sdk-path)"
export CLANG_MODULE_CACHE_PATH="$PROJECT_DIR/.build/checks-module-cache"
CHECK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/devnotes-checks.XXXXXX")"
trap 'rm -rf "$CHECK_DIR"' EXIT

run_check() {
    local name="$1"
    shift
    swiftc -swift-version 5 "$@" -o "$CHECK_DIR/$name"
    "$CHECK_DIR/$name"
}

common=(Sources/DevNotes/AppConfiguration.swift Sources/DevNotes/Models.swift Sources/DevNotes/LabelColor.swift Sources/DevNotes/NotesVault.swift)
run_check vault -parse-as-library "${common[@]}" Checks/NotesVaultChecks/main.swift
run_check access -parse-as-library "${common[@]}" Sources/DevNotes/LaunchAccess.swift Checks/LaunchAccessChecks/main.swift
run_check bindings Sources/DevNotes/Models.swift Sources/DevNotes/StableBindings.swift Checks/BindingChecks/main.swift
run_check dictation Sources/DevNotes/DictationTranscript.swift Checks/DictationTranscriptChecks/main.swift
run_check export Sources/DevNotes/TableExporter.swift Checks/TableExportChecks/main.swift
run_check markdown Sources/DevNotes/MarkdownTableParser.swift Checks/MarkdownTableChecks/main.swift
