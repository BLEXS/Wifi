#!/bin/bash
# Author: BLEXS

# ===================================================
# PALETA DE TEMAS
# ===================================================
apply_theme() {
    case "$1" in
        1) # Cyber Green (default)
            NC='\033[0m'; L_GREEN='\033[1;92m'; L_RED='\033[1;91m'
            L_YELLOW='\033[1;93m'; L_BLUE='\033[1;94m'; L_CYAN='\033[1;96m'
            MAGENTA='\033[1;35m'; WHITE='\033[1;97m'
            THEME_NAME="🟢 Cyber Green"
            ;;
        2) # Blood Red
            NC='\033[0m'; L_GREEN='\033[1;31m'; L_RED='\033[1;91m'
            L_YELLOW='\033[1;33m'; L_BLUE='\033[1;31m'; L_CYAN='\033[1;91m'
            MAGENTA='\033[1;35m'; WHITE='\033[1;97m'
            THEME_NAME="🔴 Blood Red"
            ;;
        3) # Ocean Blue
            NC='\033[0m'; L_GREEN='\033[1;36m'; L_RED='\033[1;91m'
            L_YELLOW='\033[1;34m'; L_BLUE='\033[1;36m'; L_CYAN='\033[1;94m'
            MAGENTA='\033[1;96m'; WHITE='\033[1;97m'
            THEME_NAME="🔵 Ocean Blue"
            ;;
        4) # Neon Purple
            NC='\033[0m'; L_GREEN='\033[1;35m'; L_RED='\033[1;91m'
            L_YELLOW='\033[1;33m'; L_BLUE='\033[1;35m'; L_CYAN='\033[1;95m'
            MAGENTA='\033[1;96m'; WHITE='\033[1;97m'
            THEME_NAME="🟣 Neon Purple"
            ;;
        5) # Solar Orange
            NC='\033[0m'; L_GREEN='\033[1;33m'; L_RED='\033[1;91m'
            L_YELLOW='\033[1;93m'; L_BLUE='\033[1;33m'; L_CYAN='\033[1;93m'
            MAGENTA='\033[1;31m'; WHITE='\033[1;97m'
            THEME_NAME="🟠 Solar Orange"
            ;;
        6) # Ice White
            NC='\033[0m'; L_GREEN='\033[1;97m'; L_RED='\033[1;91m'
            L_YELLOW='\033[1;96m'; L_BLUE='\033[1;37m'; L_CYAN='\033[1;96m'
            MAGENTA='\033[1;95m'; WHITE='\033[1;97m'
            THEME_NAME="⚪ Ice White"
            ;;
        *) apply_theme 1; return ;;
    esac
}

apply_theme 1  # Tema por defecto al inicio
CURRENT_THEME=1

# ===================================================
# GESTIÓN DE ARCHIVOS TEMPORALES
# ===================================================
TEMP_LOG=""
INHIBIT_PID=""
HASH_FILE=""

cleanup() {
    [ -n "$TEMP_LOG" ] && rm -f "$TEMP_LOG"
    [ -n "$HASH_FILE" ] && rm -f "$HASH_FILE"
    if [ -n "$INHIBIT_PID" ]; then
        echo -e "\n${L_CYAN}INFO: Deteniendo inhibidor de suspensión (PID: $INHIBIT_PID)...${NC}"
        kill "$INHIBIT_PID" 2>/dev/null
    fi
}
trap cleanup EXIT

