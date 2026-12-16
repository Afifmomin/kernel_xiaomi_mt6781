#!/usr/bin/env bash
set -euo pipefail

KERNEL_DIR="${KERNEL_DIR:-$(pwd)}"
OUT_DIR="${OUT_DIR:-$KERNEL_DIR/out}"
DEFCONFIG="${DEFCONFIG:-fleur_defconfig}"
JOBS="${JOBS:-$(nproc)}"

TC_DIR="${TC_DIR:-$HOME/tc/clang}"
CLANG_DIR="${CLANG_DIR:-$TC_DIR/bin}"
CLANG_URL="https://android.googlesource.com/platform/prebuilts/clang/host/linux-x86/+archive/refs/tags/android-16.0.0_r1/clang-r547379.tar.gz"

if [[ ! -x "$CLANG_DIR/clang" ]]; then
    echo "Downloading clang-r547379 into $TC_DIR..."
    mkdir -p "$TC_DIR"
    curl -fL "$CLANG_URL" | tar -xz -C "$TC_DIR"
fi

if [[ "${1:-}" == "--clean" ]]; then
    rm -rf "$OUT_DIR"
fi

export PATH="$CLANG_DIR:$PATH"

MAKE_ARGS=(
    -j192
    -C "$KERNEL_DIR"
    O="$OUT_DIR"
    ARCH=arm64
    SUBARCH=arm64
    CC=clang
    LD=ld.lld
    AR=llvm-ar
    NM=llvm-nm
    OBJCOPY=llvm-objcopy
    OBJDUMP=llvm-objdump
    STRIP=llvm-strip
    LLVM=1
    LLVM_IAS=1
    CROSS_COMPILE=aarch64-linux-gnu-
    CROSS_COMPILE_ARM32=arm-linux-gnueabi-
)

make "${MAKE_ARGS[@]}" "$DEFCONFIG"
make "${MAKE_ARGS[@]}" Image.gz-dtb dtbs

echo
echo "Build complete:"
ls -lh \
    "$OUT_DIR/arch/arm64/boot/Image.gz" \
    "$OUT_DIR/arch/arm64/boot/Image.gz-dtb" \
    "$OUT_DIR/arch/arm64/boot/dts/mediatek/mt6781.dtb" \
    "$OUT_DIR/arch/arm64/boot/dts/mediatek/fleur.dtbo"
