#!/bin/bash

# SOC Lab Setup Script
# Author: Ndiaga Matar Niang

echo "--- Starting SOC Lab Configuration ---"

# 1. Kernel Parameter for Wazuh/Elasticsearch
echo "[1/4] Configuring kernel parameters..."
sudo sysctl -w vm.max_map_count=262144
echo "vm.max_map_count=262144" | sudo tee -a /etc/sysctl.conf

# 2. Environment File
echo "[2/4] Setting up environment file..."
if [ ! -f .env ]; then
    cp .env.example .env
    echo "Created .env from .env.example. PLEASE EDIT IT with your passwords!"
else
    echo ".env already exists, skipping copy."
fi

# 3. Directory Structure
echo "[3/4] Ensuring directory structure..."
mkdir -p suricata/logs rapport/captures
touch suricata/logs/.gitkeep rapport/captures/.gitkeep

# 4. Docker Check
echo "[4/4] Checking Docker installation..."
if command -v docker &> /dev/null && command -v docker compose &> /dev/null; then
    echo "Docker and Docker Compose are installed."
    echo "You can now run: docker compose up -d"
else
    echo "WARNING: Docker or Docker Compose not found. Please install them first."
fi

echo "--- Setup Complete ---"
