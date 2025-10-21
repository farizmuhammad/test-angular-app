# Deployment Guide - VPS Production

Panduan lengkap untuk deploy aplikasi Angular + Node.js + MongoDB ke VPS.

## Prasyarat

- VPS dengan Ubuntu 20.04 atau lebih baru
- Domain yang sudah diarahkan ke IP VPS (opsional, untuk SSL)
- SSH access ke VPS
- Minimum 1GB RAM, 20GB storage

## Arsitektur Deployment

```
Internet
   ↓
Nginx (Port 80/443) → Reverse Proxy
   ↓
   ├─→ Angular (Static Files)
   └─→ Node.js API (Port 3000)
          ↓
       MongoDB (Port 27017, local only)
```

---

## Part 1: Persiapan VPS

### 1.1 Update System
```bash
sudo apt update && sudo apt upgrade -y
```

### 1.2 Install Node.js (v20.x LTS)
```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt install -y nodejs
node --version
npm --version
```

### 1.3 Install MongoDB
```bash
# Import MongoDB public key
curl -fsSL https://www.mongodb.org/static/pgp/server-7.0.asc | \
   sudo gpg -o /usr/share/keyrings/mongodb-server-7.0.gpg --dearmor

# Add MongoDB repository
echo "deb [ arch=amd64,arm64 signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg ] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/7.0 multiverse" | \
   sudo tee /etc/apt/sources.list.d/mongodb-org-7.0.list

# Install MongoDB
sudo apt update
sudo apt install -y mongodb-org

# Start MongoDB
sudo systemctl start mongod
sudo systemctl enable mongod
sudo systemctl status mongod
```

### 1.4 Install Nginx
```bash
sudo apt install -y nginx
sudo systemctl start nginx
sudo systemctl enable nginx
```

### 1.5 Install PM2 (Process Manager)
```bash
sudo npm install -g pm2
pm2 startup systemd
```

### 1.6 Install Git
```bash
sudo apt install -y git
```

---

## Part 2: Setup MongoDB Security

### 2.1 Create MongoDB Admin User
```bash
mongosh
```

Di MongoDB shell:
```javascript
use admin
db.createUser({
  user: "admin",
  pwd: "your_strong_password_here",
  roles: [ { role: "userAdminAnyDatabase", db: "admin" } ]
})

use testdb
db.createUser({
  user: "testapp_user",
  pwd: "your_app_password_here",
  roles: [ { role: "readWrite", db: "testdb" } ]
})

exit
```

### 2.2 Enable MongoDB Authentication
```bash
sudo nano /etc/mongod.conf
```

Uncomment dan edit bagian security:
```yaml
security:
  authorization: enabled
```

Restart MongoDB:
```bash
sudo systemctl restart mongod
```

### 2.3 Test Connection
```bash
mongosh -u testapp_user -p your_app_password_here --authenticationDatabase testdb
```

---

## Part 3: Upload & Setup Aplikasi

### 3.1 Create App Directory
```bash
sudo mkdir -p /var/www/test-app
sudo chown -R $USER:$USER /var/www/test-app
cd /var/www/test-app
```

### 3.2 Upload Files
**Opsi A: Via Git**
```bash
git clone https://github.com/your-username/test-app.git .
```

**Opsi B: Via SCP (dari komputer lokal)**
```bash
# Jalankan di komputer lokal
scp -r /path/to/test-app user@your-vps-ip:/var/www/test-app
```

### 3.3 Setup Backend
```bash
cd /var/www/test-app/server
npm install --production

# Copy dan edit .env
cp .env.example .env
nano .env
```

Edit `.env` untuk production:
```env
PORT=3000
MONGODB_URI=mongodb://testapp_user:your_app_password_here@localhost:27017/testdb?authSource=testdb
DB_NAME=testdb
COLLECTION_NAME=titles
NODE_ENV=production
```

### 3.4 Seed Data (Opsional)
```bash
node seed-data.js
```

### 3.5 Test Backend
```bash
node server.js
# Ctrl+C untuk stop
```

---

## Part 4: Setup Frontend (Angular)

### 4.1 Update Environment Production
```bash
cd /var/www/test-app
nano src/environments/environment.prod.ts
```

Edit dengan domain/IP Anda:
```typescript
export const environment = {
  production: true,
  apiUrl: 'https://yourdomain.com/api' // atau http://your-vps-ip/api
};
```

### 4.2 Install Dependencies & Build
```bash
cd /var/www/test-app
npm install
npm run build -- --configuration production
```

Build output akan ada di `dist/test-app/browser/`

---

## Part 5: Setup PM2 untuk Backend

### 5.1 Start Backend with PM2
```bash
cd /var/www/test-app/server
pm2 start server.js --name test-app-api
pm2 save
```

### 5.2 Monitoring
```bash
pm2 status
pm2 logs test-app-api
pm2 monit
```

### 5.3 Auto Restart on Changes
```bash
pm2 restart test-app-api
```

---

## Part 6: Setup Nginx

### 6.1 Create Nginx Configuration
```bash
sudo nano /etc/nginx/sites-available/test-app
```

Paste konfigurasi berikut:
```nginx
server {
    listen 80;
    server_name yourdomain.com www.yourdomain.com; # Ganti dengan domain Anda
    # atau gunakan: server_name _; # untuk accept semua domain/IP

    # Root directory untuk Angular build
    root /var/www/test-app/dist/test-app/browser;
    index index.html;

    # Gzip compression
    gzip on;
    gzip_types text/plain text/css application/json application/javascript text/xml application/xml application/xml+rss text/javascript;

    # Angular routing
    location / {
        try_files $uri $uri/ /index.html;
    }

    # API proxy ke backend Node.js
    location /api {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }

    # Cache static files
    location ~* \.(jpg|jpeg|png|gif|ico|css|js|woff|woff2|ttf|svg)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
```

