param([switch]$Restore, [string]$ExePath)

& {
    $ErrorActionPreference = 'Stop'
    $original = '025A6BC70F339B21ADD150AE9176E3D9690CC397CDBD9908BC8AE90818F4E7AA'
    $localized = '6D1102DF9BABEC272D07BC4E3651EB3251BDDCD62F32A2707EA17BD2399CDBD3'
    $resourceHash = '0127329A0E74A6970D6BE4C3012A8CF323011D788EF87A826C028A1C16D91CC9'
    $url = 'https://raw.githubusercontent.com/Diggoryite42/cc-switch-vi/v4.0.55-patch.1/vi.resources'
    if ($env:OS -ne 'Windows_NT') { throw 'Requires Windows.' }
    if (!$ExePath) {
        $candidates = @(
            "$env:LOCALAPPDATA\Programs\CC Switch\cc-switch.exe"
            "$env:ProgramFiles\CC Switch\cc-switch.exe"
            "$env:ProgramW6432\CC Switch\cc-switch.exe"
        ) | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Sort-Object -Unique
        if (@($candidates).Count -ne 1) {
            throw 'Cannot select a unique installation. See README for -ExePath.'
        }
        $ExePath = @($candidates)[0]
    }
    $file = Get-Item -LiteralPath $ExePath
    if ($file.Name -ne 'cc-switch.exe' -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw 'Select the actual cc-switch.exe file.'
    }
    $exe = $file.FullName
    $backup = "$exe.original-4.0.55.bak"
    $hash = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash
    if ($hash -notin @($original, $localized)) {
        throw 'Unsupported EXE. Requires CC Switch 4.0.55 Windows x64. No changes made.'
    }
    if ($Restore -and $hash -eq $original) { Write-Host 'Already original.'; return }
    if (!$Restore -and $hash -eq $localized) { Write-Host 'Vietnamese is already installed.'; return }
    if (Get-Process -Name cc-switch -ErrorAction SilentlyContinue) {
        throw 'Quit CC Switch from the system tray first. No process was stopped.'
    }
    $hasBackup = Test-Path -LiteralPath $backup
    if ($hasBackup -and (Get-FileHash -LiteralPath $backup -Algorithm SHA256).Hash -ne $original) {
        throw "Unexpected backup. No changes made: $backup"
    }
    $stage = Join-Path $file.DirectoryName ([IO.Path]::GetRandomFileName())
    $download = Join-Path $file.DirectoryName ([IO.Path]::GetRandomFileName())
    $tls = [Net.ServicePointManager]::SecurityProtocol
    try {
        if ($Restore) {
            if (!$hasBackup) { throw 'Original backup missing. Reinstall CC Switch from its official source.' }
            [IO.File]::Copy($backup, $stage)
            $target = $original
        } else {
            $ProgressPreference = 'SilentlyContinue'
            [Net.ServicePointManager]::SecurityProtocol = $tls -bor [Net.SecurityProtocolType]::Tls12
            Write-Host 'Downloading Vietnamese UI resources for CC Switch 4.0.55...'
            Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $download
            if ((Get-FileHash -LiteralPath $download -Algorithm SHA256).Hash -ne $resourceHash) {
                throw 'Resource hash mismatch. No changes made.'
            }
            $res = [IO.File]::ReadAllBytes($download)
            $bytes = [IO.File]::ReadAllBytes($exe)
            # Tauri web assets and their 36 directory entries.
            [Array]::Copy($res, 0, $bytes, 41540904, 1615968)
            [Array]::Copy($res, 1615968, $bytes, 44792728, 1152)
            [IO.File]::WriteAllBytes($stage, $bytes)
            $target = $localized
        }
        if ((Get-FileHash -LiteralPath $stage -Algorithm SHA256).Hash -ne $target) {
            throw 'Staged file did not match. Original unchanged.'
        }
        if (!$hasBackup) { [IO.File]::Copy($exe, $backup) }
        if ((Get-FileHash -LiteralPath $backup -Algorithm SHA256).Hash -ne $original -or
            (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash -ne $hash -or
            (Get-Process -Name cc-switch -ErrorAction SilentlyContinue)) {
            throw 'File changed or CC Switch started. Cancelled.'
        }
        [IO.File]::Replace($stage, $exe, [System.Management.Automation.Language.NullString]::Value)
        if ((Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash -ne $target) {
            throw "Verification failed. Backup: $backup"
        }
        if ($Restore) { Write-Host 'Original CC Switch restored.' }
        else { Write-Host 'Open CC Switch > Settings > General > Language > Tieng Viet.' }
        Write-Host "Verified: $exe"
    } finally {
        [Net.ServicePointManager]::SecurityProtocol = $tls
        foreach ($tmp in @($download, $stage)) {
            if (Test-Path -LiteralPath $tmp -PathType Leaf) { Remove-Item -LiteralPath $tmp }
        }
    }
}
