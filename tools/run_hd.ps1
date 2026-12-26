$ErrorActionPreference = 'Stop'
try {
    $root = Split-Path -Parent $PSScriptRoot
    $branded = Join-Path $root 'Stick RPG 2 HD.exe'
    $official = Join-Path $root 'flashplayer_32_sa.exe'
    $shell = Join-Path $root 'Zinc Shell Mac.swf'
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.WorkingDirectory = $root
    $psi.UseShellExecute = $false
    if (Test-Path -LiteralPath $branded -PathType Leaf) {
        $psi.FileName = $branded
    } elseif ((Test-Path -LiteralPath $official -PathType Leaf) -and (Test-Path -LiteralPath $shell -PathType Leaf)) {
        $psi.FileName = $official
        $psi.Arguments = '"Zinc Shell Mac.swf"'
    } else {
        throw '找不到可用的啟動器檔案。請重新安裝 Stick RPG 2 繁中 HD版。'
    }
    [System.Diagnostics.Process]::Start($psi) | Out-Null
} catch {
    Write-Host "啟動失敗：$($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
exit 0
