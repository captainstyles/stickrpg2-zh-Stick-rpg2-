param(
    [string]$GameDir = '',
    [string]$InstallDir = '',
    [string]$ShortcutDir = '',
    [string]$FlashPlayerPath = '',
    [string]$LauncherMode = '',
    [switch]$Force,
    [switch]$NoShortcut,
    [switch]$NoDialog,
    [switch]$KeepStaging
)

$ErrorActionPreference = 'Stop'

function Resolve-HDLauncherMode {
    param(
        [string]$RequestedMode = '',
        [switch]$NoDialog,
        [scriptblock]$Prompt
    )
    if (-not [string]::IsNullOrWhiteSpace($RequestedMode)) {
        $mode = $RequestedMode.Trim().ToUpperInvariant()
        if ($mode -in @('A', 'B')) { return $mode }
        throw "啟動器模式只能是 A 或 B：$RequestedMode"
    }
    if ($NoDialog) { return 'B' }
    if (-not $Prompt) {
        $Prompt = { Read-Host '選擇啟動器模式：A = projector patch（Stick RPG 2 HD）；B = 官方未修改 Flash Player（預設）' }
    }
    $raw = & $Prompt
    if ([string]::IsNullOrWhiteSpace([string]$raw)) { return 'B' }
    $mode = ([string]$raw).Trim().ToUpperInvariant()
    if ($mode -in @('A', 'B')) { return $mode }
    throw "啟動器模式只能是 A 或 B：$raw"
}

function Get-HDInstallTargetAction {
    param(
        [string]$InstallDir,
        [string]$GameDir,
        [switch]$Force
    )
    $installFull = [System.IO.Path]::GetFullPath($InstallDir).TrimEnd('\')
    $gameFull = [System.IO.Path]::GetFullPath($GameDir).TrimEnd('\')
    if ($installFull -eq $gameFull -or
        $installFull.StartsWith($gameFull + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
        return 'RefuseInsideGame'
    }
    if (Test-Path -LiteralPath $installFull) {
        if (Test-Path -LiteralPath $installFull -PathType Leaf) { return 'RefuseFile' }
        if ($Force) { return 'Replace' }
        $marker = Join-Path $installFull 'VERSION.txt'
        if (Test-Path -LiteralPath $marker -PathType Leaf) {
            $content = Get-Content -LiteralPath $marker -Raw -ErrorAction SilentlyContinue
            if ($content -match '(?mi)^\s*edition\s*=\s*hd\s*$') { return 'Prompt' }
        }
        return 'RefuseUnknown'
    }
    return 'Create'
}

function Get-HDLauncherSpec {
    param([ValidateSet('A', 'B')][string]$Mode)
    if ($Mode -eq 'A') {
        return [pscustomobject]@{
            Mode = 'A'
            Executable = 'Stick RPG 2 HD.exe'
            Arguments = ''
            UsesProjector = $true
        }
    }
    return [pscustomobject]@{
        Mode = 'B'
        Executable = 'flashplayer_32_sa.exe'
        Arguments = '"Zinc Shell Mac.swf"'
        UsesProjector = $false
    }
}

function Get-HDFinalizeBytes {
    param([int]$ShellLength)
    return [byte[]]@(
        0x56, 0x34, 0x12, 0xFA,
        [byte]($ShellLength -band 0xFF),
        [byte](($ShellLength -shr 8) -band 0xFF),
        [byte](($ShellLength -shr 16) -band 0xFF),
        [byte](($ShellLength -shr 24) -band 0xFF)
    )
}

if ($MyInvocation.InvocationName -ne '.') {
    throw 'v0.2.0 安裝器主流程尚未實作（Task 3）。'
}
