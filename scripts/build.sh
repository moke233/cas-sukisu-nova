#!/usr/bin/env bash
# Build a MIUI-compatible 4.19 kernel for Xiaomi SM8250 "cas" (Mi 10 Ultra)
# with SukiSU Nova (builtin) integrated, and pack it into an AnyKernel3 zip.
#
# Based on liyafe1997 / Strawing's build.sh (kernel_xiaomi_sm8250_mod),
# including their MIUI display DTS fixes.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEVICE="${DEVICE:-cas}"
TOOLCHAIN_PATH="${TOOLCHAIN_PATH:-$HOME/proton-clang/proton-clang-20210522/bin}"

export PATH="$TOOLCHAIN_PATH:$PATH"
export CCACHE_DIR="${CCACHE_DIR:-$HOME/.ccache}"
export CCACHE_MAXSIZE="${CCACHE_MAXSIZE:-4G}"
export USE_CCACHE=1

command -v clang >/dev/null || { echo "clang not found in $TOOLCHAIN_PATH"; exit 1; }
clang --version | head -2
aarch64-linux-gnu-ld --version | head -1

cd "$ROOT/kernel"
GIT_COMMIT_ID="$(git rev-parse --short=8 HEAD 2>/dev/null || echo unknown)"
echo "kernel tree: $(git log --oneline -1 2>/dev/null || echo 'no git')"

MAKE_COMMON=(
	ARCH=arm64 SUBARCH=arm64 O=out
	CC="ccache clang"
	CROSS_COMPILE=aarch64-linux-gnu-
	CROSS_COMPILE_ARM32=arm-linux-gnueabi-
	CROSS_COMPILE_COMPAT=arm-linux-gnueabi-
	CLANG_TRIPLE=aarch64-linux-gnu-
)

# ---------------------------------------------------------------------------
# MIUI display/panel fixes (copied from upstream build.sh, MIUI section)
# ---------------------------------------------------------------------------
dts_source=arch/arm64/boot/dts/vendor/qcom
rm -rf .dts.bak
cp -a "$dts_source" .dts.bak

sed -i 's/<154>/<1537>/g' ${dts_source}/dsi-panel-j1s*
sed -i 's/<154>/<1537>/g' ${dts_source}/dsi-panel-j2*
sed -i 's/<155>/<1544>/g' ${dts_source}/dsi-panel-j3s-37-02-0a-dsc-video.dtsi
sed -i 's/<155>/<1545>/g' ${dts_source}/dsi-panel-j11-38-08-0a-fhd-cmd.dtsi
sed -i 's/<155>/<1546>/g' ${dts_source}/dsi-panel-k11a-38-08-0a-dsc-cmd.dtsi
sed -i 's/<155>/<1546>/g' ${dts_source}/dsi-panel-l11r-38-08-0a-dsc-cmd.dtsi
sed -i 's/<70>/<695>/g' ${dts_source}/dsi-panel-j11-38-08-0a-fhd-cmd.dtsi
sed -i 's/<70>/<695>/g' ${dts_source}/dsi-panel-j3s-37-02-0a-dsc-video.dtsi
sed -i 's/<70>/<695>/g' ${dts_source}/dsi-panel-k11a-38-08-0a-dsc-cmd.dtsi
sed -i 's/<70>/<695>/g' ${dts_source}/dsi-panel-l11r-38-08-0a-dsc-cmd.dtsi
sed -i 's/<71>/<710>/g' ${dts_source}/dsi-panel-j1s*
sed -i 's/<71>/<710>/g' ${dts_source}/dsi-panel-j2*

sed -i 's/\/\/ mi,mdss-dsi-pan-enable-smart-fps/mi,mdss-dsi-pan-enable-smart-fps/g' ${dts_source}/dsi-panel*
sed -i 's/\/\/ mi,mdss-dsi-smart-fps-max_framerate/mi,mdss-dsi-smart-fps-max_framerate/g' ${dts_source}/dsi-panel*
sed -i 's/\/\/ qcom,mdss-dsi-pan-enable-smart-fps/qcom,mdss-dsi-pan-enable-smart-fps/g' ${dts_source}/dsi-panel*
sed -i 's/qcom,mdss-dsi-qsync-min-refresh-rate/\/\/qcom,mdss-dsi-qsync-min-refresh-rate/g' ${dts_source}/dsi-panel*

sed -i 's/120 90 60/120 90 60 50 30/g' ${dts_source}/dsi-panel-g7a-36-02-0c-dsc-video.dtsi
sed -i 's/120 90 60/120 90 60 50 30/g' ${dts_source}/dsi-panel-g7a-37-02-0a-dsc-video.dtsi
sed -i 's/120 90 60/120 90 60 50 30/g' ${dts_source}/dsi-panel-g7a-37-02-0b-dsc-video.dtsi
sed -i 's/144 120 90 60/144 120 90 60 50 48 30/g' ${dts_source}/dsi-panel-j3s-37-02-0a-dsc-video.dtsi

