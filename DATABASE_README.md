# NightRx Dataset & Database

This package holds the same pharmacy/medicine data that powers the NightRx
website, now as a proper relational database plus flat CSV exports.

## Files

| File                     | What it is                                                          |
|---------------------------|----------------------------------------------------------------------|
| `nightrx.db`               | SQLite database — open directly with any SQLite client, DB Browser for SQLite, or Python's `sqlite3` |
| `nightrx_database.sql`     | Full SQL dump (schema + data) — import into SQLite/MySQL/Postgres with minor tweaks |
| `csv/cities.csv`           | 3 demo locations (Greater Noida, Noida, Delhi) with center coordinates |
| `csv/medicines.csv`        | 22 medicines with category, description, prescription flag, unit, base price |
| `csv/medicine_aliases.csv` | Brand names / common alt-spellings mapped to each medicine |
| `csv/stores.csv`           | 18 pharmacies with location, phone, hours, and a price-factor multiplier |
| `csv/inventory.csv`        | Which store stocks which medicine, its stock status, and computed price |
| `csv/full_dataset.csv`     | Denormalized single-table view (one row per store × medicine) — easiest to open in Excel/Sheets |

## Schema

```
cities
  id, city_key, label, center_lat, center_lng

medicines
  id, slug, label, category, description, rx_required, unit, base_price

medicine_aliases
  id, medicine_id -> medicines.id, alias

stores
  id, city_id -> cities.id, name, address, lat, lng, phone,
  is_24_hours, open_time, close_time, price_factor

inventory
  id, store_id -> stores.id, medicine_id -> medicines.id,
  status ('in_stock' | 'low_stock' | 'out_of_stock'), price
  UNIQUE(store_id, medicine_id)
```

Each store's price for a medicine is `medicines.base_price * stores.price_factor`,
rounded to the nearest ₹5 — the same formula `launch.js` uses on the front end,
so the database and the live demo always agree.

## Example queries

Find every open-right-now store carrying Paracetamol in Noida, cheapest first:

```sql
SELECT s.name, s.address, i.status, i.price
FROM inventory i
JOIN stores s ON s.id = i.store_id
JOIN cities c ON c.id = s.city_id
JOIN medicines m ON m.id = i.medicine_id
WHERE m.slug = 'paracetamol' AND c.city_key = 'noida'
ORDER BY i.price ASC;
```

Look up a medicine by brand name:

```sql
SELECT m.label, m.category, m.rx_required, m.base_price
FROM medicine_aliases ma
JOIN medicines m ON m.id = ma.medicine_id
WHERE ma.alias = 'dolo 650';
```

## Wiring this into the website

Right now `launch.js` holds this same data as hardcoded JavaScript objects, so
the site works instantly with no server. To make it live off this database
instead, you'd stand up a small API (Node/Express, Python/Flask, etc.) that
queries `nightrx.db` and returns JSON, then swap the hardcoded `MEDICINES` /
`CITIES` objects in `launch.js` for `fetch()` calls to that API. Happy to build
that backend next if you want the site reading from a real database live.

## Note

All data here (pharmacy names, addresses, stock, prices) is illustrative —
built for this demo, not sourced from real pharmacies.
