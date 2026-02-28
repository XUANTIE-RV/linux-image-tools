#!/bin/bash

set -ex

SCRIPT_DIR="$(cd -- "$(dirname "$0")" >/dev/null 2>&1 ; pwd -P )"

ROOT_PATH=`pwd`
TOOLS_PATH="tools/bin2ext4"

SINGLE_CPU="false"
if [ -v DISTRO ]; then
    echo "DISTRO is ${DISTRO}"
    SINGLE_CPU="true"
    if [[ "$DISTRO" == *rv32* ]]; then
        SKIP_RV64_IMAGE="true"
        SKIP_RV32_IMAGE="false"
    else
        SKIP_RV64_IMAGE="false"
        SKIP_RV32_IMAGE="true"
    fi
fi
DISTRO=${DISTRO:-"rv64-k6.6-debug"}

MACHINE_64k6_DEBUG="riscv64-k6.6ry-kcdebug-tcxt"
MACHINE_32k6_DEBUG="riscv32-k6.6ry-kcdebug-tcxt"
DEB_PATH=${ROOT_PATH}"/../tmp-glibc/deploy/deb"
IMAGE_k230=${ROOT_PATH}"/../../../meta-k230/images/prebuit_20240828"
OPENTEE_BRINGUP_64k6_PATH=${ROOT_PATH}"/../tmp-glibc/work/riscv64_k6.6ry_kcdebug_tcxt-oe-linux/trusted-firmware-a/2.3-r0/git/build/qemu_xuantie/debug"
OPENTEE_TEEOS_64k6_PATH=${ROOT_PATH}"/../tmp-glibc/work/riscv64_k6.6ry_kcdebug_tcxt-oe-linux/optee-os/3.15-r0/build/out/riscv/core"

IMAGE_PATH_64k6_DEBUG=${ROOT_PATH}"/../tmp-glibc/deploy/images/riscv64-k6.6ry-kcdebug-tcxt"
IMAGE_PATH_64k6_DEFAULT=${ROOT_PATH}"/../tmp-glibc/deploy/images/riscv64-k6.6ry-kcdefault-tcxt"
IMAGE_PATH_32k6_DEBUG=${ROOT_PATH}"/../tmp-glibc/deploy/images/riscv32-k6.6ry-kcdebug-tcxt"
IMAGE_PATH_32k6_DEFAULT=${ROOT_PATH}"/../tmp-glibc/deploy/images/riscv32-k6.6ry-kcdefault-tcxt"
IMAGE_PATH_64QEMU_UBOOT=${ROOT_PATH}"/../tmp-glibc/work/riscv64-oe-linux/u-boot/1_2024.10-r0/build/qemu-riscv64_smode_defconfig"
IMAGE_PATH_64FPGA_UBOOT=${ROOT_PATH}"/../tmp-glibc/work/riscv64-oe-linux/u-boot-fpga/1_2024.10-r0/build/fpga_xuantie_riscv64_smode_defconfig"
IMAGE_PATH_32QEMU_UBOOT=${ROOT_PATH}"/../tmp-glibc/work/riscv32-oe-linux/u-boot/1_2024.10-r0/build/qemu-riscv32_smode_defconfig"
IMAGE_PATH_32FPGA_UBOOT=${ROOT_PATH}"/../tmp-glibc/work/riscv32-oe-linux/u-boot-fpga/1_2024.10-r0/build/fpga_xuantie_riscv32_smode_defconfig"


SKIP_RV64_IMAGE=${SKIP_RV64_IMAGE:-"false"}
if [ -d "${IMAGE_PATH_64k6_DEFAULT}" ] \
    && [ -d "${IMAGE_PATH_32k6_DEFAULT}" ] \
    && [ -d "${IMAGE_PATH_32k6_DEBUG}" ]; then
    SKIP_RV32_IMAGE=${SKIP_RV32_IMAGE:-"false"}
    SKIP_K230_IMAGE="false"
    SKIP_OPTEE_IMAGE="false"
    SKIP_DEB="false"
else
    SKIP_RV32_IMAGE=${SKIP_RV32_IMAGE:-"true"}
    SKIP_K230_IMAGE="true"
    SKIP_OPTEE_IMAGE="true"
    SKIP_DEB="true"
fi

if [ -d "${IMAGE_PATH_64FPGA_UBOOT}" ]; then
    SKIP_UBOOT_IMAGE="false"
else
    SKIP_UBOOT_IMAGE="true"
fi

VERSION="$1"

print_help(){
    echo -e "\033[32m ===\t\t This is a script used to generate Linux SDK \t\t\t==\033[0m"
    echo -e "\033[32m ** it will get MACHINE and IMAGE information from file build-id.txt saved in buildhistory** ==\033[0m"
}

