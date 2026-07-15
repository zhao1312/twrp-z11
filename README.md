# TWRP for XTC Z11 (monaco) - 完整编译方案

基于 GitHub Actions 云端编译完整 TWRP Recovery，支持**触摸界面**、**图形化操作**和**完整功能**。

## 设备信息

| 项目 | 值 |
|------|-----|
| 设备 | 小天才 Z11 |
| 平台 | Qualcomm monaco (Wear 4100+) |
| Android 版本 | 11 (SDK 30) |
| 架构 | ARM64 |
| 屏幕 | 640x400, 32bpp |
| DPI | 416 |
| 分区 | 虚拟 A/B (动态分区) |
| Recovery | 独立分区 (50MB) |

## 编译步骤

### 第 1 步：创建 GitHub 仓库

1. 登录 GitHub (https://github.com)
2. 点击右上角 **+** → **New repository**
3. 仓库名填 `twrp-z11`
4. 选择 **Private**（私有）
5. 勾选 **Add a README file**
6. 点击 **Create repository**

### 第 2 步：上传设备树文件

**方法 A：网页上传（推荐，适合小文件）**

1. 解压 `twrp_z11.zip`
2. 在 GitHub 仓库页面点击 **Add file** → **Upload files**
3. 将解压出来的所有文件/文件夹拖入上传区域
4. 注意：`.github` 文件夹是隐藏文件夹，需要在网页上手动创建
5. 点击 **Commit changes**

**方法 B：Git 命令行上传（推荐，支持大文件）**

```bash
# 克隆空仓库
git clone https://github.com/你的用户名/twrp-z11.git
cd twrp-z11

# 复制设备树文件
cp -r /path/to/twrp_z11/* .

# 添加 recovery.img（48MB，需要 git 命令行）
cp /path/to/Z11root/recovery.img .

# 提交并推送
git add .
git commit -m "Add TWRP device tree for XTC Z11"
git push origin main
```

### 第 3 步：上传 recovery.img

recovery.img（48MB）是编译 TWRP 所需的内核来源。

```bash
# 在仓库目录中
cp D:\123pan\Downloads\Z11root\recovery.img .

git add recovery.img
git commit -m "Add recovery.img for kernel extraction"
git push origin main
```

> **注意**：recovery.img 超过 25MB，无法通过 GitHub 网页上传，必须用 git 命令行。

### 第 4 步：触发编译

1. 在仓库页面点击 **Actions** 标签
2. 左侧选择 **Build TWRP for XTC Z11**
3. 点击右侧 **Run workflow** 按钮
4. 参数说明：
   - **twrp_version**: `twrp-12.1`（推荐，兼容 Android 11）
   - **build_target**: `recovery`（设备有独立 recovery 分区）
   - **makeflags**: `-j16`（GitHub Actions 默认 4 核，填 -j8 即可）
5. 点击绿色 **Run workflow** 按钮开始编译

### 第 5 步：等待编译完成

- 编译时间：约 **1-3 小时**（取决于网络和 GitHub 负载）
- 可以在 Actions 页面实时查看编译日志
- 编译完成后会在 **Releases** 页面生成下载链接

### 第 6 步：下载并刷入 TWRP

1. 在仓库的 **Releases** 页面下载 `twrp-XTC-monaco.img`
2. 进入 fastboot 模式
3. 执行：

```bash
# 刷入禁用验证的 vbmeta
fastboot flash vbmeta vbmeta.img
fastboot flash vbmeta_system vbmeta_system.img

# 刷入 TWRP
fastboot flash recovery twrp-XTC-monaco.img

# 重启进入 TWRP
fastboot reboot recovery
```

## 文件结构

```
twrp_z11/
├── .github/
│   └── workflows/
│       └── build_twrp.yml          # GitHub Action 编译工作流
├── device/
│   └── XTC/
│       └── monaco/
│           ├── AndroidProducts.mk   # 产品配置入口
│           ├── twrp_monaco.mk       # TWRP 产品 Makefile
│           ├── BoardConfig.mk       # 板级配置（内核/分区/屏幕）
│           ├── device.mk            # 设备包配置
│           ├── twrp.fstab           # TWRP 文件系统表
│           ├── system.prop          # 系统属性
│           ├── recovery.prop        # Recovery 属性
│           ├── twrp_exclusions.txt  # 备份排除列表
│           ├── twres/
│           │   └── ui.xml           # TWRP 自定义 UI 主题 (640x400)
│           ├── prebuilt/            # 内核和 DTB（编译时自动填充）
│           │   ├── kernel           # 从 recovery.img 提取
│           │   ├── dtb              # 从 recovery.img 提取
│           │   └── dtbo.img         # DTBO 镜像
│           └── recovery/
│               └── root/
│                   ├── init.recovery.qcom.rc   # Recovery 初始化脚本
│                   ├── init.recovery.qcom.sh   # Shell 初始化脚本
│                   ├── init.recovery.sensors.rc # 传感器初始化
│                   └── fstab.qcom              # Recovery fstab
├── scripts/
│   └── extract_kernel.sh            # 内核提取脚本
├── recovery.img                     # 原始 recovery 镜像（需上传）
├── .gitignore
└── README.md                        # 本文件
```

## TWRP 功能列表

| 功能 | 状态 | 说明 |
|------|------|------|
| 触摸界面 | ✅ | 支持触摸操作 |
| 图形化 UI | ✅ | 完整 TWRP 图形界面 |
| ADB 支持 | ✅ | Recovery 模式可用 ADB |
| Install (刷入 ZIP) | ✅ | 支持 sideload 和本地安装 |
| Backup / Restore | ✅ | 分区备份恢复 |
| Wipe (清除) | ✅ | data/cache/dalvik 清除 |
| Mount (挂载) | ✅ | 手动挂载分区 |
| 动态分区支持 | ✅ | super 分区读写 |
| 虚拟 A/B 支持 | ✅ | A/B 槽位切换 |
| FBE 解密 | ✅ | 文件级加密解密 |
| USB OTG | ✅ | U盘/键盘 |
| 命令行终端 | ✅ | Advanced → Terminal |
| 文件管理 | ✅ | Advanced → File Manager |
| 亮度调节 | ✅ | Settings → Brightness |
| 振动反馈 | ✅ | 触摸振动反馈 |

## 常见问题

### Q: 编译失败怎么办？
A: 在 Actions 页面查看编译日志，常见问题：
- `No rule to make target` → 设备树缺少文件，检查文件完整性
- `Image out of size` → 分区大小设置不匹配
- `lunch twrp_monaco-eng not found` → AndroidProducts.mk 路径错误

### Q: 编译完成后 TWRP 无法启动？
A: 检查以下几点：
1. 确保已刷入禁用验证的 vbmeta
2. 确保内核 cmdline 正确（与原始 recovery.img 一致）
3. 尝试使用 twrp-11 分支而非 twrp-12.1

### Q: 触摸不灵敏或坐标偏移？
A: 修改 BoardConfig.mk 中的触摸参数：
```makefile
TW_DELAY_TOUCH_INIT_MS := 1000  # 增加延迟
# 如果坐标轴反转：
RECOVERY_TOUCHSCREEN_SWAP_XY := true
RECOVERY_TOUCHSCREEN_FLIP_X := true
RECOVERY_TOUCHSCREEN_FLIP_Y := true
```

### Q: 屏幕显示异常？
A: 尝试修改像素格式：
```makefile
TARGET_RECOVERY_PIXEL_FORMAT := "BGRA_8888"
# 或
TARGET_RECOVERY_PIXEL_FORMAT := "RGBA_8888"
```

### Q: 想要修改 TWRP 界面语言为中文？
A: 在 BoardConfig.mk 中添加：
```makefile
TW_EXTRA_LANGUAGES := true
TW_DEFAULT_LANGUAGE := zh_CN
```

## 技术参数

| 参数 | 值 | 来源 |
|------|-----|------|
| Kernel base | 0x00000000 | recovery.img header |
| Kernel offset | 0x00008000 | recovery.img header |
| Ramdisk offset | 0x01000000 | recovery.img header |
| Tags offset | 0x00000100 | recovery.img header |
| Page size | 4096 | recovery.img header |
| Header version | 2 | recovery.img header |
| Kernel size | 31.2 MB | recovery.img |
| Ramdisk size | 7.5 MB | recovery.img (gzip) |
| DTB size | 9.3 MB | Qualcomm DTB image |
| Cmdline | console=ttyMSM0,115200n8 ... | recovery.img header |
