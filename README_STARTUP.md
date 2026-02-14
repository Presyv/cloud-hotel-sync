# Cloud Hotel Sync - Quick Startup Guide

## 🚀 Easiest Way to Start

Simply **double-click** this file:
```
start-cloud-hotel.bat
```

This will:
1. ✅ Check if dependencies are installed (if not, install them)
2. ✅ Start the development server on port 3000
3. ✅ Auto-open your browser to the application

---

## 🌐 Accessing the Application

Once the server starts, open your browser to:
- **http://localhost:3000/**

### Default Login Credentials
```
Email:    admin@cloudhotel.com
Password: admin123
```

---

## ⚙️ Manual Commands (Alternative)

If you prefer to run commands manually:

### Install Dependencies (First Time)
```bash
npm install
```

### Start Development Server
```bash
npm run dev
```

### Stop the Server
Press `Ctrl + C` in the terminal

---

## 📊 Before Using the Application

### Apply Database Migrations to Supabase

The application requires 14 database migrations to be applied:

1. Go to **Supabase Dashboard** → **SQL Editor**
2. Run each migration file in order:
   - `V8__auth_tables.sql` through `V21__payments_folios.sql`
   - `seed_gl_data.sql`
   - `seed_pos_data.sql`

All files are in: `supabase/migrations/`

See `QUICK_START.md` in the brain folder for detailed instructions.

---

## 🔧 Troubleshooting

### Port Already in Use?
The script will automatically try the next available port if 3000 is occupied.

### npm install Fails?
Try these commands:
```bash
npm config set registry https://registry.npmjs.org/
npm cache clean --force
npm install --legacy-peer-deps
```

### Application Won't Load?
1. Check browser console (F12) for errors
2. Make sure Supabase migrations are applied
3. Verify `.env` file has correct Supabase credentials

---

## 📁 Project Structure

```
cloud-hotel-sync/
├── start-cloud-hotel.bat    ← Double-click this to start
├── src/                      ← Application source code
├── supabase/migrations/      ← Database migrations (V8-V21)
├── public/                   ← Static assets
└── vite.config.ts           ← Dev server config (port 3000)
```

---

## ✅ What's Included

- **73+ Database Tables** (V8-V21 migrations)
- **12+ PMS Modules** (Reservations, Rooms, Guests, POS, etc.)
- **Authentication System** (Login, User Management)
- **General Ledger** (USALI Chart of Accounts)
- **OTA Integration** (UI ready, APIs to be connected)
- **Reports & Analytics**
- **Night Audit**
- **Inventory Management**
- **City Ledger**

---

**🎉 Happy Hoteliering!**
