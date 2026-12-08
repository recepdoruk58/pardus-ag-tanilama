#!/usr/bin/env bash
# YAD grafik arayüzü: işlemler core.sh ve cron.sh fonksiyonlarını çağırır

# Verilen fonksiyonun çıktısını yazı kutusunda gösterir
gui_goster() {
    local gecici
    gecici=$(fonksiyon_ciktisi "$@") || return 1
    yad --text-info --title="Pardus Ağ Tanılama" --filename="$gecici" \
        --fontname="Monospace 10" --width=900 --height=500 --center \
        --button="Kapat:0"
    rm -f "$gecici"
}

# Ana menü döngüsü: pencere kapatılınca veya Çıkış seçilince biter
gui_baslat() {
    bagimlilik_kontrol zorunlu yad || return 1
    if [[ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
        hata "Grafik ortam bulunamadı; --gui için masaüstü oturumu gerekir (terminalde --tui kullanın)"
        return 1
    fi
    local secim
    while true; do
        secim=$(yad --list --title="Pardus Ağ Tanılama" --text="Bir işlem seçin:" \
            --column="İşlem" --no-headers --separator="" \
            --width=420 --height=420 --center \
            "IP, ağ geçidi ve DNS bilgisi" "Ping kontrolü" "DNS çözümleme" \
            "Port kontrolü" "Dinlenen portlar" "Tam tanılama" "Rapor üret" \
            "Cron görevi ekle" "Cron görevi kaldır" "Çıkış") || break
        case "$secim" in
            "IP, ağ geçidi ve DNS bilgisi") gui_goster ip_bilgisi ;;
            "Ping kontrolü")                gui_goster ping_tablo ;;
            "DNS çözümleme")                gui_goster dns_tablo ;;
            "Port kontrolü")                gui_goster port_tablo ;;
            "Dinlenen portlar")             gui_goster dinleyen_tablo ;;
            "Tam tanılama")                 gui_goster tam_tanilama ;;
            "Rapor üret")                   gui_goster rapor_uret ;;
            "Cron görevi ekle")             gui_goster cron_ekle ;;
            "Cron görevi kaldır")           gui_goster cron_kaldir ;;
            "Çıkış")                        break ;;
        esac
    done
    log "BILGI" "GUI kapatıldı"
}
