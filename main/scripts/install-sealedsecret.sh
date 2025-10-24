#!/bin/bash
#___________________________________
# TO RUN THE SCRIPT:
# chmod +x install-sealedsecret.sh
# ./install-sealedsecret.sh
#
# CREATES: sealed-secret.yaml
#___________________________________

# Set the version of kubeseal
KUBESEAL_VERSION='0.27.0'
INSTALL_DIR="$HOME/bin"

# Check if kubeseal is already installed
if [ -x "$INSTALL_DIR/kubeseal" ]; then
  echo "kubeseal is already installed in $INSTALL_DIR"
  exit 0
fi

# Create the installation directory if it doesn't exist
mkdir -p "$INSTALL_DIR"

# Download the specified version of kubeseal
curl -OL "https://github.com/bitnami-labs/sealed-secrets/releases/download/v${KUBESEAL_VERSION}/kubeseal-${KUBESEAL_VERSION}-linux-amd64.tar.gz"

# Extract the kubeseal binary from the downloaded tar.gz file
tar -xvzf kubeseal-${KUBESEAL_VERSION}-linux-amd64.tar.gz kubeseal

# Move the kubeseal binary to the installation directory
mv kubeseal "$INSTALL_DIR/kubeseal"

# Clean up the downloaded tar.gz file
rm kubeseal-${KUBESEAL_VERSION}-linux-amd64.tar.gz

# Confirm installation
kubeseal --version

# Add the installation directory to the PATH in .bashrc if it's not already there
if ! grep -q "$INSTALL_DIR" ~/.bashrc; then
  echo "export PATH=\$PATH:$INSTALL_DIR" >> ~/.bashrc
fi

# Set environment variables for Sealed Secrets
if ! grep -q "export SEALED_SECRETS_CONTROLLER_NAME=" ~/.bashrc; then
  echo "export SEALED_SECRETS_CONTROLLER_NAME=sealed-secrets" >> ~/.bashrc
fi

if ! grep -q "export SEALED_SECRETS_CONTROLLER_NAMESPACE=" ~/.bashrc; then
  echo "export SEALED_SECRETS_CONTROLLER_NAMESPACE=sealed-secrets" >> ~/.bashrc
fi

# Refresh the bash session to apply changes
source ~/.bashrc