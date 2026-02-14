# Cloud Hotel Sync — Product Requirements Document (PRD)

**Product Name:** Cloud Hotel Sync (Cloud PMS + CRS)  
**Version:** 1.0.0  
**Last Updated:** 2026-02-14  
**Author:** Cloud Hotel Sync Team  
**Status:** Production Implementation  

---

## 1. Executive Summary

**Cloud Hotel Sync** is a modern, cloud-native Property Management System (PMS) with an integrated Central Reservation System (CRS) designed for small-to-medium hotels, resorts, and hospitality chains. Built on **React 18**, **TypeScript**, **Vite**, and **Supabase** (PostgreSQL + real-time subscriptions), the platform delivers a fully web-based, mobile-responsive interface accessible from any device with a browser.

Unlike legacy desktop PMS systems, Cloud Hotel Sync embraces the cloud-first paradigm with:
- **Multi-property management** via a centralized CRS
- **Real-time OTA integration** (Booking.com, Expedia) for rate parity and availability sync
- **USALI-compliant General Ledger** with double-entry accounting
- **Role-based access control** (9 roles) with audit logging
- **Zero infrastructure management** — fully deployed on Render.com + Supabase

The system covers the full hotel operations lifecycle: reservations, front desk, POS, housekeeping, night audit, accounting, city ledger, inventory, and reporting — all within a unified web application.

---

## 2. Problem Statement

Modern hospitality properties face several critical challenges:

### Legacy Desktop PMS Limitations
- **No remote access** — staff cannot manage reservations or view reports from home/mobile
- **Single-property silos** — properties with multiple locations cannot share inventory or cross-sell
- **Manual OTA updates** — staff waste hours updating rates/availability on Booking.com, Expedia, etc.
- **No central reservations** — chains cannot route bookings across properties

### Cloud-Only SaaS Gaps
- **Expensive per-seat pricing** with aggressive upsells for basic features
- **Limited customization** and vendor lock-in
- **Poor offline experience** — total downtime during internet outages
- **Data privacy concerns** — guest PII stored on third-party clouds

### Disconnected Workflows
- **Separate tools** for PMS, POS, accounting, and channel management
- **Manual reconciliation** between systems causes errors and delays
- **No unified guest profile** across departments

**Cloud Hotel Sync solves these** by delivering a unified, cloud-native platform with offline-resilient design (via Supabase local caching), OTA integrations, and a CRS for multi-property operations — all at a predictable cost with full data ownership.

---

## 3. Target Users

| Persona | Role(s) | Description |
|---------|---------|-------------|
| **Property Owner / GM** | `admin`, `manager` | Oversees all operations, views reports, manages staff, configures system |
| **Front Desk Agent** | `frontdesk` | Handles check-in/out, reservations, guest inquiries, processes payments |
| **Night Auditor** | `auditor` | Runs nightly close, reconciles revenue, generates reports, reviews discrepancies |
| **POS Cashier / Barman** | `cashier`, `barman` | Processes restaurant/bar orders, handles payments, manages tabs |
| **POS Manager** | `posmanager` | Manages menu, inventory, pricing, POS configuration |
| **Housekeeping Staff** | `housekeeping` | Updates room status, views assignments, reports maintenance issues |
| **Supervisor** | `supervisor` | Elevated access across modules, monitors operations |
| **Maintenance Staff** | `maintenance` | Manages work orders, equipment tracking |(not yet implemented)
| **CRS Manager** | `admin` | Manages multi-property inventory, cross-sells, rate strategies |

---

## 4. Product Goals & Success Metrics

### 4.1 Goals
1. **Cloud-first with offline resilience** — Web-based UI with Supabase real-time sync and offline caching
2. **OTA integration** — Two-way sync with Booking.com and Expedia for rates, availability, and reservations
3. **CRS for multi-property** — Central reservation dashboard for property chains
4. **USALI-compliant accounting** — 60+ GL accounts, double-entry bookkeeping, automated posting
5. **Mobile-responsive** — Full functionality on tablets and smartphones
6. **Security & compliance** — AES-256 encryption for guest IDs, PCI-compliant tokenization for credit cards, RLS on all tables

