#!/bin/bash -e

# https://antigravity.google/download/?os=linux
VERSION=2.10.0-5643617398816768
INSTALL_DIR=/opt/antigravity-ide
URL="https://edgedl.me.gvt1.com/edgedl/release2/j0qc3/antigravity/stable/${VERSION}/linux-x64/Antigravity%20IDE.tar.gz"

TMP_DIR=$(mktemp -d)
trap 'rm -rf "${TMP_DIR}"' EXIT

curl -fL -o "${TMP_DIR}/antigravity-ide.tar.gz" "${URL}"
tar -C "${TMP_DIR}" -xzf "${TMP_DIR}/antigravity-ide.tar.gz"

sudo rm -rf "${INSTALL_DIR}"
sudo mv "${TMP_DIR}/Antigravity IDE" "${INSTALL_DIR}"
sudo chown -R root:root "${INSTALL_DIR}"

# Required for the Chromium sandbox on Ubuntu 24.04+.
sudo chmod 4755 "${INSTALL_DIR}/chrome-sandbox"

sudo ln -sf "${INSTALL_DIR}/bin/antigravity-ide" /usr/local/bin/antigravity-ide

# Register as a desktop application.
sudo tee /usr/share/applications/antigravity-ide.desktop > /dev/null << EOF
[Desktop Entry]
Name=Antigravity IDE
Comment=Agentic development editor
Exec=${INSTALL_DIR}/antigravity-ide %F
Icon=${INSTALL_DIR}/resources/app/resources/linux/code.png
Type=Application
Categories=Development;IDE;TextEditor;
StartupWMClass=Antigravity IDE
StartupNotify=true
EOF
