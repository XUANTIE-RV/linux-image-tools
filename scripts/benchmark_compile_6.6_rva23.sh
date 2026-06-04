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
compile_packages "rva23u64-k6.6-debug" "xuantie-common-packages" "xuantie-debug-tools"
compile_packages "rva23u64-k6.6-default" "xuantie-common-packages" "xuantie-debug-tools"
compile_packages "xt-c930v-cp"    "coremark" "dhrystone" "whetstone" "linpack" "stream"
compile_packages "xt-c9251fdvkt"    "coremark" "dhrystone" "whetstone" "linpack" "stream"
compile_packages "xt-c9501fdvkmt" "coremark" "dhrystone" "whetstone" "linpack" "stream"
compile_packages "xt-c9501fdvkt"  "coremark" "dhrystone" "whetstone" "linpack" "stream"