### 4.2 Success Metrics
| Metric | Target |
|--------|--------|
| Page load time (Lighthouse Performance) | >90 |
| Mobile responsiveness score | >90 |
| OTA reservation sync latency | <30 seconds |
| Night Audit completion time | <2 minutes |
| System uptime (Render.com SLA) | 99.9% |
| Session timeout (security) | 30 minutes idle |

---

## 5. System Architecture

### 5.1 Technology Stack

| Layer | Technology |
|-------|-----------|
| **Frontend** | React 18, TypeScript, Vite, Tailwind CSS, shadcn/ui (Radix primitives) |
| **State Management** | TanStack React Query (server state), React Context (local state) |
| **Database** | Supabase (PostgreSQL 15) with Row Level Security (RLS) |
| **Real-time** | Supabase Realtime (WebSocket subscriptions for live updates) |
| **Authentication** | Supabase Auth (email/password, session management, role-based access) |
| **Forms** | React Hook Form + Zod validation |
| **Charts** | Recharts |
| **OTA Integration** | Booking.com XML API, Expedia Connectivity API (webhooks + polling) |
| **Email** | SendGrid (booking confirmations, password resets, invoices) |
| **Deployment** | Render.com (Web Service) + Supabase Cloud |
| **Monitoring** | Sentry (error tracking), Render.com Metrics (uptime) |
| **Testing** | Vitest, Testing Library, Playwright (E2E) |

### 5.2 Architecture Overview

```mermaid
graph TD
    A[Browser Client] -->|HTTPS| B[Render.com Web Service]
    B --> C[React 18 SPA]
    C -->|Supabase Client| D[Supabase PostgreSQL]
    C -->|Realtime WebSocket| E[Supabase Realtime]
    C -->|Auth| F[Supabase Auth]
    B -->|Webhooks| G[OTA APIs]
    G -->|Booking.com| H[Booking.com XML API]
    G -->|Expedia| I[Expedia Connectivity API]
    D -->|RLS Policies| J[Row Level Security]
    D -->|Triggers| K[GL Auto-Posting]
    B -->|SendGrid API| L[Email Service]
    
    style A fill:#e1f5ff
    style D fill:#ffecb3
    style G fill:#c8e6c9
```

### 5.3 Database Schema (Key Tables)

| Module | Tables |
|--------|--------|
| **Core** | `hotels`, `rooms`, `guests`, `reservations` |
| **Folios & Billing** | `folios`, `folio_items`, `payments` |
| **Housekeeping** | `housekeeping_tasks` |
| **Authentication** | `app_users`, `user_sessions`, `access_logs`, `login_attempts` |
| **General Ledger** | `gl_accounts`, `gl_journal_entries`, `gl_journal_lines`, `gl_code_mappings`, `accounting_periods`, `budgets` |
| **Expenses** | `vendors`, `expenses`, `expense_attachments` |
| **City Ledger** | `city_ledger_accounts`, `city_ledger_transactions` |
| **Inventory** | `suppliers`, `inventory_items`, `inventory_movements` |
| **Configuration** | `taxes`, `breakfast_packages`, `package_seasonal_rates` |
| **Reconciliation** | `reconciliation_logs`, `variance_journal_entries` |
| **OTA** | `ota_channels`, `ota_reservations`, `rate_parity_logs` |
| **Audit** | `activity_log` |

**Total: 35+ tables**, all with Row Level Security (RLS) policies enforcing role-based access.

---

## 6. Functional Requirements

### 6.1 Authentication & User Management

#### 6.1.1 User Login
- Email/password authentication via Supabase Auth
- Account lockout after 5 failed attempts (15-minute timeout)
- Session timeout after 30 minutes of inactivity
- Force password change on first login (for default admin user)

#### 6.1.2 Role-Based Access Control (RBAC)
| Role | Permissions |
|------|-------------|
| `admin` | Full system access (create users, configure GL, manage OTA, access all modules) |
| `manager` | Manage operations (approve expenses, run reports, manage reservations, access accounting) |
| `supervisor` | Monitor operations (view reports, manage staff schedules, limited config access) |
| `frontdesk` | Reservations, check-in/out, guest profiles, folio management |
| `auditor` | Night audit, reconciliation, GL viewing, reports (read-only accounting) |
| `posmanager` | POS configuration, menu management, inventory, POS reports |
| `cashier` | POS sales, payment processing |
| `barman` | POS sales (bar only), payment processing |
| `housekeeping` | Room status updates, task management |

