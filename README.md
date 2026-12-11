# Pardus Ağ Tanılama Aracı

Bu araç, pardus üzerinde çalışan ve  bash ile yazılmış bir ağ tanılama aracıdır. IP, ağ geçidi ve DNS bilgilerini gösterir.Ayar dosyasındaki hedef kısmı  için ping,dig ve port  kontrollerini yapar.Dinlenen portları ve bunları kullanan programları listeler.Sonuçları başarılı / başarısız olarak özetleyen bir rapor üretir. Aynı işlevler üç şekilde kullanılabilir.Bunlar: grafik arayüz (YAD), terminal arayüzü (whiptail) ve arayüzsüz komut satırı.

## Özellikler

- IP adresleri, ağ geçidi ve DNS sunucularını gösterme
- Hedef listesi için ping kontrolü 
- Hedefler için isim çözümleme
- Hedef portlar için `nc` kontrolü
- Dinlenen portları ve programları listeleme
- Kontrol sonuçlarını başarılı / başarısız olarak özetleyen tarihli rapor dosyası
- Raporu cron ile zamanlama ekleme ve kaldırma
- Üç kip: GUI,TUI,CLI
- Tüm işlemler tarih bilgisiyle log dosyasına yazılır

## Gereksinimler ve Kurulum

Pardus üzerinde test edilmiştir. Gerekli paketler:

| Komut | Paket |
|---|---|
| `ip`, `ss` | `iproute2` |
| `ping` | `iputils-ping` |
| `dig` | `bind9-dnsutils` |
| `nc` | `netcat-openbsd` |
| `crontab` | `cron` |
| `whiptail` (TUI) | `whiptail` |
| `yad` (GUI) | `yad` |

```bash
sudo apt update
sudo apt install git bind9-dnsutils netcat-openbsd whiptail yad
git clone https://github.com/recepdoruk58/pardus-ag-tanilama.git
cd pardus-ag-tanilama
chmod +x ag_tanilama.sh
./ag_tanilama.sh --yardim
```

Eksik bir zorunlu komut varsa araç hangi komutun eksik olduğunu söyler ve log dosyasına yazar.

## Kullanım

```
./ag_tanilama.sh [SEÇENEK]
```

| Seçenek | Açıklama |
|---|---|
| `--ip-bilgisi` | IP, ağ geçidi ve DNS bilgisini gösterir |
| `--ping` | Hedeflerin erişilebilirliğini (ping) kontrol eder |
| `--dns` | Hedeflerin isim çözümlemesini (dig) kontrol eder |
| `--port` | Hedef portların açık olup olmadığını (nc) kontrol eder |
| `--dinleyen` | Dinlenen portları ve kullanan programları listeler (program adları için `sudo`) |
| `--cli` | Komut satırı kipinde tam ağ tanılama çalıştırır |
| `--tui` | whiptail terminal arayüzünü başlatır |
| `--gui` | YAD grafik arayüzünü başlatır (masaüstü oturumu gerekir) |
| `--rapor` | Arayüz açmadan tarama yapar ve rapor üretir |
| `--cron-ekle` | Rapor görevini crontab'a ekler |
| `--cron-kaldir` | Rapor görevini crontab'tan kaldırır |
| `--yardim` | Yardım bilgisini gösterir |


### Cron ile zamanlama

`--cron-ekle`, raporu `config/ag_tanilama.conf` içindeki `CRON_SIKLIGI` değerine göre crontab'a ekler. Görev bir etiketle işaretlenir; aynı görev iki kez eklenmez ve `--cron-kaldir` yalnızca bu etiketli satırı siler. Raporlar `reports/` altına tarihli dosya olarak yazılır.

## Ayar Dosyası

`config/ag_tanilama.conf`:

