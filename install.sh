#!/usr/bin/env bash
set -Eeuo pipefail

# KUROZI TERMINAL V5 | Premium responsive VPS dashboard
if [[ ${EUID} -ne 0 ]]; then
  printf 'Jalankan sebagai root: sudo bash install.sh\n' >&2
  exit 1
fi

install -d -m 755 /etc/profile.d

cat > /etc/bash_custom <<'KUROZI_THEME'
# KUROZI TERMINAL V5
[[ -n "${BASH_VERSION:-}" ]] || return 0
[[ $- == *i* ]] || return 0
[[ -n "${KUROZI_LOADED:-}" ]] && return 0
KUROZI_LOADED=1

# Palette
K_RESET='\033[0m'
K_BOLD='\033[1m'
K_DIM='\033[2m'
K_CYAN='\033[38;5;51m'
K_BLUE='\033[38;5;39m'
K_PURPLE='\033[38;5;141m'
K_GREEN='\033[38;5;82m'
K_YELLOW='\033[38;5;220m'
K_RED='\033[38;5;203m'
K_WHITE='\033[97m'
K_GRAY='\033[38;5;245m'

_kurozi_bar() {
  local pct="${1:-0}" color="${2:-$K_GREEN}" width=18 filled i
  [[ "$pct" =~ ^[0-9]+$ ]] || pct=0
  (( pct > 100 )) && pct=100
  filled=$((pct * width / 100))
  printf '%b[' "$K_GRAY"
  for ((i=1; i<=width; i++)); do
    if (( i <= filled )); then printf '%b▰' "$color"; else printf '%b·' "$K_GRAY"; fi
  done
  printf '%b] %3s%%' "$K_RESET" "$pct"
}

