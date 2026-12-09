#!/usr/bin/env bash
set -Eeuo pipefail

# KUROZI TERMINAL | V4
# Global interactive Bash dashboard for Ubuntu/Debian VPS.

if [[ ${EUID} -ne 0 ]]; then
  printf 'Jalankan sebagai root: sudo bash install.sh\n' >&2
  exit 1
fi

install -d -m 755 /etc/profile.d

cat > /etc/bash_custom <<'KUROZI_THEME'
# KUROZI TERMINAL V4
[[ -n "${BASH_VERSION:-}" ]] || return 0
[[ $- == *i* ]] || return 0
[[ -n "${KUROZI_LOADED:-}" ]] && return 0
KUROZI_LOADED=1

kurozi() {
  local RST='\033[0m' BOLD='\033[1m' DIM='\033[2m'
  local CYAN='\033[38;5;51m' BLUE='\033[38;5;39m'
  local PURPLE='\033[38;5;141m' GREEN='\033[38;5;82m'
  local YELLOW='\033[38;5;220m' WHITE='\033[97m' GRAY='\033[38;5;245m'
  local host os kernel arch cpu ram_used ram_total ram_pct
  local swap_used swap_total disk_used disk_total disk_pct
  local uptime load ip virt now width=64 filled i
  local bar

  host=$(hostname 2>/dev/null || echo unknown)
  os=$(. /etc/os-release 2>/dev/null; echo "${PRETTY_NAME:-Linux}")
  kernel=$(uname -r 2>/dev/null || echo unknown)
  arch=$(uname -m 2>/dev/null || echo unknown)
  cpu=$(nproc 2>/dev/null || echo '?')
  read -r ram_used ram_total < <(free -m 2>/dev/null | awk '/^Mem:/ {print $3, $2}')
  ram_used=${ram_used:-0}; ram_total=${ram_total:-1}
  ram_pct=$((ram_used * 100 / (ram_total > 0 ? ram_total : 1)))
  read -r swap_used swap_total < <(free -m 2>/dev/null | awk '/^Swap:/ {print $3, $2}')
  swap_used=${swap_used:-0}; swap_total=${swap_total:-0}
  read -r disk_used disk_total disk_pct < <(df -hP / 2>/dev/null | awk 'NR==2 {print $3, $2, $5}')
  uptime=$(uptime -p 2>/dev/null | sed 's/^up //' || echo unknown)
  load=$(awk '{print $1 "  " $2 "  " $3}' /proc/loadavg 2>/dev/null || echo 'n/a')
  ip=$(hostname -I 2>/dev/null | awk '{print $1}')
  ip=${ip:-not detected}
  virt=$(systemd-detect-virt 2>/dev/null || echo bare-metal/unknown)
  now=$(date '+%a %d %b %Y  |  %H:%M:%S %Z' 2>/dev/null || date)

  printf '\033[2J\033[H'
  printf "${CYAN}${BOLD}"
  cat <<'LOGO'
  ██╗  ██╗██╗   ██╗██████╗  ██████╗ ███████╗██╗
  ██║ ██╔╝██║   ██║██╔══██╗██╔═══██╗╚══███╔╝██║
  █████╔╝ ██║   ██║██████╔╝██║   ██║  ███╔╝ ██║
  ██╔═██╗ ██║   ██║██╔══██╗██║   ██║ ███╔╝  ██║
  ██║  ██╗╚██████╔╝██║  ██║╚██████╔╝███████╗██║
  ╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═╝ ╚═════╝ ╚══════╝╚═╝
LOGO
  printf "${RST}"
  printf "  ${PURPLE}╭──────────────────────────────────────────────────────────────╮${RST}\n"
  printf "  ${PURPLE}│${WHITE}${BOLD}                    VPS COMMAND CENTER                     ${RST}${PURPLE}│${RST}\n"
  printf "  ${PURPLE}│${GRAY}                 SECURE SHELL  •  KUROZI V4                  ${RST}${PURPLE}│${RST}\n"
  printf "  ${PURPLE}╰──────────────────────────────────────────────────────────────╯${RST}\n"
  printf "  ${GRAY}%s${RST}\n\n" "$now"

  printf "  ${CYAN}${BOLD}▰ SYSTEM OVERVIEW${RST}\n"
  printf "  ${GRAY}┌──────────────────────────────────────────────────────────────┐${RST}\n"
  printf "  ${GRAY}│${RST} ${WHITE}HOST       ${RST} ${CYAN}%-47.47s${RST}${GRAY}│${RST}\n" "$host"
  printf "  ${GRAY}│${RST} ${WHITE}OPERATING  ${RST} ${CYAN}%-47.47s${RST}${GRAY}│${RST}\n" "$os"
  printf "  ${GRAY}│${RST} ${WHITE}KERNEL     ${RST} ${CYAN}%-47.47s${RST}${GRAY}│${RST}\n" "$kernel"
  printf "  ${GRAY}│${RST} ${WHITE}CPU / ARCH ${RST} ${CYAN}%-47.47s${RST}${GRAY}│${RST}\n" "$cpu cores / $arch"
  printf "  ${GRAY}│${RST} ${WHITE}VIRTUAL    ${RST} ${CYAN}%-47.47s${RST}${GRAY}│${RST}\n" "$virt"
  printf "  ${GRAY}│${RST} ${WHITE}IP ADDRESS ${RST} ${CYAN}%-47.47s${RST}${GRAY}│${RST}\n" "$ip"
  printf "  ${GRAY}│${RST} ${WHITE}UPTIME     ${RST} ${GREEN}%-47.47s${RST}${GRAY}│${RST}\n" "$uptime"
  printf "  ${GRAY}│${RST} ${WHITE}LOAD AVG   ${RST} ${YELLOW}%-47.47s${RST}${GRAY}│${RST}\n" "$load"
  printf "  ${GRAY}└──────────────────────────────────────────────────────────────┘${RST}\n"

  printf "\n  ${CYAN}${BOLD}▰ RESOURCE MONITOR${RST}\n"
  printf "  ${WHITE}RAM  ${RST}${GRAY}%s MB / %s MB${RST}  " "$ram_used" "$ram_total"
  filled=$((ram_pct * 24 / 100)); (( filled > 24 )) && filled=24
  printf "["
  for ((i=1; i<=24; i++)); do
    if (( i <= filled )); then printf "${GREEN}▰${RST}"; else printf "${GRAY}▱${RST}"; fi
  done
  printf "] ${WHITE}%s%%${RST}\n" "$ram_pct"
  printf "  ${WHITE}DISK ${RST}${GRAY}%s / %s${RST}  ${BLUE}%s used${RST}\n" "${disk_used:-?}" "${disk_total:-?}" "${disk_pct:-?}"
  printf "  ${WHITE}SWAP ${RST}${GRAY}%s MB / %s MB${RST}\n" "$swap_used" "$swap_total"

  printf "\n  ${CYAN}${BOLD}▰ QUICK ACCESS${RST}\n"
  printf "  ${PURPLE}01${RST}  ${YELLOW}sysinfo${RST}     ${GRAY}Detailed system report${RST}\n"
  printf "  ${PURPLE}02${RST}  ${YELLOW}ram${RST}         ${GRAY}Memory information${RST}\n"
  printf "  ${PURPLE}03${RST}  ${YELLOW}disk${RST}        ${GRAY}Storage information${RST}\n"
  printf "  ${PURPLE}04${RST}  ${YELLOW}ports${RST}       ${GRAY}Listening network ports${RST}\n"
  printf "  ${PURPLE}05${RST}  ${YELLOW}myip${RST}        ${GRAY}Server IP addresses${RST}\n"
  printf "  ${PURPLE}06${RST}  ${YELLOW}processes${RST}   ${GRAY}Top running processes${RST}\n"
  printf "  ${PURPLE}07${RST}  ${YELLOW}kurozi${RST}      ${GRAY}Refresh this dashboard${RST}\n"
  printf "\n  ${GREEN}● SYSTEM ONLINE${RST}  ${GRAY}│${RST} ${CYAN}KUROZI TERMINAL V4${RST}\n"
  printf "  ${GRAY}Type 'kurozi-help' to view all shortcuts.${RST}\n\n"
}

