#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

export HOME="$tmp_dir/home"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_DATA_HOME="$HOME/.local/share"
mkdir -p "$HOME"

python3 -m py_compile "$repo_dir/bin/teams-linux-native"
bash -n "$repo_dir/install.sh"
bash -n "$repo_dir/extras/install-fonts.sh"

"$repo_dir/install.sh" --no-fonts >/tmp/teams-linux-native-install.log

main_desktop="$XDG_DATA_HOME/applications/io.github.kwran420.TeamsLinuxNative.desktop"
router_desktop="$XDG_DATA_HOME/applications/io.github.kwran420.TeamsLinuxNative.Router.desktop"
test -x "$HOME/.local/bin/teams-linux-native"
test -f "$main_desktop"
test -f "$router_desktop"
test -f "$XDG_DATA_HOME/icons/hicolor/scalable/apps/io.github.kwran420.TeamsLinuxNative.svg"
grep -q '^Exec=.*teams-linux-native run --profile work$' "$main_desktop"

if command -v desktop-file-validate >/dev/null 2>&1; then
  desktop-file-validate "$main_desktop"
  desktop-file-validate "$router_desktop"
fi

"$repo_dir/bin/teams-linux-native" classify 'https://teams.cloud.microsoft/l/meetup-join/test' | grep -q 'teams profile=work'
"$repo_dir/bin/teams-linux-native" classify 'https://teams.live.com/v2/' | grep -q 'teams profile=personal'
"$repo_dir/bin/teams-linux-native" classify 'https://example.com/' | grep -q 'external'
"$repo_dir/bin/teams-linux-native" print-command --profile guest | grep -q -- '--user-data-dir=.*profiles/guest'
"$repo_dir/bin/teams-linux-native" run --dry-run --profile work | grep -q '^bootstrap: enable HTTP/HTTPS Teams link routing'
"$repo_dir/bin/teams-linux-native" route --dry-run 'https://teams.microsoft.com/l/meetup-join/test' | grep -q '^teams:work:'

echo "smoke tests passed"
