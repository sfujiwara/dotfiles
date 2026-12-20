#!/bin/bash -e

# https://antigravity.google/download/?os=linux
VERSION=2.42.0-6194469217894400
INSTALL_DIR=/opt/antigravity-app
URL="https://storage.googleapis.com/antigravity-public/antigravity-hub/${VERSION}/linux-x64/Antigravity.tar.gz"

TMP_DIR=$(mktemp -d)
trap 'rm -rf "${TMP_DIR}"' EXIT

curl -fL -o "${TMP_DIR}/antigravity-app.tar.gz" "${URL}"
tar -C "${TMP_DIR}" -xzf "${TMP_DIR}/antigravity-app.tar.gz"

sudo rm -rf "${INSTALL_DIR}"
sudo mv "${TMP_DIR}/Antigravity-x64" "${INSTALL_DIR}"
sudo chown -R root:root "${INSTALL_DIR}"

# Required for the Chromium sandbox on Ubuntu 24.04+.
sudo chmod 4755 "${INSTALL_DIR}/chrome-sandbox"

sudo ln -sf "${INSTALL_DIR}/antigravity-app" /usr/local/bin/antigravity-app

# Extract the icon from app.asar (requires Node.js).
(cd "${TMP_DIR}" && npx -y @electron/asar extract-file "${INSTALL_DIR}/resources/app.asar" icon.png)
sudo install -m 644 "${TMP_DIR}/icon.png" "${INSTALL_DIR}/icon.png"

# Register as a desktop application.
# The file name must match "desktopName" (antigravity-app.desktop) in package.json.
sudo tee /usr/share/applications/antigravity-app.desktop > /dev/null << EOF
[Desktop Entry]
Name=Antigravity
Comment=Agentic desktop application
Exec=${INSTALL_DIR}/antigravity-app %U
Icon=${INSTALL_DIR}/icon.png
Type=Application
Categories=Development;
StartupWMClass=Antigravity
StartupNotify=true
EOF