#### 6.1.3 Access Logging
- All user actions logged to `access_logs` table with timestamp, IP, user agent
- Login attempts tracked in `login_attempts` (success/failure, reason)

---

### 6.2 Reservations & Front Desk

#### 6.2.1 Reservation Management
- Create/edit/cancel reservations
- Guest search by name, email, phone, passport
- Room assignment (auto-suggest available rooms by type)
- Rate plans: BAR, Corporate, OTA rates
- Breakfast packages: RO, BB, HB, FB, DBB, AI
- Multi-night bookings with rate breakdown
- Group reservations (link multiple reservations)

#### 6.2.2 Check-In / Check-Out
- Quick check-in with ID scan (manual entry for MVP)
- Deposit collection (cash/card)
- Room key assignment (manual for MVP, future: integrate key card systems)
- Folio creation with auto-posting of room charges
- Check-out with folio settlement (cash, card, city ledger transfer)
- Late checkout charges (auto-calculated based on policy)

#### 6.2.3 Guest Profiles
- Name, contact info, passport/ID details (encrypted at rest)
- Preferences (smoking, bed type, floor, special requests)
- Guest history (previous stays, total spend, loyalty points - future)
- Blacklist flag (with reason)

---

### 6.3 Guest Folios & Billing

#### 6.3.1 Folio Management
- Auto-create folio on check-in
- Add charges: Room, F&B, Services, Misc
- Apply discounts (% or fixed amount)
- Tax calculation (VAT, Service Charge) — configurable as inclusive/exclusive
- Split folio to multiple payers (future)
- Transfer balance to City Ledger

#### 6.3.2 Payments
- Payment methods: Cash, Credit Card, City Ledger
- Partial payments supported
- Credit card tokenization via Stripe (future - for PCI compliance)
- Receipt generation (PDF - future)

#### 6.3.3 GL Integration
- Folio charges auto-post to GL using `gl_code_mappings`
  - Room charge → GL code 4110 (Room Sales)
  - POS food → GL code 4210 (Food Revenue - Restaurant)
  - Cash payment → GL code 1010 (Cash)
  - Credit card → GL code 2050 (Credit Card Payable)

---

### 6.4 Housekeeping

#### 6.4.1 Room Status Management
- Status tracking: Clean, Dirty, Inspected, Out of Order, Occupied
- Real-time status updates via Supabase Realtime
- Assignment of tasks to housekeeping staff
- Task completion tracking

#### 6.4.2 Housekeeping Dashboard
- Room list with current status
- Today's departures (priority cleaning)
- Today's arrivals (target ready time)
- Out of order rooms (maintenance alerts)

---

### 6.5 Point of Sale (POS)

#### 6.5.1 Sales Processing
- Menu item selection (categories: Food, Beverage, Dessert, etc.)
- Quantity, modifiers (e.g., "No ice", "Extra cheese")
- Order types: Dine-in, Takeaway, Room Service
- Post to guest folio (search by room/guest name)
- Direct payment (cash/card)

#### 6.5.2 Inventory Deduction
- Auto-deduct inventory on POS sale (based on recipe/BoM)
- Low stock alerts when quantity < `min_level`

#### 6.5.3 POS Reports
- Daily sales summary (by outlet, cashier)
- Void/discount tracking
- Shift handover report

---

### 6.6 General Ledger & Accounting

#### 6.6.1 Chart of Accounts (USALI-Aligned)
- 60+ pre-configured GL accounts:
  - **Assets** (1000-1999): Cash, AR, City Ledger, Inventory, Fixed Assets
  - **Liabilities** (2000-2999): AP, Accrued Salaries, Guest Deposits, Credit Card Payable
  - **Equity** (3000-3999): Owner's Capital, Retained Earnings
  - **Revenue** (4000-4999): Room Sales, F&B Revenue, Other Revenue
  - **Expenses** (5000-9999): Rooms Dept, F&B Dept, Admin, Marketing, Energy, Fixed Charges

