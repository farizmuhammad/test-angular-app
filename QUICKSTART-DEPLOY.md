# Quick Start - VPS Deployment

Panduan cepat untuk deploy aplikasi ke VPS dalam waktu singkat.

## Prerequisites

- VPS Ubuntu 20.04+ dengan SSH access
- Domain (optional, untuk SSL)

---

## Option 1: Automated Setup (Recommended)

### Step 1: Upload Files ke VPS
```bash
# Di komputer lokal
scp -r /path/to/test-app user@your-vps-ip:/var/www/
```

### Step 2: Run Setup Script
```bash
# SSH ke VPS
ssh user@your-vps-ip

# Masuk ke directory
cd /var/www/test-app

# Jalankan setup script
bash scripts/setup-vps.sh
```

### Step 3: Configure MongoDB
```bash
# Buat MongoDB user
mongosh

# Di MongoDB shell:
use admin
db.createUser({
  user: "admin",
  pwd: "STRONG_PASSWORD_HERE",
  roles: [ { role: "userAdminAnyDatabase", db: "admin" } ]
})

use testdb
db.createUser({
  user: "testapp_user",
  pwd: "APP_PASSWORD_HERE",
  roles: [ { role: "readWrite", db: "testdb" } ]
})
exit

# Enable authentication
sudo nano /etc/mongod.conf
# Uncomment: security.authorization: enabled

sudo systemctl restart mongod
```

### Step 4: Configure Environment
```bash
cd /var/www/test-app/server
cp .env.example .env
nano .env

# Edit:
PORT=3000
MONGODB_URI=mongodb://testapp_user:APP_PASSWORD_HERE@localhost:27017/testdb?authSource=testdb
DB_NAME=testdb
COLLECTION_NAME=titles
NODE_ENV=production
```

### Step 5: Update Frontend Environment
```bash
cd /var/www/test-app
nano src/environments/environment.prod.ts

# Edit apiUrl dengan domain/IP Anda:
apiUrl: 'http://YOUR_DOMAIN_OR_IP/api'
```

### Step 6: Add Sample Data
```bash
cd /var/www/test-app/server
node seed-data.js
```

### Step 7: Configure Nginx
```bash
# Copy config
sudo cp /var/www/test-app/nginx.conf.example /etc/nginx/sites-available/test-app

# Edit config
sudo nano /etc/nginx/sites-available/test-app
# Ganti: server_name yourdomain.com; (atau gunakan _)

# Enable site
sudo ln -s /etc/nginx/sites-available/test-app /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

### Step 8: Deploy Application
```bash
cd /var/www/test-app

# Make scripts executable
chmod +x deploy.sh
chmod +x scripts/*.sh

# Deploy
./deploy.sh
```

### Step 9: Verify
```bash
# Check PM2
pm2 status
pm2 logs test-app-api

# Check Nginx
sudo systemctl status nginx

# Access app
curl http://localhost/api/titles
```

**Done!** Akses aplikasi di browser: `http://your-vps-ip`

---

## Option 2: Manual Setup

### 1. Install Dependencies
```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Node.js
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs

# MongoDB
curl -fsSL https://www.mongodb.org/static/pgp/server-7.0.asc | \
   sudo gpg -o /usr/share/keyrings/mongodb-server-7.0.gpg --dearmor
echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/7.0 multiverse" | \
   sudo tee /etc/apt/sources.list.d/mongodb-org-7.0.list
sudo apt update && sudo apt install -y mongodb-org
sudo systemctl start mongod && sudo systemctl enable mongod

# Nginx
sudo apt install -y nginx
sudo systemctl start nginx && sudo systemctl enable nginx

# PM2
sudo npm install -g pm2
```

### 2. Setup Application
```bash
# Create directory
sudo mkdir -p /var/www/test-app
sudo chown -R $USER:$USER /var/www/test-app

# Upload files (dari komputer lokal)
scp -r /path/to/test-app user@vps-ip:/var/www/

# Install backend
cd /var/www/test-app/server
npm install --production

# Configure .env
cp .env.example .env
nano .env  # Edit dengan konfigurasi Anda

# Install frontend & build
cd /var/www/test-app
npm install
npm run build -- --configuration production
```

### 3. Start Backend
```bash
cd /var/www/test-app
pm2 start ecosystem.config.js
pm2 save
```

### 4. Configure Nginx
```bash
sudo nano /etc/nginx/sites-available/test-app

# Paste config dari nginx.conf.example
# Enable site
sudo ln -s /etc/nginx/sites-available/test-app /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

### 5. Setup Firewall
```bash
sudo ufw allow OpenSSH
sudo ufw allow 'Nginx Full'
sudo ufw enable
```

---

## Quick Commands

### Update/Redeploy
```bash
cd /var/www/test-app && ./deploy.sh
```

### View Logs
```bash
pm2 logs test-app-api
```

### Restart Backend
```bash
pm2 restart test-app-api
```

### Backup Database
```bash
bash scripts/backup-mongodb.sh
```

### Restore Database
```bash
bash scripts/restore-mongodb.sh BACKUP_FILE.tar.gz
```

---

## Setup SSL/HTTPS (Optional)

```bash
# Install Certbot
sudo apt install -y certbot python3-certbot-nginx

# Get certificate
sudo certbot --nginx -d yourdomain.com -d www.yourdomain.com

# Test auto-renewal
sudo certbot renew --dry-run
```

After SSL:
1. Update `src/environments/environment.prod.ts` → change `http` to `https`
2. Rebuild: `npm run build -- --configuration production`

---

## Troubleshooting

**Backend tidak jalan:**
```bash
pm2 status
pm2 logs test-app-api
```

**Nginx error:**
```bash
sudo nginx -t
sudo tail -f /var/log/nginx/error.log
```

**MongoDB connection error:**
```bash
sudo systemctl status mongod
sudo tail -f /var/log/mongodb/mongod.log
```

---

## Support

Lihat dokumentasi lengkap di `DEPLOYMENT.md`
