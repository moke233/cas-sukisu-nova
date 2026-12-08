# 小米 10 Ultra (cas) · SukiSU Nova 内核构建

为 **小米 10 Ultra（codename `cas`，SM8250，内核 4.19.157，MIUI 14 / Android 13）**
编译集成 **SukiSU Nova**（`builtin` 分支，非 GKI 方案）的内核，并在 GitHub Actions
上产出可直接在 TWRP 刷入的 **AnyKernel3** zip。

## 组成

| 部分 | 说明 |
| --- | --- |
| 内核源码 | [liyafe1997/kernel_xiaomi_sm8250_mod](https://github.com/liyafe1997/kernel_xiaomi_sm8250_mod) `android15-lineage22-mod`（LineageOS 22.1 SM8250 + MIUI 显示/驱动适配） |
| Root 方案 | [SukiSU Nova](https://sukisu.org/zh/) `builtin` 分支，`CONFIG_KSU=y` 内置进内核 |
| Hook 方式 | `CONFIG_KSU_HACK_ARM64_BRANCH_LINK=y`（内核运行时改写入调用点的 `bl` 指令，4.19+ ARM64 的推荐做法，无需手工改内核源码） |
| 工具链 | [proton-clang 20210522](https://github.com/kdrag0n/proton-clang)（clang + aarch64/arm binutils） |
| 打包 | [AnyKernel3](https://github.com/liyafe1997/AnyKernel3) `kona` 分支（只替换 boot 里的 kernel，保留原 ramdisk / dtbo） |

## 为什么不是 GKI / LKM

内核 4.19 不是 GKI 2.0（GKI 从 5.10 开始），官方预编译 LKM 模块的 KMI 对不上，
所以只能自己编译内核并内置 SukiSU。这也是 SukiSU 文档里
[「手动内核集成」](https://sukisu.org/zh/guide/how-to-integrate) 对应的情况。

## 构建

推送到 `main` 或手动 `Run workflow` 即可。产物在 Actions 的
**Artifacts → `cas-sukisu-nova-anykernel3`** 里，文件名形如
`Kernel_MIUI_cas_SukiSU-Nova_<日期>_anykernel3_<commit>.zip`。

本地构建（Linux）也可以：

```bash
git clone --depth 1 -b android15-lineage22-mod \
  https://github.com/liyafe1997/kernel_xiaomi_sm8250_mod.git kernel
mkdir -p ~/proton-clang && cd ~/proton-clang
curl -LO https://github.com/kdrag0n/proton-clang/archive/refs/tags/20210522.zip
unzip 20210522.zip && cd -
bash scripts/integrate.sh      # 集成 SukiSU Nova + 禁用旧 KernelSU 内联 hook
bash scripts/build.sh          # 构建 MIUI 版 + 打包 AnyKernel3
```

## 刷入

> ⚠️ 前提：Bootloader 已解锁、有 TWRP、**已备份当前 boot 分区**。
> 变砖风险由刷机者承担。

1. **先把 Magisk 清干净**（重要）：本内核已内置 root，如果当前 boot 的 ramdisk
   里还有 Magisk 的 patch，两者会打架。最稳的做法是先刷回**原厂 boot.img**
   （或用 Magisk 的「完全卸载 / 恢复原厂镜像」），确认能正常开机。
2. 进 TWRP → Install → 选 `Kernel_MIUI_cas_SukiSU-Nova_*.zip` → 滑动刷入。
3. 重启，进入系统后安装 **SukiSU Nova 管理器 APK**
   （从 [SukiSU Releases](https://git.zako.shirkneko.top:20004/shirkneko/SukiSU/releases) 下载）。
4. 打开管理器，确认 root 状态；`设置 → 关于手机 → 内核版本` 应带本次构建的日期后缀。

## 回滚

- 刷回刷机前的 `boot.img`（TWRP Install → Install Image → 选 boot），或
- TWRP 里恢复之前的 boot 备份。

## 已知取舍

- **不做 SUSFS**：`CONFIG_KSU_SUSFS` 需要给内核打 susfs4ksu 的大补丁，与
  SukiSU Nova 的 branch-link hook 互斥（Kconfig 里就写着 `depends on !KSU_SUSFS`），
  为了先保证能开机，这一版关闭。需要隐藏能力可以后续再单独做一版。
- **不做 KPM**：`CONFIG_KPM` 会引入额外内核改动、官方也提示可能影响稳定性，
  首版关闭；确认能开机后可再开启。
- **不刷 dtbo**：AnyKernel3 只写 boot 的 kernel，dtbo 保持原厂（上游作者也建议保留原厂 dtbo）。
- 内核版本串会带 `-perf` 及构建日期，属正常现象。
