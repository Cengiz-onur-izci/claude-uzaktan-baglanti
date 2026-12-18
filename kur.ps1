# Claude Remote Control gorevini kurar, gunceller, yeniden baslatir ya da kaldirir. Yonetici izni gerekmez.
#   kur.ps1 -Klasor "C:\projem"            kur / guncelle + yeniden baslat (kopru adi: bilgisayar adi)
#   kur.ps1 -Klasor "C:\projem" -Ad Ev-PC   farkli kopru adiyla
#   kur.ps1 -Chrome                        uzak oturumlarda Claude in Chrome eklentisini ac
#   kur.ps1 -Kaldir                        gorevi ve kopruyu kaldir (betik dosyasi kalir)
#   kur.ps1 -Baslatma                      yalniz kaydet, baslatma (deneme icin)
param(
    [string]$Ad = $env:COMPUTERNAME,
    [string]$Klasor = $env:USERPROFILE,
    [string]$GorevAdi = 'Claude Remote Control',
    [string]$Hedef = (Join-Path $env:USERPROFILE '.claude\uzaktan-baglanti\remote_control.ps1'),
    [switch]$Chrome,
    [switch]$Kaldir,
    [switch]$Baslatma
)
$ErrorActionPreference = 'Stop'

function Stop-Kopru([string]$KopruAdi) {
    Get-CimInstance Win32_Process -Filter "Name='claude.exe'" |
        Where-Object { $_.CommandLine -match 'remote-control' -and $_.CommandLine -match ('--name\s+"?' + [regex]::Escape($KopruAdi) + '("|\s|$)') } |
        ForEach-Object {
            Write-Output ("kopru durduruldu: PID {0}" -f $_.ProcessId)
            Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue
        }
}

$gorev = Get-ScheduledTask -TaskName $GorevAdi -ErrorAction SilentlyContinue

if ($Kaldir) {
    if ($gorev) {
        # Kopru adini kayitli gorevden al (kurulumda -Ad verildiyse)
        if ($gorev.Actions[0].Arguments -match '-Ad\s+"([^"]+)"') { $Ad = $Matches[1] }
        Stop-ScheduledTask -TaskName $GorevAdi -ErrorAction SilentlyContinue
        Unregister-ScheduledTask -TaskName $GorevAdi -Confirm:$false
        Write-Output "gorev kaldirildi: $GorevAdi"
    } else { Write-Output "gorev zaten yok: $GorevAdi" }
    Stop-Kopru $Ad
    return
}

if (-not (Test-Path $Klasor)) { throw "klasor yok: $Klasor" }
$Klasor = (Resolve-Path $Klasor).Path

# 1. Betigi yerine kopyala (farkliysa eskisini yedekle)
$kaynak = Join-Path $PSScriptRoot 'remote_control.ps1'
New-Item -ItemType Directory -Force -Path (Split-Path $Hedef) | Out-Null
if (Test-Path $Hedef) {
    if ((Get-FileHash $Hedef).Hash -ne (Get-FileHash $kaynak).Hash) {
        $yedek = "$Hedef.yedek-" + (Get-Date -Format 'yyyyMMdd-HHmm')
        Copy-Item $Hedef $yedek
        Write-Output "eski betik yedeklendi: $yedek"
    }
}
Copy-Item $kaynak $Hedef -Force
Write-Output "betik: $Hedef"

# 2. Gorevi kaydet (oturum acilinca, 30 sn gecikme, sure siniri yok, pilde de calisir)
$arg = '-NoProfile -ExecutionPolicy Bypass -WindowStyle Minimized -File "{0}" -Ad "{1}" -Klasor "{2}"' -f $Hedef, $Ad, $Klasor
if ($Chrome) { $arg += ' -Chrome' }
$eylem = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $arg -WorkingDirectory $Klasor
$tetik = New-ScheduledTaskTrigger -AtLogOn -User "$env:USERDOMAIN\$env:USERNAME"
$tetik.Delay = 'PT30S'
$ayar = New-ScheduledTaskSettingsSet -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew `
    -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable
$kim = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Limited
Register-ScheduledTask -TaskName $GorevAdi -Action $eylem -Trigger $tetik -Settings $ayar -Principal $kim `
    -Description 'Oturum acilinca claude remote-control koprusunu baslatir (skill: uzaktan-baglanti)' -Force | Out-Null
Write-Output "gorev kaydedildi: $GorevAdi (kopru adi: $Ad, klasor: $Klasor)"

if ($Baslatma) { return }

# 3. Yeniden baslat: dongu betigi yalniz acilista okur, bu yuzden gorev + kopru birlikte
Stop-ScheduledTask -TaskName $GorevAdi -ErrorAction SilentlyContinue
Stop-Kopru $Ad
Start-Sleep -Seconds 2
Start-ScheduledTask -TaskName $GorevAdi
Write-Output "gorev baslatildi; kopru ~5 sn icinde acilir. Durum: durum.ps1"
