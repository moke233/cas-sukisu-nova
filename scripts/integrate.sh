#!/usr/bin/env bash
# Integrate SukiSU Nova (builtin branch) into the Xiaomi SM8250 4.19 kernel tree.
#
# The kernel tree ships KernelSU 3.x style *inline* hook call sites
# (ksu_handle_execveat / ksu_handle_faccessat / ksu_handle_stat / input / devpts).
# SukiSU Nova's builtin branch does not export the old `ksu_execveat_hook` flag
# and uses its own runtime hooking (CONFIG_KSU_HACK_ARM64_BRANCH_LINK on arm64),
# so those legacy call sites are compiled out here to avoid duplicate handling
# and undefined symbols.
set -euo pipefail

KERNEL_DIR="${KERNEL_DIR:-kernel}"
SUKISU_URL="${SUKISU_URL:-https://git.zako.shirkneko.top:20004/shirkneko/SukiSU.git}"
SUKISU_BRANCH="${SUKISU_BRANCH:-builtin}"

cd "$KERNEL_DIR"

echo "== [1/3] disabling legacy KernelSU inline hooks =="
LEGACY_FILES="fs/exec.c fs/open.c fs/stat.c fs/read_write.c drivers/input/input.c drivers/tty/pty.c"
for f in $LEGACY_FILES; do
	if [ -f "$f" ] && grep -q 'CONFIG_KSU' "$f"; then
		sed -i \
			-e 's|^#ifdef CONFIG_KSU$|#if 0 /* legacy KernelSU hook: handled by SukiSU Nova at runtime */|' \
			-e 's|^#if defined(CONFIG_KSU)$|#if 0 /* legacy KernelSU hook: handled by SukiSU Nova at runtime */|' \
			"$f"
		echo "   patched $f"
	fi
done

echo "   remaining live CONFIG_KSU references (should only be drivers/Makefile):"
grep -rn '^#if.*CONFIG_KSU' --include='*.c' --include='*.h' . || true

echo "== [2/3] fetching SukiSU Nova ($SUKISU_BRANCH) =="
rm -rf KernelSU
git clone --depth 1 -b "$SUKISU_BRANCH" "$SUKISU_URL" KernelSU
git -C KernelSU log --oneline -1

echo "== [3/3] wiring drivers/kernelsu =="
rm -rf drivers/kernelsu
ln -sfn ../KernelSU/kernel drivers/kernelsu
grep -q 'kernelsu' drivers/Makefile || echo 'obj-$(CONFIG_KSU) += kernelsu/' >> drivers/Makefile
if ! grep -q 'drivers/kernelsu/Kconfig' drivers/Kconfig; then
	sed -i '0,/^endmenu$/s/^endmenu$/source "drivers\/kernelsu\/Kconfig"\nendmenu/' drivers/Kconfig
fi
echo "   drivers/Makefile : $(grep kernelsu drivers/Makefile | tail -1)"
echo "   drivers/Kconfig  : $(grep -n 'kernelsu' drivers/Kconfig | tail -1)"
ls -l drivers/kernelsu
