#!/usr/bin/env bash
set -Eeuo pipefail

# KUROZI VPS Terminal Installer
# Installs a lightweight Bash dashboard globally for interactive Bash users.

if [[ "${EUID}" -ne 0 ]]; then
  echo "Jalankan dengan root: sudo bash install.sh"
  exit 1
fi

install -d -m 755 /etc/profile.d
cat > /etc/bash_custom <<'KUROZI_THEME'
# KUROZI VPS TERMINAL
# Loaded only in interactive Bash sessions.

[[ -n "${BASH_VERSION:-}" ]] || return 0
[[ $- == *i* ]] || return 0
[[ -n "${KUROZI_LOADED:-}" ]] && return 0
export KUROZI_LOADED=1

kurozi_dashboard() {
  local reset='\033[0m' cyan='\033[1;36m' green='\033[1;32m'
  local purple='\033[1;35m' white='\033[1;37m' yellow='\033[1;33m'
  local dim='\033[2;37m'
  local host os kernel cpu_count ram_used ram_total ram_percent
  local disk_used disk_total disk_percent uptime ip load date_now time_now
  local i

  host=$(hostname 2>/dev/null || printf 'unknown')
  os=$(. /etc/os-release 2>/dev/null; printf '%s' "${PRETTY_NAME:-Linux}")
  kernel=$(uname -r 2>/dev/null || printf 'unknown')
  cpu_count=$(nproc 2>/dev/null || printf '?')
  read -r ram_used ram_total < <(free -m | awk '/^Mem:/ {print $3, $2}')
  ram_used=${ram_used:-0}; ram_total=${ram_total:-1}
  ram_percent=$((ram_used * 100 / (ram_total > 0 ? ram_total : 1)))
  read -r disk_used disk_total disk_percent < <(df -hP / | awk 'NR==2 {print $3, $2, $5}')
  uptime=$(uptime -p 2>/dev/null || uptime 2>/dev/null || printf 'unknown')
  ip=$(hostname -I 2>/dev/null | awk '{print $1}')
  ip=${ip:-not detected}
  load=$(awk '{print $1 " / " $2 " / " $3}' /proc/loadavg 2>/dev/null || printf 'n/a')
  date_now=$(date '+%A, %d %B %Y')
  time_now=$(date '+%H:%M:%S')

  printf '\033[H\033[2J'
  printf "${cyan}"
  cat <<'LOGO'
  ██╗  ██╗██╗   ██╗██████╗  ██████╗ ███████╗██╗
  ██║ ██╔╝██║   ██║██╔══██╗██╔═══██╗╚══███╔╝██║
  █████╔╝ ██║   ██║██████╔╝██║   ██║  ███╔╝ ██║
  ██╔═██╗ ██║   ██║██╔══██╗██║   ██║ ███╔╝  ██║
  ██║  ██╗╚██████╔╝██║  ██║╚██████╔╝███████╗██║
  ╚═╝  ╚═╝ ╚═════╝ ╚═╝  ╚═╝ ╚═════╝ ╚══════╝╚═╝
LOGO
  printf "${reset}"
  printf "${purple}  ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓\n"
  printf "  ┃${white}                 VPS CONTROL CENTER                    ${purple}┃\n"
  printf "  ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛${reset}\n"
  printf "\n  ${cyan}SYSTEM${reset}\n"
  printf "  ${green}●${white} HOST       ${cyan}%s${reset}\n" "$host"
  printf "  ${green}●${white} OS         ${cyan}%s${reset}\n" "$os"
  printf "  ${green}●${white} KERNEL     ${cyan}%s${reset}\n" "$kernel"
  printf "  ${green}●${white} CPU        ${cyan}%s cores${reset}\n" "$cpu_count"
  printf "  ${green}●${white} LOAD       ${cyan}%s${reset}\n" "$load"
  printf "  ${green}●${white} IP         ${cyan}%s${reset}\n" "$ip"
  printf "  ${green}●${white} UPTIME     ${cyan}%s${reset}\n" "$uptime"

  printf "\n  ${cyan}RESOURCE USAGE${reset}\n"
  printf "  ${white}RAM    ${cyan}%s MB / %s MB${white}  [" "$ram_used" "$ram_total"
  for ((i=1; i<=24; i++)); do
    if (( i <= ram_percent * 24 / 100 )); then
      printf "${green}▰${reset}"
    else
      printf "${dim}▱${reset}"
    fi
  done
  printf "${white}] %s%%${reset}\n" "$ram_percent"
  printf "  ${white}DISK   ${cyan}%s / %s${white}  (%s used)${reset}\n" "${disk_used:-?}" "${disk_total:-?}" "${disk_percent:-?}"

  printf "\n  ${cyan}QUICK COMMANDS${reset}\n"
  printf "  ${yellow}sysinfo${white}     Full system information\n"
  printf "  ${yellow}ram${white}         Memory usage\n"
  printf "  ${yellow}disk${white}        Disk usage\n"
  printf "  ${yellow}ports${white}       Listening ports\n"
  printf "  ${yellow}myip${white}        Server IP addresses\n"
  printf "  ${yellow}processes${white}   Top CPU processes\n"
  printf "\n  ${purple}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${reset}\n"
  printf "  ${green}● KUROZI ONLINE${reset}  ${dim}%s  |  %s${reset}\n\n" "$date_now" "$time_now"
}

kurozi_dashboard

# Clean, informative two-line prompt.
PS1='\[\033[1;35m\]┌──[\[\033[1;36m\]\u@\h\[\033[1;35m\]]──[\[\033[1;32m\]\w\[\033[1;35m\]]\n└──➤ \[\033[0m\]'

alias sysinfo='uname -a; uptime; free -h; df -h'
alias ports='ss -tulnp'
alias myip='hostname -I'
alias disk='df -h'
alias ram='free -h'
alias processes='ps aux --sort=-%cpu | head -15'
KUROZI_THEME

chmod 644 /etc/bash_custom

cat > /etc/profile.d/00-kurozi.sh <<'KUROZI_PROFILE'
# KUROZI global Bash theme
if [ -n "${BASH_VERSION:-}" ] && [[ $- == *i* ]]; then
  source /etc/bash_custom
fi
KUROZI_PROFILE
chmod 644 /etc/profile.d/00-kurozi.sh

# Also cover interactive non-login Bash shells (guard prevents duplicate display).
if ! grep -qF '# KUROZI GLOBAL BASH THEME' /etc/bash.bashrc 2>/dev/null; then
  cat >> /etc/bash.bashrc <<'KUROZI_BASHRC'

# KUROZI GLOBAL BASH THEME
if [ -n "${BASH_VERSION:-}" ] && [[ $- == *i* ]]; then
  source /etc/bash_custom
fi
KUROZI_BASHRC
fi

echo
echo "KUROZI VPS Terminal berhasil dipasang secara global."
echo "Berlaku untuk sesi Bash interaktif semua user."
echo "Keluar lalu login SSH kembali untuk melihat dashboard."
