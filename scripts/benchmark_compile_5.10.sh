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
compile_packages "rv64-k5.10-debug" "xuantie-common-packages" "xuantie-debug-tools" "perf"
compile_packages "c906fd"  "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench"  "whetstone" "linpack" "circustent" "atomicbench"  "stream"
compile_packages "c910v2"  "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench"  "whetstone" "linpack" "circustent" "atomicbench"  "stream"
compile_packages "c920v2"  "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench"  "whetstone" "linpack" "circustent" "atomicbench"  "stream"
compile_packages "c906fdv" "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench"  "whetstone" "linpack" "circustent" "atomicbench"  "stream"
compile_packages "c908v"   "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench"  "whetstone" "linpack" "circustent" "atomicbench"  "stream" "aibench"
