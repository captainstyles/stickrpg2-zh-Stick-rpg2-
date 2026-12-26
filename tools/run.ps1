$ErrorActionPreference = 'Stop'
try {
    $root = Split-Path -Parent $PSScriptRoot
    $gameDir = Join-Path $root 'game'
    $exe = Join-Path $gameDir "Stick RPG 2 Director's Cut.exe"
    $runtime = Join-Path $root 'runtime'

    if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) {
        throw "找不到原版主程式：$exe"
    }
    if (-not (Test-Path -LiteralPath $runtime -PathType Container)) {
        throw "找不到 runtime 資料夾：$runtime"
    }
    foreach ($name in @('dat.swf', 'Minigames.swf', 'srpg2_data.xml', 'srpg2_achievements.xml', 'srpg2_item_data.xml')) {
        $path = Join-Path $runtime $name
        if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
            throw "缺少 runtime 檔案：$path"
        }
        $item = Get-Item -LiteralPath $path -Force
        if (-not $item.IsReadOnly) {
            $item.IsReadOnly = $true
        }
    }

    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $exe
    $psi.WorkingDirectory = $gameDir
    $psi.UseShellExecute = $false
    $psi.EnvironmentVariables['TEMP'] = $runtime
    $psi.EnvironmentVariables['TMP'] = $runtime
    [System.Diagnostics.Process]::Start($psi) | Out-Null
} catch {
    Write-Host "啟動失敗：$($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
exit 0
