#!/bin/bash

set -xe

commands=(
    "DISTRO=rv64-k5.10-debug bitbake linux-xuantie opensbi xuantie-image-lite"
    "DISTRO=rv64-k5.10-default bitbake linux-xuantie"
    "DISTRO=rv64-k5.10-default@c906fdv bitbake linux-xuantie"
    "DISTRO=rv64-k5.10-kcdebug@c906fdv bitbake linux-xuantie"
    "DISTRO=rv64-k5.10-default@c908v bitbake linux-xuantie"
    "DISTRO=rv64-k5.10-kcdebug@c908v bitbake linux-xuantie"

)

for cmd in "${commands[@]}"; do
    echo "Executing: $cmd"
    eval $cmd
done

echo "All commands executed."

