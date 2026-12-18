# Claude Remote Control koprusu: bu bilgisayardaki Claude Code'u baska cihazdan (claude.ai/code, Claude mobil) kullanmak icin.
# kur.ps1'in kurdugu zamanlanmis gorev bunu oturum acilinca baslatir. Kopru kapanirsa 30 sn sonra yeniden acar.
# Not: gorev bu betigi yalniz acilista okur; degisince gorevi durdur/baslat (kur.ps1 bunu yapar).
param(
    [string]$Ad = $env:COMPUTERNAME,
    [string]$Klasor = $env:USERPROFILE,
    [switch]$Chrome
)
$ErrorActionPreference = 'Continue'
$log = Join-Path $env:USERPROFILE '.claude\uzaktan-baglanti\remote_control.log'
New-Item -ItemType Directory -Force -Path (Split-Path $log) | Out-Null
$host.UI.RawUI.WindowTitle = 'Claude Remote Control (kapatma)'

$claude = Join-Path $env:USERPROFILE '.local\bin\claude.exe'
if (-not (Test-Path $claude)) {
    $c = Get-Command claude -ErrorAction SilentlyContinue
    if ($c) { $claude = $c.Source }
}
$ek = @('--spawn', 'same-dir')   # ilk calistirmadaki "Spawn mode" sorusunda takilmasin
if ($Chrome) { $ek += '--chrome' } # uzak oturumlarda Claude in Chrome eklentisi varsayilan kapali gelir

Set-Location $Klasor
while ($true) {
    Add-Content -Path $log -Value ("{0} basladi ({1})" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Ad)
    & $claude remote-control --name $Ad @ek
    Add-Content -Path $log -Value ("{0} kapandi (cikis {1}), 30 sn sonra yeniden" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $LASTEXITCODE)
    Start-Sleep -Seconds 30
}