kurozi
PS1='\[\033[38;5;141m\]╭─[\[\033[38;5;51m\]\u@\h\[\033[38;5;141m\]]─[\[\033[38;5;82m\]\w\[\033[38;5;141m\]]\n╰─➤ \[\033[0m\]'

alias sysinfo='uname -a; uptime; free -h; df -h'
alias ports='ss -tulnp'
alias myip='hostname -I'
alias disk='df -h'
alias ram='free -h'
alias processes='ps aux --sort=-%cpu | head -15'
kurozi-help() {
  printf '\nKUROZI SHORTCUTS\n  kurozi      Refresh dashboard\n  sysinfo     System report\n  ram         Memory usage\n  disk        Disk usage\n  ports       Listening ports\n  myip        IP addresses\n  processes   Top CPU processes\n\n'
}
KUROZI_THEME

chmod 644 /etc/bash_custom

cat > /etc/profile.d/00-kurozi.sh <<'KUROZI_PROFILE'
# KUROZI global Bash theme for interactive login shells.
if [ -n "${BASH_VERSION:-}" ] && [[ $- == *i* ]]; then
  . /etc/bash_custom
fi
KUROZI_PROFILE
chmod 644 /etc/profile.d/00-kurozi.sh

# Ubuntu/Debian global rc file for interactive non-login Bash shells.
if ! grep -qF '# KUROZI GLOBAL BASH THEME' /etc/bash.bashrc 2>/dev/null; then
  cat >> /etc/bash.bashrc <<'KUROZI_BASHRC'

# KUROZI GLOBAL BASH THEME
if [ -n "${BASH_VERSION:-}" ] && [[ $- == *i* ]]; then
  . /etc/bash_custom
fi
KUROZI_BASHRC
fi

printf '\n\033[1;32mKUROZI TERMINAL V4 installed successfully.\033[0m\n'
printf 'Reconnect SSH or run: bash -l\n'