kurozi() {
  local host os kernel cpu_model cores arch virt ip uptime load now
  local ram_used ram_total ram_pct disk_used disk_total disk_pct
  local swap_used swap_total users procs root_name color
  host=$(hostname 2>/dev/null || echo unknown)
  os=$(. /etc/os-release 2>/dev/null; echo "${PRETTY_NAME:-Linux}")
  kernel=$(uname -r 2>/dev/null || echo unknown)
  cpu_model=$(awk -F: '/model name/ {gsub(/^ +/,"",$2); print $2; exit}' /proc/cpuinfo 2>/dev/null)
  cpu_model=${cpu_model:-Virtual CPU}
  cores=$(nproc 2>/dev/null || echo '?')
  arch=$(uname -m 2>/dev/null || echo '?')
  virt=$(systemd-detect-virt 2>/dev/null || echo 'container / unknown')
  ip=$(hostname -I 2>/dev/null | awk '{print $1}')
  ip=${ip:-not detected}
  uptime=$(uptime -p 2>/dev/null | sed 's/^up //' || echo unknown)
  load=$(awk '{print $1 " / " $2 " / " $3}' /proc/loadavg 2>/dev/null || echo n/a)
  now=$(date '+%d %b %Y  •  %H:%M:%S %Z' 2>/dev/null || date)
  read -r ram_used ram_total < <(free -m 2>/dev/null | awk '/^Mem:/ {print $3, $2}')
  ram_used=${ram_used:-0}; ram_total=${ram_total:-1}
  (( ram_total > 0 )) || ram_total=1
  ram_pct=$((ram_used * 100 / ram_total))
  read -r swap_used swap_total < <(free -m 2>/dev/null | awk '/^Swap:/ {print $3, $2}')
  swap_used=${swap_used:-0}; swap_total=${swap_total:-0}
  read -r disk_used disk_total disk_pct < <(df -hP / 2>/dev/null | awk 'NR==2 {gsub("%","",$5); print $3, $2, $5}')
  disk_pct=${disk_pct:-0}
  users=$(who 2>/dev/null | awk '{print $1}' | sort -u | wc -l)
  procs=$(ps -e --no-headers 2>/dev/null | wc -l)
  root_name=$(id -un 2>/dev/null || echo user)

  printf '\033[2J\033[H'
  printf '%b' "$K_CYAN$K_BOLD"
  cat <<'LOGO'
██╗  ██╗██╗   ██╗██████╗  ██████╗ ███████╗██╗
██║ ██╔╝██║   ██║██╔══██╗██╔═══██╗╚══███╔╝██║
█████╔╝ ██║   ██║██████╔╝██║   ██║  ███╔╝ ██║
██╔═██╗ ██║   ██║██╔══██╗██║   ██║ ███╔╝  ██║
██║  ██╗╚██████╔╝██║  ██║╚██████╔╝███████╗██║
╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═╝ ╚═════╝ ╚══════╝╚═╝
LOGO
  printf '%b\n' "$K_RESET"
  printf ' %b╭──────────────────────────────────────────────╮%b\n' "$K_PURPLE" "$K_RESET"
  printf ' %b│%b       %bN E X U S   /   V P S   P A N E L%b       %b│%b\n' "$K_PURPLE" "$K_WHITE" "$K_BOLD" "$K_RESET" "$K_PURPLE" "$K_RESET"
  printf ' %b│%b             %bKUROZI TERMINAL V5%b              %b│%b\n' "$K_PURPLE" "$K_GRAY" "$K_CYAN" "$K_RESET" "$K_PURPLE" "$K_RESET"
  printf ' %b╰──────────────────────────────────────────────╯%b\n' "$K_PURPLE" "$K_RESET"
  printf ' %b%s%b\n\n' "$K_GRAY" "$now" "$K_RESET"

  printf ' %b● LIVE%b  %bHOST%b %b%s%b\n' "$K_GREEN$K_BOLD" "$K_RESET" "$K_GRAY" "$K_CYAN" "$host" "$K_RESET"
  printf ' %b┌─ SYSTEM%b\n' "$K_BLUE$K_BOLD"
  printf ' %b│%b OS       %b%s%b\n' "$K_GRAY" "$K_RESET" "$K_WHITE" "$os" "$K_RESET"
  printf ' %b│%b KERNEL   %b%s%b\n' "$K_GRAY" "$K_RESET" "$K_WHITE" "$kernel" "$K_RESET"
  printf ' %b│%b CPU      %b%s cores · %s%b\n' "$K_GRAY" "$K_RESET" "$K_WHITE" "$cores" "$arch" "$K_RESET"
  printf ' %b│%b MODEL    %b%s%b\n' "$K_GRAY" "$K_RESET" "$K_WHITE" "${cpu_model:0:42}" "$K_RESET"
  printf ' %b│%b VIRT     %b%s%b\n' "$K_GRAY" "$K_RESET" "$K_WHITE" "$virt" "$K_RESET"
  printf ' %b│%b IP       %b%s%b\n' "$K_GRAY" "$K_RESET" "$K_CYAN" "$ip" "$K_RESET"
  printf ' %b│%b UPTIME   %b%s%b\n' "$K_GRAY" "$K_RESET" "$K_GREEN" "$uptime" "$K_RESET"
  printf ' %b└────────────────────────────────────────────%b\n' "$K_GRAY" "$K_RESET"

  printf '\n %b▰ RESOURCE MONITOR%b\n' "$K_BLUE$K_BOLD"
  printf ' %bRAM  %b%4s MB / %-4s MB  ' "$K_WHITE" "$K_GRAY" "$ram_used" "$ram_total"
  color=$K_GREEN; (( ram_pct >= 80 )) && color=$K_YELLOW; (( ram_pct >= 95 )) && color=$K_RED
  _kurozi_bar "$ram_pct" "$color"; printf '%b\n' "$K_RESET"
  printf ' %bDISK %b%-7s / %-7s  ' "$K_WHITE" "$K_GRAY" "${disk_used:-?}" "${disk_total:-?}"
  color=$K_GREEN; (( disk_pct >= 80 )) && color=$K_YELLOW; (( disk_pct >= 95 )) && color=$K_RED
  _kurozi_bar "$disk_pct" "$color"; printf '%b\n' "$K_RESET"
  printf ' %bSWAP %b%s MB / %s MB%b\n' "$K_WHITE" "$K_GRAY" "$swap_used" "$swap_total" "$K_RESET"

  printf '\n %b▰ ACTIVITY%b\n' "$K_BLUE$K_BOLD"
  printf ' %bLOAD %b%s    %bPROCS%b %s    %bUSERS%b %s\n' "$K_CYAN" "$K_WHITE" "$load" "$K_CYAN" "$procs" "$K_CYAN" "$users"
  printf '\n %b╭─ QUICK COMMANDS ────────────────────────────╮%b\n' "$K_PURPLE" "$K_RESET"
  printf ' %b│%b %b1%b  sysinfo     %bSystem details%b\n' "$K_PURPLE" "$K_RESET" "$K_YELLOW" "$K_RESET" "$K_GRAY" "$K_RESET"
  printf ' %b│%b %b2%b  ram         %bMemory status%b\n' "$K_PURPLE" "$K_RESET" "$K_YELLOW" "$K_RESET" "$K_GRAY" "$K_RESET"
  printf ' %b│%b %b3%b  disk        %bStorage status%b\n' "$K_PURPLE" "$K_RESET" "$K_YELLOW" "$K_RESET" "$K_GRAY" "$K_RESET"
  printf ' %b│%b %b4%b  ports       %bListening ports%b\n' "$K_PURPLE" "$K_RESET" "$K_YELLOW" "$K_RESET" "$K_GRAY" "$K_RESET"
  printf ' %b│%b %b5%b  processes   %bTop processes%b\n' "$K_PURPLE" "$K_RESET" "$K_YELLOW" "$K_RESET" "$K_GRAY" "$K_RESET"
  printf ' %b│%b %b6%b  myip        %bServer address%b\n' "$K_PURPLE" "$K_RESET" "$K_YELLOW" "$K_RESET" "$K_GRAY" "$K_RESET"
  printf ' %b│%b %b7%b  kurozi      %bRefresh panel%b\n' "$K_PURPLE" "$K_RESET" "$K_YELLOW" "$K_RESET" "$K_GRAY" "$K_RESET"
  printf ' %b╰────────────────────────────────────────────╯%b\n' "$K_PURPLE" "$K_RESET"
  printf '\n %b◆%b %bALL SYSTEMS OPERATIONAL%b  %b•%b  %bTYPE kurozi-help%b\n\n' "$K_GREEN" "$K_RESET" "$K_GREEN$K_BOLD" "$K_RESET" "$K_GRAY" "$K_RESET" "$K_CYAN" "$K_RESET"
}

