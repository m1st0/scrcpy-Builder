<!--
SPDX-FileCopyrightText: Copyright (c) 2023–2026 Maulik Mistry
SPDX-License-Identifier: Apache-2.0
-->
# scrcpy Build and Server Fetch Script

This script builds [scrcpy](https://github.com/Genymobile/scrcpy) from source 
using Meson and Ninja, then downloads the matching `scrcpy-server` binary to 
ensure compatibility with your phone. It automates the otherwise error-prone 
process of compiling and fetching the correct server version.

Please share support:  
- [PayPal](https://www.paypal.com/paypalme/m1st0)  
- [Venmo](https://venmo.com/code?user_id=3319592654995456106&created=1753280522)

© 2023–2026 Maulik Mistry

This project is licensed under the Apache License 2.0 contained in the included 
[LICENSE.txt](LICENSE.txt) file.

## Purpose

The official build system does not always produce a working `scrcpy-server`. 
This script ensures that:  
- scrcpy is built locally with optimizations (`LTO`, `strip`)  
- the correct `scrcpy-server` binary is downloaded to match the version tag  
- the binary is installed in `/usr/local/bin` with its server placed under 
  `/usr/local/share/scrcpy/`  

## Setup and Use

1. Clone this repo and make scripts executable:

    ```zsh
    git clone --recurse-submodules https://github.com/m1st0/scrcpy-Builder scrcpy_android_mirror_over_adb
    cd ugu
    ```

    If the project was already cloned without its submodules:

    ```zsh
    git submodule update --init --recursive
    ```

2. Make the desired scripts executable:

    ```zsh
    chmod +x scrcpy_build.zsh
    chmod +x scrcpy_run.zsh
    ```

3. Clone [scrcpy](https://github.com/Genymobile/scrcpy) and symlink or place 
   the build script in that directory.

4. Run the desired script to build or run scrcpy after building it.

    ```zsh
    ./scrcpy_build.zsh
    ```

    ```zsh
    ./scrcpy_run.zsh
    ```

# Notes

- Requires working Meson, Ninja, Git, and an Android SDK for adb.
- Installs to `/usr/local/bin` and `/usr/local/share/scrcpy` .
- The script will try to automatically fetch and install the correct 
  scrcpy-server. 
- On success, `scrcpy` will be launched directly after the build output.
