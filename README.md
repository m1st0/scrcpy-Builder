# scrcpy Build and Server Fetch Script

This script builds [scrcpy](https://github.com/Genymobile/scrcpy) from source using Meson and Ninja, then downloads the matching `scrcpy-server` binary to ensure compatibility with your phone. It automates the otherwise error-prone process of compiling and fetching the correct server version.

If you find this project useful and would like to support its development, consider donating via PayPal or Venmo:  
- [PayPal](https://www.paypal.com/paypalme/m1st0)  
- [Venmo](https://venmo.com/code?user_id=3319592654995456106&created=1753280522)  

© 2023–2025 Maulik Mistry

This project is licensed under the Apache License 2.0.  
See the [LICENSE.txt](LICENSE.txt) file for full license text.

## Purpose

The official build system does not always produce a working `scrcpy-server`. This script ensures that:  
- scrcpy is built locally with optimizations (`LTO`, `strip`)  
- the correct `scrcpy-server` binary is downloaded to match the version tag  
- the binary is installed in `/usr/local/bin` with its server placed under `/usr/local/share/scrcpy/`  

## Install and Run

1. Clone scrcpy and place this script in the project directory.  
2. Make the script executable:

   ```bash
   chmod +x build-scrcpy.zsh

3. Run the script

	```bash
	./build-scrcpy.zsh

4. The script will automatically fetch and install the correct scrcpy-server.
5. On success, scrcpy will be launched directly from the build output.

# Notes

- Requires Meson, Ninja, Git, and a working Android SDK.
- Installs to /usr/local/bin and /usr/local/share/.
- If the server download fails, scrcpy will not function properly until corrected.

