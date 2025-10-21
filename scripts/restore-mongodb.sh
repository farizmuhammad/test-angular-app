#!/bin/bash

##############################################
# MongoDB Restore Script
# Usage: bash scripts/restore-mongodb.sh [backup_file]
# Example: bash scripts/restore-mongodb.sh 20250121_120000.tar.gz
##############################################

set -e

# Configuration
MONGODB_USER="testapp_user"
MONGODB_PASS="your_app_password_here"
MONGODB_DB="testdb"
BACKUP_DIR="/var/backups/mongodb"

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "🔄 MongoDB Restore Script"
echo "════════════════════════"

# Check if backup file provided
if [ -z "$1" ]; then
    echo -e "${RED}Error: Please provide backup file${NC}"
    echo ""
    echo "Usage: bash scripts/restore-mongodb.sh [backup_file]"
    echo ""
    echo "Available backups:"
    ls -1 $BACKUP_DIR/*.tar.gz 2>/dev/null | xargs -n1 basename
    exit 1
fi

BACKUP_FILE="$1"
BACKUP_PATH="$BACKUP_DIR/$BACKUP_FILE"

# Check if file exists
if [ ! -f "$BACKUP_PATH" ]; then
    echo -e "${RED}Error: Backup file not found: $BACKUP_PATH${NC}"
    exit 1
fi

# Confirm
echo ""
echo -e "${YELLOW}⚠️  WARNING: This will overwrite the current database!${NC}"
echo "Backup file: $BACKUP_FILE"
read -p "Are you sure? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
    echo "Restore cancelled."
    exit 0
fi

# Extract
echo ""
echo "📦 Extracting backup..."
cd $BACKUP_DIR
tar -xzf $BACKUP_FILE

# Get folder name (without .tar.gz)
FOLDER_NAME="${BACKUP_FILE%.tar.gz}"

# Restore
echo ""
echo "🔄 Restoring database..."
mongorestore \
    --uri="mongodb://$MONGODB_USER:$MONGODB_PASS@localhost:27017/$MONGODB_DB?authSource=$MONGODB_DB" \
    --drop \
    $BACKUP_DIR/$FOLDER_NAME/$MONGODB_DB

# Cleanup
rm -rf $BACKUP_DIR/$FOLDER_NAME

echo ""
echo -e "${GREEN}✓ Database restored successfully!${NC}"