do_copy_opensbi(){
    echo -e "\033[32m === copy opensbi image ==\033[0m"
    set -x
    mkdir -p archived/images/opensbi/
    if [ "${SKIP_RV64_IMAGE}" = "false" ] ; then
        OPENSBI_FULL_VERSION=""
        for d in ${SCRIPT_DIR}/../tmp-glibc/work/riscv64-oe-linux/opensbi/[0-9]*-[rR][0-9]*; do
            if [ -d "$d" ]; then
                OPENSBI_FULL_VERSION="$(basename "$d")"
                break
            fi
        done

        if [ -z "$OPENSBI_FULL_VERSION" ]; then
            echo "Warning: OpenSBI build dir not found, using fallback version 1.3"
            OPENSBI_VERSION="1.3"
        else
            OPENSBI_VERSION="${OPENSBI_FULL_VERSION%-r*}"
        fi
        cp ${IMAGE_PATH_64k6_DEBUG}/fw_dynamic.elf archived/images/opensbi/fw_dynamic-v${OPENSBI_VERSION}-rv64.elf
        if [ $? -ne 0 ]; then
            echo "failed to copy fw_dynamic.elf"
            exit -1
        fi
        cp ${IMAGE_PATH_64k6_DEBUG}/fw_dynamic.bin archived/images/opensbi/fw_dynamic-v${OPENSBI_VERSION}-rv64.bin
        if [ $? -ne 0 ]; then
            echo "failed to copy fw_dynamic.bin"
            exit -1
        fi
    fi
    if [ "${SKIP_RV32_IMAGE}" = "false" ] ; then
        OPENSBI_FULL_VERSION=""
        for d in ${SCRIPT_DIR}/../tmp-glibc/work/riscv32-oe-linux/opensbi/[0-9]*-[rR][0-9]*; do
            if [ -d "$d" ]; then
                OPENSBI_FULL_VERSION="$(basename "$d")"
                break
            fi
        done

        if [ -z "$OPENSBI_FULL_VERSION" ]; then
            echo "Warning: OpenSBI build dir not found, using fallback version 1.3"
            OPENSBI_VERSION="1.3"
        else
            OPENSBI_VERSION="${OPENSBI_FULL_VERSION%-r*}"
        fi
        cp ${IMAGE_PATH_32k6_DEBUG}/fw_dynamic.bin  archived/images/opensbi/fw_dynamic-v${OPENSBI_VERSION}-rv32.bin
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_32k6_DEBUG}/fw_dynamic.elf  archived/images/opensbi/fw_dynamic-v${OPENSBI_VERSION}-rv32.elf
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
    fi
}
do_copy_optee(){
    echo -e "\033[32m === copy optee image ==\033[0m"
    set -x
    mkdir -p archived/images/optee/kernel6.6-rv64-fpga/bringup
    mkdir -p archived/images/optee/kernel6.6-rv64-qemu/bringup
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${OPENTEE_BRINGUP_64k6_PATH}/bl1.bin archived/images/optee/kernel6.6-rv64-qemu/bringup
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${OPENTEE_BRINGUP_64k6_PATH}/bl2.bin archived/images/optee/kernel6.6-rv64-qemu/bringup
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${OPENTEE_BRINGUP_64k6_PATH}/bl31.bin archived/images/optee/kernel6.6-rv64-qemu/bringup
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${OPENTEE_BRINGUP_64k6_PATH}/fip.bin archived/images/optee/kernel6.6-rv64-qemu/bringup
    if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
    fi
    cp ${OPENTEE_BRINGUP_64k6_PATH}/nt_fw_content.crt archived/images/optee/kernel6.6-rv64-qemu/bringup
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${OPENTEE_BRINGUP_64k6_PATH}/nt_fw_key.crt archived/images/optee/kernel6.6-rv64-qemu/bringup
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${OPENTEE_BRINGUP_64k6_PATH}/soc_fw_content.crt archived/images/optee/kernel6.6-rv64-qemu/bringup
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${OPENTEE_BRINGUP_64k6_PATH}/soc_fw_key.crt archived/images/optee/kernel6.6-rv64-qemu/bringup
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${OPENTEE_BRINGUP_64k6_PATH}/tb_fw.crt archived/images/optee/kernel6.6-rv64-qemu/bringup
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${OPENTEE_BRINGUP_64k6_PATH}/tos_fw_content.crt archived/images/optee/kernel6.6-rv64-qemu/bringup
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${OPENTEE_BRINGUP_64k6_PATH}/tos_fw_key.crt archived/images/optee/kernel6.6-rv64-qemu/bringup
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${OPENTEE_BRINGUP_64k6_PATH}/trusted_key.crt archived/images/optee/kernel6.6-rv64-qemu/bringup
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    mkdir -p archived/images/optee/kernel6.6-rv64-qemu/tee-os
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${OPENTEE_TEEOS_64k6_PATH}/tee-header_v2.bin archived/images/optee/kernel6.6-rv64-qemu/tee-os/bl32.bin
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${OPENTEE_TEEOS_64k6_PATH}/tee-pager_v2.bin archived/images/optee/kernel6.6-rv64-qemu/tee-os/bl32_extra1.bin
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${OPENTEE_TEEOS_64k6_PATH}/tee-pageable_v2.bin archived/images/optee/kernel6.6-rv64-qemu/tee-os/bl32_extra2.bin
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${ROOT_PATH}/../tmp-glibc/work/riscv64_k6.6ry_kcdebug_tcxt-oe-linux/optee-os-fpga/3.15-r0/build/out/riscv/core/tee-pager_v2.bin archived/images/optee/kernel6.6-rv64-fpga/bringup
    cp ${ROOT_PATH}/../tmp-glibc/work/riscv64_k6.6ry_kcdebug_tcxt-oe-linux/trusted-firmware-a-fpga/2.3-r0/git/build/xiaohui/debug/bl31.bin archived/images/optee/kernel6.6-rv64-fpga/bringup
    set +x
}
do_copy_kernel(){
    echo -e "\033[32m === copy kernel6.6 image ==\033[0m"
    set -x
    mkdir -p archived/images/kernel
    if [ "${SKIP_RV64_IMAGE}" = "false" ] ; then
        cp ${IMAGE_PATH_64k6_DEBUG}/Image archived/images/kernel/Image-6.6-rv64-kcdebug
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_64k6_DEBUG}/vmlinux archived/images/kernel/vmlinux-6.6-rv64-kcdebug
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        if [ "${SINGLE_CPU}" = "false" ] ; then
            cp ${IMAGE_PATH_64k6_DEFAULT}/Image archived/images/kernel/Image-6.6-rv64-kcdefault
            if [ $? -ne 0 ]; then
                echo "failed"
                exit -1
            fi
            cp ${IMAGE_PATH_64k6_DEFAULT}/vmlinux archived/images/kernel/vmlinux-6.6-rv64-kcdefault
            if [ $? -ne 0 ]; then
                echo "failed"
                exit -1
            fi
        fi
    fi
    if [ "${SKIP_RV32_IMAGE}" = "false" ] ; then
        cp ${IMAGE_PATH_32k6_DEBUG}/Image archived/images/kernel/Image-6.6-rv32-kcdebug
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_32k6_DEBUG}/vmlinux archived/images/kernel/vmlinux-6.6-rv32-kcdebug
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        if [ "${SINGLE_CPU}" = "false" ] ; then
            cp ${IMAGE_PATH_32k6_DEFAULT}/Image archived/images/kernel/Image-6.6-rv32-kcdefault
            if [ $? -ne 0 ]; then
                echo "failed"
                exit -1
            fi
            cp ${IMAGE_PATH_32k6_DEFAULT}/vmlinux archived/images/kernel/vmlinux-6.6-rv32-kcdefault
            if [ $? -ne 0 ]; then
                echo "failed"
                exit -1
            fi
        fi
    fi
}

