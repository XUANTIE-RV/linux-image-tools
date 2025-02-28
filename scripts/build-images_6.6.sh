#!/bin/bash

commands=(
    "DISTRO=rv64-k6.6-debug bitbake xuantie-image-lite"
    "DISTRO=rv64-k6.6-debug bitbake  u-boot"
    "DISTRO=rv64-k6.6-debug bitbake u-boot-fpga"
    "DISTRO=rv64-k6.6-debug bitbake optee-os"
    "DISTRO=rv64-k6.6-debug bitbake trusted-firmware-a"
    "DISTRO=rv64-k6.6-debug bitbake optee-os-fpga"
    "DISTRO=rv64-k6.6-debug bitbake trusted-firmware-a-fpga"
    "DISTRO=rv64-k6.6-debug bitbake optee-client optee-examples optee-test"
    "DISTRO=rv64-k6.6-default bitbake xuantie-image-lite"
    "DISTRO=rv64-k6.6-default bitbake linux-xuantie"
    "DISTRO=rv32-k6.6-debug bitbake xuantie-image-lite"
    "DISTRO=rv32-k6.6-debug bitbake  u-boot"
    "DISTRO=rv32-k6.6-debug bitbake u-boot-fpga"
    "DISTRO=rv32-k6.6-default bitbake linux-xuantie"
)

for cmd in "${commands[@]}"; do
    echo "Executing: $cmd"
    eval $cmd  
done

echo "All commands executed."

