#!/bin/bash

##############################################
# Auto Deploy Script untuk Test App
# Jalankan di VPS: bash deploy.sh
##############################################

set -e # Exit on error

echo "🚀 Starting deployment..."

# Configuration
APP_DIR="/var/www/test-app"
BACKUP_DIR="/var/backups/test-app"
DATE=$(date +%Y%m%d_%H%M%S)

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Functions
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Step 1: Create backup
echo ""
echo "📦 Step 1: Creating backup..."
mkdir -p $BACKUP_DIR
if [ -d "$APP_DIR/dist" ]; then
    tar -czf $BACKUP_DIR/backup-$DATE.tar.gz $APP_DIR/dist $APP_DIR/server/node_modules 2>/dev/null || true
    print_success "Backup created: $BACKUP_DIR/backup-$DATE.tar.gz"
else
    print_warning "No previous build found, skipping backup"
fi

# Step 2: Pull latest code (if using git)
echo ""
echo "📥 Step 2: Pulling latest code..."
cd $APP_DIR
if [ -d ".git" ]; then
    git pull origin main
    print_success "Code updated from git"
else
    print_warning "Not a git repository, skipping git pull"
fi

# Step 3: Install backend dependencies
echo ""
echo "📦 Step 3: Installing backend dependencies..."
cd $APP_DIR/server
npm install --production
print_success "Backend dependencies installed"

# Step 4: Install frontend dependencies
echo ""
echo "📦 Step 4: Installing frontend dependencies..."
cd $APP_DIR
npm install
print_success "Frontend dependencies installed"

# Step 5: Build Angular
echo ""
echo "🔨 Step 5: Building Angular production..."
npm run build -- --configuration production
print_success "Angular build completed"

# Step 6: Restart PM2
echo ""
echo "🔄 Step 6: Restarting backend with PM2..."
pm2 restart test-app-api || pm2 start ecosystem.config.js
print_success "Backend restarted"

# Step 7: Reload Nginx
echo ""
echo "🔄 Step 7: Reloading Nginx..."
sudo nginx -t && sudo systemctl reload nginx
print_success "Nginx reloaded"

# Step 8: Cleanup old backups (keep last 5)
echo ""
echo "🧹 Step 8: Cleaning up old backups..."
cd $BACKUP_DIR
ls -t | tail -n +6 | xargs -r rm -f
print_success "Old backups cleaned"

# Done
echo ""
echo "═══════════════════════════════════════"
print_success "Deployment completed successfully! 🎉"
echo "═══════════════════════════════════════"
echo ""
echo "📊 Status:"
echo "  • PM2: pm2 status"
echo "  • Logs: pm2 logs test-app-api"
echo "  • Nginx: sudo systemctl status nginx"
echo ""
echo "🌐 Your app should be live at:"
echo "  • http://$(hostname -I | awk '{print $1}')"
echo ""
