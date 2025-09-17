#!/usr/bin/env zsh
# Builds scrcpy and downloads scrcpy-server to send to phone.

# Maulik Mistry <mistry01.com>
# Copyright (c) 2023-2025 Maulik Mistry
#
# Licensed under the Apache 2.0 License. See LICENSE.txt for details.

ANDROID_SDK_ROOT="${HOME}/my_builds/android-sdk/"
BUILDDIR="build"

# Colors
red="\033[0;31m"
yellow="\033[0;33m"
end_text="\033[0m\n"

std_out() {
  printf "${yellow}%s${end_text}" "$1"
}

error_out() {
  printf "${red}%s${end_text}" "$1"
  exit 1
}

# Extract a .tar.gz into its own directory
extract() {
  local file="$1"
  local dir="${file%.*.*}"
  if ! mkdir -p "$dir"; then
    error_out "Failed to create dir: ${dir}"
  fi
  tar -xvzf "$file" -C "$dir"
}

mkdir -p "$BUILDDIR"
meson setup "$BUILDDIR" --buildtype=release --strip -Db_lto=true -Dprebuilt_server=scrcpy-server -Dprefix="/usr/local"
ninja -C "$BUILDDIR" clean
ninja -C "$BUILDDIR"

# Install to /usr/local/bin and /usr/local/share/
# scrcpy-server however never matches version, so further actions are necessary
sudo ninja -C "$BUILDDIR" install

# Obtain scrcpy-server matching version since building it does not yet succeed
tag=$(git describe --tags)
curl -fL --retry 3 --retry-delay 5 \
  -A "Mozilla/5.0 (X11; rv:127.0) Gecko/20100101 Firefox/143.0" \
  -o "scrcpy-linux-x86_64-$tag.tar.gz" \
  "https://github.com/Genymobile/scrcpy/releases/download/$tag/scrcpy-linux-x86_64-$tag.tar.gz"

if [[ -f "scrcpy-linux-x86_64-$tag.tar.gz" ]]; then
  extract "scrcpy-linux-x86_64-$tag.tar.gz"
else
  error_out "The scrcpy-server not found or could not be downloaded."
fi

# Move server into place and link
if [[ -f "scrcpy-linux-x86_64-$tag/scrcpy-linux-x86_64-$tag/scrcpy-server" ]]; then
  sudo cp "scrcpy-linux-x86_64-$tag/scrcpy-linux-x86_64-$tag/scrcpy-server" "/usr/local/share/scrcpy/scrcpy-server"
else
  error_out "The scrcpy-server binary was not found or failed to copy."
fi

# Run scrcpy
./build/app/scrcpy

