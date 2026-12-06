#!/usr/bin/env bash

BETIK_DIZINI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AYAR_DOSYASI="$BETIK_DIZINI/config/ag_tanilama.conf"

if [[ -f "$AYAR_DOSYASI" ]]; then
    # shellcheck source=config/ag_tanilama.conf
    source "$AYAR_DOSYASI"
else
    echo "HATA: Yapılandırma dosyası bulunamadı: $AYAR_DOSYASI" >&2
    exit 1
fi

# shellcheck source=lib/utils.sh
source "$BETIK_DIZINI/lib/utils.sh"

# shellcheck source=lib/core.sh
source "$BETIK_DIZINI/lib/core.sh"

# shellcheck source=lib/cron.sh
source "$BETIK_DIZINI/lib/cron.sh"

yardim_goster() {
    cat <<HELP
Pardus Ağ Tanılama Aracı
Kullanım: $0 [SEÇENEK]

Seçenekler:
  --port          Hedef portların açık olup olmadığını (nc) kontrol eder
  --dinleyen      Dinlenen portları ve kullanan programları listeler (tam bilgi için sudo)
  --ip-bilgisi    IP, ağ geçidi ve DNS bilgisini gösterir
  --dns           Hedeflerin isim çözümlemesini (dig) kontrol eder
  --ping          Hedeflerin erişilebilirliğini (ping) kontrol eder
  --cli           Komut satırı kipinde tam ağ tanılama çalıştırır
  --tui           Whiptail terminal arayüzünü başlatır
  --gui           YAD grafik arayüzünü başlatır
  --rapor         Arayüz açmadan tarama yapar ve özet rapor üretir
  --cron-ekle     Otomatik rapor görevini crontab'a ekler
  --cron-kaldir   Otomatik rapor görevini crontab'tan kaldırır
  --yardim        Yardım bilgisini gösterir
HELP
}

case "${1:-}" in
    --tui|--gui)
        bagimlilik_kontrol zorunlu ip ping host dig nc ss || exit 1
        bagimlilik_kontrol istege_bagli whiptail yad
        echo "Bilgi: '$1' kipi seçildi. İlgili modül henüz geliştirme aşamasında."
        ;;
    --cron-ekle)
        cron_ekle
        ;;
    --cron-kaldir)
        cron_kaldir
        ;;
    --rapor)
        rapor_uret
        ;;
    --cli)
        ip_bilgisi
        echo
        tum_kayitlar_topla | tablo_yazdir
        ;;
    --ip-bilgisi)
        ip_bilgisi
        ;;
    --dns)
        dns_topla | tablo_yazdir
        ;;
    --dinleyen)
        dinleyen_topla | tablo_yazdir
        ;;
    --port)
        port_topla | tablo_yazdir
        ;;
    --ping)
        ping_topla | tablo_yazdir
        ;;
    --yardim|-h|"")
        yardim_goster
        ;;
    *)
        echo "HATA: Geçersiz parametre -> $1" >&2
        yardim_goster
        exit 1
        ;;
esac