#### 6.6.2 Journal Entries
- Manual journal entries (standard, adjusting, closing)
- Double-entry validation (debits = credits)
- Entry status: Draft, Posted, Voided
- Posting updates GL account balances
- Voiding reverses GL balances (with audit trail)

#### 6.6.3 Auto-Posting
- Folio charges, payments, and POS sales auto-create journal entries using `gl_code_mappings`
- Expense approval auto-posts: Debit Expense account, Credit Accounts Payable

#### 6.6.4 Accounting Periods
- Monthly/quarterly periods with status: Open, Closing, Closed, Locked
- Prevent posting to closed periods

#### 6.6.5 Budgets
- Set budgets per GL account, period, department
- Budget vs. actuals reporting

---

### 6.7 Expenses & Vendor Management

#### 6.7.1 Vendor Profiles
- Name, contact, payment terms (Net 30, Net 60), tax ID
- Vendor types: Supplier, Contractor, Utility, Service

#### 6.7.2 Expense Tracking
- Create expense with vendor, amount, category, invoice number, due date
- Attach receipts (Base64-encoded images/PDFs stored in `expense_attachments`)
- Approval workflow: Pending → Approved → Posted (or Rejected)
- On approval, auto-create GL journal entry: Debit Expense, Credit AP

---

### 6.8 City Ledger (Accounts Receivable)

#### 6.8.1 City Ledger Accounts
- Types: Corporate, Travel Agent, Credit Card Company, Banquet/Event, Direct Bill
- Credit limit, payment terms, billing cycle
- Current balance tracking

#### 6.8.2 Transactions
- Transfer folio balance to city ledger (on check-out)
- Record payments from corporate clients
- Generate invoices (future: PDF export via SendGrid)
- Aging reports (30/60/90 days overdue)

---

### 6.9 Inventory Management

#### 6.9.1 Inventory Items
- SKU, name, category (Food, Beverage, Supplies, Amenities)
- Unit (kg, liter, piece, box), cost price, quantity
- Min/max/reorder levels
- Supplier assignment

#### 6.9.2 Inventory Movements
- Types: Receipt, Issue, Adjustment, Waste, Transfer
- Auto-update quantity on movement
- Prevent negative inventory (validation in DB function)

#### 6.9.3 Low Stock Alerts
- Dashboard widget showing items below `min_level`
- Email alerts (future)

---

### 6.10 Tax Configuration & Breakfast Packages

#### 6.10.1 Taxes
- Configurable tax types: VAT, Service Charge, Sales Tax, Tourism Tax
- Applicability: All, Accommodation, POS, Services
- Inclusive vs. Exclusive (price includes tax or tax added on top)
- Default: VAT 10%, Service Charge 12%

#### 6.10.2 Breakfast Packages
- Pre-defined packages: RO, BB, HB, FB, DBB, AI
- Pricing: Base price, adult price, child price
- Seasonal rate multipliers (e.g., high season = 1.5x)

---

### 6.11 Reconciliation & Night Audit

#### 6.11.1 Daily Reconciliation
- Business date selection
- Expected vs. actual cash count
- Folio total, shift total, cash total
- Variance detection (threshold: $50)
- Variance auto-creates GL adjustment: Cash Over/Short (GL code 6090)

#### 6.11.2 Night Audit Process
1. Review daily sales (folios, POS, payments)
2. Run reconciliation
3. Auto-post room charges for next day
4. Close accounting period if end of month
5. Generate night audit report (revenue, occupancy, ADR, RevPAR)

---

### 6.12 Central Reservation System (CRS)

#### 6.12.1 Multi-Property Dashboard
- View inventory across all properties
- Cross-sell recommendations (e.g., if Property A is full, suggest Property B)
- Rate parity monitoring (compare rates across OTAs and direct bookings)

#### 6.12.2 OTA Integration (Booking.com, Expedia)

**Two-Way Sync:**
- **Push to OTA:** Update rates, availability, restrictions (min stay, closed dates)
- **Pull from OTA:** Receive new reservations via webhooks, update local database

**Rate Parity Monitor:**
- Compare rates across channels
- Alert if OTA rate < direct booking rate (prevent rate parity violations)

**Webhook Receivers:**
- `/api/webhooks/booking-com` — Receive new reservations from Booking.com
- `/api/webhooks/expedia` — Receive new reservations from Expedia