sed -i 's/\/\/39 00 00 00 00 00 03 51 03 FF/39 00 00 00 00 00 03 51 03 FF/g' ${dts_source}/dsi-panel-j9-38-0a-0a-fhd-video.dtsi
sed -i 's/\/\/39 00 00 00 00 00 03 51 0D FF/39 00 00 00 00 00 03 51 0D FF/g' ${dts_source}/dsi-panel-j2-p2-1-38-0c-0a-dsc-cmd.dtsi
sed -i 's/\/\/39 00 00 00 00 00 05 51 0F 8F 00 00/39 00 00 00 00 00 05 51 0F 8F 00 00/g' ${dts_source}/dsi-panel-j1s-42-02-0a-dsc-cmd.dtsi
sed -i 's/\/\/39 00 00 00 00 00 05 51 0F 8F 00 00/39 00 00 00 00 00 05 51 0F 8F 00 00/g' ${dts_source}/dsi-panel-j1s-42-02-0a-mp-dsc-cmd.dtsi
sed -i 's/\/\/39 00 00 00 00 00 05 51 0F 8F 00 00/39 00 00 00 00 00 05 51 0F 8F 00 00/g' ${dts_source}/dsi-panel-j2-mp-42-02-0b-dsc-cmd.dtsi
sed -i 's/\/\/39 00 00 00 00 00 05 51 0F 8F 00 00/39 00 00 00 00 00 05 51 0F 8F 00 00/g' ${dts_source}/dsi-panel-j2-p2-1-42-02-0b-dsc-cmd.dtsi
sed -i 's/\/\/39 00 00 00 00 00 05 51 0F 8F 00 00/39 00 00 00 00 00 05 51 0F 8F 00 00/g' ${dts_source}/dsi-panel-j2s-mp-42-02-0a-dsc-cmd.dtsi
sed -i 's/\/\/39 01 00 00 00 00 03 51 00 00/39 01 00 00 00 00 03 51 00 00/g' ${dts_source}/dsi-panel-j2-38-0c-0a-dsc-cmd.dtsi
sed -i 's/\/\/39 01 00 00 00 00 03 51 03 FF/39 01 00 00 00 00 03 51 03 FF/g' ${dts_source}/dsi-panel-j11-38-08-0a-fhd-cmd.dtsi
sed -i 's/\/\/39 01 00 00 00 00 03 51 03 FF/39 01 00 00 00 00 03 51 03 FF/g' ${dts_source}/dsi-panel-j9-38-0a-0a-fhd-video.dtsi
sed -i 's/\/\/39 01 00 00 00 00 03 51 07 FF/39 01 00 00 00 00 03 51 07 FF/g' ${dts_source}/dsi-panel-j1u-42-02-0b-dsc-cmd.dtsi
sed -i 's/\/\/39 01 00 00 00 00 03 51 07 FF/39 01 00 00 00 00 03 51 07 FF/g' ${dts_source}/dsi-panel-j2-42-02-0b-dsc-cmd.dtsi
sed -i 's/\/\/39 01 00 00 00 00 03 51 07 FF/39 01 00 00 00 00 03 51 07 FF/g' ${dts_source}/dsi-panel-j2-p1-42-02-0b-dsc-cmd.dtsi
sed -i 's/\/\/39 01 00 00 00 00 03 51 0F FF/39 01 00 00 00 00 03 51 0F FF/g' ${dts_source}/dsi-panel-j1u-42-02-0b-dsc-cmd.dtsi
sed -i 's/\/\/39 01 00 00 00 00 03 51 0F FF/39 01 00 00 00 00 03 51 0F FF/g' ${dts_source}/dsi-panel-j2-42-02-0b-dsc-cmd.dtsi
sed -i 's/\/\/39 01 00 00 00 00 03 51 0F FF/39 01 00 00 00 00 03 51 0F FF/g' ${dts_source}/dsi-panel-j2-p1-42-02-0b-dsc-cmd.dtsi
sed -i 's/\/\/39 01 00 00 00 00 05 51 07 FF 00 00/39 01 00 00 00 00 05 51 07 FF 00 00/g' ${dts_source}/dsi-panel-j1s-42-02-0a-dsc-cmd.dtsi
sed -i 's/\/\/39 01 00 00 00 00 05 51 07 FF 00 00/39 01 00 00 00 00 05 51 07 FF 00 00/g' ${dts_source}/dsi-panel-j1s-42-02-0a-mp-dsc-cmd.dtsi
sed -i 's/\/\/39 01 00 00 00 00 05 51 07 FF 00 00/39 01 00 00 00 00 05 51 07 FF 00 00/g' ${dts_source}/dsi-panel-j2-mp-42-02-0b-dsc-cmd.dtsi
sed -i 's/\/\/39 01 00 00 00 00 05 51 07 FF 00 00/39 01 00 00 00 00 05 51 07 FF 00 00/g' ${dts_source}/dsi-panel-j2-p2-1-42-02-0b-dsc-cmd.dtsi
sed -i 's/\/\/39 01 00 00 00 00 05 51 07 FF 00 00/39 01 00 00 00 00 05 51 07 FF 00 00/g' ${dts_source}/dsi-panel-j2s-mp-42-02-0a-dsc-cmd.dtsi
sed -i 's/\/\/39 01 00 00 01 00 03 51 03 FF/39 01 00 00 01 00 03 51 03 FF/g' ${dts_source}/dsi-panel-j11-38-08-0a-fhd-cmd.dtsi
sed -i 's/\/\/39 01 00 00 11 00 03 51 03 FF/39 01 00 00 11 00 03 51 03 FF/g' ${dts_source}/dsi-panel-j2-p2-1-38-0c-0a-dsc-cmd.dtsi

