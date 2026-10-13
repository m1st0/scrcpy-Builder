#!/usr/bin/env zsh
# SPDX-License-Identifier: Apache-2.0
# SPDX-FileCopyrightText: Copyright (c) 2023-2026 Maulik Mistry
#
# Runs scrcpy.
#
# Author: Maulik Mistry
# Please share support: https://www.paypal.com/paypalme/m1st0
#                       https://venmo.com/code?user_id=3319592654995456106&created=1753283702


SCRIPT_DIR="${0:A:h}"
source "$SCRIPT_DIR/vendor/tput_shell_colorize/tput_shell_colorize.sh"

# Required executables
for cmd in adb scrcpy; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    messenger_end "Required executable not found: $cmd"
    exit 1
  fi
done

# Required scrcpy server
SCRCPY_SERVER_PATH="/usr/local/share/scrcpy/scrcpy-server"

if [[ ! -f "$SCRCPY_SERVER_PATH" ]]; then
  messenger_end "scrcpy-server not found: $SCRCPY_SERVER_PATH"
  exit 1
fi

# Run scrcpy
scrcpy \
  --stay-awake \
  --always-on-top \
  --disable-screensaver \
  --audio-buffer 100 \
  -S -t -K

