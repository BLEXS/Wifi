#!/bin/bash
# ===================================================
# Script: handshake_Craker
# Author: BLEXS
# Version: 4.4 (Banner 5 segundos)
# ===================================================

# --- Paleta de Colores ---
NC='\033[0m'         # No Color
L_GREEN='\033[1;92m' # Verde Lima
L_RED='\033[1;91m'     # Rojo Claro
L_YELLOW='\033[1;93m'  # Amarillo Brillante
L_BLUE='\033[1;94m'    # Azul Claro
L_CYAN='\033[1;96m'    # Cian Brillante
MAGENTA='\033[1;35m'   # Magenta
WHITE='\033[1;97m'     # Blanco Brillante

# --- Gestión de Archivos Temporales ---
TEMP_LOG=""
INHIBIT_PID="" # PID del proceso inhibidor
cleanup() {
    # Se asegura de que el archivo temporal siempre se elimine al salir.
    rm -f "$TEMP_LOG"

    # Detiene el inhibidor de suspensión si está corriendo
    if [ -n "$INHIBIT_PID" ]; then
        echo -e "\n${L_CYAN}INFO: Deteniendo inhibidor de suspensión (PID: $INHIBIT_PID)...${NC}"
        kill "$INHIBIT_PID" 2>/dev/null
    fi
}
trap cleanup EXIT

# --- Funciones de Interfaz ---
print_banner() {
    clear
    echo -e "${L_CYAN}"
    cat << "EOF"
           ⣀⣤⣶⣿⠷⠾⠛⠛⠛⠛⠷⠶⢶⣶⣤⣄
        ⣀⣴⡾⠛⠉⠁⠀         ⠀⠉⠛⠿⣷⣄⡀
      ⣠⣾⠟⠁⠀⠀⠀⠀              ⠈⠛⢿⣦⡀
    ⢠⣼⠟⠁⠀⠀⠀⠀⣠⣴⣶⣿⣿⣿⣿⣿⣿⣿⣿⣷⣦⣄⠀ ⠀⠀⠀⠙⣧⡀
    ⣿⡇⠀⠀⠀⢀⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣿⣦⡀⠀ ⠀⠀⢈⣷
    ⣿⣿⣦⡀⣠⣾⣿⣿⣿⡿⠟⠛⠁⠁⠁⠁⠁⠁⠛⠻⢿⣿⣿⣿⣿⣀⣠⣾⣿
    ⠉⠻⣿⣿⣿⣿⣽⡿⠋⠀⠀         ⠀⠉⠻⣿⣿⣿⣿⣿⠟⠁
      ⠈⠙⠛⣿⣿⠀⠀⠀⠀           ⠀⣹⣿⡟⠋⠁
         ⢿⣿⣷⣄⣀⣴⣿⣿⣿⣿⣿⣿⣿⣿⣷⣀⣀⣾⣿⣿⠇
         ⠈⠻⢿⣿⣿⣿⣿⣿⠟⠛⠛⠻⣿⣿⣿⣿⣿⡿⠛⠉
            ⠉⠉⠁⣿⡇⠀⠀⠀⠀⢸⣿⡏⠙⠋
               ⣿⣷⣄⠀⠀⣀⣾⣿⡇
               ⠙⢿⣿⣿⣿⣿⣿⣿

       Handshake_Cracker - by BLEXS
EOF
    echo -e "${NC}\n"
}

print_header() {
    echo -e "\n${L_CYAN}══════════════════════════════════════════════════════${NC}"
    echo -e "${L_CYAN} $1 ${NC}"
    echo -e "${L_CYAN}══════════════════════════════════════════════════════${NC}"
}

# --- Inicio del Script ---
print_banner
sleep 5 # <-- LÍNEA AÑADIDA: Pausa de 5 segundos

# --- Verificación de Dependencias ---
print_header "⚙️ Verificando Dependencias ⚙️"
if [[ $EUID -ne 0 ]]; then
   echo -e "${L_RED}❌ Error: Este script debe ejecutarse como root (con sudo).${NC}"
   exit 1
fi

if ! command -v aircrack-ng &> /dev/null; then
    echo -e "${L_RED}❌ Error: aircrack-ng no está instalado.${NC}"
    echo -e "${L_YELLOW}💡 Sugerencia: Instálalo con 'sudo apt update && sudo apt install aircrack-ng'.${NC}"
    exit 1
fi

USE_EXTERNAL_TERMINAL=false
if command -v xterm &> /dev/null; then
    USE_EXTERNAL_TERMINAL=true
else
    echo -e "${L_YELLOW}⚠️ Advertencia: xterm no está instalado. El proceso se ejecutará en esta misma ventana.${NC}"
