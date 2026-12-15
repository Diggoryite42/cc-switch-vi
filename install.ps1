# Windows PowerShell 5.1 or PowerShell 7, current user only.
& {
    $ErrorActionPreference = 'Stop'
    if ($env:OS -ne 'Windows_NT' -or ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64' -and $env:PROCESSOR_ARCHITEW6432 -ne 'AMD64')) {
        throw 'CC Switch VI requires Windows x64.'
    }
    $url = 'https://github.com/Diggoryite42/cc-switch-vi/releases/download/v4.0.55-vi.1/CC-Switch-VI-x64.exe'
    $sha = '7B118A6C23FA7C393C66C97833AAD959D29DA2FADE879EDC8A14E5DA86BEA026'
    $dir = Join-Path $env:LOCALAPPDATA 'Programs\CC Switch VI'
    $exe = Join-Path $dir 'cc-switch.exe'
    $marker = Join-Path $dir 'portable.ini'
    $link = Join-Path ([Environment]::GetFolderPath('Programs')) 'CC Switch VI.lnk'
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut($link)
    if ((Test-Path -LiteralPath $link) -and $shortcut.TargetPath -ne $exe) {
        throw "Another shortcut already exists at $link"
    }
    if ((Test-Path -LiteralPath $exe) -and (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash -ne $sha) {
        throw "Unexpected file at $exe. Nothing was overwritten."
    }
    if (-not (Test-Path -LiteralPath $exe)) {
        $null = New-Item -ItemType Directory -Path $dir -Force
        $temp = Join-Path $dir ([IO.Path]::GetRandomFileName())
        $oldProgress = $ProgressPreference
        $oldTls = [Net.ServicePointManager]::SecurityProtocol
        try {
            $ProgressPreference = 'SilentlyContinue'
            [Net.ServicePointManager]::SecurityProtocol = $oldTls -bor [Net.SecurityProtocolType]::Tls12
            Write-Host 'Downloading CC Switch VI 4.0.55 (Windows x64)...'
            Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $temp
            if ((Get-FileHash -LiteralPath $temp -Algorithm SHA256).Hash -ne $sha) {
                throw 'SHA-256 mismatch. Installation cancelled.'
            }
            [IO.File]::Move($temp, $exe)
        } finally {
            $ProgressPreference = $oldProgress
            [Net.ServicePointManager]::SecurityProtocol = $oldTls
            if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp }
        }
    }
    if (-not (Test-Path -LiteralPath $marker)) {
        Set-Content -LiteralPath $marker -Value 'CC Switch VI 4.0.55' -Encoding ascii
    }
    $shortcut.TargetPath = $exe
    $shortcut.WorkingDirectory = $dir
    $shortcut.Save()
    Write-Host 'Installed. Quit CC Switch from the tray, then open CC Switch VI in Start.'
    Write-Host 'Settings > General > Language > Tieng Viet (auto-saved)'
}
