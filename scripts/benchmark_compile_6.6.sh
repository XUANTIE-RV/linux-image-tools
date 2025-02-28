#!/bin/bash

#benchmark package & common package compile
compile_packages() {
    DISTRO=$1
    shift
    PACKAGES="$@"
    echo "CPU: $DISTRO package: $PACKAGES"
    DISTRO=$DISTRO bitbake $PACKAGES
}

#64 package compile
compile_packages "rv64-k6.6-debug" "xuantie-common-packages" "xuantie-debug-tools"
compile_packages "c908v_v2"   "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream"
compile_packages "c906fdv"    "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream"
compile_packages "c907fdv"    "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream" "aibench"
compile_packages "c907fdvm"   "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream"
compile_packages "c908v"      "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream" "aibench"
compile_packages "c920v2"     "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream"
compile_packages "r908fdv"    "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream" "aibench"
compile_packages "r908fdv-cp" "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream" "aibench"
compile_packages "c920v3"     "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream" "aibench"
compile_packages "c920v3-cp"  "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream"
compile_packages "r908fd"     "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream"
compile_packages "r908fd-cp"  "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream"
compile_packages "c906fd"     "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream"
compile_packages "c908"       "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream"
compile_packages "c910v2"     "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream"
compile_packages "c907fd"     "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2" "spec2006" "nbench" "whetstone" "linpack" "circustent" "atomicbench"  "stream"
#32 package compile
compile_packages "rv32-k6.6-debug" "xuantie-common-packages" "xuantie-debug-tools"
compile_packages "c907fd-rv32"   "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2"
compile_packages "c907fdv-rv32"  "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2"
compile_packages "c907fdvm-rv32" "coremark" "dhrystone" "unixbench" "lmbench" "sysbench" "iperf3" "iperf2"
