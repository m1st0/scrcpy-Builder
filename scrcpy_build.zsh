#!/usr/bin/env zsh
# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: Copyright (c) 2023-2026 Maulik Mistry
#
# Builds scrcpy and downloads scrcpy-server to send to phone.
#
# Author: Maulik Mistry
# Please share support: https://www.paypal.com/paypalme/m1st0
#                       https://venmo.com/code?user_id=3319592654995456106&created=1753283702

SCRIPT_DIR="${0:A:h}"
source "$SCRIPT_DIR/vendor/tput_shell_colorize/tput_shell_colorize.sh"

# Location for adb executable
ANDROID_SDK_ROOT="${HOME}/my_builds/android-sdk/"

# Local build directory
BUILDDIR="build"

# Extract the server archive and install the matching server binary
extract_server() {
  local archive="$1"
  local dir="$BUILDDIR/server-extract"
  local server

  if ! mkdir -p "$dir"; then
    messenger_end "Failed to create extraction directory: $dir"
    return 1
  fi

  if ! tar -xzf "$archive" -C "$dir"; then
    messenger_end "Failed to extract archive: $archive"
    return 1
  fi

  server=$(find "$dir" -type f -name scrcpy-server -print -quit)

  if [[ -z "$server" ]]; then
    messenger_end "scrcpy-server was not found in the archive."
    return 1
  fi

  if ! sudo install -D -m 0644 "$server" \
    /usr/local/share/scrcpy/scrcpy-server; then
    messenger_end "Failed to install scrcpy-server."
    return 1
  fi
}

if ! mkdir -p "$BUILDDIR"; then
  messenger_end "Failed to create build directory: $BUILDDIR"
  exit 1
fi

if ! meson setup "$BUILDDIR" \
  --buildtype=release \
  --strip \
  -Db_lto=true \
  -Dprebuilt_server=scrcpy-server \
  -Dprefix="/usr/local"; then
  messenger_end "Meson setup failed."
  exit 1
fi

if ! ninja -C "$BUILDDIR"; then
  messenger_end "scrcpy build failed."
  exit 1
fi

if ! sudo ninja -C "$BUILDDIR" install; then
  messenger_end "scrcpy installation failed."
  exit 1
fi

# Require an exact release tag, not a development commit.
if ! tag=$(git describe --tags --exact-match 2>/dev/null); then
  messenger_end "HEAD is not on an exact scrcpy release tag."
  exit 1
fi

archive="scrcpy-linux-x86_64-${tag}.tar.gz"
url="https://github.com/Genymobile/scrcpy/releases/download/${tag}/${archive}"

if ! curl -fL --retry 3 --retry-delay 5 \
  -o "$archive" "$url"; then
  messenger_end "Failed to download scrcpy release: ${tag}"
  exit 1
fi

if ! extract_server "$archive"; then
  exit 1
fi

# Run scrcpy
if [[ ! -x "$BUILDDIR/app/scrcpy" ]]; then
  messenger_end "Built scrcpy executable was not found."
  exit 1
fi

"$BUILDDIR/app/scrcpy"