fi
echo -e "${L_GREEN}✅ Dependencias listas.${NC}"

# --- Inhibidor de Suspensión ---
print_header "🔒 Iniciando Inhibidor de Suspensión 🔒"
if command -v systemd-inhibit &> /dev/null; then
    systemd-inhibit --what=idle:sleep --why="Handshake Cracker en ejecución" sleep 86400 &
    INHIBIT_PID=$!
    echo -e "${L_GREEN}✅ systemd-inhibit activado (PID: $INHIBIT_PID). El sistema no debería suspenderse.${NC}"
else
    echo -e "${L_YELLOW}⚠️ Advertencia: 'systemd-inhibit' no se encontró.${NC}"
    echo -e "${L_YELLOW}   La pantalla podría apagarse o el sistema suspenderse.${NC}"
fi

# --- Búsqueda y Selección de Handshake ---
print_header "🔍 Buscando Handshakes (.cap) 🔍"
echo -e "${L_YELLOW}Buscando en directorios comunes (/home, /root, /tmp)...${NC}"
mapfile -t HANDSHAKES < <(find /home /root /tmp -type f -name "*.cap" 2>/dev/null)

if [ ${#HANDSHAKES[@]} -eq 0 ]; then
    echo -e "\n${L_RED}❌ No se encontraron archivos .cap.${NC}"
    exit 1
fi

echo -e "\n${WHITE}📂 Handshakes encontrados:${NC}"
for i in "${!HANDSHAKES[@]}"; do
    echo -e "${L_BLUE}$((i+1)). 📄 ${HANDSHAKES[$i]}${NC}"
done

echo -ne "\n${MAGENTA}👉 Selecciona el número del handshake a usar: ${NC}"
read -r SEL
if ! [[ "$SEL" =~ ^[0-9]+$ ]] || [ "$SEL" -lt 1 ] || [ "$SEL" -gt "${#HANDSHAKES[@]}" ]; then
    echo -e "\n${L_RED}❌ Selección inválida.${NC}"
    exit 1
fi

SELECTED_FILE="${HANDSHAKES[$((SEL-1))]}"
BSSID=$(aircrack-ng "$SELECTED_FILE" 2>/dev/null | grep -oE '([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}' | head -n 1 || echo "No detectado")

echo -e "\n${L_GREEN}✅ Archivo seleccionado: ${WHITE}$(basename "$SELECTED_FILE")${NC}"
echo -e "${L_GREEN}📡 BSSID detectado: ${WHITE}${BSSID}${NC}"

# --- Verificación del Handshake ---
print_header "🔎 Verificando Handshake 🔎"
if ! aircrack-ng "$SELECTED_FILE" 2>&1 | grep -q "1 handshake"; then
    echo -e "${L_RED}❌ El archivo no contiene un handshake WPA/WPA2 válido.${NC}"
    exit 1
fi
echo -e "${L_GREEN}✅ Handshake válido encontrado.${NC}"

# --- Búsqueda y Selección de Diccionarios ---
print_header "📚 Buscando Diccionarios (.txt) 📚"
echo -e "${L_YELLOW}💡 Ingresa una ruta o deja en blanco para buscar en /usr/share/wordlists, /home y /root.${NC}"
echo -ne "${MAGENTA}👉 Ruta: ${NC}"
read -r DICT_PATH

DICT_PATH="${DICT_PATH/#\~/$HOME}"
SEARCH_DIRS=("/usr/share/wordlists" "/home" "/root")

if [ -n "$DICT_PATH" ]; then
    if [ -d "$DICT_PATH" ]; then
        mapfile -t DICT_FILES < <(find "$DICT_PATH" -type f -name "*.txt" 2>/dev/null)
    else
        DICT_FILES=("$DICT_PATH")
    fi
else
    echo -e "${L_YELLOW}Buscando en directorios comunes...${NC}"
    mapfile -t DICT_FILES < <(find "${SEARCH_DIRS[@]}" -type f -name "*.txt" 2>/dev/null)
fi

if [ ${#DICT_FILES[@]} -eq 0 ]; then
    echo -e "\n${L_RED}❌ No se encontraron diccionarios (.txt).${NC}"
    exit 1
fi

select_dictionaries() {
    echo -e "\n${WHITE}📖 Diccionarios disponibles:${NC}"
    for i in "${!DICT_FILES[@]}"; do
        echo -e "${L_BLUE}$((i+1)). 🗂️ ${DICT_FILES[$i]}${NC}"
    done
    echo -ne "\n${MAGENTA}👉 Ingresa los números de los diccionarios (separados por espacios): ${NC}"
    read -r -a DICT_SEL
    
    DICT_LIST=()
    for IDX in "${DICT_SEL[@]}"; do
        if [[ "$IDX" =~ ^[0-9]+$ ]] && [ "$IDX" -ge 1 ] && [ "$IDX" -le "${#DICT_FILES[@]}" ]; then
            DICT_LIST+=("${DICT_FILES[$((IDX-1))]}")
        else
            echo -e "${L_RED}⚠️ Selección inválida: $IDX. Omitiendo.${NC}"
        fi
    done

    if [ ${#DICT_LIST[@]} -eq 0 ]; then
        echo -e "\n${L_RED}❌ No se seleccionaron diccionarios válidos.${NC}"
        return 1
    fi
    return 0
}

# --- Bucle Principal de Ataque ---
START_TIME=$(date +%s)
FOUND_KEY=""
while true; do
    print_header "🎯 Selección de Diccionarios 🎯"
    
    if ! select_dictionaries; then
        break
    fi

    print_header "💥 Iniciando Proceso de Crackeo 💥"
    for WORDLIST in "${DICT_LIST[@]}"; do
        if [ ! -r "$WORDLIST" ]; then
            echo -e "${L_RED}⚠️ Diccionario no encontrado o sin permisos: ${L_YELLOW}${WORDLIST}${NC}"
            continue
        fi

        echo -e "\n${L_CYAN}🧪 Probando con: ${WHITE}${WORDLIST}${NC}"
        TEMP_LOG=$(mktemp)

        if [ "$USE_EXTERNAL_TERMINAL" = true ]; then
            xterm -T "Handshake Cracker" -e bash -c '
                echo "📡 BSSID: $3"
                echo "📖 Diccionario: $2"
                echo "--------------------------------------------------"
                aircrack-ng -w "$2" -b "$3" "$1" 2>&1 | tee "$4"
                
                echo "--------------------------------------------------"
                echo "Proceso finalizado. Presiona Enter para cerrar."
                read
            ' _ "$SELECTED_FILE" "$WORDLIST" "$BSSID" "$TEMP_LOG" &
            wait $!
        else
            echo -e "${L_YELLOW}⏳ Procesando... Esto puede tardar tiempo.${NC}"
            aircrack-ng -w "$WORDLIST" -b "$BSSID" "$SELECTED_FILE" > "$TEMP_LOG" 2>&1
        fi
        
        OUTPUT=$(cat "$TEMP_LOG")
        
        if echo "$OUTPUT" | grep -q "KEY FOUND!"; then
            KEY=$(echo "$OUTPUT" | grep "KEY FOUND!" | awk -F'[][]' '{print $2}')
            FOUND_KEY="$KEY"
            
            echo -e "\n${L_GREEN}🎉🎉🎉 ¡CONTRASEÑA ENCONCONTRADA! 🎉🎉🎉${NC}"
            echo -e "${WHITE}🔓 Clave: ${L_GREEN}${KEY}${NC}"
            echo -e "${WHITE}📖 Diccionario: ${L_GREEN}${WORDLIST}${NC}"
            echo -e "\a"
            
            LOG_FILE="$HOME/handshake_crackeados.log"
            echo "[$(date '+%Y-%m-%d %H:%M:%S')] BSSID: $BSSID | Clave: $KEY | Diccionario: $WORDLIST" >> "$LOG_FILE"
            echo -e "${WHITE}💾 Resultado guardado en: ${L_GREEN}${LOG_FILE}${NC}"
            break 2
        fi
    done
    
    if [ -n "$FOUND_KEY" ]; then
        break
    fi

    echo -e "\n${L_RED}😕 Contraseña no encontrada con los diccionarios seleccionados.${NC}"
    echo -ne "${MAGENTA}❓ ¿Probar con otros diccionarios? (s/n): ${NC}"
    read -r -n 1 CONTINUE
    echo ""
    if [[ "$CONTINUE" != "s" && "$CONTINUE" != "S" ]]; then
        break
    fi
done

# --- Resultado Final ---
END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

print_header "🏁 Resultado Final 🏁"
if [ -z "$FOUND_KEY" ]; then
    echo -e "${L_RED}❌ Proceso finalizado sin éxito.${NC}"
else
    echo -e "${L_GREEN}✅ ¡Éxito! La clave fue encontrada.${NC}"
fi
echo -e "${WHITE}⏱️ Tiempo total de ejecución: ${L_YELLOW}${DURATION} segundos${NC}"
echo -e "${L_CYAN}══════════════════════════════════════════════════════${NC}"
