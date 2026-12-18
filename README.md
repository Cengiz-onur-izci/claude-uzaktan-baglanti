# Claude Uzaktan Bağlantı

**Türkçe** · [English](#english)

Windows'ta [Claude Code](https://claude.com/claude-code)'un **Remote Control** köprüsünü (`claude remote-control`) bilgisayar her açıldığında kendiliğinden başlatan küçük bir araç ve onu yöneten bir Claude Code skill'i. Kurduktan sonra bu bilgisayardaki Claude'a telefondan ya da başka bir bilgisayardan (claude.ai/code, Claude mobil) bağlanırsın; terminali açık bırakmayı hatırlaman gerekmez.

## Ne yapar

- Oturum açılınca 30 sn sonra seçtiğin klasörde `claude remote-control --name <ad> --spawn same-dir` çalıştırır.
- Köprü kapanırsa (ağ kopması, uyku) 30 sn sonra yeniden açar, her açılışı ve kapanışı kayda yazar.
- Windows Görev Zamanlayıcı'yı kullanır, **yönetici izni gerekmez**. Görev kendi kullanıcı hakların ile çalışır.
- Skill, Claude'a durum kontrolünü, yeniden başlatmayı, kurmayı, kaldırmayı ve bilinen arızaları öğretir.

## Gereksinimler

- Windows 10/11, Windows PowerShell 5.1+
- Claude Code kurulu ve giriş yapılmış, hesabın Remote Control'ü destekliyor olmalı (önce elle `claude remote-control` deneyip çalıştığını gör)

## Kurulum

Skill olarak (önerilen):

```powershell
git clone https://github.com/Cengiz-onur-izci/claude-uzaktan-baglanti.git "$HOME\.claude\skills\uzaktan-baglanti"
```

Sonra Claude Code'a "remote control kur" de. Köprü adını ve klasörü sorar, görevi kurar, çalıştığını kontrol eder.

Elle:

```powershell
cd "$HOME\.claude\skills\uzaktan-baglanti"
powershell -NoProfile -ExecutionPolicy Bypass -File .\kur.ps1 -Ad "Ev-PC" -Klasor "C:\projelerim"
powershell -NoProfile -ExecutionPolicy Bypass -File .\durum.ps1
```

| Parametre | Varsayılan | Anlamı |
|---|---|---|
| `-Ad` | bilgisayar adı | Telefonda görünen oturum adı. İki bilgisayara kuruyorsan farklı ver. |
| `-Klasor` | kullanıcı klasörü | Uzak oturumların açılacağı klasör |
| `-Chrome` | kapalı | Uzak oturumlarda Claude in Chrome eklentisini aç |
| `-Baslatma` | — | Görevi kaydet ama şimdi başlatma |
| `-Kaldir` | — | Görevi ve köprüyü kaldır |

Kayıt: `~/.claude/uzaktan-baglanti/remote_control.log`.

## Kaldırma

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\kur.ps1 -Kaldir
```

Görev ve köprü süreci kalkar. Kopyalanan betik `~/.claude/uzaktan-baglanti/` altında kalır, istersen o klasörü silebilirsin.

## Güvenlik

- Köprü açıkken Claude hesabına erişen herkes bu bilgisayarda, **senin kullanıcı hakların ile** komut çalıştırabilir. Hesabında iki adımlı doğrulamayı aç.
- Uzak oturum `-Klasor` ile verdiğin klasörde başlar. Tüm kullanıcı klasörü yerine dar bir proje klasörü seçmek daha güvenlidir.
- Claude Code'un izin ayarları uzak oturumlarda da geçerli. İzin sormayan bir modu kalıcı açık bırakma.

## Arıza giderme

Skill'deki [Arıza giderme](SKILL.md#arıza-giderme) bölümüne bak: telefonda oturum görünmemesi, `already served`, art arda `cikis 69` gibi durumlar orada.

## Lisans

MIT

---

<a name="english"></a>
## English

A small tool plus a [Claude Code](https://claude.com/claude-code) skill that starts Claude Code's **Remote Control** bridge (`claude remote-control`) automatically on Windows every time you sign in, so you can reach the Claude on this computer from your phone or another computer (claude.ai/code, Claude mobile) without keeping a terminal open.

**What it does:** 30 s after sign-in it runs `claude remote-control --name <name> --spawn same-dir` in the folder you chose and restarts it 30 s after it exits (network drop, sleep), logging each start and exit. It uses Windows Task Scheduler and needs **no admin rights**. The skill teaches Claude how to check, restart, install, uninstall and troubleshoot it. Script parameters and messages are in Turkish.

**Requirements:** Windows 10/11, Windows PowerShell 5.1+, Claude Code installed and signed in with an account that supports Remote Control. Try `claude remote-control` by hand first.

**Install:**

```powershell
git clone https://github.com/Cengiz-onur-izci/claude-uzaktan-baglanti.git "$HOME\.claude\skills\uzaktan-baglanti"
cd "$HOME\.claude\skills\uzaktan-baglanti"
powershell -NoProfile -ExecutionPolicy Bypass -File .\kur.ps1 -Ad "Home-PC" -Klasor "C:\projects"
powershell -NoProfile -ExecutionPolicy Bypass -File .\durum.ps1
```

`-Ad` = session name shown on your phone (default: computer name; use different names on two machines), `-Klasor` = working folder for remote sessions (default: your user folder), `-Chrome` = enable Claude in Chrome in remote sessions, `-Baslatma` = register without starting, `-Kaldir` = uninstall. Log: `~/.claude/uzaktan-baglanti/remote_control.log`.

**Security:** while the bridge runs, anyone with access to your Claude account can run commands on this computer with your user rights. Turn on two-factor sign-in. Prefer a narrow project folder for `-Klasor`. Claude Code's permission settings still apply to remote sessions.

**License:** MIT
