#!/bin/bash

set -xe

#benchmark package & common package compile
compile_packages() {
    DISTRO=$1
    shift
    PACKAGES="$@"
    echo "CPU: $DISTRO package: $PACKAGES"
    DISTRO=$DISTRO bitbake $PACKAGES
}

#64 package compile
compile_packages "rv64-k5.10-debug" "xuantie-common-packages" "xuantie-debug-tools"
compile_packages "c910v2"  "coremark" "dhrystone" "whetstone" "linpack" "stream"
compile_packages "c920v2"  "coremark" "dhrystone" "whetstone" "linpack" "stream" "aibench"
compile_packages "c906fdv" "coremark" "dhrystone" "whetstone" "linpack" "stream"
compile_packages "c908v"   "coremark" "dhrystone" "whetstone" "linpack" "stream" "aibench"
