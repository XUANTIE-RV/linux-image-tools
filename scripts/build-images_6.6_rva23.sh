#!/bin/bash

set -xe

commands=(
    "DISTRO=rva23u64-k6.6-default bitbake xuantie-image-lite xuantie-image-lite-debug"
    "DISTRO=rva23u64-k6.6-debug bitbake linux-xuantie"
)

for cmd in "${commands[@]}"; do
    echo "Executing: $cmd"
    eval $cmd
done

echo "All commands executed."

