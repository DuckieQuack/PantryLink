# PantryLink

**PantryLink** is a community food rescue network and hierarchical inventory map connecting **churches, food pantries, private 3rd-party commercial donors, volunteer drivers, and local residents** in one unified platform.

🌐 **Live Interactive Map:** [http://duckiequack.github.io/PantryLink/]([https://github.io](http://duckiequack.github.io/PantryLink/))


---

## Core Architecture

PantryLink combines a **Hierarchical Lineage Model** (Regional Hubs → Main Church Pantries → Satellite Drop-Boxes) with a real-time **Chain-of-Custody Ledger** for commercial food rescues and resident deliveries.

### Four-Role Ecosystem
* **Churches & Food Pantries:** Manage multi-tier parent/child inventory, broadcast urgent needs, and coordinate stock balancing across satellite closets.
* **Private 3rd-Party Donors (Grocers, Bakeries, Farms):** Post time-sensitive surplus food drops with pickup windows and automated tax-receipt tracking.
* **Volunteer Drivers:** Claim open 3rd-party rescue pickups and fulfill masked neighborhood deliveries.
* **Residents:** Browse live local pantry hours and available stock, reserve anonymous QR pickup passes, or request home delivery.

---

## Repository Structure

```text
PantryLink/
├── index.html                  # Interactive Leaflet map & role-switcher web app
└── database/
    ├── 01_schema.sql           # PostgreSQL + PostGIS tables & lineage structure
    ├── 02_seed_data.sql        # Sample Binghamton hubs, churches, 3rd-party donors & stock
    └── 03_rls_policies.sql     # Supabase Row-Level Security (RLS) privacy policies
```

---

## Quick Setup (Supabase + GitHub Pages)

1. **Database:** Create a free project on [Supabase](https://supabase.com) and run `01_schema.sql`, `02_seed_data.sql`, and `03_rls_policies.sql` in the **SQL Editor**.
2. **Connect Frontend:** Paste your Supabase `SUPABASE_URL` and `SUPABASE_ANON_KEY` into `index.html`.
3. **Host:** Enable **GitHub Pages** from the `main` branch (`/ (root)`).
