#!/bin/bash

##############################################
# MongoDB Backup Script
# Usage: bash scripts/backup-mongodb.sh
##############################################

set -e

# Configuration - Edit sesuai dengan setup Anda
MONGODB_USER="testapp_user"
MONGODB_PASS="your_app_password_here"
MONGODB_DB="testdb"
BACKUP_DIR="/var/backups/mongodb"
RETENTION_DAYS=7

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "🗄️  MongoDB Backup Script"
echo "════════════════════════"

# Create backup directory
mkdir -p $BACKUP_DIR

# Date stamp
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_PATH="$BACKUP_DIR/$DATE"

# Backup
echo ""
echo "📦 Creating backup..."
mongodump \
    --uri="mongodb://$MONGODB_USER:$MONGODB_PASS@localhost:27017/$MONGODB_DB?authSource=$MONGODB_DB" \
    --out=$BACKUP_PATH

# Compress
echo ""
echo "🗜️  Compressing backup..."
cd $BACKUP_DIR
tar -czf "$DATE.tar.gz" $DATE
rm -rf $DATE

# Size
BACKUP_SIZE=$(du -h "$DATE.tar.gz" | cut -f1)
echo -e "${GREEN}✓ Backup created: $DATE.tar.gz ($BACKUP_SIZE)${NC}"

# Cleanup old backups
echo ""
echo "🧹 Cleaning up old backups (keeping last $RETENTION_DAYS days)..."
find $BACKUP_DIR -name "*.tar.gz" -type f -mtime +$RETENTION_DAYS -delete

# List backups
echo ""
echo "📋 Available backups:"
ls -lh $BACKUP_DIR/*.tar.gz 2>/dev/null | awk '{print "   "$9" ("$5")"}'

echo ""
echo -e "${GREEN}✓ Backup completed successfully!${NC}"
