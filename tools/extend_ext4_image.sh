#!/bin/bash

# Check parameters
if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <ext4_image> <size_MB>"
    exit 1
fi

IMAGE_FILE="$1"
SIZE_MB="$2"

# Check if the image file exists
if [ ! -f "$IMAGE_FILE" ]; then
    echo "file $IMAGE_FILE does not exist."
    exit 1
fi

# Retrieve the available space (MB) of the storage device where the file is located
avail_mb=$(df -BM --output=avail "$IMAGE_FILE" | awk 'NR==2 {gsub("M","",$1); print $1}')

if [ -z "$avail_mb" ]; then
    echo "Error: Failed to check available space for '$IMAGE_FILE'."
else
    # Check if the available space is sufficient
    if [ "$avail_mb" -lt "$SIZE_MB" ]; then
        echo "Error: Insufficient space. Available: ${avail_mb}M, Required: ${SIZE_MB}M."
        exit 1
    fi
fi

# Check file system
e2fsck -f -y "$IMAGE_FILE"
if [ $? -ne 0 ]; then
    echo "File system check failed."
    exit 1
fi

resize2fs "$IMAGE_FILE" ${SIZE_MB}M
if [ $? -ne 0 ]; then
    echo "resize failed."
    exit 1
fi
echo "resize success."
exit 0