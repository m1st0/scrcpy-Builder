#!/usr/bin/env zsh
# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: Copyright (c) 2023-2026 Maulik Mistry
#
# Builds scrcpy with the matching prebuilt scrcpy-server.
# Run from the scrcpy source directory, checked out on a release tag.
#
# Author: Maulik Mistry
# Please share support: https://www.paypal.com/paypalme/m1st0
#                       https://venmo.com/code?user_id=3319592654995456106&created=1753283702


SCRIPT_DIR="${0:A:h}"
source "$SCRIPT_DIR/vendor/tput_shell_colorize/tput_shell_colorize.sh"

# Location for adb executable
ANDROID_SDK_ROOT="${HOME}/my_builds/android-sdk/"

BUILDDIR="build"
SERVER_DIR="$PWD/prebuilt-server"

die() {
  messenger_end "$1"
  exit 1
}

# Download and verify the server for a tag, then remove other versions
fetch_server() {
  local tag="$1"
  local name="scrcpy-server-${tag}"
  local base="https://github.com/Genymobile/scrcpy/releases/download/${tag}"
  local file sum

  mkdir -p "$SERVER_DIR" || die "Failed to create $SERVER_DIR"

  if [[ ! -f "$SERVER_DIR/$name" ]]; then
    curl -fL --retry 3 --retry-delay 5 -o "$SERVER_DIR/$name.tmp" "$base/$name" \
      || die "Failed to download $name"

    sum=$(curl -fsSL --retry 3 "$base/SHA256SUMS.txt" \
      | awk -v n="$name" '$2 == n {print $1}')
    [[ -n "$sum" ]] || die "No checksum listed for $name"

    print -r -- "$sum  $SERVER_DIR/$name.tmp" | sha256sum -c - \
      || die "Checksum mismatch for $name"

    mv "$SERVER_DIR/$name.tmp" "$SERVER_DIR/$name" || die "Failed to save $name"
  fi

  local trash
  for file in "$SERVER_DIR"/scrcpy-server-*(N); do
    [[ "${file:t}" == "$name" ]] && continue
    [[ -n "$trash" ]] || trash=$(mktemp -d /tmp/scrcpy-old.XXXXXX) \
      || die "Failed to create a backup directory in /tmp"
    mv -- "$file" "$trash/" || die "Failed to move $file"
    print -r -- "Moved ${file:t} to $trash"
  done
}

# Require an exact release tag, checked before building
tag=$(git describe --tags --exact-match --match 'v*' 2>/dev/null) \
  || die "HEAD is not on an exact scrcpy release tag."

fetch_server "$tag"

setup_args=(
  --buildtype=release
  --strip
  -Db_lto=true
  -Dprebuilt_server="$SERVER_DIR/scrcpy-server-${tag}"
  -Dprefix=/usr/local
)
[[ -f "$BUILDDIR/meson-private/coredata.dat" ]] && setup_args+=(--reconfigure)

meson setup "$BUILDDIR" "${setup_args[@]}" || die "Meson setup failed."
ninja -C "$BUILDDIR" || die "scrcpy build failed."
sudo ninja -C "$BUILDDIR" install || die "scrcpy installation failed."

/usr/local/bin/scrcpy