# ===================================================
# INTERFAZ
# ===================================================
print_banner() {
    clear
    local DIM='\033[2;37m'
    local BLD='\033[1;97m'
    echo ""
    echo -e "  ${L_CYAN}╔═══════════════════════════════════════════════════════════════════════╗${NC}"
    echo -e "  ${L_CYAN}║${NC}                                                                       ${L_CYAN}║${NC}"
    echo -e "  ${L_CYAN}║${NC}  ${BLD}██╗  ██╗ ██████╗${NC}  ${DIM}·····································${NC}  ${L_CYAN}║${NC}"
    echo -e "  ${L_CYAN}║${NC}  ${BLD}██║  ██║██╔════╝${NC}  ${L_CYAN}[ WPA / WPA2 HANDSHAKE CRACKER ]${NC}   ${L_CYAN}║${NC}"
    echo -e "  ${L_CYAN}║${NC}  ${BLD}███████║██║     ${NC}  ${DIM}·····································${NC}  ${L_CYAN}║${NC}"
    echo -e "  ${L_CYAN}║${NC}  ${BLD}██╔══██║██║     ${NC}                                           ${L_CYAN}║${NC}"
    echo -e "  ${L_CYAN}║${NC}  ${BLD}██║  ██║╚██████╗${NC}  ${DIM}by${NC} ${L_GREEN}BLEXS${NC}  ${DIM}//  v6.0  //  aircrack + hashcat${NC}  ${L_CYAN}║${NC}"
    echo -e "  ${L_CYAN}║${NC}  ${DIM}╚═╝  ╚═╝ ╚═════╝${NC}                                           ${L_CYAN}║${NC}"
    echo -e "  ${L_CYAN}║${NC}                                                                       ${L_CYAN}║${NC}"
    echo -e "  ${L_CYAN}║${NC}  ${DIM}TEMA${NC} ${L_CYAN}▸${NC} ${WHITE}${THEME_NAME}${NC}$(printf '%*s' $((52 - ${#THEME_NAME})) '')${L_CYAN}║${NC}"
    echo -e "  ${L_CYAN}╚═══════════════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

print_header() {
    echo -e "\n${L_CYAN}╔══════════════════════════════════════════════════════╗${NC}"
    echo -e "${L_CYAN}║  $1${NC}"
    echo -e "${L_CYAN}╚══════════════════════════════════════════════════════╝${NC}"
}

divider() {
    echo -e "${L_CYAN}  ──────────────────────────────────────────────────────${NC}"
}

# ===================================================
# SELECTOR DE TEMA
# ===================================================
select_theme() {
    print_header "🎨 Selección de Tema de Color"
    echo -e "  ${L_BLUE}1.${NC} 🟢 Cyber Green   ${L_BLUE}2.${NC} 🔴 Blood Red"
    echo -e "  ${L_BLUE}3.${NC} 🔵 Ocean Blue    ${L_BLUE}4.${NC} 🟣 Neon Purple"
    echo -e "  ${L_BLUE}5.${NC} 🟠 Solar Orange  ${L_BLUE}6.${NC} ⚪ Ice White"
    echo -ne "\n${MAGENTA}  👉 Selecciona tema (1-6): ${NC}"
    read -r T_SEL
    if [[ "$T_SEL" =~ ^[1-6]$ ]]; then
        apply_theme "$T_SEL"
        CURRENT_THEME="$T_SEL"
        print_banner
        echo -e "${L_GREEN}  ✅ Tema aplicado: ${WHITE}${THEME_NAME}${NC}"
        sleep 1
    else
        echo -e "${L_YELLOW}  ⚠️ Opción inválida, se mantiene el tema actual.${NC}"
        sleep 1
    fi
}

# ===================================================
# DETECCIÓN DE HARDWARE
# ===================================================
detect_hardware() {
    print_header "🔍 Analizando Hardware"
    GPU_FOUND=false; GPU_NAME=""; GPU_VRAM=""; CPU_NAME=""; CPU_CORES=""; RECOMMENDED=""
    INTEL_IGPU=false; HASHCAT_HAS_GPU=false

    if [ -f /proc/cpuinfo ]; then
        CPU_NAME=$(grep -m1 "model name" /proc/cpuinfo | cut -d':' -f2 | xargs)
        CPU_CORES=$(nproc 2>/dev/null || grep -c "^processor" /proc/cpuinfo)
    fi
    [ -z "$CPU_NAME" ] && CPU_NAME="CPU desconocida"
    [ -z "$CPU_CORES" ] && CPU_CORES="?"

    echo -e "  ${WHITE}💻 CPU:${NC} ${L_BLUE}${CPU_NAME}${NC} (${CPU_CORES} núcleos)"

    if command -v nvidia-smi &> /dev/null; then
        GPU_NAME=$(nvidia-smi --query-gpu=name --format=csv,noheader 2>/dev/null | head -n1 | xargs)
        GPU_VRAM=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader 2>/dev/null | head -n1 | xargs)
        [ -n "$GPU_NAME" ] && GPU_FOUND=true && echo -e "  ${WHITE}🎮 GPU NVIDIA:${NC} ${L_GREEN}${GPU_NAME}${NC} (${GPU_VRAM})"
    fi

    if [ "$GPU_FOUND" = false ] && command -v rocm-smi &> /dev/null; then
        GPU_NAME=$(rocm-smi --showproductname 2>/dev/null | grep -i "card" | head -n1 | xargs)
        [ -n "$GPU_NAME" ] && GPU_FOUND=true && echo -e "  ${WHITE}🎮 GPU AMD:${NC} ${L_GREEN}${GPU_NAME}${NC}"
    fi

    if [ "$GPU_FOUND" = false ] && command -v lspci &> /dev/null; then
        _LSPCI_GPU=$(lspci 2>/dev/null | grep -iE "vga|3d|display" | grep -ivE "integrated|intel" | head -n1)
        if [ -n "$_LSPCI_GPU" ]; then
            GPU_NAME=$(echo "$_LSPCI_GPU" | sed 's/.*: //')
            GPU_FOUND=true
            echo -e "  ${WHITE}🎮 GPU (lspci):${NC} ${L_YELLOW}${GPU_NAME}${NC}"
        fi
    fi

    if [ "$GPU_FOUND" = false ] && command -v lspci &> /dev/null; then
        _INTEL=$(lspci 2>/dev/null | grep -iE "vga|3d|display" | grep -i "intel" | head -n1)
        if [ -n "$_INTEL" ]; then
            INTEL_IGPU=true
            GPU_NAME=$(echo "$_INTEL" | sed 's/.*: //')
            echo -e "  ${WHITE}🎮 GPU Integrada:${NC} ${L_YELLOW}${GPU_NAME}${NC}"
        fi
    fi

    if command -v hashcat &> /dev/null; then
        _HC_DEVS=$(hashcat --backend-info 2>/dev/null)
        echo "$_HC_DEVS" | grep -qiE "nvidia|cuda|opencl.*gpu|rocm" && HASHCAT_HAS_GPU=true
    fi

    divider
    if [ "$GPU_FOUND" = true ] && [ "$HASHCAT_HAS_GPU" = true ]; then
        RECOMMENDED="1"
        echo -e "  ${L_GREEN}⭐ RECOMENDADO: GPU — ${GPU_NAME} es compatible con hashcat${NC}"
    elif [ "$GPU_FOUND" = true ] && [ "$HASHCAT_HAS_GPU" = false ]; then
        RECOMMENDED="2"
        echo -e "  ${L_YELLOW}⭐ RECOMENDADO: CPU — GPU detectada pero sin drivers OpenCL/CUDA${NC}"
    elif [ "$INTEL_IGPU" = true ]; then
        RECOMMENDED="2"
        echo -e "  ${L_YELLOW}⭐ RECOMENDADO: CPU — GPU integrada no eficiente para cracking${NC}"
    else
        RECOMMENDED="2"
        echo -e "  ${L_YELLOW}⭐ RECOMENDADO: CPU — No se detectó GPU dedicada${NC}"
    fi
    divider
}