| Ayar | Anlamı |
|---|---|
| `HEDEFLER` | Kontrol edilecek `host:port` listesi |
| `PING_PAKET_SAYISI` | Her hedefe gönderilecek ping paketi sayısı |
| `ZAMAN_ASIMI_SN` | ping, dig ve nc için zaman aşımı (saniye) |
| `LOG_DOSYASI` | Log dosyasının yolu |
| `RAPOR_DIZINI` | Raporların yazılacağı dizin |
| `CRON_SIKLIGI` | Cron zamanlaması (dakika saat gün ay haftanın_günü) |

## Proje Yapısı

```
ag_tanilama.sh           Ana betik: ayarı okur, modülleri yükler ve  parametreyi işler
config/ag_tanilama.conf  Ayar dosyası
lib/utils.sh             Log, hata/uyarı mesajı, hedef ayrıştırma, tablo yazdırma
lib/core.sh              Ağ kontrolleri, özet ve rapor üretimi
lib/cron.sh              Cron ekleme ve kaldırma
lib/tui.sh               whiptail arayüzü
lib/gui.sh               YAD arayüzü
logs/                    Log dosyası
reports/                 Üretilen raporlar
README.md                Projeye dair tüm bilgiler ve detaylar
```

Tasarım: kontrol fonksiyonları (`ping_topla`, `dns_topla`, `port_topla`, `dinleyen_topla`) ekrana bir şey yazdırmaz, `tür|hedef|durum|detay` biçiminde kayıt üretir. Sunum fonksiyonları bu kayıtları tabloya çevirir. CLI, TUI ve GUI aynı fonksiyonları çağırır, aynı iş üç kez yazılmamıştır.

## Zorunlu Özellikler Tablosu

| No | Özellik | Dosya ve satır |
|---|---|---|
| 1 | Üç çalışma kipi | `ag_tanilama.sh:50` (`case`: `--cli`, `--rapor`, `--tui`, `--gui`), `lib/tui.sh:14`, `lib/gui.sh:15` |
| 2 | Cron ile zamanlama | `lib/cron.sh:7` (`cron_ekle`), `lib/cron.sh:24` (`cron_kaldir`) |
| 3 | Günlük (log) tutma | `lib/utils.sh:7-8` (`>>`), `2>>`: `lib/core.sh:10, 28, 35, 57, 80, 117, 141, 153`, `lib/cron.sh:14, 30` |
| 4 | Fonksiyonlar | 31 fonksiyon: `lib/core.sh`, `lib/utils.sh`, `lib/cron.sh`, `lib/tui.sh`, `lib/gui.sh`, `ag_tanilama.sh:29` |
| 5 | Koşul ve döngüler | `case`: `ag_tanilama.sh:50`, `lib/tui.sh:29`, `lib/gui.sh:29`; `for`: `lib/core.sh:9, 54, 73, 97`; `while`: `lib/core.sh:45`, `lib/tui.sh:17`, `lib/gui.sh:22`, `lib/utils.sh:22`; `if`: `lib/core.sh:76`, `lib/cron.sh:9` |
| 6 | Dizi | `lib/core.sh:8` (`eksik=()`), `config/ag_tanilama.conf:5` (`HEDEFLER`), `lib/core.sh:54, 73, 97` |
| 7 | Pipe zinciri | `lib/core.sh:31` (`ip route \| grep \| awk \| head`), `lib/core.sh:37` (`resolvectl \| awk \| sort`), `lib/cron.sh:30` (`crontab \| grep \| crontab`) |
| 8 | Düzenli ifade | `lib/core.sh:58` (`grep -oE`), `lib/core.sh:76` (`=~`), `lib/core.sh:31, 35` (`grep '^...'`), `lib/core.sh:59` (`awk '/^rtt/'`) |
| 9 | Ayarlar | `ag_tanilama.sh:8` (`source`), `config/ag_tanilama.conf:5` ve `:12-18` |
| 10 | Hata kontrolü | `lib/core.sh:6` (eksik bağımlılık), `lib/core.sh:116` (root uyarısı), `lib/gui.sh:17` (grafik ortam yok), `lib/core.sh:141, 153` (rapor hataları), `lib/cron.sh:9, 26`, `ag_tanilama.sh` `*)` dalı (geçersiz parametre) |


