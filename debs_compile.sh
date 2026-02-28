#!/bin/bash

set -ex

SCRIPT_DIR="$(cd -- "$(dirname "$0")" >/dev/null 2>&1 ; pwd -P )"
cd $SCRIPT_DIR

if [[ $# -ne 1 ]]; then
    echo "Usage: $0 <build_target>" >&2
    echo "Supported targets: 5.10, 6.6, rva23" >&2
    exit 1
fi

BUILD_TARGET="$1"

case "${BUILD_TARGET}" in
    5.10|6.6|rva23) ;;
    *)
        echo "Error: Invalid BUILD_TARGET: '${BUILD_TARGET}'. Must be one of: 5.10, 6.6, rva23." >&2
        exit 1
        ;;
esac

case "${BUILD_TARGET}" in
    "6.6")
        echo "Compiling for 6.6"
        ./scripts/benchmark_compile_6.6.sh
        ;;

    "5.10")
        echo "Compiling for 5.10"
        ./scripts/benchmark_compile_5.10.sh
        ;;

    "rva23")
        echo "Compiling for rva23"
        ./scripts/benchmark_compile_6.6_rva23.sh
        ;;

    *)
        echo "Error: Unsupported combination: BUILD_TARGET=${BUILD_TARGET}" >&2
        exit 1
        ;;
esac
