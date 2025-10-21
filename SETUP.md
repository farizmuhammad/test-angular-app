# Setup Aplikasi Angular dengan MongoDB

## Prasyarat
- Node.js dan npm terinstal
- MongoDB terinstal dan berjalan di localhost:27017

## Cara Setup

### 1. Install Dependencies Backend
```bash
cd server
npm install
```

### 2. Konfigurasi Environment Variables Backend
Copy file `.env.example` menjadi `.env`:
```bash
cp .env.example .env
```

Edit file `.env` sesuai konfigurasi Anda:
```env
PORT=3000
MONGODB_URI=mongodb://localhost:27017
DB_NAME=testdb
COLLECTION_NAME=titles
```

### 3. Install Dependencies Frontend
```bash
cd ..
npm install
```

### 4. Konfigurasi Environment Variables Frontend
Environment files sudah tersedia di `src/environments/`:
- `environment.ts` - Untuk development (localhost)
- `environment.prod.ts` - Untuk production

Edit `environment.ts` jika backend API Anda berjalan di port berbeda:
```typescript
export const environment = {
  production: false,
  apiUrl: 'http://localhost:3000/api' // Sesuaikan port jika berbeda
};
```

Untuk production, edit `environment.prod.ts`:
```typescript
export const environment = {
  production: true,
  apiUrl: 'https://your-domain.com/api' // Ganti dengan URL production
};
```

### 5. Setup MongoDB (Opsional - Untuk Testing)
Jalankan script untuk menambahkan sample data:
```bash
cd server
node seed-data.js
```

Atau buka MongoDB shell dan jalankan manual:
```javascript
use testdb
db.titles.insertMany([
  { title: "Judul Pertama", createdAt: new Date() },
  { title: "Judul Kedua", createdAt: new Date() },
  { title: "Judul Ketiga", createdAt: new Date() }
])
```

### 6. Jalankan Backend Server
```bash
cd server
npm start
```
Server akan berjalan di http://localhost:3000

### 7. Jalankan Angular App (Terminal Baru)
```bash
npm start
```
Aplikasi akan berjalan di http://localhost:4200

## Konfigurasi Environment Variables

### Backend (Node.js/Express)
Konfigurasi backend disimpan dalam file `server/.env`:

```env
# Port server backend
PORT=3000

# MongoDB connection string
MONGODB_URI=mongodb://localhost:27017

# Database name
DB_NAME=testdb

# Collection name
COLLECTION_NAME=titles
```

**Penting:** File `.env` tidak akan di-commit ke git (sudah ada di .gitignore). Gunakan `.env.example` sebagai template.

### Frontend (Angular)
Konfigurasi frontend menggunakan environment files di `src/environments/`:

**Development** (`environment.ts`):
```typescript
export const environment = {
  production: false,
  apiUrl: 'http://localhost:3000/api'
};
```

**Production** (`environment.prod.ts`):
```typescript
export const environment = {
  production: true,
  apiUrl: 'https://your-production-api.com/api'
};
```

File environment akan otomatis diganti saat build production:
- `ng serve` → Menggunakan `environment.ts`
- `ng build --configuration production` → Menggunakan `environment.prod.ts`

## Endpoint API
- GET /api/titles - Mengambil semua judul
- POST /api/titles - Menambah judul baru

## Struktur File yang Dibuat
```
test-app/
├── server/
│   ├── server.js              # Backend API Express
│   ├── package.json           # Dependencies backend
│   ├── .env                   # Environment variables (tidak di-commit)
│   ├── .env.example           # Template environment variables
│   ├── .gitignore             # Git ignore untuk backend
│   ├── seed-data.js           # Script untuk sample data
│   └── test-connection.js     # Script test koneksi MongoDB
├── src/
│   ├── app/
│   │   ├── pages/
│   │   │   └── titles/        # Component halaman judul
│   │   │       ├── titles.component.ts
│   │   │       ├── titles.component.html
│   │   │       └── titles.component.css
│   │   ├── services/
│   │   │   └── title.service.ts  # Service untuk API calls
│   │   ├── app.config.ts      # Updated dengan HttpClient
│   │   └── app.routes.ts      # Updated dengan routing
│   └── environments/
│       ├── environment.ts         # Development config
│       ├── environment.prod.ts    # Production config
│       └── environment.example.ts # Template environment
├── angular.json               # Updated dengan fileReplacements
└── SETUP.md                   # Dokumentasi setup
```
