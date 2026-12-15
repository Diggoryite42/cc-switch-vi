& {
    $ErrorActionPreference = 'Stop'
    $dir = Join-Path $env:LOCALAPPDATA 'Programs\CC Switch VI'
    $exe = Join-Path $dir 'cc-switch.exe'
    $marker = Join-Path $dir 'portable.ini'
    $link = Join-Path ([Environment]::GetFolderPath('Programs')) 'CC Switch VI.lnk'
    if (Get-Process -Name cc-switch -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $exe }) {
        throw 'Quit CC Switch VI from the tray before uninstalling.'
    }
    if (Test-Path -LiteralPath $exe) {
        if ((Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash -ne '7B118A6C23FA7C393C66C97833AAD959D29DA2FADE879EDC8A14E5DA86BEA026') {
            throw "Unexpected file at $exe. Nothing was removed."
        }
        Remove-Item -LiteralPath $exe
    }
    if ((Test-Path -LiteralPath $marker) -and (Get-Content -LiteralPath $marker -Raw).Trim() -eq 'CC Switch VI 4.0.55') {
        Remove-Item -LiteralPath $marker
    }
    if (Test-Path -LiteralPath $link) {
        $shell = New-Object -ComObject WScript.Shell
        if ($shell.CreateShortcut($link).TargetPath -eq $exe) { Remove-Item -LiteralPath $link }
    }
    if ((Test-Path -LiteralPath $dir) -and -not (Get-ChildItem -LiteralPath $dir -Force)) {
        [IO.Directory]::Delete($dir)
    }
    Write-Host 'CC Switch VI removed. Shared CC Switch settings and data were kept.'
}