### 6.2 Enable Site
```bash
sudo ln -s /etc/nginx/sites-available/test-app /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

### 6.3 Setup Firewall
```bash
sudo ufw allow 'Nginx Full'
sudo ufw allow OpenSSH
sudo ufw enable
sudo ufw status
```

---

## Part 7: Setup SSL/HTTPS dengan Let's Encrypt (Opsional)

### 7.1 Install Certbot
```bash
sudo apt install -y certbot python3-certbot-nginx
```

### 7.2 Obtain SSL Certificate
```bash
sudo certbot --nginx -d yourdomain.com -d www.yourdomain.com
```

Follow the prompts:
- Email address untuk renewal notices
- Agree to terms
- Pilih redirect HTTP ke HTTPS (recommended)

### 7.3 Test Auto-renewal
```bash
sudo certbot renew --dry-run
```

Certificate akan auto-renew setiap 90 hari.

### 7.4 Update Environment Angular (jika pakai HTTPS)
```bash
nano /var/www/test-app/src/environments/environment.prod.ts
```

```typescript
export const environment = {
  production: true,
  apiUrl: 'https://yourdomain.com/api' // Pastikan pakai https
};
```

Rebuild Angular:
```bash
cd /var/www/test-app
npm run build -- --configuration production
```

---

## Part 8: Maintenance & Monitoring

### 8.1 Update Aplikasi
```bash
cd /var/www/test-app

# Pull changes (jika pakai git)
git pull

# Backend
cd server
npm install --production
pm2 restart test-app-api

# Frontend
cd ..
npm install
npm run build -- --configuration production
```

### 8.2 Monitoring PM2
```bash
pm2 logs test-app-api --lines 100
pm2 monit
```

### 8.3 Monitoring Nginx
```bash
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log
```

### 8.4 Monitoring MongoDB
```bash
mongosh -u admin -p --authenticationDatabase admin
# Di shell:
use testdb
db.stats()
db.titles.stats()
```

### 8.5 System Resources
```bash
htop
df -h
free -h
```

---

## Part 9: Backup Strategy

### 9.1 MongoDB Backup
```bash
# Create backup directory
sudo mkdir -p /var/backups/mongodb

# Backup script
mongodump --uri="mongodb://testapp_user:your_app_password_here@localhost:27017/testdb?authSource=testdb" --out=/var/backups/mongodb/$(date +%Y%m%d)
```

### 9.2 Automated Daily Backup (Cron)
```bash
sudo nano /etc/cron.daily/mongodb-backup
```

Paste script:
```bash
#!/bin/bash
BACKUP_DIR="/var/backups/mongodb"
DATE=$(date +%Y%m%d)
mongodump --uri="mongodb://testapp_user:your_app_password_here@localhost:27017/testdb?authSource=testdb" --out=$BACKUP_DIR/$DATE
# Delete backups older than 7 days
find $BACKUP_DIR -type d -mtime +7 -exec rm -rf {} \;
```

Make executable:
```bash
sudo chmod +x /etc/cron.daily/mongodb-backup
```

### 9.3 Application Backup
```bash
tar -czf /var/backups/test-app-$(date +%Y%m%d).tar.gz /var/www/test-app
```

---

## Part 10: Troubleshooting

### 10.1 Backend tidak bisa connect ke MongoDB
```bash
# Check MongoDB status
sudo systemctl status mongod

# Check logs
sudo tail -f /var/log/mongodb/mongod.log

# Test connection
mongosh -u testapp_user -p --authenticationDatabase testdb
```

### 10.2 Nginx 502 Bad Gateway
```bash
# Check PM2 status
pm2 status
pm2 logs test-app-api

# Restart backend
pm2 restart test-app-api

# Check Nginx error log
sudo tail -f /var/log/nginx/error.log
```

### 10.3 Angular tidak load/404
```bash
# Check Nginx config
sudo nginx -t

# Check file permissions
ls -la /var/www/test-app/dist/test-app/browser

# Rebuild Angular
cd /var/www/test-app
npm run build -- --configuration production
```

### 10.4 CORS Issues
Edit `server/server.js`, tambahkan CORS config:
```javascript
const cors = require('cors');
app.use(cors({
  origin: 'https://yourdomain.com', // Domain frontend
  credentials: true
}));
```

---

## Checklist Deployment

- [ ] VPS siap (Ubuntu, SSH access)
- [ ] Node.js terinstall
- [ ] MongoDB terinstall & secured
- [ ] Nginx terinstall
- [ ] PM2 terinstall
- [ ] MongoDB user created
- [ ] Aplikasi di upload ke `/var/www/test-app`
- [ ] Backend `.env` configured
- [ ] Backend running dengan PM2
- [ ] Frontend environment.prod.ts updated
- [ ] Frontend build production
- [ ] Nginx configured & restarted
- [ ] Firewall configured
- [ ] SSL/HTTPS setup (jika pakai domain)
- [ ] Backup strategy implemented
- [ ] Monitoring setup

---

## URLs Production

Setelah deployment:
- **Frontend**: http://yourdomain.com atau http://your-vps-ip
- **API**: http://yourdomain.com/api atau http://your-vps-ip/api
- **Test API**: http://yourdomain.com/api/titles

---

## Support & Issues

Jika ada masalah, check:
1. PM2 logs: `pm2 logs test-app-api`
2. Nginx logs: `sudo tail -f /var/log/nginx/error.log`
3. MongoDB logs: `sudo tail -f /var/log/mongodb/mongod.log`
4. System resources: `htop`, `df -h`, `free -h`