do_copy_uboot (){
    echo -e "\033[32m === copy u-boot image ==\033[0m"
    set -x
    mkdir -p archived/images/u-boot/
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    if [ "${SKIP_RV64_IMAGE}" = "false" ] ; then
        cp ${IMAGE_PATH_64QEMU_UBOOT}/u-boot archived/images/u-boot/u-boot-qemu-rv64.elf
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_64QEMU_UBOOT}/u-boot.bin archived/images/u-boot/u-boot-qemu-rv64.bin
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_64FPGA_UBOOT}/u-boot archived/images/u-boot/u-boot-fpga-rv64.elf
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_64FPGA_UBOOT}/u-boot.bin archived/images/u-boot/u-boot-fpga-rv64.bin
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
    fi
    if [ "${SKIP_RV32_IMAGE}" = "false" ] ; then
        cp ${IMAGE_PATH_32QEMU_UBOOT}/u-boot.bin archived/images/u-boot/u-boot-qemu-rv32.bin
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_32QEMU_UBOOT}/u-boot archived/images/u-boot/u-boot-qemu-rv32.elf
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_32FPGA_UBOOT}/u-boot.bin archived/images/u-boot/u-boot-fpga-rv32.bin
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_32FPGA_UBOOT}/u-boot archived/images/u-boot/u-boot-fpga-rv32.elf
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
    fi
}