# ===================================================
# INICIO
# ===================================================
print_banner
sleep 3

# --- Selector de tema en el inicio ---
echo -ne "  ${MAGENTA}🎨 ¿Deseas cambiar el tema de color? (s/n): ${NC}"
read -r -n 1 CHANGE_THEME
echo ""
[[ "$CHANGE_THEME" = "s" || "$CHANGE_THEME" = "S" ]] && select_theme

if [[ $EUID -ne 0 ]]; then
    echo -e "  ${L_RED}❌ Este script debe ejecutarse como root (sudo).${NC}"
    exit 1
fi

# ===================================================
# SELECCIÓN DE MOTOR
# ===================================================
print_header "⚡ Selección de Motor de Crackeo"
echo -e "  ${L_BLUE}1.${NC} 🔧 Aircrack-ng"
echo -e "  ${L_BLUE}2.${NC} 🚀 Hashcat (GPU/CPU)"
echo -ne "\n${MAGENTA}  👉 Selecciona motor (1 o 2): ${NC}"
read -r ENGINE_SEL

if [[ "$ENGINE_SEL" != "1" && "$ENGINE_SEL" != "2" ]]; then
    echo -e "  ${L_RED}❌ Selección inválida.${NC}"; exit 1
fi

# ===================================================
# VERIFICACIÓN DE DEPENDENCIAS
# ===================================================
print_header "⚙️  Verificando Dependencias"
USE_EXTERNAL_TERMINAL=false
CONVERTER=""

if [ "$ENGINE_SEL" = "1" ]; then
    if ! command -v aircrack-ng &> /dev/null; then
        echo -e "  ${L_RED}❌ aircrack-ng no instalado.${NC}"
        echo -e "  ${L_YELLOW}💡 sudo apt install aircrack-ng${NC}"; exit 1
    fi
    echo -e "  ${L_GREEN}✅ aircrack-ng listo.${NC}"
    command -v xterm &> /dev/null && USE_EXTERNAL_TERMINAL=true || \
        echo -e "  ${L_YELLOW}⚠️ xterm no encontrado. Modo terminal actual.${NC}"
else
    if ! command -v hashcat &> /dev/null; then
        echo -e "  ${L_RED}❌ hashcat no instalado.${NC}"
        echo -e "  ${L_YELLOW}💡 sudo apt install hashcat${NC}"; exit 1
    fi
    echo -e "  ${L_GREEN}✅ hashcat listo.${NC}"
    if command -v cap2hccapx &> /dev/null; then
        CONVERTER="cap2hccapx"
    elif command -v hcxpcapngtool &> /dev/null; then
        CONVERTER="hcxpcapngtool"
    else
        echo -e "  ${L_RED}❌ Necesitas cap2hccapx o hcxpcapngtool.${NC}"
        echo -e "  ${L_YELLOW}💡 sudo apt install hashcat-utils / hcxtools${NC}"; exit 1
    fi
    echo -e "  ${L_GREEN}✅ Conversor: ${WHITE}${CONVERTER}${NC}"
