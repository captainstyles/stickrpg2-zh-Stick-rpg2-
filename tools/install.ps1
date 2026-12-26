[CmdletBinding()]
param(
    [string]$GameDir = '',
    [string]$InstallDir = '',
    [string]$ShortcutDir = '',
    [switch]$Force,
    [switch]$NoShortcut,
    [switch]$NoDialog,
    [switch]$KeepStaging
)

$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }
$script:StagingDir = $null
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

$exitCode = 0
try {
    $root = Split-Path -Parent $PSScriptRoot
    $manifestPath = Join-Path $root 'tools\patch_manifest.json'
    $patchDir = Join-Path $root 'patch'
    if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
        throw '找不到 patch_manifest.json；請確認 Release ZIP 解壓完整。'
    }
    $manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $targets = @($manifest.targets)
    $xdeltaRelative = [string]$manifest.tools.xdelta3
    $xdelta = Join-Path $root ('tools\' + $xdeltaRelative)
    $runTemplate = Join-Path $root 'tools\run.ps1'
    foreach ($required in @($xdelta, $runTemplate)) {
        if (-not (Test-Path -LiteralPath $required -PathType Leaf)) {
            throw "找不到必要檔案：$required"
        }
    }
    foreach ($target in $targets) {
        $patchPath = Join-Path $patchDir ([string]$target.patch_file)
        if (-not (Test-Path -LiteralPath $patchPath -PathType Leaf)) {
            throw "找不到 patch 檔案：$($target.patch_file)"
        }
    }
    if ((Get-FileSha256 $xdelta) -ne ([string]$manifest.tools.xdelta3_sha256).ToLowerInvariant()) {
        throw 'xdelta3.exe 雜湊不符，請重新解壓 Release ZIP。'
    }

    Write-Host ''
    Write-Host 'Stick RPG 2 繁體中文版安裝器' -ForegroundColor White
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
        throw "找不到原版主程式：$mainExe。請在 Steam 對 Stick RPG 2 執行「驗證遊戲檔案完整性」後再試；若是其他 mod 留下的 original.exe 備份，不能代替主程式。"
    }
    if ((Get-FileSha256 $mainExe) -ne ([string]$manifest.game.main_exe_sha256).ToLowerInvariant()) {
        throw '原版主程式的 SHA256 與支援的版本不符。此安裝器只支援 Stick RPG 2 Director''s Cut 1.0.0.0；請確認 Steam 遊戲未被其他 mod 修改，或以 Steam 驗證檔案。'
    }
    Write-Good "找到：$GameDir"

    $processName = [System.IO.Path]::GetFileNameWithoutExtension([string]$manifest.game.main_exe)
    $running = @(Get-Process -Name $processName -ErrorAction SilentlyContinue)
    if ($running.Count -gt 0) {
        throw 'Stick RPG 2 目前正在執行。請先關閉遊戲，再執行安裝器。'
    }

    if (-not $InstallDir) {
        $InstallDir = Join-Path $env:USERPROFILE 'StickRPG2_ZH'
    }
    $InstallDir = [System.IO.Path]::GetFullPath($InstallDir).TrimEnd('\')
    $gameFull = [System.IO.Path]::GetFullPath($GameDir).TrimEnd('\')
    if ($InstallDir -eq $gameFull -or $InstallDir.StartsWith($gameFull + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
        throw '安裝資料夾不能位於原版 Steam 遊戲資料夾內，請選擇其他位置。'
    }

    $overwrite = $false
    if (Test-Path -LiteralPath $InstallDir) {
        if (Test-Path -LiteralPath $InstallDir -PathType Leaf) {
            throw "安裝路徑已存在且不是資料夾：$InstallDir"
        }
        if ($Force) {
            $overwrite = $true
        } else {
            Write-Host ''
            Write-Host "安裝資料夾已存在：$InstallDir" -ForegroundColor Yellow
            $answer = Read-Host '輸入 Y 覆蓋，其他按鍵取消'
            if ($answer -notmatch '^[Yy]') {
                throw '已取消安裝。'
            }
            $overwrite = $true
        }
    }

    $staging = Join-Path ([System.IO.Path]::GetTempPath()) ('StickRPG2_ZH_' + [guid]::NewGuid().ToString('N'))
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

    $requiredNames = @($targets | ForEach-Object { [string]$_.file }) + @('Zinc Shell Mac.swf')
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
        if ($present -and $fileCount -ge $minFiles) {
            $found = $true
            break
        }
        if ($gameProcess.HasExited) { break }
    }
    if ($found) {
        Start-Sleep -Seconds 2
    }
    if (-not $gameProcess.HasExited) {
        Stop-Process -Id $gameProcess.Id -Force -ErrorAction SilentlyContinue
        Start-Sleep -Milliseconds 500
    }
    $script:GameProcess = $null
    if (-not $found) {
        throw '無法從原版遊戲擷取必要檔案。請確認 Steam 遊戲可正常啟動、檔案完整（Steam → 右鍵 → 內容 → 已安裝檔案 → 驗證遊戲檔案完整性），或稍後再試。'
    }

    $fileCount = @(Get-ChildItem -LiteralPath $staging -File -ErrorAction SilentlyContinue).Count
    if ($fileCount -lt $minFiles) {
        throw "擷取到的 runtime 檔案不足（$fileCount / 至少 $minFiles）。請在 Steam 驗證遊戲檔案。"
    }

    Write-Step '驗證擷取到的原版檔案'
    foreach ($target in $targets) {
        $name = [string]$target.file
        $path = Join-Path $staging $name
        $actual = Get-FileSha256 $path
        $expected = ([string]$target.base_sha256).ToLowerInvariant()
        if ($actual -ne $expected) {
            throw "原版檔案 $name 的 SHA256 與支援的版本不符。請確認 Steam 遊戲版本，或以 Steam 驗證遊戲檔案。"
        }
    }
    Write-Good '五個原始目標檔的 SHA256 全部符合。'

    Write-Step '套用繁體中文化 patch'
    $oldLocation = (Get-Location).Path
    try {
        Set-Location -LiteralPath $staging
        $index = 0
        foreach ($target in $targets) {
            $name = [string]$target.file
            $patchSource = Join-Path $patchDir ([string]$target.patch_file)
            if ((Get-FileSha256 $patchSource) -ne ([string]$target.patch_sha256).ToLowerInvariant()) {
                throw "patch 檔案雜湊不符：$($target.patch_file)"
            }
            $patchCopyName = "__zh_patch_$index"
            $outName = "__zh_out_$index"
            Copy-Item -LiteralPath $patchSource -Destination (Join-Path $staging $patchCopyName) -Force
            & $xdelta -d -s $name $patchCopyName $outName
            if ($LASTEXITCODE -ne 0) {
                throw "xdelta3 套用失敗：$name"
            }
            $outPath = Join-Path $staging $outName
            $outHash = Get-FileSha256 $outPath
            $expectedFinal = ([string]$target.final_sha256).ToLowerInvariant()
            if ($outHash -ne $expectedFinal) {
                throw "patch 後的 $name SHA256 不符，可能是 patch 損壞或原版版本不同。"
            }
            Remove-Item -LiteralPath (Join-Path $staging $name) -Force
            Move-Item -LiteralPath $outPath -Destination (Join-Path $staging $name) -Force
            Remove-Item -LiteralPath (Join-Path $staging $patchCopyName) -Force -ErrorAction SilentlyContinue
            Write-Good "$name → OK"
            $index++
        }
    } finally {
        Set-Location -LiteralPath $oldLocation
    }

    Write-Step '建立繁中版獨立遊戲資料夾'
    if ($overwrite -and (Test-Path -LiteralPath $InstallDir)) {
        Remove-Item -LiteralPath $InstallDir -Recurse -Force
    }
    $installGameDir = Join-Path $InstallDir 'game'
    $installRuntimeDir = Join-Path $InstallDir 'runtime'
    $installToolsDir = Join-Path $InstallDir 'tools'
    New-Item -ItemType Directory -Force -Path $InstallDir, $installGameDir, $installRuntimeDir, $installToolsDir | Out-Null

    Copy-Item -LiteralPath $mainExe -Destination (Join-Path $installGameDir ([string]$manifest.game.main_exe)) -Force
    Copy-Item -Path (Join-Path $staging '*') -Destination $installRuntimeDir -Recurse -Force
    foreach ($target in $targets) {
        $installedTarget = Join-Path $installRuntimeDir ([string]$target.file)
        $item = Get-Item -LiteralPath $installedTarget
        $item.IsReadOnly = $true
    }
    Copy-Item -LiteralPath $runTemplate -Destination (Join-Path $installToolsDir 'run.ps1') -Force

    foreach ($extra in @('README.md', 'LICENSE', 'THIRD-PARTY-NOTICES.md')) {
        $source = Join-Path $root $extra
        if (Test-Path -LiteralPath $source -PathType Leaf) {
            Copy-Item -LiteralPath $source -Destination (Join-Path $InstallDir $extra) -Force
        }
    }
    $installedReadme = Join-Path $root 'tools\INSTALLED_README.txt'
    if (Test-Path -LiteralPath $installedReadme -PathType Leaf) {
        Copy-Item -LiteralPath $installedReadme -Destination (Join-Path $InstallDir 'README.txt') -Force
    }

    $cmdPath = Join-Path $InstallDir 'Run_StickRPG2_ZH.cmd'
    $cmdText = @'
@echo off
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\run.ps1"
if errorlevel 1 pause
'@
    [System.IO.File]::WriteAllText($cmdPath, $cmdText + "`r`n", [System.Text.Encoding]::ASCII)

    $versionText = @(
        "Stick RPG 2 繁中版",
        "Release: $($manifest.release)",
        "Installed: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')",
        "Game: $($manifest.game.name) $($manifest.game.version)",
        "Steam App ID: $($manifest.game.steam_app_id)",
        ""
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
            $shortcutPath = Join-Path $shortcutDirectory 'Stick RPG 2 繁中版.lnk'
            $shortcut = $shell.CreateShortcut($shortcutPath)
            $shortcut.TargetPath = $cmdPath
            $shortcut.WorkingDirectory = $InstallDir
            $shortcut.Description = 'Stick RPG 2 繁中版'
            $shortcut.IconLocation = "$(Join-Path $installGameDir ([string]$manifest.game.main_exe)),0"
            $shortcut.Save()
            $shortcutCreated = $true
            Write-Good "已建立桌面捷徑：$shortcutPath"
        } catch {
            Write-Note "桌面捷徑建立失敗：$($_.Exception.Message)"
            Write-Note "仍可執行：$cmdPath"
        }
    }

    Write-Host ''
    Write-Host '安裝完成！' -ForegroundColor Green
    Write-Host "安裝位置：$InstallDir"
    Write-Host "啟動方式：$cmdPath"
    if ($shortcutCreated) {
        Write-Host '也可以從桌面捷徑「Stick RPG 2 繁中版」啟動。'
    } elseif (-not $NoShortcut) {
        Write-Host '桌面捷徑未建立，請直接執行上面的 Run_StickRPG2_ZH.cmd。'
    }
    Write-Host '原版 Steam 安裝沒有被修改；要移除繁中版，關閉遊戲後刪除此資料夾與桌面捷徑即可。'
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
        if ($KeepStaging) {
            Write-Host "暫存資料保留在：$($script:StagingDir)"
        } else {
            Remove-Item -LiteralPath $script:StagingDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}
if ($exitCode -ne 0) { exit $exitCode }
exit 0