#cp k230 image
do_copy_k230(){
    mkdir -p archived/k230
    cp -r ${IMAGE_k230}/* archived/k230 && rm -rf archived/k230/post-image.sh
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
}

do_copy_uboot (){
    echo -e "\033[32m === copy u-boot image ==\033[0m"
    set -x
    mkdir -p archived/images/u-boot/
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    if [ "${SKIP_RV64_IMAGE}" = "false" ] ; then
        cp ${IMAGE_PATH_64QEMU_UBOOT}/u-boot archived/images/u-boot/u-boot-qemu-rv64.elf
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_64QEMU_UBOOT}/u-boot.bin archived/images/u-boot/u-boot-qemu-rv64.bin
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_64FPGA_UBOOT}/u-boot archived/images/u-boot/u-boot-fpga-rv64.elf
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_64FPGA_UBOOT}/u-boot.bin archived/images/u-boot/u-boot-fpga-rv64.bin
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
    fi
    if [ "${SKIP_RV32_IMAGE}" = "false" ] ; then
        cp ${IMAGE_PATH_32QEMU_UBOOT}/u-boot.bin archived/images/u-boot/u-boot-qemu-rv32.bin
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_32QEMU_UBOOT}/u-boot archived/images/u-boot/u-boot-qemu-rv32.elf
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_32FPGA_UBOOT}/u-boot.bin archived/images/u-boot/u-boot-fpga-rv32.bin
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_32FPGA_UBOOT}/u-boot archived/images/u-boot/u-boot-fpga-rv32.elf
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
    fi
}

# copy rootfs,if more than one rootfs have been compiled, all of them will be copied
do_copy_rootfs(){
    echo -e "\033[32m === copy rootfs,if more than one rootfs have been compiled, all of them will be copied ==\033[0m"
    set -x
    mkdir -p archived/images/rootfs
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    if [ "${SKIP_RV64_IMAGE}" = "false" ] ; then
        cp ${IMAGE_PATH_64k6_DEBUG}/${IMAGE}-${MACHINE_64k6_DEBUG}.ext4 archived/images/rootfs/rootfs.xuantie-image-rv64-6.6-lite.ext4
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_64k6_DEBUG}/${IMAGE}-${MACHINE_64k6_DEBUG}.cpio.gz archived/images/rootfs/rootfs.xuantie-image-rv64-6.6-lite.cpio.gz
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
    fi
    if [ "${SKIP_RV32_IMAGE}" = "false" ] ; then
        cp ${IMAGE_PATH_32k6_DEBUG}/${IMAGE}-${MACHINE_32k6_DEBUG}.ext4 archived/images/rootfs/rootfs.xuantie-image-rv32-6.6-lite.ext4
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_32k6_DEBUG}/${IMAGE}-${MACHINE_32k6_DEBUG}.cpio.gz archived/images/rootfs/rootfs.xuantie-image-rv32-6.6-lite.cpio.gz
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
    fi
    cp -r ${ROOT_PATH}"/../../../meta-xuantie/recipes-bsp/hw-c9xx/files/fpga"  archived/
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    #cp -r ${ROOT_PATH}"/../../../meta-xuantie/recipes-bsp/hw-c9xx/files/qemu"  archived/
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    #cp -r ${ROOT_PATH}"/../../../meta-xuantie/recipes-bsp/hw-c9xx/files/qemu"  archived/
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp -r ${ROOT_PATH}"/../../../riscv-toolchain-gcc/bin/riscv64-unknown-linux-gnu-gdb" archived/fpga/riscv64-linux-gdb
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    set +x
}
do_copy_zsb(){
    echo -e "\033[32m === copy zsb, all of them will be copied ==\033[0m"
    set -x
    mkdir -p archived/images/zsb
    if [ "${SKIP_RV64_IMAGE}" = "false" ] ; then
        cp ${IMAGE_PATH_64k6_DEBUG}/zero_stage_boot.bin archived/images/zsb/zero_stage_boot-rv64.bin
        cp ${IMAGE_PATH_64k6_DEBUG}/zero_stage_boot.elf archived/images/zsb/zero_stage_boot-rv64.elf
    fi
    if [ "${SKIP_RV32_IMAGE}" = "false" ] ; then
        cp ${IMAGE_PATH_32k6_DEBUG}/zero_stage_boot.bin archived/images/zsb/zero_stage_boot-rv32.bin
        cp ${IMAGE_PATH_32k6_DEBUG}/zero_stage_boot.elf archived/images/zsb/zero_stage_boot-rv32.elf
    fi
}

do_copy_tools(){
    echo -e "\033[32m === copy tools ==\033[0m"
    set -x
    mkdir -p archived/
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp -rfd ${SCRIPT_DIR}/tools  archived/
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    set +x
}

# copy deb
do_copy_deb(){
    cmd_args=$*
    for item in $cmd_args; do
        if [ "$item" = "no-deb" ]; then
            echo "do_copy_deb() does not executed"
            return 0
        fi
    done

    echo -e "\033[32m === copy deb ==\033[0m"
    set -x
    cp -r ${DEB_PATH} ./
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    set +x
}

do_tarball(){
    cmd_args=$*
    version=$1
    if [ -z "$version" ]; then
        echo "请输入 version number"
        return 1
    fi
    for item in $cmd_args; do
        if [ "$item" = "no-tarball" ]; then
            echo "do_tarball() does not executed"
            return 0
        fi
    done
    echo -e "\033[32m === build tarball for ${MACHINE} ==\033[0m"
    set -x
    mkdir -p tarball
    rm -rf ./tmp/sdk_tarball
    mkdir -p ./tmp/sdk_tarball/
    cp -r archived ./tmp/sdk_tarball/
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cd ./tmp/sdk_tarball/ && tar -zcvf xuantie-linux-${version}-6.6.tar.gz archived && cd -
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ./tmp/sdk_tarball/xuantie-linux-${version}-6.6.tar.gz ./tarball/
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    rm -rf ./tmp
    set +x
}

do_work(){
    cmd_args=$*

    echo -e "\033[32m === copy images, go through every MACHINE and copy target images ==\033[0m"
    do_copy_tools
    BUILD_INFO_FILE=`find ${ROOT_PATH}/../buildhistory/  -name build-id.txt`
    echo "BUILD_INFO_FILE="${BUILD_INFO_FILE}
    for file in ${BUILD_INFO_FILE}
    do
        info=`cat ${file} |head -n 1`
        echo ${info}
        MACHINE=`echo ${info} |cut -d \: -f 1`
        #echo "MACHINE="${MACHINE}
        IMAGE=`echo ${info} | cut -d \: -f 2 |cut -d ' ' -f 2`
        echo "----------IMAGE="${IMAGE}
        distro=`cat ${file} | grep -w DISTRO | sed -n 's/.*=\s*"\([^"]*\)".*/\1/p'`
        echo "----------distro="${distro}
        if [[ "${distro}" != "${DISTRO}" ]]; then
            continue
        fi
        if [ "${SINGLE_CPU}" = "true" ] ; then
            IMAGE_PATH_64k6_DEBUG=${ROOT_PATH}"/../tmp-glibc/deploy/images/${MACHINE}"
            IMAGE_PATH_32k6_DEBUG=${ROOT_PATH}"/../tmp-glibc/deploy/images/${MACHINE}"
            MACHINE_64k6_DEBUG=${MACHINE}
            MACHINE_32k6_DEBUG=${MACHINE}
        fi
        #IMAGE_PATH=${ROOT_PATH}"/../tmp-glibc/deploy/images/"${MACHINE}
        #TARGET=`echo ${IMAGE##*-}`
        #echo "TARGET="${TARGET}

        #echo "create images/"${MACHINE}
        #mkdir -p images/${MACHINE}

        echo -e "\033[36m copy ${MACHINE} images\033[0m"
        do_copy_opensbi
        do_copy_rootfs
        #do_copy_optee
        if [ "${SKIP_UBOOT_IMAGE}" = "false" ] ; then
            do_copy_uboot
        fi
        do_copy_kernel
        do_copy_zsb
        if [ "${SKIP_K230_IMAGE}" = "false" ] ; then
            do_copy_k230
        fi
        do_tarball $cmd_args
        #break
    done
    mkdir -p ${SCRIPT_DIR}/${VERSION}
    mv tarball ${SCRIPT_DIR}/${VERSION}
    if [ ! -f archived/images/rootfs/rootfs.xuantie-image-rv64-6.6-lite.ext4 ] \
    && [ ! -f archived/images/rootfs/rootfs.xuantie-image-rv32-6.6-lite.ext4 ]; then
        echo "failed: no rootfs"
        exit -1
    fi
    if [ "${SKIP_DEB}" = "false" ] ; then
        do_copy_deb $cmd_args
    fi
}

finish(){
    echo -e -e "\033[32m Done \033[0m"
}

# start from here
cmd_args=$*

print_help
do_work $cmd_args
finish
echo "All done, SUCCESS!"
