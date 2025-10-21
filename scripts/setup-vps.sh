#!/bin/bash

##############################################
# VPS Initial Setup Script
# Run this on fresh VPS (Ubuntu 20.04+)
# Usage: bash scripts/setup-vps.sh
##############################################

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}"
echo "════════════════════════════════════"
echo "  Test App VPS Setup Script"
echo "════════════════════════════════════"
echo -e "${NC}"

# Update system
echo ""
echo "📦 Step 1: Updating system..."
sudo apt update && sudo apt upgrade -y
echo -e "${GREEN}✓ System updated${NC}"

# Install Node.js
echo ""
echo "📦 Step 2: Installing Node.js 20.x..."
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
echo -e "${GREEN}✓ Node.js $(node --version) installed${NC}"

# Install MongoDB
echo ""
echo "📦 Step 3: Installing MongoDB..."
curl -fsSL https://www.mongodb.org/static/pgp/server-7.0.asc | \
   sudo gpg -o /usr/share/keyrings/mongodb-server-7.0.gpg --dearmor

echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/7.0 multiverse" | \
   sudo tee /etc/apt/sources.list.d/mongodb-org-7.0.list

sudo apt update
sudo apt install -y mongodb-org

sudo systemctl start mongod
sudo systemctl enable mongod
echo -e "${GREEN}✓ MongoDB installed and started${NC}"

# Install Nginx
echo ""
echo "📦 Step 4: Installing Nginx..."
sudo apt install -y nginx
sudo systemctl start nginx
sudo systemctl enable nginx
echo -e "${GREEN}✓ Nginx installed and started${NC}"

# Install PM2
echo ""
echo "📦 Step 5: Installing PM2..."
sudo npm install -g pm2
pm2 startup systemd -u $USER --hp /home/$USER
echo -e "${GREEN}✓ PM2 installed${NC}"

# Install Git
echo ""
echo "📦 Step 6: Installing Git..."
sudo apt install -y git
echo -e "${GREEN}✓ Git installed${NC}"

# Create app directory
echo ""
echo "📁 Step 7: Creating app directory..."
sudo mkdir -p /var/www/test-app
sudo chown -R $USER:$USER /var/www/test-app
echo -e "${GREEN}✓ App directory created: /var/www/test-app${NC}"

# Create logs directory
echo ""
echo "📁 Step 8: Creating logs directory..."
mkdir -p /var/www/test-app/logs
echo -e "${GREEN}✓ Logs directory created${NC}"

# Create backup directory
echo ""
echo "📁 Step 9: Creating backup directory..."
sudo mkdir -p /var/backups/mongodb
sudo mkdir -p /var/backups/test-app
sudo chown -R $USER:$USER /var/backups/test-app
echo -e "${GREEN}✓ Backup directories created${NC}"

# Setup firewall
echo ""
echo "🔥 Step 10: Setting up firewall..."
sudo ufw allow OpenSSH
sudo ufw allow 'Nginx Full'
echo "y" | sudo ufw enable
echo -e "${GREEN}✓ Firewall configured${NC}"

# Summary
echo ""
echo -e "${BLUE}════════════════════════════════════${NC}"
echo -e "${GREEN}✓ VPS Setup Completed!${NC}"
echo -e "${BLUE}════════════════════════════════════${NC}"
echo ""
echo "📋 Installed:"
echo "   • Node.js: $(node --version)"
echo "   • npm: $(npm --version)"
echo "   • MongoDB: $(mongod --version | head -n1)"
echo "   • Nginx: $(nginx -v 2>&1)"
echo "   • PM2: $(pm2 --version)"
echo ""
echo "📁 Directories:"
echo "   • App: /var/www/test-app"
echo "   • Logs: /var/www/test-app/logs"
echo "   • Backups: /var/backups/mongodb"
echo ""
echo "🔐 Next steps:"
echo "   1. Setup MongoDB authentication (see DEPLOYMENT.md Part 2)"
echo "   2. Upload your application files"
echo "   3. Configure .env files"
echo "   4. Run deploy.sh"
echo ""
