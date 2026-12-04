# Antigravity-Hans Native Sidecar Plugin

将开源无损汉化工具 [**yuexps/Antigravity-Hans**](https://github.com/yuexps/Antigravity-Hans) 注册为 **Google Antigravity 原生插件 Sidecar** 的轻量一键安装套件。

## 为什么用 Native Sidecar 包装？

- **更新不掉汉化**：Antigravity 官方自动更新重启后，核心进程会自动重新拉起注册好的原生 Sidecar，无需手动重开汉化。
- **零后台残留**：随 Antigravity 启动而自动运行，关闭 Antigravity 时自动退出，不需要配置 Windows 独立开机自启或常驻托盘。
- **零改包、保签名**：底层依然调用官方原版 `Antigravity-Hans` 的 CDP 无损动态注入方案，不修改 `app.asar`。
- **自动校验哈希**：安装脚本直接从 `yuexps/Antigravity-Hans` 最新 GitHub Release 下载二进制并核对 `SHA256SUMS`，本仓库不打包任何二进制文件。
- **与壁纸/主题插件兼容**：支持与 `antigravity-wallpaper-engine-theme` 等其他 CDP 主题插件无缝共存。

## Windows 一键安装

在 PowerShell 中运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\install-win.ps1
```

安装脚本会自动完成以下步骤：
1. 查询 `yuexps/Antigravity-Hans` 最新 Release，下载 `antigravity-hans-windows-amd64.exe` 到 `%LOCALAPPDATA%\Antigravity-Hans\` 并校验 `SHA256SUMS`。
2. 清理旧的独立登录自启服务（如曾安装过），避免重复进程。
3. 在 `~/.gemini/config/plugins/antigravity-hans-plugin/` 注册原生 Sidecar（启动参数：`--daemon --no-tray --attach-only --app`）。
4. 检查桌面 / 开始菜单 / 任务栏的 `Antigravity.lnk` 快捷方式，自动补充 `--remote-debugging-port=0`。

> **提示**：如果当前运行的 Antigravity 尚未带 `--remote-debugging-port=0` 启动，安装完成后**完全退出并从桌面或开始菜单快捷方式重新打开一次**即可生效。

## 一键卸载

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\uninstall-win.ps1
```

## 致谢与声明

- 核心汉化引擎、词库与无损注入能力完全归功于上游开源项目 [**yuexps/Antigravity-Hans**](https://github.com/yuexps/Antigravity-Hans)。
- 本仓库仅提供 Antigravity Native Sidecar 生命周期注册脚本与配置模板。
