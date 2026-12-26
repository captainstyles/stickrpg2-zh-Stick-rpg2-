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
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }
$script:StagingDir = $null
$script:BinaryDir = $null
$script:GameProcess = $null

function Write-Step {
    param([string]$Text)
    Write-Host "==> $Text" -ForegroundColor Cyan
}
function Write-Note {
    param([string]$Text)
    Write-Host "    $Text" -ForegroundColor DarkGray
}
function Write-Good {
    param([string]$Text)
    Write-Host "    $Text" -ForegroundColor Green
}
function Get-FileSha256 {
    param([string]$Path)
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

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

function Get-SteamLibraryDirs {
    $steamRoots = @()
    $registryCandidates = @(
        @{ Path = 'HKCU:\Software\Valve\Steam'; Name = 'SteamPath' },
        @{ Path = 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam'; Name = 'InstallPath' }
    )
    foreach ($reg in $registryCandidates) {
        try {
            $properties = Get-ItemProperty -LiteralPath $reg.Path -ErrorAction Stop
            $prop = $properties.PSObject.Properties[$reg.Name]
            if ($prop -and $prop.Value) { $steamRoots += [string]$prop.Value }
        } catch { }
    }
    foreach ($default in @('C:\Program Files (x86)\Steam', 'C:\Program Files\Steam')) {
        if (Test-Path -LiteralPath $default -PathType Container) { $steamRoots += $default }
    }
    $libraries = @()
    foreach ($root in ($steamRoots | Select-Object -Unique)) {
        $vdf = Join-Path $root 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf -PathType Leaf) {
            $text = Get-Content -LiteralPath $vdf -Raw -Encoding UTF8
            foreach ($match in [regex]::Matches($text, '"path"\s+"([^"]+)"')) {
                $libraries += $match.Groups[1].Value.Replace('\\', '\')
            }
        }
        $libraries += $root
    }
    return @($libraries | Select-Object -Unique)
}
function Get-GameDirCandidates {
    $candidates = @()
    foreach ($library in (Get-SteamLibraryDirs)) {
        $common = Join-Path $library 'steamapps\common'
        $installName = 'Stick RPG 2'
        $manifest = Join-Path $library 'steamapps\appmanifest_307640.acf'
        if (Test-Path -LiteralPath $manifest -PathType Leaf) {
            $text = Get-Content -LiteralPath $manifest -Raw -Encoding UTF8
            $match = [regex]::Match($text, '"installdir"\s+"([^"]+)"')
            if ($match.Success) { $installName = $match.Groups[1].Value.Replace('\\', '\') }
        }
        $candidate = Join-Path $common $installName
        if (Test-Path -LiteralPath $candidate -PathType Container) { $candidates += $candidate }
        $fallback = Join-Path $common 'Stick RPG 2'
        if ((Test-Path -LiteralPath $fallback -PathType Container) -and ($candidates -notcontains $fallback)) {
            $candidates += $fallback
        }
    }
    return @($candidates | Select-Object -Unique)
}
function Select-GameDir {
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    $dialog.Description = 'Select the Stick RPG 2 installation folder'
    $dialog.ShowNewFolderButton = $false
    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        return $dialog.SelectedPath
    }
    return $null
}

function Get-OfficialFlashPlayer {
    param(
        [string]$DestinationDir,
        [string]$ProvidedPath,
        [pscustomobject]$Launcher
    )
    $officialName = [string]$Launcher.official_exe
    $destination = Join-Path $DestinationDir $officialName
    if (Test-Path -LiteralPath $destination) { Remove-Item -LiteralPath $destination -Force }
    if ($ProvidedPath) {
        $provided = [System.IO.Path]::GetFullPath($ProvidedPath)
        if (-not (Test-Path -LiteralPath $provided -PathType Leaf)) {
            throw "找不到指定的 Flash Player：$provided"
        }
        Copy-Item -LiteralPath $provided -Destination $destination -Force
    } else {
        $curl = Join-Path $env:WINDIR 'System32\curl.exe'
        if (-not (Test-Path -LiteralPath $curl -PathType Leaf)) {
            throw '找不到 Windows 內建的 curl.exe；請使用 -FlashPlayerPath 指定官方 Flash Player 檔案。'
        }
        Write-Note '下載官方 Flash Player 32.0.0.465...'
        & $curl --fail --location --silent --show-error --output $destination ([string]$Launcher.flashplayer_url) 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0) {
            throw "下載 Flash Player 失敗。請確認網路後重試，或使用 -FlashPlayerPath 指定官方 flashplayer_32_sa.exe。"
        }
    }
    $actual = Get-FileSha256 $destination
    $expected = ([string]$Launcher.flashplayer_sha256).ToLowerInvariant()
    if ($actual -ne $expected) {
        throw "Flash Player 的 SHA256 不符：$actual。請使用官方 flashplayer_32_sa.exe，或稍後再試。"
    }
    return $destination
}

function Invoke-HDInstall {
    param(
        [string]$GameDir,
        [string]$InstallDir,
        [string]$ShortcutDir,
        [string]$FlashPlayerPath,
        [string]$LauncherMode,
        [switch]$Force,
        [switch]$NoShortcut,
        [switch]$NoDialog,
        [switch]$KeepStaging
    )
    $exitCode = 0
    try {
        $root = Split-Path -Parent $PSScriptRoot
        $manifestPath = Join-Path $root 'tools\patch_manifest_hd.json'
        if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
            throw '找不到 patch_manifest_hd.json；請確認 Release ZIP 解壓完整。'
        }
        $manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
        $targets = @($manifest.targets)
        $xdelta = Join-Path $root ('tools\' + [string]$manifest.tools.xdelta3)
        $runTemplate = Join-Path $root 'tools\run_hd.ps1'
        $installedReadmeTemplate = Join-Path $root 'tools\INSTALLED_README_HD.txt'
        foreach ($required in @($xdelta, $runTemplate, $installedReadmeTemplate)) {
            if (-not (Test-Path -LiteralPath $required -PathType Leaf)) {
                throw "找不到必要檔案：$required"
            }
        }
        foreach ($target in $targets) {
            $patchPath = Join-Path $root ([string]$target.patch_file)
            if (-not (Test-Path -LiteralPath $patchPath -PathType Leaf)) {
                throw "找不到 patch 檔案：$($target.patch_file)"
            }
        }
        if ((Get-FileSha256 $xdelta) -ne ([string]$manifest.tools.xdelta3_sha256).ToLowerInvariant()) {
            throw 'xdelta3.exe 雜湊不符，請重新解壓 Release ZIP。'
        }
        $projectorPatch = Join-Path $root ([string]$manifest.launcher.projector_patch)
        if (-not (Test-Path -LiteralPath $projectorPatch -PathType Leaf)) {
            throw '找不到 HD projector patch。'
        }

        Write-Host ''
        Write-Host 'Stick RPG 2 繁體中文 HD 版安裝器' -ForegroundColor White
        Write-Note "版本 $($manifest.release)"
        Write-Host ''

        Write-Step '尋找已購買的正版 Steam 版 Stick RPG 2'
        if ($GameDir) {
            $GameDir = [System.IO.Path]::GetFullPath($GameDir)
        } else {
            $candidates = @(Get-GameDirCandidates)
            $chosen = $null
            foreach ($candidate in $candidates) {
                if (Test-Path -LiteralPath (Join-Path $candidate ([string]$manifest.game.main_exe)) -PathType Leaf) {
                    $chosen = $candidate
                    break
                }
            }
            if (-not $chosen -and $candidates.Count -gt 0) { $chosen = $candidates[0] }
            if (-not $chosen) {
                if ($NoDialog) {
                    throw '找不到 Stick RPG 2 安裝資料夾。請確認已從 Steam 購買並安裝 Stick RPG 2 Director''s Cut。'
                }
                Write-Note '找不到 Steam 安裝資訊，請手動選取 Stick RPG 2 安裝資料夾。'
                $chosen = Select-GameDir
            }
            $GameDir = $chosen
        }
        if (-not $GameDir) {
            throw '找不到 Stick RPG 2 安裝資料夾。請確認已從 Steam 購買並安裝 Stick RPG 2 Director''s Cut。'
        }
        if (-not (Test-Path -LiteralPath $GameDir -PathType Container)) {
            throw "找不到 Stick RPG 2 安裝資料夾：$GameDir"
        }
        $mainExe = Join-Path $GameDir ([string]$manifest.game.main_exe)
        if (-not (Test-Path -LiteralPath $mainExe -PathType Leaf)) {
            throw "找不到原版主程式：$mainExe。請先關閉其他 mod，並在 Steam 對 Stick RPG 2 執行「驗證遊戲檔案完整性」。"
        }
        if ((Get-FileSha256 $mainExe) -ne ([string]$manifest.game.main_exe_sha256).ToLowerInvariant()) {
            throw '原版主程式的 SHA256 與支援的版本不符。此安裝器只支援 Stick RPG 2 Director''s Cut 1.0.0.0。'
        }
        Write-Good "找到：$GameDir"

        $processName = [System.IO.Path]::GetFileNameWithoutExtension([string]$manifest.game.main_exe)
        if (@(Get-Process -Name $processName -ErrorAction SilentlyContinue).Count -gt 0) {
            throw 'Stick RPG 2 目前正在執行。請先關閉遊戲，再執行安裝器。'
        }

        if (-not $InstallDir) { $InstallDir = Join-Path $env:USERPROFILE 'StickRPG2_ZH_HD' }
        $InstallDir = [System.IO.Path]::GetFullPath($InstallDir).TrimEnd('\')
        $targetAction = Get-HDInstallTargetAction -InstallDir $InstallDir -GameDir $GameDir -Force:$Force
        $overwrite = $false
        switch ($targetAction) {
            'RefuseInsideGame' { throw '安裝資料夾不能位於原版 Steam 遊戲資料夾內，請選擇其他位置。' }
            'RefuseFile' { throw "安裝路徑已存在且不是資料夾：$InstallDir" }
            'RefuseUnknown' { throw "安裝資料夾已存在，但不是本工具建立的，且未指定 -Force：$InstallDir" }
            'Replace' { $overwrite = $true }
            'Create' { $overwrite = $false }
            'Prompt' {
                if ($NoDialog) {
                    throw "安裝資料夾已存在且需要確認：$InstallDir。請使用 -Force 或先移除該資料夾。"
                }
                Write-Host ''
                Write-Host "安裝資料夾已存在：$InstallDir" -ForegroundColor Yellow
                $answer = Read-Host '輸入 Y 覆蓋，其他按鍵取消'
                if ($answer -notmatch '^[Yy]') { throw '已取消安裝。' }
                $overwrite = $true
            }
        }

        $mode = Resolve-HDLauncherMode -RequestedMode $LauncherMode -NoDialog:$NoDialog

        $script:BinaryDir = Join-Path ([System.IO.Path]::GetTempPath()) ('StickRPG2_ZH_HD_bin_' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Force -Path $script:BinaryDir | Out-Null
        $flashPlayer = Get-OfficialFlashPlayer -DestinationDir $script:BinaryDir -ProvidedPath $FlashPlayerPath -Launcher $manifest.launcher
        Write-Good '官方 Flash Player 雜湊驗證通過'

        $staging = Join-Path ([System.IO.Path]::GetTempPath()) ('StickRPG2_ZH_HD_' + [guid]::NewGuid().ToString('N'))
        $script:StagingDir = $staging
        New-Item -ItemType Directory -Force -Path $staging | Out-Null

        Write-Step '用原版遊戲擷取工作資料（不會修改 Steam 原始安裝）'
        $psi = New-Object System.Diagnostics.ProcessStartInfo
        $psi.FileName = $mainExe
        $psi.WorkingDirectory = $GameDir
        $psi.UseShellExecute = $false
        $psi.EnvironmentVariables['TEMP'] = $staging
        $psi.EnvironmentVariables['TMP'] = $staging
        $gameProcess = [System.Diagnostics.Process]::Start($psi)
        $script:GameProcess = $gameProcess
        Write-Note "啟動原版 exe 擷取資料（PID $($gameProcess.Id)）..."
        $requiredNames = @($targets | ForEach-Object { [string]$_.file }) + @([string]$manifest.launcher.shell_file)
        $minFiles = [int]$manifest.game.expected_extracted_files_min
        $deadline = (Get-Date).AddSeconds(90)
        $found = $false
        while ((Get-Date) -lt $deadline) {
            Start-Sleep -Milliseconds 700
            $present = $true
            foreach ($requiredName in $requiredNames) {
                if (-not (Test-Path -LiteralPath (Join-Path $staging $requiredName) -PathType Leaf)) {
                    $present = $false
                    break
                }
            }
            $fileCount = @(Get-ChildItem -LiteralPath $staging -File -ErrorAction SilentlyContinue).Count
            if ($present -and $fileCount -ge $minFiles) { $found = $true; break }
            if ($gameProcess.HasExited) { break }
        }
        if ($found) { Start-Sleep -Seconds 2 }
        if (-not $gameProcess.HasExited) {
            Stop-Process -Id $gameProcess.Id -Force -ErrorAction SilentlyContinue
            Start-Sleep -Milliseconds 500
        }
        $script:GameProcess = $null
        if (-not $found) {
            throw '無法從原版遊戲擷取必要檔案。請確認 Steam 遊戲可正常啟動、檔案完整，或稍後再試。'
        }
        $fileCount = @(Get-ChildItem -LiteralPath $staging -File -ErrorAction SilentlyContinue).Count
        if ($fileCount -lt $minFiles) {
            throw "擷取到的 runtime 檔案不足（$fileCount / 至少 $minFiles）。請在 Steam 驗證遊戲檔案。"
        }

        Write-Step '驗證擷取到的原版檔案'
        foreach ($target in $targets) {
            $name = [string]$target.file
            $path = Join-Path $staging $name
            if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "擷取不到原始檔案：$name" }
            $actual = Get-FileSha256 $path
            if ($actual -ne ([string]$target.base_sha256).ToLowerInvariant()) {
                throw "原版檔案 $name 的 SHA256 與支援的版本不符。請確認 Steam 遊戲版本，或以 Steam 驗證遊戲檔案。"
            }
        }
        Write-Good '五個原始目標檔的 SHA256 全部符合。'

        Write-Step '套用繁體中文 HD patch'
        $oldLocation = (Get-Location).Path
        try {
            $index = 0
            foreach ($target in $targets) {
                $name = [string]$target.file
                $patchFile = Join-Path $root ([string]$target.patch_file)
                if ((Get-FileSha256 $patchFile) -ne ([string]$target.patch_sha256).ToLowerInvariant()) {
                    throw "patch 檔案雜湊不符：$($target.patch_file)"
                }
                $outPath = Join-Path $staging ("__hd_out_$index")
                & $xdelta -d -s (Join-Path $staging $name) $patchFile $outPath
                if ($LASTEXITCODE -ne 0) { throw "xdelta3 套用失敗：$name" }
                $outHash = Get-FileSha256 $outPath
                if ($outHash -ne ([string]$target.final_sha256).ToLowerInvariant()) {
                    throw "patch 後的 $name SHA256 不符，可能是 patch 損壞或原版版本不同。"
                }
                Remove-Item -LiteralPath (Join-Path $staging $name) -Force
                Move-Item -LiteralPath $outPath -Destination (Join-Path $staging $name) -Force
                Write-Good "$name → OK"
                $index++
            }
        } finally {
            Set-Location -LiteralPath $oldLocation
        }

        Write-Step '排列 HD 版 runtime 資料'
        $dataDir = Join-Path $staging 'data'
        $combatDir = Join-Path $dataDir 'combat'
        $mapsDir = Join-Path $staging 'maps\559'
        New-Item -ItemType Directory -Force -Path $dataDir, $combatDir, $mapsDir | Out-Null
        $racer = Join-Path $staging 'racer-attributes.txt'
        if (Test-Path -LiteralPath $racer -PathType Leaf) { Move-Item -LiteralPath $racer -Destination (Join-Path $dataDir 'racer-attributes.txt') -Force }
        $allXml = @(Get-ChildItem -LiteralPath $staging -File -Filter '*.xml' -ErrorAction SilentlyContinue)
        $srpgXml = @($allXml | Where-Object { $_.Name -match '^srpg2_.*\.xml$' })
        $otherXml = @($allXml | Where-Object { $_.Name -notmatch '^srpg2_.*\.xml$' })
        foreach ($item in $srpgXml) { Move-Item -LiteralPath $item.FullName -Destination (Join-Path $dataDir $item.Name) -Force }
        foreach ($item in $otherXml) { Move-Item -LiteralPath $item.FullName -Destination (Join-Path $combatDir $item.Name) -Force }
        foreach ($item in @(Get-ChildItem -LiteralPath $staging -File -Filter '__*.dat' -ErrorAction SilentlyContinue)) {
            Move-Item -LiteralPath $item.FullName -Destination (Join-Path $mapsDir $item.Name) -Force
        }

        $installerSource = $flashPlayer
        $installerName = [string]$manifest.launcher.official_exe
        if ($mode -eq 'A') {
            if ((Get-FileSha256 $projectorPatch) -ne ([string]$manifest.launcher.projector_patch_sha256).ToLowerInvariant()) {
                throw 'projector patch 檔案雜湊不符。'
            }
            $patchedPlayer = Join-Path $script:BinaryDir 'flashplayer_patched.exe'
            & $xdelta -d -s $flashPlayer $projectorPatch $patchedPlayer
            if ($LASTEXITCODE -ne 0) { throw 'xdelta3 套用 projector patch 失敗。' }
            $shellPath = Join-Path $staging ([string]$manifest.launcher.shell_file)
            if (-not (Test-Path -LiteralPath $shellPath -PathType Leaf)) {
                throw '找不到 Zinc Shell Mac.swf，無法建立 Stick RPG 2 HD.exe。'
            }
            $patchedBytes = [System.IO.File]::ReadAllBytes($patchedPlayer)
            $shellBytes = [System.IO.File]::ReadAllBytes($shellPath)
            $finalize = Get-HDFinalizeBytes -ShellLength $shellBytes.Length
            $brandedBytes = [byte[]]::new($patchedBytes.Length + $shellBytes.Length + $finalize.Length)
            [System.Array]::Copy($patchedBytes, 0, $brandedBytes, 0, $patchedBytes.Length)
            [System.Array]::Copy($shellBytes, 0, $brandedBytes, $patchedBytes.Length, $shellBytes.Length)
            [System.Array]::Copy($finalize, 0, $brandedBytes, $patchedBytes.Length + $shellBytes.Length, $finalize.Length)
            $brandedPlayer = Join-Path $script:BinaryDir ([string]$manifest.launcher.branded_exe)
            [System.IO.File]::WriteAllBytes($brandedPlayer, $brandedBytes)
            $brandedHash = Get-FileSha256 $brandedPlayer
            if ($brandedHash -ne ([string]$manifest.launcher.branded_exe_sha256).ToLowerInvariant()) {
                throw "Stick RPG 2 HD.exe 的 SHA256 不符：$brandedHash"
            }
            $installerSource = $brandedPlayer
            $installerName = [string]$manifest.launcher.branded_exe
        }

        Write-Step '建立繁中 HD 版獨立遊戲資料夾'
        if ($overwrite -and (Test-Path -LiteralPath $InstallDir)) {
            Remove-Item -LiteralPath $InstallDir -Recurse -Force
        }
        New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
        Copy-Item -Path (Join-Path $staging '*') -Destination $InstallDir -Recurse -Force
        $installTools = Join-Path $InstallDir 'tools'
        New-Item -ItemType Directory -Force -Path $installTools | Out-Null
        Copy-Item -LiteralPath $runTemplate -Destination (Join-Path $installTools 'run_hd.ps1') -Force
        Copy-Item -LiteralPath $installedReadmeTemplate -Destination (Join-Path $InstallDir 'README.txt') -Force
        foreach ($extra in @('LICENSE', 'THIRD-PARTY-NOTICES.md')) {
            $source = Join-Path $root $extra
            if (Test-Path -LiteralPath $source -PathType Leaf) {
                Copy-Item -LiteralPath $source -Destination (Join-Path $InstallDir $extra) -Force
            }
        }
        $licensesSource = Join-Path $root 'licenses'
        if (Test-Path -LiteralPath $licensesSource -PathType Container) {
            Copy-Item -LiteralPath $licensesSource -Destination (Join-Path $InstallDir 'licenses') -Recurse -Force
        }
        $launcherSpec = Get-HDLauncherSpec -Mode $mode
        $installedLauncherPath = Join-Path $InstallDir ([string]$launcherSpec.Executable)
        Copy-Item -LiteralPath $installerSource -Destination $installedLauncherPath -Force

        $cmdPath = Join-Path $InstallDir 'Run_StickRPG2_ZH_HD.cmd'
        $cmdText = @'
@echo off
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\run_hd.ps1"
if errorlevel 1 pause
'@
        [System.IO.File]::WriteAllText($cmdPath, $cmdText + "`r`n", [System.Text.Encoding]::ASCII)

        $versionText = @(
            'Stick RPG 2 繁中 HD版',
            "Release: $($manifest.release)",
            'edition=hd',
            "launcher_mode=$mode",
            "Installed: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')",
            "Game: $($manifest.game.name) $($manifest.game.version)",
            "Steam App ID: $($manifest.game.steam_app_id)",
            ''
        ) -join "`r`n"
        [System.IO.File]::WriteAllText((Join-Path $InstallDir 'VERSION.txt'), $versionText, (New-Object System.Text.UTF8Encoding($true)))

        $shortcutCreated = $false
        if (-not $NoShortcut) {
            try {
                if ($ShortcutDir) {
                    $shortcutDirectory = [System.IO.Path]::GetFullPath($ShortcutDir)
                } else {
                    $shortcutDirectory = [Environment]::GetFolderPath('Desktop')
                }
                if (-not (Test-Path -LiteralPath $shortcutDirectory -PathType Container)) {
                    New-Item -ItemType Directory -Force -Path $shortcutDirectory | Out-Null
                }
                $shell = New-Object -ComObject WScript.Shell
                $shortcutPath = Join-Path $shortcutDirectory 'Stick RPG 2 繁中 HD版.lnk'
                $shortcut = $shell.CreateShortcut($shortcutPath)
                $shortcut.TargetPath = $cmdPath
                $shortcut.WorkingDirectory = $InstallDir
                $shortcut.Description = 'Stick RPG 2 繁中 HD版'
                $shortcut.IconLocation = "$installedLauncherPath,0"
                $shortcut.Save()
                $shortcutCreated = $true
                Write-Good "已建立桌面捷徑：$shortcutPath"
            } catch {
                Write-Note "桌面捷徑建立失敗：$($_.Exception.Message)"
                Write-Note "仍可執行：$cmdPath"
            }
        }
        Write-Step '安裝完成'
        Write-Host "安裝位置：$InstallDir"
        Write-Host "啟動方式：$cmdPath"
        if ($shortcutCreated) { Write-Host '也可以從桌面捷徑「Stick RPG 2 繁中 HD版」啟動。' }
        Write-Host '原版 Steam 安裝沒有被修改；要移除繁中 HD 版，關閉遊戲後刪除此資料夾與桌面捷徑即可。'
        Write-Host ''
    } catch {
        Write-Host ''
        Write-Host "安裝失敗：$($_.Exception.Message)" -ForegroundColor Red
        $exitCode = 1
    } finally {
        if ($script:GameProcess -and -not $script:GameProcess.HasExited) {
            Stop-Process -Id $script:GameProcess.Id -Force -ErrorAction SilentlyContinue
        }
        if ($script:StagingDir -and (Test-Path -LiteralPath $script:StagingDir)) {
            if ($KeepStaging) { Write-Host "暫存 runtime 保留在：$($script:StagingDir)" }
            else { Remove-Item -LiteralPath $script:StagingDir -Recurse -Force -ErrorAction SilentlyContinue }
        }
        if ($script:BinaryDir -and (Test-Path -LiteralPath $script:BinaryDir)) {
            if ($KeepStaging) { Write-Host "暫存 Flash Player 保留在：$($script:BinaryDir)" }
            else { Remove-Item -LiteralPath $script:BinaryDir -Recurse -Force -ErrorAction SilentlyContinue }
        }
    }
    return $exitCode
}

if ($MyInvocation.InvocationName -ne '.') {
    $code = Invoke-HDInstall -GameDir $GameDir -InstallDir $InstallDir -ShortcutDir $ShortcutDir `
        -FlashPlayerPath $FlashPlayerPath -LauncherMode $LauncherMode `
        -Force:$Force -NoShortcut:$NoShortcut -NoDialog:$NoDialog -KeepStaging:$KeepStaging
    exit $code
}
