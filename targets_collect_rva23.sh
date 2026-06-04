#!/bin/bash
set -ex

SCRIPT_DIR="$(cd -- "$(dirname "$0")" >/dev/null 2>&1 ; pwd -P )"


IMAGEDIR_NAME="images-rva23"
SKIP_64k6_DEFAULT_KERNEL_IMAGE=${SKIP_64k6_DEFAULT_KERNEL_IMAGE:-"false"}
SKIP_64k6_DEBUG_KERNEL_IMAGE=${SKIP_64k6_DEBUG_KERNEL_IMAGE:-"false"}
SKIP_XT_C930V_DEB=${SKIP_XT_C930V_DEB:-"false"}
SKIP_XT_C925V_DEB=${SKIP_XT_C925V_DEB:-"false"}
SKIP_XT_C9501FDVKMT_DEB=${SKIP_XT_C9501FDVKMT_DEB:-"false"}
SKIP_XT_C9501FDVKT_DEB=${SKIP_XT_C9501FDVKT_DEB:-"false"}

VERSION="$1"

ROOT_PATH=`pwd`
TOOLS_PATH="tools/bin2ext4"

DEB_PATH=${ROOT_PATH}"/../tmp-glibc/deploy/deb"

IMAGE_PATH_64k6_DEBUG=${ROOT_PATH}"/../tmp-glibc/deploy/images/rva23u64-k6.6ry-kcdebug-tcxt"
IMAGE_PATH_64k6_DEFAULT=${ROOT_PATH}"/../tmp-glibc/deploy/images/rva23u64-k6.6ry-kcdefault-tcxt"

print_help(){
    echo -e "\033[32m ===\t\t This is a script used to generate Linux SDK \t\t\t==\033[0m"
    echo -e "\033[32m ** it will get MACHINE and IMAGE information from file build-id.txt saved in buildhistory** ==\033[0m"
}

do_copy_opensbi(){
    echo -e "\033[32m === copy opensbi image ==\033[0m"
    set -x
    mkdir -p archived/${IMAGEDIR_NAME}/opensbi/
    cp ${IMAGE_PATH_64k6_DEFAULT}/fw_dynamic.elf  archived/${IMAGEDIR_NAME}/opensbi/fw_dynamic-v1.7-rv64.elf
    if [ $? -ne 0 ]; then
        echo  "failed"
        exit -1
    fi
    cp ${IMAGE_PATH_64k6_DEFAULT}/fw_dynamic.bin  archived/${IMAGEDIR_NAME}/opensbi/fw_dynamic-v1.7-rv64.bin
    if [ $? -ne 0 ]; then
        echo  "failed"
        exit -1
    fi
}

do_copy_kernel(){
    echo -e "\033[32m === copy kernel6.6 image ==\033[0m"
    set -x
    mkdir -p archived/${IMAGEDIR_NAME}/kernel
    if [ "${SKIP_64k6_DEFAULT_KERNEL_IMAGE}" = "false" ] ; then
        cp ${IMAGE_PATH_64k6_DEFAULT}/Image archived/${IMAGEDIR_NAME}/kernel/Image-6.6-rv64-kcdefault
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_64k6_DEFAULT}/vmlinux archived/${IMAGEDIR_NAME}/kernel/vmlinux-6.6-rv64-kcdefault
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        ASM_FILE_NAME="vmlinux-6.6-rv64-kcdefault.asm"
        cp ${IMAGE_PATH_64k6_DEFAULT}/vmlinux.asm archived/${IMAGEDIR_NAME}/kernel/${ASM_FILE_NAME}
        cd archived/${IMAGEDIR_NAME}/kernel/
        tar -czvf ${ASM_FILE_NAME}.tgz ${ASM_FILE_NAME}
        rm ${ASM_FILE_NAME}
        cd -
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
    fi
    if [ "${SKIP_64k6_DEBUG_KERNEL_IMAGE}" = "false" ] ; then
        cp ${IMAGE_PATH_64k6_DEBUG}/Image archived/${IMAGEDIR_NAME}/kernel/Image-6.6-rv64-kcdebug
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        cp ${IMAGE_PATH_64k6_DEBUG}/vmlinux archived/${IMAGEDIR_NAME}/kernel/vmlinux-6.6-rv64-kcdebug
        if [ $? -ne 0 ]; then
            echo "failed"
            exit -1
        fi
        ASM_FILE_NAME="vmlinux-6.6-rv64-kcdebug.asm"
        cp ${IMAGE_PATH_64k6_DEBUG}/vmlinux.asm archived/${IMAGEDIR_NAME}/kernel/${ASM_FILE_NAME}
        cd archived/${IMAGEDIR_NAME}/kernel/
        tar -czvf ${ASM_FILE_NAME}.tgz ${ASM_FILE_NAME}
        rm ${ASM_FILE_NAME}
        cd -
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
    mkdir -p archived/${IMAGEDIR_NAME}/rootfs
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi

    if [ "$IMAGE" == "xuantie-image-lite" ]; then
    	IMAGE_PATH=${IMAGE_PATH_64k6_DEFAULT}
    	IMAGE_MACHINE_NAME="rva23u64-k6.6ry-kcdefault-tcxt"
        DEST_IMAGE_NAME="rootfs.xuantie-image-rv64-6.6-lite"
    elif [ "$IMAGE" == "xuantie-image-lite-debug" ]; then
    	IMAGE_PATH=${IMAGE_PATH_64k6_DEFAULT}
    	IMAGE_MACHINE_NAME="rva23u64-k6.6ry-kcdefault-tcxt"
        DEST_IMAGE_NAME="rootfs.xuantie-image-rv64-6.6-lite-debug"
    else
        return 0
    fi

    cp ${IMAGE_PATH}/${IMAGE}-${IMAGE_MACHINE_NAME}.ext4 archived/${IMAGEDIR_NAME}/rootfs/${DEST_IMAGE_NAME}.ext4
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ${IMAGE_PATH}/${IMAGE}-${IMAGE_MACHINE_NAME}.cpio.gz archived/${IMAGEDIR_NAME}/rootfs/${DEST_IMAGE_NAME}.cpio.gz
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi

    cp -rd ${IMAGE_PATH_64k6_DEFAULT}/fpga archived/
    if [ $? -ne 0 ]; then
        echo "fpga copy failed"
        exit -1
    fi

    set +x
}

