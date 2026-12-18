# Native Mouse Mover v1.0.1

修复状态栏动态提示偶尔出现在鼠标指针附近、以及频繁刷新菜单导致鼠标移动变卡的问题。菜单状态现在只在打开时或运行状态变化时刷新。

## v1.0.0

Native Mouse Mover 的首个公开版本。使用 Swift / AppKit，为 Apple Silicon 原生构建。

### 功能

- 菜单栏运行，支持 Start、Stop 和 Quit。
- 每秒检查系统输入空闲时长；空闲达到 60 秒后，轻移鼠标 1 像素并交替方向。
- Mac 或显示器睡眠时暂停移动。
- 本地运行日志及辅助功能授权提示。
- 不联网、不记录按键、窗口标题或屏幕内容。

### 下载与安装

1. 下载 **NativeMouseMover-arm64.zip** 并解压。
2. 将 **Native Mouse Mover.app** 拖入 **Applications**。
3. 在 **系统设置 → 隐私与安全性 → 辅助功能** 中授权，再从菜单栏选择 **Start**。

系统要求：Apple Silicon（ARM64），macOS 13+。

### 签名与验证

此版本采用 ad-hoc 临时签名，尚未使用 Developer ID 签名或通过 Apple 公证。macOS 首次打开时可能显示安全提示。请核对仓库来源及 SHA-256 校验值后自行决定是否运行；也可以使用公开源码构建。校验文件为 **SHA256SUMS.txt**。

```sh
shasum -a 256 -c SHA256SUMS.txt
```

### 验证范围

本地原生 ARM64 构建、核心逻辑断言、签名完整性校验和一次鼠标事件测试已通过；GitHub macOS runner 会在发布前重新运行构建和测试。完整的多日稳定性及所有系统版本兼容性仍需后续使用验证。应用不保证特定聊天软件的在线状态，也不会阻止主动睡眠或解锁 Mac。

MIT License · https://github.com/Libra-Jiang/native-mouse-mover
