#!/usr/bin/env bash
# Ağ tanılama işlevleri

# Kullanım: bagimlilik_kontrol <zorunlu|istege_bagli> komut...
# Eksik komut varsa 1 döner; zorunluysa hata, değilse yalnızca uyarı loglar.
bagimlilik_kontrol() {
    local seviye="$1"; shift
    local eksik=()
    for komut in "$@"; do
        command -v "$komut" > /dev/null 2>> "$LOG_DOSYASI" || eksik+=("$komut")
    done

    (( ${#eksik[@]} == 0 )) && return 0

    if [[ "$seviye" == "zorunlu" ]]; then
        hata "Zorunlu bağımlılık eksik: ${eksik[*]}"
    else
        log "UYARI" "İsteğe bağlı bağımlılık eksik: ${eksik[*]}"
    fi
    return 1
}
