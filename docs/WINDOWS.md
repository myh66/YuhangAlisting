# Windows 构建

当前构建目标为 Windows x64，生成 NSIS `.exe` 和 MSI `.msi` 安装包。

## 环境

- Node.js 22 或 24 LTS x64 与 Corepack（若缺少 Corepack，运行 `npm install -g corepack`）。
- Rust stable，默认工具链为 `x86_64-pc-windows-msvc`。
- Visual Studio 2022 Build Tools，勾选“使用 C++ 的桌面开发”及 Windows SDK。
- 运行桌面应用需要 WebView2；挂载需要 WinFsp，构建脚本会下载 WinFsp MSI 随包提供。

安装构建工具后重新打开 PowerShell，从仓库根目录运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\alist-desktop\scripts\build-windows.ps1 -CheckOnly
powershell -NoProfile -ExecutionPolicy Bypass -File .\alist-desktop\scripts\build-windows.ps1
```

添加 `-RefreshSidecars` 会重新下载 AList、Rclone 和 WinFsp。默认复用已有文件。
脚本不会安装系统构建工具，也不会启动 AList 或修改用户服务配置。

如果 WinFsp 下载遇到 GitHub API 403 限流，可在当前终端设置 `GH_TOKEN` 或
`GITHUB_TOKEN`。已登录 GitHub CLI 时可使用 `$env:GH_TOKEN = gh auth token`，
构建结束后使用 `Remove-Item Env:GH_TOKEN` 清除。令牌仅发送给 GitHub API，
不要把它写进项目文件。GitHub Actions 已配置使用工作流临时令牌。

安装包输出：

- `alist-desktop/src-tauri/target/release/bundle/nsis/`
- `alist-desktop/src-tauri/target/release/bundle/msi/`

也可使用 GitHub Actions 的 `YuhangAlisting` 工作流手动构建，下载 Windows artifact。

## 0.10.1 Windows 更新

- 修复源码目录含空格、中文、单引号或 PowerShell 特殊字符时的 ZIP 解压失败。
- 让解压错误立即中止构建，隐藏解压 PowerShell 窗口。
- 添加 Windows 实际 ZIP 解压回归测试和本地打包脚本，提前检查工具链及架构。
- 兼容 Windows PowerShell 5.1 的 Node.js 架构检查，并支持 GitHub API 认证下载。

验证安装包时，请检查首次启动、AList 启停、WinFsp 安装、盘符挂载与卸载，以及升级后配置保留。
