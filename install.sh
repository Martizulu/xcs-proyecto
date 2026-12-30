#!/usr/bin/env bash

set -euo pipefail

if [[ "${EUID}" -eq 0 ]]; then
  echo "This script must not be run as root. Run it as your regular user." >&2
  exit 1
fi

# Update the complete system before installing or changing any packages.
sudo pacman -Syu

extract_numeric_version() {
  grep -Eo '[0-9]+([.][0-9]+)*' | head -n 1
}

normalize_pacman_version() {
  sed -E 's/^[0-9]+://; s/-[0-9]+$//'
}

get_pacman_candidate_version() {
  local package="$1"
  LC_ALL=C pacman -Si "$package" 2>/dev/null |
    awk -F ': ' '/^Version[[:space:]]*:/ { if (!n++) print $2 }' |
    normalize_pacman_version
}

is_version_acceptable() {
  local current="$1"
  local candidate="$2"
  local comparison

  [[ -n "$current" && -n "$candidate" ]] || return 1

  comparison="$(vercmp "$current" "$candidate")"
  (( comparison >= 0 ))
}

ensure_pacman_package() {
  local package="$1"
  local executable="$2"
  local version_output="$3"

  if pacman -Qq "$package" >/dev/null 2>&1; then
    return
  fi

  local candidate
  candidate="$(get_pacman_candidate_version "$package")"

  if command -v "$executable" >/dev/null 2>&1; then
    local current=""

    case "$version_output" in
      git)
        current="$(git --version 2>/dev/null | extract_numeric_version || true)"
        ;;
      maven)
        current="$(mvn --version 2>/dev/null | extract_numeric_version || true)"
        ;;
      docker)
        current="$(docker --version 2>/dev/null | extract_numeric_version || true)"
        ;;
      docker-compose)
        current="$(docker-compose --version 2>/dev/null | extract_numeric_version || true)"
        ;;
      code)
        current="$(code --version 2>/dev/null | extract_numeric_version || true)"
        ;;
    esac

    if [[ -z "$current" ]] || is_version_acceptable "$current" "$candidate"; then
      return
    fi
  fi

  sudo pacman -S --needed "$package"
}

ensure_git() {
  ensure_pacman_package "git" "git" "git"
}

ensure_jdk21() {
  local current_major=""

  if command -v javac >/dev/null 2>&1; then
    current_major="$(
      javac -version 2>&1 |
        extract_numeric_version |
        cut -d. -f1
    )"
  fi

  if [[ -z "$current_major" ]] || (( current_major < 21)); then
    sudo pacman -S --needed jdk21-openjdk
  fi

  if [[ -z "$current_major" ]] || (( current_major < 21)); then
    sudo archlinux-java set java-21-openjdk
  fi
}

ensure_maven() {
  ensure_pacman_package "maven" "mvn" "maven"
}

ensure_docker() {
  ensure_pacman_package "docker" "docker" "docker"

  if command -v docker-compose >/dev/null 2>&1; then
    ensure_pacman_package "docker-compose" "docker-compose" "docker-compose"
  elif command -v docker >/dev/null 2>&1 &&
    docker compose version >/dev/null 2>&1; then
    : # Docker Compose plugin is already available.
  else
    sudo pacman -S --needed docker-compose
  fi
}

ensure_code() {
  ensure_pacman_package "code" "code" "code"
}

ensure_git
ensure_jdk21
ensure_maven
ensure_docker
ensure_code

if ! command -v paru >/dev/null 2>&1; then
  sudo pacman -S --needed paru
fi

if pacman -Qq github-desktop-bin >/dev/null 2>&1; then
  github_desktop_current="$(
    pacman -Q github-desktop-bin 2>/dev/null |
      awk '{print $2}' |
      normalize_pacman_version
  )"
  github_desktop_candidate="$(
    LC_ALL=C paru -Si github-desktop-bin 2>/dev/null |
      awk -F ': ' '/^Version[[:space:]]*:/ { if (!n++) print $2 }' |
      normalize_pacman_version
  )"

  if [[ -n "$github_desktop_current" && -n "$github_desktop_candidate" ]] &&
    ! is_version_acceptable "$github_desktop_current" "$github_desktop_candidate"; then
    paru -S --needed github-desktop-bin
  fi
elif ! command -v github-desktop >/dev/null 2>&1; then
  paru -S --needed github-desktop-bin
fi

echo "Enabling and starting Docker..."
sudo systemctl enable --now docker.service

if ! id -nG "$USER" | tr ' ' '\n' | grep -Fxq docker; then
  sudo usermod -aG docker "$USER"
  echo "User '$USER' was added to the docker group."
  echo "Log out and back in for the docker group membership to take effect."
fi

echo
echo "Installed program versions:"
git --version 2>/dev/null || echo "git: not available"
javac -version 2>&1 || echo "JDK: not available"
mvn --version 2>/dev/null | head -n 1 || echo "Maven: not available"
docker --version 2>/dev/null || echo "docker: not available"
if command -v docker-compose >/dev/null 2>&1; then
  docker-compose --version 2>/dev/null || echo "docker-compose: not available"
elif command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
  docker compose version 2>/dev/null || echo "docker compose: not available"
else
  echo "Docker Compose: not available"
fi
code --version 2>/dev/null | head -n 1 || echo "Visual Studio Code: not available"
if pacman -Q github-desktop-bin >/dev/null 2>&1; then
  pacman -Q github-desktop-bin
elif command -v github-desktop >/dev/null 2>&1; then
  echo "GitHub Desktop: installed externally"
else
  echo "GitHub Desktop: not available"
fi
if command -v paru >/dev/null 2>&1; then
  paru --version 2>/dev/null | head -n 1 || echo "paru: installed"
else
  echo "paru: not available"
fi
