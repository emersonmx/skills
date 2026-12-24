#!/usr/bin/env bash

set -euo pipefail

cd "$(git rev-parse --show-toplevel)"

function main() {
    if (($# != 1)); then
        usage
        exit 2
    fi

    local mode="$1"

    case "$mode" in
    --check | --write) ;;
    *)
        echo "Unknown mode: $mode" >&2
        usage
        exit 2
        ;;
    esac

    pnpm exec prettier \
        "$mode" \
        --no-error-on-unmatched-pattern \
        "**/*.{md,json,yaml}"
}

function usage() {
    echo "Usage: ./scripts/format.sh <--check|--write>" >&2
}

main "$@"