**Polling Fallback:**
- If webhooks fail, poll OTA APIs every 5 minutes for new reservations

---

### 6.13 Reports & Analytics

#### 6.13.1 Operational Reports
- Daily sales summary
- Occupancy report (by room type, date range)
- Revenue report (by department: Rooms, F&B, Other)
- Guest list (in-house, arrivals, departures)
- Housekeeping status report

#### 6.13.2 Financial Reports
- Profit & Loss (P&L) statement
- Balance Sheet
- Trial Balance
- General Ledger report (by account, date range)
- Budget vs. Actuals
- Aging report (City Ledger)

#### 6.13.3 Analytics Dashboard
- Key metrics: ADR, RevPAR, Occupancy %
- Charts: Revenue trend, room type distribution, payment method breakdown
- OTA vs. Direct booking ratio

---

## 7. Non-Functional Requirements

### 7.1 Performance
- **Page load time:** <2 seconds (Lighthouse Performance >90)
- **API response time:** <500ms for 95th percentile
- **Database queries:** <100ms for 95th percentile (indexed properly)
- **Real-time sync latency:** <1 second (Supabase Realtime)

### 7.2 Security
- **Authentication:** Supabase Auth with email/password, bcrypt hashing
- **Session management:** 30-minute idle timeout, JWT tokens
- **Data encryption:**
  - Guest ID documents: AES-256 at rest (via Supabase pgcrypto)
  - Credit card data: Tokenized via Stripe (future), never stored raw
- **Row Level Security (RLS):** All tables enforce role-based policies
- **Input validation:** Zod schemas on frontend, server-side validation in Supabase functions
- **Rate limiting:** Login endpoint (5 attempts per 15 min), webhook endpoints (100 req/min)
- **HTTPS only:** Enforce TLS 1.3 on Render.com deployment

### 7.3 Reliability
- **Uptime:** 99.9% SLA (Render.com + Supabase Cloud)
- **Backups:** Daily automated backups of Supabase database
- **Disaster recovery:** Point-in-time recovery (PITR) enabled on Supabase
- **Error tracking:** Sentry integration for real-time error monitoring

### 7.4 Scalability
- **Concurrent users:** Support 50+ simultaneous users per property
- **Database size:** Handle 10,000+ reservations per property per year
- **Multi-property:** Support 10+ properties per CRS account

### 7.5 Usability
- **Mobile-responsive:** Full functionality on tablets (iPad, Android), limited on smartphones
- **Dark mode:** Optional dark theme (future)
- **Accessibility:** WCAG 2.1 AA compliance (keyboard navigation, screen reader support)

---

## 8. User Interface (UI) Structure

### 8.1 Layout
- **Header:** Logo, property selector (multi-property), user menu (logout, settings)
- **Sidebar:** Module navigation (collapsible on mobile)
- **Main Content Area:** Active module view
- **Toasts:** Top-right corner for notifications (success, error, info)

### 8.2 Modules
| Module | Route | Access Roles |
|--------|-------|--------------|
| **Dashboard** | `/` | All |
| **Reservations** | `/reservations` | frontdesk, manager, admin |
| **Rooms** | `/rooms` | frontdesk, housekeeping, manager, admin |
| **Guests** | `/guests` | frontdesk, manager, admin |
| **Folios** | `/folios` | frontdesk, manager, admin, auditor |
| **Housekeeping** | `/housekeeping` | housekeeping, supervisor, manager, admin |
| **POS** | `/pos` | cashier, barman, posmanager, admin |
| **CRS Command Center** | `/crs` | admin, manager |
| **Channel Manager** | `/channels` | admin, manager |
| **Reports** | `/reports` | auditor, manager, admin |
| **Night Audit** | `/night-audit` | auditor, admin |
| **Rate Manager** | `/rates` | manager, admin |
| **General Ledger** | `/gl` | auditor, manager, admin |
| **Expenses** | `/expenses` | manager, admin |
| **City Ledger** | `/city-ledger` | auditor, manager, admin |
| **Inventory** | `/inventory` | posmanager, manager, admin |
| **Reconciliation** | `/reconciliation` | auditor, admin |
| **Settings** | `/settings` | admin |
| **User Management** | `/users` | admin |

