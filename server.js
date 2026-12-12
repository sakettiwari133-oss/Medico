const express = require('express');
const sqlite3 = require('sqlite3');
const { open } = require('sqlite');
const path = require('path');
const fs = require('fs');

const app = express();
const PORT = process.env.PORT || 3000;
const DB_PATH = path.join(__dirname, 'nightrx.db');

app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

let db;

// Connect to SQLite Database
async function initDb() {
  db = await open({
    filename: DB_PATH,
    driver: sqlite3.Database
  });
  console.log('Connected to NightRx SQLite database.');
}

// Haversine formula to compute distance in km
function haversine(lat1, lng1, lat2, lng2) {
  const R = 6371; // km
  const dLat = (lat2 - lat1) * Math.PI / 180;
  const dLng = (lng2 - lng1) * Math.PI / 180;
  const a = Math.sin(dLat / 2) ** 2 + Math.cos(lat1 * Math.PI / 180) * Math.cos(lat2 * Math.PI / 180) * Math.sin(dLng / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

// Convert "HH:MM" to minutes from midnight
function toMinutes(hhmm) {
  if (!hhmm) return 0;
  const [h, m] = hhmm.split(':').map(Number);
  return h * 60 + m;
}

// Check if store is open
function isStoreOpen(store, clientMinutes) {
  if (store.is_24_hours === 1) return true;
  if (!store.open_time || !store.close_time) return false;
  const open = toMinutes(store.open_time);
  const close = toMinutes(store.close_time);
  if (close <= open) { // wraps past midnight
    return clientMinutes >= open || clientMinutes < close;
  }
  return clientMinutes >= open && clientMinutes < close;
}

// --- API Endpoints ---

// 1. Get all cities
app.get('/api/cities', async (req, res) => {
  try {
    const rows = await db.all('SELECT city_key, label, center_lat, center_lng FROM cities');
    const cities = rows.map(r => ({
      key: r.city_key,
      label: r.label,
      center: { lat: r.center_lat, lng: r.center_lng }
    }));
    res.json(cities);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// 2. Get all medicines
app.get('/api/medicines', async (req, res) => {
  try {
    const rows = await db.all('SELECT slug, label, category, description, rx_required, unit, base_price FROM medicines');
    const medicines = rows.map(r => ({
      slug: r.slug,
      label: r.label,
      category: r.category,
      desc: r.description,
      rx: r.rx_required === 1,
      unit: r.unit,
      basePrice: r.base_price
    }));
    res.json(medicines);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// 3. Search endpoint
app.get('/api/search', async (req, res) => {
  try {
    const query = req.query.query ? req.query.query.trim().toLowerCase() : '';
    const cityKey = req.query.city ? req.query.city.trim().toLowerCase() : '';
    const latOverride = req.query.lat ? parseFloat(req.query.lat) : null;
    const lngOverride = req.query.lng ? parseFloat(req.query.lng) : null;
    const timeMode = req.query.timeMode || 'now';
    let clientMinutes = parseInt(req.query.clientMinutes);

    if (!query || !cityKey) {
      return res.status(400).json({ error: 'Missing query or city parameter' });
    }

    // Match medicine by slug, label, or brand aliases (exact match first)
    let med = await db.get(`
      SELECT DISTINCT m.*
      FROM medicines m
      LEFT JOIN medicine_aliases ma ON ma.medicine_id = m.id
      WHERE LOWER(m.label) = ? 
         OR LOWER(m.slug) = ? 
         OR LOWER(ma.alias) = ?
    `, [query, query, query]);

    // If no exact match, try substring match
    if (!med) {
      med = await db.get(`
        SELECT DISTINCT m.*
        FROM medicines m
        LEFT JOIN medicine_aliases ma ON ma.medicine_id = m.id
        WHERE LOWER(m.label) LIKE ? 
           OR LOWER(m.slug) LIKE ? 
           OR LOWER(ma.alias) LIKE ?
        LIMIT 1
      `, [`%${query}%`, `%${query}%`, `%${query}%`]);
    }

    if (!med) {
      return res.json({ medicine: null, results: [], alternatives: [] });
    }

    // Find the city coordinates
    const city = await db.get('SELECT * FROM cities WHERE LOWER(city_key) = ?', [cityKey]);
    if (!city) {
      return res.status(404).json({ error: 'City not found' });
    }

    const userLat = latOverride !== null ? latOverride : city.center_lat;
    const userLng = lngOverride !== null ? lngOverride : city.center_lng;

    // Fetch stores stocking this medicine
    const stores = await db.all(`
      SELECT 
        s.id,
        s.name,
        s.address AS addr,
        s.lat,
        s.lng,
        s.phone,
        s.is_24_hours,
        s.open_time,
        s.close_time,
        s.price_factor,
        inv.status AS stockStatus,
        inv.price
      FROM stores s
      JOIN inventory inv ON inv.store_id = s.id
      WHERE s.city_id = ? AND inv.medicine_id = ?
    `, [city.id, med.id]);

    // Parse time minutes
    if (isNaN(clientMinutes)) {
      const d = new Date();
      clientMinutes = d.getHours() * 60 + d.getMinutes();
    }
    if (timeMode === '0300') clientMinutes = 180;
    else if (timeMode === '0900') clientMinutes = 540;
    else if (timeMode === '2130') clientMinutes = 1290;

    // Build matched results
    let results = stores.map(s => {
      const distance = haversine(userLat, userLng, s.lat, s.lng);
      const open = isStoreOpen(s, clientMinutes);

      // Closes soon check (within 60 mins)
      let closesSoon = false;
      let timeRemaining = null;
      if (s.is_24_hours !== 1 && open && s.close_time) {
        const closeMin = toMinutes(s.close_time);
        let diff = closeMin - clientMinutes;
        if (diff < 0) diff += 1440; // wraps past midnight
        if (diff <= 60) {
          closesSoon = true;
          timeRemaining = diff;
        }
      }

      return {
        storeId: s.id,
        name: s.name,
        addr: s.addr,
        lat: s.lat,
        lng: s.lng,
        phone: s.phone,
        hours: {
          is24: s.is_24_hours === 1,
          open: s.open_time,
          close: s.close_time
        },
        distance,
        open,
        closesSoon,
        timeRemaining,
        stockStatus: s.stockStatus,
        price: s.price
      };
    });

    // Apply filter parameters
    const onlyOpen = req.query.onlyOpen === 'true';
    const onlyStock = req.query.onlyStock === 'true';

    if (onlyOpen) {
      results = results.filter(r => r.open);
    }
    if (onlyStock) {
      results = results.filter(r => r.stockStatus !== 'out_of_stock');
    }

    // Apply sorting
    const sort = req.query.sort || 'relevance';
    if (sort === 'price') {
      results.sort((a, b) => a.price - b.price);
    } else if (sort === 'distance') {
      results.sort((a, b) => a.distance - b.distance);
    } else { // relevance: open first, then nearest
      results.sort((a, b) => {
        if (a.open !== b.open) return a.open ? -1 : 1;
        return a.distance - b.distance;
      });
    }

    // Fetch alternatives in the same category that are available
    const alts = await db.all(`
      SELECT m.slug, m.label, m.category,
             (SELECT COUNT(*) FROM inventory inv WHERE inv.medicine_id = m.id AND inv.status != 'out_of_stock') AS availableCount
      FROM medicines m
      WHERE m.category = ? AND m.id != ?
    `, [med.category, med.id]);

    const alternatives = alts.filter(a => a.availableCount > 0);

    res.json({
      medicine: {
        id: med.id,
        slug: med.slug,
        label: med.label,
        category: med.category,
        desc: med.description,
        rx: med.rx_required === 1,
        unit: med.unit,
        basePrice: med.base_price
      },
      results,
      alternatives
    });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// 4. Update Price in Database
app.post('/api/inventory/update-price', async (req, res) => {
  try {
    const { storeId, medicineId, price } = req.body;
    if (storeId === undefined || medicineId === undefined || price === undefined) {
      return res.status(400).json({ error: 'Missing storeId, medicineId, or price' });
    }
    const numPrice = parseFloat(price);
    if (isNaN(numPrice) || numPrice < 0) {
      return res.status(400).json({ error: 'Price must be a positive number' });
    }

    // Update the inventory table
    const result = await db.run(`
      UPDATE inventory
      SET price = ?
      WHERE store_id = ? AND medicine_id = ?
    `, [numPrice, storeId, medicineId]);

    if (result.changes === 0) {
      return res.status(404).json({ error: 'Inventory record not found' });
    }

    res.json({ success: true, updatedPrice: numPrice });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});


// --- Download Endpoints ---

// 1. Download CSV
app.get('/api/download/csv', async (req, res) => {
  try {
    const rows = await db.all(`
      SELECT 
        c.label AS city,
        s.name AS store,
        s.address AS address,
        s.lat,
        s.lng,
        s.phone,
        CASE WHEN s.is_24_hours = 1 THEN '24 hours' ELSE s.open_time || '-' || s.close_time END AS hours,
        m.label AS medicine,
        m.category,
        m.rx_required,
        m.unit,
        inv.status,
        inv.price
      FROM inventory inv
      JOIN stores s ON s.id = inv.store_id
      JOIN cities c ON c.id = s.city_id
      JOIN medicines m ON m.id = inv.medicine_id
    `);

    const cols = ['city','store','address','lat','lng','phone','hours','medicine','category','rx_required','unit','status','price'];
    const esc = v => `"${String(v ?? '').replace(/"/g,'""')}"`;
    const csvContent = cols.join(',') + '\n' + rows.map(r => cols.map(c => esc(r[c])).join(',')).join('\n');

    res.setHeader('Content-Type', 'text/csv');
    res.setHeader('Content-Disposition', 'attachment; filename="nightrx_dataset.csv"');
    res.send(csvContent);
  } catch (err) {
    res.status(500).send(err.message);
  }
});

// 2. Download SQL
app.get('/api/download/sql', (req, res) => {
  const sqlPath = path.join(__dirname, 'nightrx_database.sql');
  if (fs.existsSync(sqlPath)) {
    res.setHeader('Content-Type', 'application/sql');
    res.setHeader('Content-Disposition', 'attachment; filename="nightrx_database.sql"');
    res.sendFile(sqlPath);
  } else {
    res.status(404).send('SQL file not found');
  }
});

// 3. Download JSON
app.get('/api/download/json', async (req, res) => {
  try {
    // Reconstruct CITIES and MEDICINES structured objects
    const dbMedicines = await db.all('SELECT * FROM medicines');
    const dbCities = await db.all('SELECT * FROM cities');
    const dbStores = await db.all('SELECT * FROM stores');
    const dbInventory = await db.all('SELECT * FROM inventory');
    const dbAliases = await db.all('SELECT * FROM medicine_aliases');

    const medicines = dbMedicines.map(m => {
      const aliases = dbAliases.filter(a => a.medicine_id === m.id).map(a => a.alias);
      return {
        slug: m.slug,
        label: m.label,
        aliases,
        category: m.category,
        desc: m.description,
        rx: m.rx_required === 1,
        unit: m.unit,
        basePrice: m.base_price
      };
    });

    const cities = {};
    dbCities.forEach(c => {
      const cityStores = dbStores.filter(s => s.city_id === c.id).map(s => {
        const stock = {};
        dbInventory.filter(inv => inv.store_id === s.id).forEach(inv => {
          const med = dbMedicines.find(m => m.id === inv.medicine_id);
          if (med) {
            stock[med.slug] = inv.status;
          }
        });
        return {
          name: s.name,
          addr: s.address,
          lat: s.lat,
          lng: s.lng,
          phone: s.phone,
          hours: {
            is24: s.is_24_hours === 1,
            open: s.open_time,
            close: s.close_time
          },
          priceFactor: s.price_factor,
          stock
        };
      });

      cities[c.city_key] = {
        label: c.label,
        center: { lat: c.center_lat, lng: c.center_lng },
        stores: cityStores
      };
    });

    res.setHeader('Content-Type', 'application/json');
    res.setHeader('Content-Disposition', 'attachment; filename="nightrx_dataset.json"');
    res.send(JSON.stringify({ medicines, cities }, null, 2));
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// Start Server after database initialization
initDb().then(() => {
  app.listen(PORT, () => {
    console.log(`NightRx server running at http://localhost:${PORT}`);
  });
}).catch(err => {
  console.error('Database initialization failed:', err);
});