do_copy_zsb(){
    echo -e "\033[32m === copy zsb, all of them will be copied ==\033[0m"
    set -x
    mkdir -p archived/${IMAGEDIR_NAME}/zsb
    cp ${IMAGE_PATH_64k6_DEFAULT}/zero_stage_boot* archived/${IMAGEDIR_NAME}/zsb/
}

do_copy_tools(){
    echo -e "\033[32m === copy tools ==\033[0m"
    mkdir -p archived/
    cp -rfd ${SCRIPT_DIR}/tools archived/
    if [ $? -ne 0 ]; then
        echo "copy tools failed"
        exit -1
    fi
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
    mkdir -p deb/common
    cp -r ${DEB_PATH}/all/* ./deb/common
    cp -r ${DEB_PATH}/riscv64/* ${DEB_PATH}/c9xx-riscv64/* ./deb/common
    if [ "${SKIP_64k6_DEBUG_KERNEL_IMAGE}" = "false" ] ; then
        cp -r ${DEB_PATH}/rva23u64_k6.6ry_kcdebug_tcxt deb/kernel_6.6_debug
    fi
    if [ "${SKIP_64k6_DEFAULT_KERNEL_IMAGE}" = "false" ] ; then
        cp -r ${DEB_PATH}/rva23u64_k6.6ry_kcdefault_tcxt deb/kernel_6.6_default
    fi
    if [ "${SKIP_XT_C930V_DEB}" = "false" ] ; then
        cp -r ${DEB_PATH}/xt-c930v-cp deb/xt-c930v-cp
        cp -r ${DEB_PATH}/xt-c930v-cp_external/* deb/xt-c930v-cp
    fi
    if [ "${SKIP_XT_C925V_DEB}" = "false" ] ; then
        cp -r ${DEB_PATH}/xt-c9251fdvkt deb/xt-c9251fdvkt
        cp -r ${DEB_PATH}/xt-c9251fdvkt_external/* deb/xt-c9251fdvkt
    fi
    if [ "${SKIP_XT_C9501FDVKMT_DEB}" = "false" ] ; then
        cp -r ${DEB_PATH}/xt-c9501fdvkmt deb/xt-c9501fdvkmt
        cp -r ${DEB_PATH}/xt-c9501fdvkmt_external/* deb/xt-c9501fdvkmt
    fi
    if [ "${SKIP_XT_C9501FDVKT_DEB}" = "false" ] ; then
        cp -r ${DEB_PATH}/xt-c9501fdvkt deb/xt-c9501fdvkt
        cp -r ${DEB_PATH}/xt-c9501fdvkt_external/* deb/xt-c9501fdvkt
    fi
    cd deb
    for i in `ls`; do
        echo $i;
        cd $i;
        apt-ftparchive packages . | gzip -9c > Packages.gz
        gunzip -f -k Packages.gz
        apt-ftparchive release ./ > Release
        cd -
    done
    cd -
    set +x
}

do_tarball(){
    cmd_args=$*
    version=$1
    if [ -z "$version" ]; then
        echo "please input version number"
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

    cd ./tmp/sdk_tarball/ && tar -zcvf xuantie-linux-${version}-6.6-rva23.tar.gz archived && cd -
    if [ $? -ne 0 ]; then
        echo "failed"
        exit -1
    fi
    cp ./tmp/sdk_tarball/xuantie-linux-${version}-6.6-rva23.tar.gz ./tarball/
    cd ./tarball/ && md5sum xuantie-linux-${version}-6.6-rva23.tar.gz > md5.txt && cd -

    rm -rf ./tmp
    set +x
}

do_work(){
    cmd_args=$*

    mkdir -p ${ROOT_PATH}/archived/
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
        #IMAGE_PATH=${ROOT_PATH}"/../tmp-glibc/deploy/images/"${MACHINE}
        #TARGET=`echo ${IMAGE##*-}`
        #echo "TARGET="${TARGET}

        #echo "create images/"${MACHINE}
        #mkdir -p images/${MACHINE}

        echo -e "\033[36m copy ${MACHINE} images\033[0m"
        do_copy_opensbi
        do_copy_rootfs
        do_copy_kernel
        do_copy_zsb
        #break
    done
    do_tarball $cmd_args
    do_copy_deb $cmd_args
    cd ${SCRIPT_DIR}
    mkdir -p $VERSION/tarball/
    tar -zcvf $VERSION/tarball/xuantie-linux-${VERSION}-6.6-rva23.tar.gz archived
    rm -rf tarball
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