# ---------------------------------------------------------------------------
# Configuration: the maintainer's cas_defconfig is self-contained on arm64
# (ARM64/I2C/USB/MMC/etc. default to y for this platform), and it selects the
# _CAS driver variants instead of the generic ones. Merging it with the stock
# MIUI defconfig would enable both driver sets and produce duplicate symbols.
# ---------------------------------------------------------------------------
echo "== generating .config =="
rm -rf out
make "${MAKE_COMMON[@]}" "${DEVICE}_defconfig"

scripts/config --file out/.config \
	--set-str STATIC_USERMODEHELPER_PATH /system/bin/micd \
	-e PERF_CRITICAL_RT_TASK \
	-e SF_BINDER \
	-e OVERLAY_FS \
	-d DEBUG_FS \
	-e MIGT \
	-e MIGT_ENERGY_MODEL \
	-e MIHW \
	-e PACKAGE_RUNTIME_INFO \
	-e BINDER_OPT \
	-e KPERFEVENTS \
	-e MILLET \
	-e PERF_HUMANTASK \
	-d LTO_CLANG \
	-d LOCALVERSION_AUTO \
	-e XIAOMI_MIUI \
	-d MI_MEMORY_SYSFS \
	-e TASK_DELAY_ACCT \
	-e MIUI_ZRAM_MEMORY_TRACKING \
	-e MI_FRAGMENTION \
	-e PERF_HELPER \
	-e BOOTUP_RECLAIM \
	-e MI_RECLAIM \
	-e RTMM \
	-d DEBUG_INFO \
	-e KSU \
	-e KSU_HACK_ARM64_BRANCH_LINK \
	-e KALLSYMS \
	-e KALLSYMS_ALL \
	-d KSU_SUSFS \
	-d KPM \
	-d KSU_DEBUG

make "${MAKE_COMMON[@]}" olddefconfig

echo "== kernel config check =="
for sym in KSU KSU_HACK_ARM64_BRANCH_LINK KALLSYMS KALLSYMS_ALL SECURITY_SELINUX SECCOMP XIAOMI_MIUI; do
	val="$(grep -E "^CONFIG_${sym}=" out/.config || echo "CONFIG_${sym} is not set")"
	echo "   $val"
done
grep -q '^CONFIG_KSU=y' out/.config || { echo "FATAL: CONFIG_KSU not enabled"; exit 1; }
grep -q '^CONFIG_KSU_HACK_ARM64_BRANCH_LINK=y' out/.config || { echo "FATAL: branch-link hook not enabled"; exit 1; }

# ---------------------------------------------------------------------------
# Build
# ---------------------------------------------------------------------------
echo "== building =="
make "${MAKE_COMMON[@]}" -j"$(nproc)"

[ -f out/arch/arm64/boot/Image ] || { echo "FATAL: Image not produced"; exit 1; }
ls -l out/arch/arm64/boot/Image

echo "== packing dtb =="
find out/arch/arm64/boot/dts -name '*.dtb' -exec cat {} + > out/arch/arm64/boot/dtb

# restore pristine dts sources so the tree can be reused
rm -rf "$dts_source"
mv .dts.bak "$dts_source"

# ---------------------------------------------------------------------------
# AnyKernel3
# ---------------------------------------------------------------------------
echo "== packaging AnyKernel3 =="
rm -rf anykernel
git clone --depth 1 -b kona https://github.com/liyafe1997/AnyKernel3.git anykernel
rm -rf anykernel/kernels
mkdir -p anykernel/kernels
cp out/arch/arm64/boot/Image anykernel/kernels/Image

ZIP_NAME="Kernel_MIUI_${DEVICE}_SukiSU-Nova_$(date +%Y%m%d_%H%M%S)_anykernel3_${GIT_COMMIT_ID}.zip"
(
	cd anykernel
	zip -r9 "../${ZIP_NAME}" ./* -x .git -x .gitignore -x '*.zip'
)
rm -rf anykernel

sha256sum "$ZIP_NAME" | tee "$ZIP_NAME.sha256"
echo "DONE: $ROOT/kernel/$ZIP_NAME"