alias sysinfo='uname -a; uptime; free -h; df -h;'
alias ports='ss -tulnp'
alias myip='hostname -I'
alias disk='df -h'
alias ram='free -h'
alias processes='ps aux --sort=-%cpu | head -15'
kurozi-help() {
  printf '\n%bKUROZI TERMINAL SHORTCUTS%b\n' "$K_CYAN"
  printf '  kurozi       Refresh dashboard\n  sysinfo      Full system report\n  ram          RAM usage\n  disk         Disk usage\n  ports        Listening ports\n  myip         Server IP\n  processes    Top CPU processes\n  kurozi-help  Show this help\n\n'
}

kurozi
PS1='\[\033[38;5;141m\]╭─[\[\033[38;5;51m\]\u@\h\[\033[38;5;141m\]]─[\[\033[38;5;82m\]\w\[\033[38;5;141m\]]\n╰─➤ \[\033[0m\]'
KUROZI_THEME

chmod 644 /etc/bash_custom

cat > /etc/profile.d/00-kurozi.sh <<'KUROZI_PROFILE'
if [ -n "${BASH_VERSION:-}" ] && [[ $- == *i* ]]; then
  . /etc/bash_custom
fi
KUROZI_PROFILE
chmod 644 /etc/profile.d/00-kurozi.sh

if ! grep -qF '# KUROZI GLOBAL BASH THEME' /etc/bash.bashrc 2>/dev/null; then
  cat >> /etc/bash.bashrc <<'KUROZI_BASHRC'

# KUROZI GLOBAL BASH THEME
if [ -n "${BASH_VERSION:-}" ] && [[ $- == *i* ]]; then
  . /etc/bash_custom
fi
KUROZI_BASHRC
fi

printf '\n\033[1;32mKUROZI TERMINAL V5 installed successfully.\033[0m\n'
printf 'Reconnect SSH to load the new dashboard.\n'
