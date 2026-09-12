[CmdletBinding()]
param(
    [switch]$CheckOnly,
    [switch]$RefreshSidecars
)

$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'This script requires Windows.' }
$projectDir = Split-Path -Parent $PSScriptRoot

function Invoke-Checked {
    param([string]$Program, [string[]]$Arguments)
    & $Program @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Program failed with exit code $LASTEXITCODE" }
}

$missing = @()
foreach ($tool in @('node', 'corepack', 'cargo', 'rustc', 'rustup')) {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) { $missing += $tool }
}
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
$vsInstallation = $null
if (Test-Path -LiteralPath $vswhere) {
    $vsInstallation = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
}
if (-not $vsInstallation) { $missing += 'Visual Studio C++ build tools (Desktop development with C++, Windows SDK)' }
if ($missing.Count) {
    throw "Missing build prerequisites: $($missing -join ', '). See docs/WINDOWS.md."
}

$rustHost = (& rustc -vV | Select-String '^host:').ToString()
if ($rustHost -notmatch 'x86_64-pc-windows-msvc') {
    throw 'Use the x86_64-pc-windows-msvc Rust toolchain for this Windows x64 build.'
}
$nodeArch = & node -p 'process.arch'
if ($LASTEXITCODE -ne 0 -or $nodeArch -ne 'x64') { throw 'Use Windows x64 Node.js to match the bundled sidecars.' }
if ($CheckOnly) { Write-Host 'Windows x64 build prerequisites are ready.'; return }

Push-Location $projectDir
try {
    Invoke-Checked 'corepack' @('yarn', 'install', '--immutable')
    Invoke-Checked 'node' @('--test', 'scripts/windows-archive.test.js')
    $prebuildArgs = @('scripts/prebuild.js')
    if ($RefreshSidecars) { $prebuildArgs += '--force' }
    Invoke-Checked 'node' $prebuildArgs
    # Tauri invokes `yarn build`; expose Corepack shims only for this build.
    $shimDir = Join-Path $projectDir 'node_modules/.bin'
    Invoke-Checked 'corepack' @('enable', '--install-directory', $shimDir)
    $originalPath = $env:PATH
    try {
        $env:PATH = "$shimDir;$originalPath"
        Invoke-Checked 'corepack' @('yarn', 'tauri', 'build', '--bundles', 'nsis', 'msi', '--ci')
    } finally { $env:PATH = $originalPath }
    Write-Host "Installers: $projectDir\src-tauri\target\release\bundle"
} finally { Pop-Location }