---

## 9. Integration Points

### 9.1 OTA APIs
| OTA | API Type | Endpoints |
|-----|----------|-----------|
| **Booking.com** | XML API | Availability, Rates, Restrictions, Reservations |
| **Expedia** | Connectivity API | Availability, Rates, Booking Retrieval |

### 9.2 Email Service (SendGrid)
- Booking confirmations
- Password reset emails
- Invoice delivery (future)

### 9.3 Payment Gateway (Future)
- Stripe for credit card tokenization (PCI compliance)

---

## 10. Release Versioning & Roadmap

### 10.1 Version 1.0.0 (MVP — 4-5 Weeks)
- [x] Database migrations (Auth, GL, Expenses, City Ledger, Inventory, Tax, Reconciliation)
- [ ] Authentication UI (login, signup, password reset)
- [ ] User Management module
- [ ] General Ledger module (Journal Entries, Chart of Accounts)
- [ ] Expenses module (with approval workflow)
- [ ] City Ledger module
- [ ] Inventory module
- [ ] Reconciliation module
- [ ] Tax & Package configuration UI
- [ ] OTA integration (Booking.com, Expedia) — 2-way sync
- [ ] Deploy to Render.com
- [ ] E2E testing (Playwright)

### 10.2 Version 1.1.0 (Post-MVP — 2 Weeks)
- [ ] Advanced folio features (split payments, split folios)
- [ ] PDF export for invoices/receipts
- [ ] Email notifications (SendGrid)
- [ ] Dashboard analytics (charts, KPIs)

### 10.3 Version 1.2.0 (Future)
- [ ] Guest portal (self-service check-in/out, booking management)
- [ ] Mobile app (React Native)
- [ ] Stripe payment gateway integration
- [ ] Loyalty program

---

## 11. Risks & Mitigations

| Risk | Impact | Probability | Mitigation |
|------|--------|-------------|------------|
| OTA API rate limits hit | High | Medium | Implement exponential backoff, caching, webhook-first design |
| Supabase downtime | High | Low | Use Supabase Pro tier (99.9% SLA), enable PITR, daily backups |
| Complex GL logic introduces bugs | Medium | Medium | Comprehensive unit tests for posting/voiding, double-entry validation |
| User adoption resistance (cloud vs desktop) | Medium | Medium | Train staff, highlight benefits (remote access, OTA sync), provide demo |
| Data privacy concerns (guest PII in cloud) | High | Low | Encrypt sensitive fields (AES-256), comply with GDPR/CCPA, RLS policies |

---

## 12. Glossary

| Term | Definition |
|------|------------|
| **ADR** | Average Daily Rate — Revenue per occupied room |
| **CRS** | Central Reservation System — Multi-property inventory management |
| **GL** | General Ledger — Core accounting system with Chart of Accounts |
| **OTA** | Online Travel Agency (e.g., Booking.com, Expedia) |
| **RLS** | Row Level Security — PostgreSQL feature to enforce access control |
| **RevPAR** | Revenue Per Available Room — Total room revenue / total rooms |
| **USALI** | Uniform System of Accounts for the Lodging Industry — Hotel accounting standard |
| **City Ledger** | Accounts receivable for corporate/travel agent billings |
| **Folio** | Guest bill/account tracking charges and payments |

---

## 13. Appendix

### 13.1 Environment Variables
```bash
VITE_SUPABASE_URL=https://lqpmrmdrejjhwvugefem.supabase.co
VITE_SUPABASE_ANON_KEY=<anon_key>
VITE_SENTRY_DSN=<sentry_dsn>
VITE_SENDGRID_API_KEY=<sendgrid_key>
VITE_STRIPE_PUBLIC_KEY=<stripe_key>
```

### 13.2 Deployment Checklist
- [ ] Update environment variables on Render.com
- [ ] Run database migrations on Supabase
- [ ] Enable RLS policies on all tables
- [ ] Setup Sentry project for error tracking
- [ ] Configure SendGrid sender domain
- [ ] Setup Render.com health check endpoint (`/api/health`)
- [ ] Enable HTTPS redirect on Render.com
- [ ] Setup custom domain (if applicable)

---

**End of PRD**
