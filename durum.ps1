# Claude Remote Control durumu: gorev, kopru sureci, son kayitlar. Hicbir seyi degistirmez.
param(
    [string]$GorevAdi = 'Claude Remote Control',
    [int]$Satir = 8
)
$gorev = Get-ScheduledTask -TaskName $GorevAdi -ErrorAction SilentlyContinue
if (-not $gorev) {
    Write-Output "GOREV YOK: $GorevAdi (kurmak icin kur.ps1)"
} else {
    $bilgi = Get-ScheduledTaskInfo -TaskName $GorevAdi
    Write-Output ("gorev: {0} | durum: {1} | son calisma: {2} | sonuc: {3}" -f $GorevAdi, $gorev.State, $bilgi.LastRunTime, $bilgi.LastTaskResult)
    Write-Output ("komut: {0}" -f $gorev.Actions[0].Arguments)
}

$kopru = Get-CimInstance Win32_Process -Filter "Name='claude.exe'" |
    Where-Object { $_.CommandLine -match 'remote-control' }
if ($kopru) {
    foreach ($k in $kopru) {
        $ad = if ($k.CommandLine -match '--name\s+"?([^"\s]+)') { $Matches[1] } else { '?' }
        Write-Output ("KOPRU ACIK: {0} | PID {1} | basladi {2}" -f $ad, $k.ProcessId, $k.CreationDate)
    }
} else {
    Write-Output "KOPRU KAPALI: claude remote-control sureci yok"
}

$log = Join-Path $env:USERPROFILE '.claude\uzaktan-baglanti\remote_control.log'
if (Test-Path $log) {
    Write-Output "--- son kayitlar ($log)"
    Get-Content $log -Tail $Satir
}
