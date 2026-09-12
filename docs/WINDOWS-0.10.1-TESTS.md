# Windows 0.10.1 validation

Tested on Windows 11 x64 on 2026-09-13.

## Build

- Node.js 24.19.0, Corepack 0.35.0, Yarn 4.9.2.
- Rust 1.98.1 stable, x86_64-pc-windows-msvc.
- Visual Studio 2022 Build Tools 17.14, C++ workload and Windows SDK.
- `build-windows.ps1 -CheckOnly`: passed under Windows PowerShell 5.1.
- `build-windows.ps1`: passed, producing NSIS and MSI installers.
- TypeScript check and Vite production build: passed.
- Windows ZIP extraction regression test: passed, including Unicode, spaces,
  single quotes, PowerShell metacharacters and missing-archive failure.
- Non-blocking build warnings: large frontend bundle, dependency annotation
  warnings and MSVC informational linker output.

## Installer and runtime smoke tests

- NSIS silent install into a path containing spaces: exit 0.
- Installed application: main window rendered; AList/Rclone binaries resolved;
  existing WinFsp detected; runtime readiness reported ready.
- AList start and restart from the application: passed. Restart changed the
  child process ID; `/ping` returned `pong`.
- Fresh local AList default administrator login API: code 200.
- Mount configuration created and saved from the application.
- NSIS silent uninstall: exit 0; saved mount configuration retained.
- MSI per-machine install with administrator elevation: exit 0. An initial
  non-elevated silent attempt correctly required administrator privileges.
- MSI-installed application launched from Program Files and reported ready.
- Mount configuration SHA-256 unchanged across uninstall/reinstall.
- Installed AList, Rclone and WinFsp files matched source payload SHA-256 hashes.

## Boundaries

Full WebDAV mount/read/unmount testing was not completed: the attempted creation
of a local test storage was blocked by the execution approval policy. No claim
is made about end-to-end cloud-drive mounting. WinFsp was already installed,
so a fresh driver installation was not exercised. AList stop via its UI and
upgrade from an older released application were not tested.

The application installers are unsigned; the bundled WinFsp MSI signature was
valid. Bundled versions: AList 3.64.0, Rclone 1.75.1, WinFsp 2.1.25156.

## Installer SHA-256

```text
09aa5706d52167afab49a1173e2f2409894646ed28a55ebcd7ba3300fe9582fe  YuhangAlisting_0.10.1_x64_en-US.msi
8cbae6519094dd70383338666049d6a038de7ac4185b8212915a2be96b6f6b6f  YuhangAlisting_0.10.1_x64-setup.exe
```
