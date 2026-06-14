#!/usr/bin/env bash
set -euo pipefail

APP_ID="io.github.kwran420.TeamsLinuxNative"
APP_NAME="Teams Linux Native"

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bindir="${XDG_BIN_HOME:-$HOME/.local/bin}"
data_home="${XDG_DATA_HOME:-$HOME/.local/share}"
apps_dir="$data_home/applications"
icons_dir="$data_home/icons/hicolor/scalable/apps"
launcher_file="$bindir/teams-linux-native"
main_desktop="$apps_dir/$APP_ID.desktop"
router_desktop="$apps_dir/$APP_ID.Router.desktop"
icon_file="$icons_dir/$APP_ID.svg"

install_fonts=1
install_apt_fonts=0
with_http_router=1
dry_run=0
uninstall=0

usage() {
  cat <<USAGE
Install $APP_NAME for the current user.

Usage:
  ./install.sh
  ./install.sh --no-http-router
  ./install.sh --with-apt-fonts
  ./install.sh --no-fonts
  ./install.sh --dry-run
  ./install.sh --uninstall

The default install makes this app the default HTTP/HTTPS handler so it can send
Teams links to Teams and forward non-Teams links to your saved real browser.
USAGE
}

log() {
  printf '%s\n' "$*"
}

run() {
  if [[ "$dry_run" == "1" ]]; then
    printf 'dry-run:'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

main_desktop_contents() {
  cat <<EOF
[Desktop Entry]
Type=Application
Version=1.5
Name=Teams Linux Native
GenericName=Microsoft Teams for Linux
Comment=Run Microsoft Teams with native Linux integration
Exec=$launcher_file run --profile work
Icon=$APP_ID
Terminal=false
Categories=Network;InstantMessaging;VideoConference;
StartupNotify=true
StartupWMClass=TeamsLinuxNative
Actions=OpenWork;OpenPersonal;OpenGuest;Settings;Doctor;EnableRouter;DisableRouter;

[Desktop Action OpenWork]
Name=Open Work Teams
Exec=$launcher_file launch --profile work

[Desktop Action OpenPersonal]
Name=Open Personal Teams
Exec=$launcher_file launch --profile personal

[Desktop Action OpenGuest]
Name=Open Guest Teams
Exec=$launcher_file launch --profile guest

[Desktop Action Settings]
Name=Settings and Diagnostics
Exec=$launcher_file settings

[Desktop Action Doctor]
Name=Run Doctor
Exec=$launcher_file doctor

[Desktop Action EnableRouter]
Name=Enable Link Routing
Exec=$launcher_file enable-router

[Desktop Action DisableRouter]
Name=Disable Link Routing
Exec=$launcher_file disable-router
EOF
}

router_desktop_contents() {
  cat <<EOF
[Desktop Entry]
Type=Application
Version=1.5
Name=Teams Linux Native Link Router
GenericName=Teams Link Router
Comment=Route Teams links to Teams and forward other links to your browser
Exec=$launcher_file route %U
Icon=$APP_ID
Terminal=false
NoDisplay=true
Categories=Network;
MimeType=x-scheme-handler/msteams;x-scheme-handler/ms-teams;x-scheme-handler/web+msteams;x-scheme-handler/teams;x-scheme-handler/http;x-scheme-handler/https;
EOF
}

install_font_setup() {
  if [[ "$install_fonts" != "1" ]]; then
    log "skipped font setup"
    return 0
  fi

  local font_args=()
  if [[ "$install_apt_fonts" == "1" ]]; then
    font_args+=(--with-apt-compat)
  fi

  if [[ "$dry_run" == "1" ]]; then
    printf 'dry-run:'
    printf ' %q' "$repo_dir/extras/install-fonts.sh" "${font_args[@]}"
    printf '\n'
    return 0
  fi

  if ! "$repo_dir/extras/install-fonts.sh" "${font_args[@]}"; then
    if [[ "$install_apt_fonts" == "1" ]]; then
      return 1
    fi
    log "warning: font setup failed; run ./extras/install-fonts.sh manually"
  fi
}

install_app() {
  run install -d "$bindir" "$apps_dir" "$icons_dir"
  run install -m 0755 "$repo_dir/bin/teams-linux-native" "$launcher_file"
  run install -m 0644 "$repo_dir/assets/teams-linux-native.svg" "$icon_file"

  if [[ "$dry_run" == "1" ]]; then
    log "dry-run: write $main_desktop"
    log "dry-run: write $router_desktop"
  else
    main_desktop_contents >"$main_desktop"
    router_desktop_contents >"$router_desktop"
  fi

  if command -v desktop-file-validate >/dev/null 2>&1 && [[ "$dry_run" != "1" ]]; then
    desktop-file-validate "$main_desktop"
    desktop-file-validate "$router_desktop"
  fi

  if command -v update-desktop-database >/dev/null 2>&1 && [[ "$dry_run" != "1" ]]; then
    update-desktop-database "$apps_dir" >/dev/null 2>&1 || true
  fi

  install_font_setup

  local router_args=()
  if [[ "$with_http_router" == "1" ]]; then
    router_args+=(--with-http-router)
  fi

  if [[ "$dry_run" == "1" ]]; then
    printf 'dry-run:'
    printf ' %q' "$launcher_file" post-install "${router_args[@]}"
    printf '\n'
  else
    "$launcher_file" post-install "${router_args[@]}"
  fi

  log "installed launcher: $launcher_file"
  log "installed app entry: $main_desktop"
  log "installed link router: $router_desktop"
  log "installed icon: $icon_file"
}

uninstall_app() {
  if [[ -x "$launcher_file" && "$dry_run" != "1" ]]; then
    "$launcher_file" pre-uninstall || true
  elif [[ "$dry_run" == "1" ]]; then
    printf 'dry-run:'
    printf ' %q' "$launcher_file" pre-uninstall
    printf '\n'
  fi

  run rm -f "$launcher_file" "$main_desktop" "$router_desktop" "$icon_file"

  if command -v update-desktop-database >/dev/null 2>&1 && [[ "$dry_run" != "1" ]]; then
    update-desktop-database "$apps_dir" >/dev/null 2>&1 || true
  fi
  log "removed installed launcher, desktop entries, and icon"
  log "profile data is left in ${XDG_CONFIG_HOME:-$HOME/.config}/teams-linux-native"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --help|-h)
      usage
      exit 0
      ;;
    --with-http-router)
      with_http_router=1
      shift
      ;;
    --no-http-router)
      with_http_router=0
      shift
      ;;
    --with-apt-fonts)
      install_fonts=1
      install_apt_fonts=1
      shift
      ;;
    --no-fonts)
      install_fonts=0
      shift
      ;;
    --dry-run)
      dry_run=1
      shift
      ;;
    --uninstall)
      uninstall=1
      shift
      ;;
    *)
      printf 'unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ "$uninstall" == "1" ]]; then
  uninstall_app
else
  install_app
fi