fi

# ===================================================
# INHIBIDOR DE SUSPENSIÓN
# ===================================================
print_header "🔒 Inhibidor de Suspensión"
if command -v systemd-inhibit &> /dev/null; then
    systemd-inhibit --what=idle:sleep --why="Handshake Cracker en ejecución" sleep 86400 &
    INHIBIT_PID=$!
    echo -e "  ${L_GREEN}✅ systemd-inhibit activo (PID: $INHIBIT_PID).${NC}"
else
    echo -e "  ${L_YELLOW}⚠️ systemd-inhibit no disponible.${NC}"
fi

# ===================================================
# BÚSQUEDA Y SELECCIÓN DE HANDSHAKE
# ===================================================
print_header "🔍 Buscando Handshakes (.cap)"
echo -e "  ${L_YELLOW}Buscando en /home, /root, /tmp...${NC}"
mapfile -t HANDSHAKES < <(find /home /root /tmp -type f -name "*.cap" 2>/dev/null)

if [ ${#HANDSHAKES[@]} -eq 0 ]; then
    echo -e "  ${L_RED}❌ No se encontraron archivos .cap.${NC}"; exit 1
fi

echo -e "\n  ${WHITE}📂 Handshakes encontrados:${NC}"
for i in "${!HANDSHAKES[@]}"; do
    echo -e "  ${L_BLUE}$((i+1)).${NC} 📄 ${HANDSHAKES[$i]}"
done

echo -ne "\n${MAGENTA}  👉 Selecciona el número del handshake: ${NC}"
read -r SEL

if ! [[ "$SEL" =~ ^[0-9]+$ ]] || [ "$SEL" -lt 1 ] || [ "$SEL" -gt "${#HANDSHAKES[@]}" ]; then
    echo -e "  ${L_RED}❌ Selección inválida.${NC}"; exit 1
fi

SELECTED_FILE="${HANDSHAKES[$((SEL-1))]}"

BSSID="No detectado"
if command -v aircrack-ng &> /dev/null; then
    _TMP=$(aircrack-ng "$SELECTED_FILE" 2>/dev/null | grep -oE '([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}' | head -n 1)
    [ -n "$_TMP" ] && BSSID="$_TMP"
fi
if [ "$BSSID" = "No detectado" ] && command -v tshark &> /dev/null; then
    _TMP=$(tshark -r "$SELECTED_FILE" -T fields -e wlan.bssid 2>/dev/null | grep -oE '([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}' | head -n 1)
    [ -n "$_TMP" ] && BSSID="$_TMP"
fi

divider
echo -e "  ${L_GREEN}✅ Archivo:${NC} ${WHITE}$(basename "$SELECTED_FILE")${NC}"
echo -e "  ${L_GREEN}📡 BSSID:${NC}   ${WHITE}${BSSID}${NC}"
divider

START_TIME=$(date +%s)
FOUND_KEY=""
FOUND_DICT=""

# ===================================================
# FUNCIÓN AUXILIAR: BUSCAR DICCIONARIOS
# ===================================================
buscar_diccionarios() {
    local ruta_custom="$1"
    DICT_FILES=()
    SEARCH_DIRS=("/usr/share/wordlists" "/home" "/root")

    if [ -n "$ruta_custom" ]; then
        ruta_custom="${ruta_custom/#\~/$HOME}"
        if [ -d "$ruta_custom" ]; then
            mapfile -t DICT_FILES < <(find "$ruta_custom" -type f -name "*.txt" 2>/dev/null | sort)
        elif [ -f "$ruta_custom" ]; then
            DICT_FILES=("$ruta_custom")
        fi
    else
        echo -e "  ${L_YELLOW}Buscando en directorios comunes...${NC}"
        mapfile -t DICT_FILES < <(find "${SEARCH_DIRS[@]}" -type f -name "*.txt" 2>/dev/null | sort)
    fi
}

mostrar_diccionarios() {
    echo -e "\n  ${WHITE}📖 Diccionarios disponibles:${NC}"
    for i in "${!DICT_FILES[@]}"; do
        local size
        size=$(du -sh "${DICT_FILES[$i]}" 2>/dev/null | cut -f1)
        echo -e "  ${L_BLUE}$((i+1)).${NC} 🗂️  ${DICT_FILES[$i]} ${L_CYAN}[${size}]${NC}"
    done
}

# Selección interactiva: múltiples, todos, carpeta entera
seleccionar_diccionarios() {
    # $1 = ruta preingresada (puede estar vacía)
    local ruta_input="$1"
    DICT_LIST=()
    DICT_FILES=()

    buscar_diccionarios "$ruta_input"

    if [ ${#DICT_FILES[@]} -eq 0 ]; then
        echo -e "  ${L_RED}❌ No se encontraron diccionarios .txt en esa ruta.${NC}"
        return 1
    fi

    mostrar_diccionarios

    echo -e "\n  ${L_CYAN}──────────────────────────────────────────────────────${NC}"
    echo -e "  ${WHITE}Opciones de selección:${NC}"
    echo -e "  ${L_BLUE}·${NC} Número(s) separados por espacio  ${L_CYAN}ej: 1 3 5${NC}"
    echo -e "  ${L_BLUE}·${NC} ${WHITE}todo${NC}  → usar todos los diccionarios listados"
    echo -e "  ${L_CYAN}──────────────────────────────────────────────────────${NC}"
    echo -ne "${MAGENTA}  👉 Selección: ${NC}"
    read -r -a RAW_SEL

    if [[ "${RAW_SEL[0],,}" == "todo" ]]; then
        DICT_LIST=("${DICT_FILES[@]}")
        echo -e "  ${L_GREEN}✅ Seleccionados todos: ${#DICT_LIST[@]} diccionarios.${NC}"
    else
        for IDX in "${RAW_SEL[@]}"; do
            if [[ "$IDX" =~ ^[0-9]+$ ]] && [ "$IDX" -ge 1 ] && [ "$IDX" -le "${#DICT_FILES[@]}" ]; then
                DICT_LIST+=("${DICT_FILES[$((IDX-1))]}")
            else
                echo -e "  ${L_YELLOW}⚠️ Ignorando entrada inválida: ${IDX}${NC}"
            fi
        done
        echo -e "  ${L_GREEN}✅ Seleccionados: ${#DICT_LIST[@]} diccionario(s).${NC}"
    fi

    [ ${#DICT_LIST[@]} -eq 0 ] && return 1
    return 0
}

# ===================================================
# FLUJO AIRCRACK
# ===================================================
if [ "$ENGINE_SEL" = "1" ]; then

    print_header "🔎 Verificando Handshake"
    if ! aircrack-ng "$SELECTED_FILE" 2>&1 | grep -q "1 handshake"; then
        echo -e "  ${L_RED}❌ No se encontró handshake WPA/WPA2 válido.${NC}"; exit 1
    fi
    echo -e "  ${L_GREEN}✅ Handshake válido.${NC}"

    DICTS_FALLIDOS=()

    while true; do
        print_header "📚 Selección de Diccionarios"
        echo -e "  ${L_YELLOW}💡 Ingresa una ruta específica, una carpeta, o deja vacío para buscar automáticamente.${NC}"
        echo -ne "${MAGENTA}  👉 Ruta (carpeta o archivo): ${NC}"
        read -r DICT_PATH_INPUT

        if ! seleccionar_diccionarios "$DICT_PATH_INPUT"; then
            echo -ne "${MAGENTA}  ❓ ¿Reintentar con otra ruta? (s/n): ${NC}"
            read -r -n 1 _R; echo ""
            [[ "$_R" = "s" || "$_R" = "S" ]] && continue || break
        fi

        TOTAL_DICTS=${#DICT_LIST[@]}
        DICT_NUM=0

        print_header "💥 Iniciando Crackeo — Aircrack-ng  [ ${TOTAL_DICTS} diccionarios ]"

        for WORDLIST in "${DICT_LIST[@]}"; do
            DICT_NUM=$((DICT_NUM + 1))
            if [ ! -r "$WORDLIST" ]; then
                echo -e "  ${L_RED}⚠️ Sin acceso: ${WORDLIST}${NC}"
                DICTS_FALLIDOS+=("$WORDLIST")
                continue
            fi

            echo -e "\n  ${L_CYAN}┌─ [${DICT_NUM}/${TOTAL_DICTS}] Probando:${NC} ${WHITE}$(basename "$WORDLIST")${NC}"
            echo -e "  ${L_CYAN}│  Ruta: ${L_YELLOW}${WORDLIST}${NC}"
            TEMP_LOG=$(mktemp)

            if [ "$USE_EXTERNAL_TERMINAL" = true ]; then
                xterm -T "Handshake Cracker — BLEXS" -e bash -c '
                    echo "📡 BSSID: $3 | 📖 Diccionario: $2"
                    echo "────────────────────────────────────────────"
                    aircrack-ng -w "$2" -b "$3" "$1" 2>&1 | tee "$4"
                    echo "────────────────────────────────────────────"
                ' _ "$SELECTED_FILE" "$WORDLIST" "$BSSID" "$TEMP_LOG"
            else
                aircrack-ng -w "$WORDLIST" -b "$BSSID" "$SELECTED_FILE" > "$TEMP_LOG" 2>&1
            fi

            OUTPUT=$(cat "$TEMP_LOG")

            if echo "$OUTPUT" | grep -q "KEY FOUND!"; then
                KEY=$(echo "$OUTPUT" | grep "KEY FOUND!" | awk -F'[][]' '{print $2}')
                FOUND_KEY="$KEY"
                FOUND_DICT="$WORDLIST"
                echo -e "  ${L_CYAN}└─${NC} ${L_GREEN}✅ ¡ENCONTRADA!${NC}"
                break 2
            else
                echo -e "  ${L_CYAN}└─${NC} ${L_RED}✗ No encontrada${NC}"
                DICTS_FALLIDOS+=("$WORDLIST")
            fi
        done

        [ -n "$FOUND_KEY" ] && break

        echo -e "\n  ${L_RED}😕 Contraseña no encontrada en ningún diccionario.${NC}"
        divider
        echo -e "  ${L_BLUE}1.${NC} 🔄 Probar con otra ruta / diccionarios"
        echo -e "  ${L_BLUE}2.${NC} 🚪 Ver reporte y salir"
        echo -ne "\n${MAGENTA}  👉 ¿Qué deseas hacer? (1 o 2): ${NC}"
        read -r -n 1 RETRY_SEL; echo ""
        [[ "$RETRY_SEL" != "1" ]] && break
    done

# ===================================================
# FLUJO HASHCAT
# ===================================================
else

    print_header "🔄 Convirtiendo .cap → formato hashcat"
    HASHCAT_MODE=""

    if [ "$CONVERTER" = "cap2hccapx" ]; then
        HASH_FILE="/tmp/hs_$$.hccapx"
        HASHCAT_MODE="2500"
        echo -e "  ${L_YELLOW}⏳ Convirtiendo con cap2hccapx...${NC}"
        CONV_OUTPUT=$(cap2hccapx "$SELECTED_FILE" "$HASH_FILE" 2>&1)
    else
        HASH_FILE="/tmp/hs_$$.22000"
        HASHCAT_MODE="22000"
        echo -e "  ${L_YELLOW}⏳ Convirtiendo con hcxpcapngtool...${NC}"
        CONV_OUTPUT=$(hcxpcapngtool -o "$HASH_FILE" "$SELECTED_FILE" 2>&1)
    fi

    if [ ! -f "$HASH_FILE" ] || [ ! -s "$HASH_FILE" ]; then
        echo -e "  ${L_RED}❌ La conversión no produjo datos válidos.${NC}"
        echo -e "  ${L_YELLOW}   ${CONV_OUTPUT}${NC}"
        echo -ne "\n${MAGENTA}  Presiona Enter para salir...${NC}"; read -r; exit 1
    fi

    echo -e "  ${L_GREEN}✅ Conversión exitosa — modo: -m ${HASHCAT_MODE}${NC}"
    echo -e "  ${L_GREEN}📄 Hash file: ${WHITE}${HASH_FILE}${NC}"

    detect_hardware

    echo -e "\n  ${L_BLUE}1.${NC} 🎮 GPU (OpenCL/CUDA)"
    echo -e "  ${L_BLUE}2.${NC} 💻 CPU"
    [ -n "$RECOMMENDED" ] && echo -e "\n  ${L_GREEN}   ⭐ Recomendación automática: Opción ${RECOMMENDED}${NC}"
    echo -ne "\n${MAGENTA}  👉 Selecciona (1 o 2) [Enter = ${RECOMMENDED}]: ${NC}"
    read -r DEV_SEL
    [ -z "$DEV_SEL" ] && DEV_SEL="$RECOMMENDED"

    if [ "$DEV_SEL" = "1" ]; then
        HASHCAT_DEVICE="-D 2"
        echo -e "  ${L_GREEN}✅ Usando GPU.${NC}"
    else
        HASHCAT_DEVICE="-D 1"
        echo -e "  ${L_GREEN}✅ Usando CPU.${NC}"
    fi

    # ===================================================
    # LOOP PRINCIPAL HASHCAT
    # ===================================================
    DICTS_FALLIDOS=()

    while true; do

        print_header "⚔️  Modo de Ataque Hashcat"
        echo -e "  ${L_BLUE}1.${NC} 📖 Diccionario(s)"
        echo -e "  ${L_BLUE}2.${NC} 📖 + 🔧 Diccionario(s) + Reglas"
        echo -e "  ${L_BLUE}3.${NC} 🔢 Fuerza Bruta (máscara)"
        echo -ne "\n${MAGENTA}  👉 Selecciona modo (1, 2 o 3): ${NC}"
        read -r ATTACK_MODE

        if [[ "$ATTACK_MODE" != "1" && "$ATTACK_MODE" != "2" && "$ATTACK_MODE" != "3" ]]; then
            echo -e "  ${L_RED}❌ Modo inválido.${NC}"; continue
        fi

        WORDLIST_SELECTED=""
        RULES_FILE=""
        MASK=""

        if [ "$ATTACK_MODE" = "1" ] || [ "$ATTACK_MODE" = "2" ]; then

            print_header "📚 Selección de Diccionarios"
            echo -e "  ${L_YELLOW}💡 Ingresa ruta, carpeta, o deja vacío para buscar automáticamente.${NC}"
            echo -ne "${MAGENTA}  👉 Ruta (carpeta o archivo): ${NC}"
            read -r DICT_PATH_INPUT

            if ! seleccionar_diccionarios "$DICT_PATH_INPUT"; then
                echo -ne "${MAGENTA}  ❓ ¿Reintentar? (s/n): ${NC}"
                read -r -n 1 _R; echo ""
                [[ "$_R" = "s" || "$_R" = "S" ]] && continue || break
            fi

            if [ "$ATTACK_MODE" = "2" ]; then
                echo -e "\n  ${L_YELLOW}💡 Reglas comunes:${NC}"
                echo -e "  ${L_BLUE}   /usr/share/hashcat/rules/best64.rule${NC}"
                echo -e "  ${L_BLUE}   /usr/share/hashcat/rules/rockyou-30000.rule${NC}"
                echo -ne "${MAGENTA}  👉 Ruta del archivo de reglas: ${NC}"
                read -r RULES_FILE
                if [ ! -f "$RULES_FILE" ]; then
                    echo -e "  ${L_YELLOW}⚠️ Reglas no encontradas. Usando solo diccionario.${NC}"
                    ATTACK_MODE="1"
                fi
            fi

        elif [ "$ATTACK_MODE" = "3" ]; then
            echo -e "\n  ${L_YELLOW}💡 Ejemplos de máscara:${NC}"
            echo -e "  ${L_BLUE}   ?d?d?d?d?d?d?d?d  = 8 dígitos${NC}"
            echo -e "  ${L_BLUE}   ?l?l?l?l?l?l      = 6 minúsculas${NC}"
            echo -e "  ${L_BLUE}   ?u?l?l?l?d?d?d    = Mayús+3minús+3dígitos${NC}"
            echo -e "  ${L_YELLOW}   ?d=dígito  ?l=minúscula  ?u=mayúscula  ?a=todos${NC}"
            echo -ne "${MAGENTA}  👉 Ingresa la máscara: ${NC}"
            read -r MASK
            if [ -z "$MASK" ]; then
                echo -e "  ${L_RED}❌ Máscara vacía.${NC}"; continue
            fi
            # Fuerza bruta no itera sobre listas, ejecuta directo
            DICT_LIST=("__MASK__")
        fi

        # --- Iterar sobre diccionarios seleccionados ---
        TOTAL_DICTS=${#DICT_LIST[@]}
        DICT_NUM=0
        POTFILE="$HOME/hashcat_hs_$$.potfile"

        print_header "💥 Iniciando Crackeo — Hashcat  [ ${TOTAL_DICTS} diccionario(s) ]"

        for WORDLIST_ENTRY in "${DICT_LIST[@]}"; do
            DICT_NUM=$((DICT_NUM + 1))
            TEMP_LOG=$(mktemp)
            [ -f "$POTFILE" ] && rm -f "$POTFILE"

            if [ "$WORDLIST_ENTRY" = "__MASK__" ]; then
                echo -e "\n  ${L_CYAN}┌─ Fuerza Bruta — Máscara: ${WHITE}${MASK}${NC}"
                hashcat -m "$HASHCAT_MODE" -a 3 $HASHCAT_DEVICE \
                    --potfile-path="$POTFILE" --status --status-timer=15 \
                    "$HASH_FILE" "$MASK" 2>&1 | tee "$TEMP_LOG"
            else
                if [ ! -r "$WORDLIST_ENTRY" ]; then
                    echo -e "  ${L_RED}⚠️ Sin acceso: ${WORDLIST_ENTRY}${NC}"
                    DICTS_FALLIDOS+=("$WORDLIST_ENTRY")
                    continue
                fi
                echo -e "\n  ${L_CYAN}┌─ [${DICT_NUM}/${TOTAL_DICTS}] Probando:${NC} ${WHITE}$(basename "$WORDLIST_ENTRY")${NC}"
                echo -e "  ${L_CYAN}│  Ruta: ${L_YELLOW}${WORDLIST_ENTRY}${NC}"

                case "$ATTACK_MODE" in
                    1)
                        hashcat -m "$HASHCAT_MODE" -a 0 $HASHCAT_DEVICE \
                            --potfile-path="$POTFILE" --status --status-timer=15 \
                            "$HASH_FILE" "$WORDLIST_ENTRY" 2>&1 | tee "$TEMP_LOG"
                        ;;
                    2)
                        hashcat -m "$HASHCAT_MODE" -a 0 $HASHCAT_DEVICE \
                            --potfile-path="$POTFILE" -r "$RULES_FILE" \
                            --status --status-timer=15 \
                            "$HASH_FILE" "$WORDLIST_ENTRY" 2>&1 | tee "$TEMP_LOG"
                        ;;
                esac
            fi

            # Extraer clave
            ITER_KEY=""
            if [ -f "$POTFILE" ] && [ -s "$POTFILE" ]; then
                ITER_KEY=$(tail -n 1 "$POTFILE" | rev | cut -d':' -f1 | rev)
            fi
            if [ -z "$ITER_KEY" ]; then
                ITER_KEY=$(grep -oP '[0-9a-f*]+:[^\s:]+$' "$TEMP_LOG" | tail -n 1 | rev | cut -d':' -f1 | rev)
            fi

            if [ -n "$ITER_KEY" ]; then
                FOUND_KEY="$ITER_KEY"
                FOUND_DICT="$WORDLIST_ENTRY"
                echo -e "  ${L_CYAN}└─${NC} ${L_GREEN}✅ ¡ENCONTRADA!${NC}"
                break 2
            else
                echo -e "  ${L_CYAN}└─${NC} ${L_RED}✗ No encontrada${NC}"
                [ "$WORDLIST_ENTRY" != "__MASK__" ] && DICTS_FALLIDOS+=("$WORDLIST_ENTRY")
            fi
        done

        [ -n "$FOUND_KEY" ] && break

        echo -e "\n  ${L_RED}😕 Contraseña no encontrada en ningún diccionario.${NC}"
        divider
        echo -e "  ${L_BLUE}1.${NC} 🔄 Probar con otro diccionario / modo"
        echo -e "  ${L_BLUE}2.${NC} 🚪 Ver reporte y salir"
        echo -ne "\n${MAGENTA}  👉 ¿Qué deseas hacer? (1 o 2): ${NC}"
        read -r -n 1 RETRY_SEL; echo ""
        [[ "$RETRY_SEL" != "1" ]] && { echo -e "\n  ${L_YELLOW}👋 Saliendo.${NC}"; break; }

    done
fi

# ===================================================
# RESULTADO FINAL
# ===================================================
END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))
LOG_FILE="$HOME/handshake_crackeados.log"

print_header "🏁 Reporte Final"

echo -e "  ${WHITE}📡 BSSID:      ${L_CYAN}${BSSID}${NC}"
echo -e "  ${WHITE}📄 Handshake:  ${L_CYAN}$(basename "$SELECTED_FILE")${NC}"
echo -e "  ${WHITE}⏱️  Tiempo:     ${L_YELLOW}${DURATION} segundos${NC}"
divider

if [ -n "$FOUND_KEY" ]; then
    echo -e "\a"
    echo -e "  ${L_GREEN}🎉🎉🎉  ¡CONTRASEÑA ENCONTRADA!  🎉🎉🎉${NC}"
    echo ""
    echo -e "  ${WHITE}  🔓 Clave:        ${L_GREEN}${FOUND_KEY}${NC}"
    echo -e "  ${WHITE}  📖 Diccionario:  ${L_GREEN}${FOUND_DICT:-N/A}${NC}"
    echo ""
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] MOTOR: ${ENGINE_SEL} | BSSID: $BSSID | Clave: $FOUND_KEY | Dict: ${FOUND_DICT:-N/A}" >> "$LOG_FILE"
    echo -e "  ${WHITE}  💾 Guardado en:  ${L_GREEN}${LOG_FILE}${NC}"
else
    echo -e "  ${L_RED}✗  Proceso finalizado sin éxito.${NC}"
fi

# --- Reporte de diccionarios fallidos ---
if [ ${#DICTS_FALLIDOS[@]} -gt 0 ]; then
    divider
    echo -e "  ${L_YELLOW}📋 Diccionarios probados sin éxito (${#DICTS_FALLIDOS[@]}):${NC}"
    echo ""
    for i in "${!DICTS_FALLIDOS[@]}"; do
        echo -e "  ${L_RED}  ✗${NC} $((i+1)). ${DICTS_FALLIDOS[$i]}"
    done
fi

divider
