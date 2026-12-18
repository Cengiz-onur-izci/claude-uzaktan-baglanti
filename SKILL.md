---
name: uzaktan-baglanti
description: "Windows'ta Claude Code'un Remote Control köprüsünü (claude remote-control) bilgisayar her açıldığında otomatik başlatan zamanlanmış görevi yönetir; böylece bu bilgisayardaki Claude'a telefondan ya da başka bir bilgisayardan (claude.ai/code, Claude mobil) bağlanılır. Durum kontrolü, yeniden başlatma, kurulum/güncelleme, kaldırma ve arıza giderme. Kullanım: \"uzaktan bağlantı\", \"remote control\", \"köprü çalışıyor mu\", \"telefondan bağlanamıyorum\", \"oturum görünmüyor\", \"remote control'ü yeniden başlat\", \"remote control kur\", /uzaktan-baglanti [durum|yeniden|kur|kaldir]. English: remote control autostart, bridge status, restart, install, uninstall."
---

# Uzaktan bağlantı (Remote Control köprüsü)

Kullanıcı Windows'ta oturum açınca **Claude Remote Control** zamanlanmış görevi çalışır:
30 sn bekler, seçilen klasörde `claude remote-control --name <ad> --spawn same-dir` açar,
köprü kapanırsa 30 sn sonra yeniden açar. Kullanıcı telefondan ya da başka bir bilgisayardan
claude.ai/code (veya Claude mobil) üzerinden **<ad>** oturumuna bağlanır.

Dosyalar (bu skill'in klasörü):
- `remote_control.ps1`: döngü betiği. `kur.ps1` bunu `~/.claude/uzaktan-baglanti/remote_control.ps1`'e kopyalar; görev oradakini çalıştırır.
- `kur.ps1`: görevi kurar/günceller ve yeniden başlatır; `-Klasor`, `-Ad`, `-Chrome`, `-Kaldir`, `-Baslatma`. Yönetici izni gerekmez.
- `durum.ps1`: yalnız okur (görev, köprü süreci, son kayıtlar).
- Kayıt: `~/.claude/uzaktan-baglanti/remote_control.log`.

Komutlar PowerShell'de çalışır. `$S` = bu skill'in klasörü (çoğunlukla `$HOME\.claude\skills\uzaktan-baglanti`).

## durum (varsayılan)
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$S\durum.ps1"
```
Sonucu tek paragrafta söyle: görev var mı ve çalışıyor mu, köprü açık mı (ad + başlama saati), son kayıtta hata var mı.

## yeniden
Köprü takıldıysa ya da betik değiştiyse. **Dikkat:** bu oturum Remote Control üzerinden açıldıysa
yeniden başlatma bu bağlantıyı da koparır; önce kullanıcıya tek satırla söyle, onay alınca çalıştır.
Kayıtlı ad ve klasörü korumak için `durum.ps1` çıktısındaki `komut:` satırından `-Ad` ve `-Klasor` değerlerini al ve aynen ver:
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$S\kur.ps1" -Ad "<ad>" -Klasor "<klasör>"
```
Ardından ~10 sn bekleyip `durum.ps1` ile köprünün yeniden açıldığını **gör**, sonra "çalışıyor" de.

## kur (yeni bilgisayar)
Kullanıcıya iki şeyi sor (varsayılanı söyle):
1. **Köprü adı** — telefonda görünecek ad (varsayılan: bilgisayar adı). İki bilgisayara kuruluyorsa adlar farklı olmalı.
2. **Klasör** — uzak oturumların açılacağı çalışma klasörü (varsayılan: kullanıcı klasörü). Uzak oturum bu klasördeki dosyalara erişir; dar bir proje klasörü daha güvenlidir.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$S\kur.ps1" -Ad "<ad>" -Klasor "<klasör>"
```
Uzak oturumlarda Claude in Chrome eklentisi lazımsa `-Chrome` ekle.

Ön koşullar: `claude` kurulu ve giriş yapılmış (`claude.exe` `~\.local\bin` altında ya da PATH'te), hesap
Remote Control'ü destekliyor. Klasör bir git deposuysa ve köprü varsayılan dal uyarısı veriyorsa
klasörde `git remote set-head origin -a`. Kurulumdan sonra `durum.ps1` ile doğrula.

## kaldir
Kalıcı bir ayarı kaldırır: önce kullanıcıya ne kalkacağını söyle, onay al.
```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$S\kur.ps1" -Kaldir
```

## Arıza giderme
- **Görev çalışıyor ama telefonda oturum yok:** köprü bir soruda bekliyor olabilir (küçültülmüş pencereye bak).
  İlk çalıştırmada "Spawn mode" sorusunda takılır; çözüm `--spawn same-dir` (betikte var).
- **Betik değişti ama etkisi yok:** döngü betiği yalnız açılışta okur. Yalnız köprüyü değil görevi de
  durdur/başlat; `kur.ps1` ikisini birlikte yapar.
- **"already served":** aynı klasöre ikinci köprü açılamaz; eski süreç hâlâ açık. `kur.ps1` aynı adlı eskisini kapatır.
- **Uzak oturumda Chrome yok:** `-Chrome` olmadan Remote Control oturumlarında Claude in Chrome eklentisi kapalı gelir.
  Masaüstü uygulamasına özgü araçlar (computer use) uzak oturumda hiç gelmez; bu normal.
- **Kayıtta art arda `cikis 69`:** köprü açılır açılmaz kapanıyor; çoğunlukla ağ ya da giriş sorunu (uykudan
  dönüşte, bağlantı kopunca). Ağ gelince döngü kendisi toparlar; sürerse terminalde `claude` ile girişi kontrol et.
- **Bilgisayar kapalıysa ya da uykudaysa** uzaktan bağlanılamaz. Köprü yalnız Windows oturumu açıkken çalışır.
