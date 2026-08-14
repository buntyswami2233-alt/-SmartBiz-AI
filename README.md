# Smart Business AI

> **AI-Powered Business Management System** for small shops, wholesalers, and local suppliers.

---

## 🚀 Quick Start

### 1. Requirements
- Python 3.10+
- MySQL 8.0+

### 2. Install dependencies
```bash
cd smart-business-ai
pip install -r requirements.txt
```

### 3. Create MySQL database
```bash
mysql -u root -p < schema.sql
```

### 4. Configure environment
```bash
cp .env.example .env
# Edit .env and set your DB_PASSWORD and other settings
```

### 5. Seed sample data (optional but recommended)
```bash
python seed.py
```

### 6. Run the application
```bash
python run.py
```

Open your browser at **http://localhost:5000**

---

## 📁 Project Structure

```
smart-business-ai/
├── app/
│   ├── __init__.py          # Flask app factory
│   ├── models/
│   │   ├── product.py       # Product, Category, StockMovement models
│   │   ├── customer.py      # Customer model
│   │   └── sale.py          # Sale, SaleItem models
│   ├── routes/
│   │   ├── dashboard.py     # Dashboard summary & chart APIs
│   │   ├── products.py      # Product & category CRUD + stock adjustments
│   │   ├── customers.py     # Customer CRUD
│   │   ├── sales.py         # Sales / order management
│   │   ├── invoices.py      # PDF invoice generation
│   │   ├── ai.py            # AI demand prediction & recommendations
│   │   └── search.py        # Natural-language search
│   ├── ml/
│   │   ├── predictor.py     # GradientBoosting demand forecasting model
│   │   └── recommender.py   # Smart reorder recommendation engine
│   ├── utils/
│   │   └── pdf.py           # ReportLab PDF invoice generator
│   └── static/
│       ├── index.html       # Single-page application shell
│       ├── css/app.css      # Application styles
│       └── js/
│           ├── api.js       # Fetch API wrapper
│           ├── ui.js        # Shared UI helpers (toast, modal, pagination)
│           ├── app.js       # SPA router
│           └── pages/       # Per-page JS modules
│               ├── dashboard.js
│               ├── products.js
│               ├── inventory.js
│               ├── sales.js
│               ├── customers.js
│               ├── ai.js
│               └── search.js
├── config.py                # Flask configuration
├── run.py                   # Application entry point
├── seed.py                  # Sample data seeder
├── schema.sql               # MySQL DDL schema
├── requirements.txt
└── tests/
    └── test_api.py          # Pytest smoke tests
```

---

## ✨ Features

| Feature | Description |
|---|---|
| **Dashboard** | KPI cards, 30-day sales chart, category pie, top products, low-stock alerts |
| **Products** | Full CRUD, SKU management, category tagging, cost & selling price |
| **Inventory** | Stock-in / stock-out / adjustment, movement history, low-stock panel |
| **Sales** | POS-style sale creation, invoice numbering, payment tracking |
| **Customers** | Customer records, purchase history, city/contact info |
| **Invoices** | Professional PDF download & preview via ReportLab |
| **AI Demand Prediction** | GradientBoosting model forecasts daily demand for any product |
| **Reorder Recommendations** | Smart urgency-ranked purchase suggestions with cost estimates |
| **Best/Slow Seller Analysis** | Configurable date-range analysis with charts |
| **Natural-Language Search** | Plain-English queries ("low stock", "best sellers", "unpaid invoices") |

---

## 🤖 AI / ML Details

### Demand Prediction (`app/ml/predictor.py`)
- **Algorithm**: `GradientBoostingRegressor` (scikit-learn)
- **Features**: day-of-week, day-of-month, month, week-of-year, weekend flag, lag-1/3/7/14, rolling-mean-3/7/14
- **Training**: POST `/api/ai/train` — fetches all sales history, builds per-product time-series, trains a single unified model
- **Prediction**: GET `/api/ai/predict/<product_id>?days=30` — auto-fills missing training days with zero, iteratively predicts with updated lag features

### Reorder Recommendations (`app/ml/recommender.py`)
- Calculates 30-day average daily velocity per product
- Computes days-of-stock-remaining
- Classifies urgency: `critical` → `urgent` → `low` → `watch` → `ok`
- Suggests reorder quantity = max(configured reorder qty, lead-days demand + 14-day safety buffer)

---

## 🧪 Running Tests
```bash
pip install pytest
pytest tests/
```

---

## ⚙️ Configuration (`.env`)

| Variable | Default | Description |
|---|---|---|
| `SECRET_KEY` | dev-secret-key | Flask session secret |
| `DB_HOST` | localhost | MySQL host |
| `DB_PORT` | 3306 | MySQL port |
| `DB_USER` | root | MySQL user |
| `DB_PASSWORD` | — | MySQL password |
| `DB_NAME` | smart_business_ai | Database name |
| `LOW_STOCK_THRESHOLD` | 10 | Global fallback threshold |
| `REORDER_LEAD_DAYS` | 7 | Days of lead time for recommendations |

---

## 🛠️ Technologies

- **Backend**: Python, Flask, SQLAlchemy, Flask-Migrate
- **Database**: MySQL (PyMySQL driver)
- **AI/ML**: scikit-learn (GradientBoosting), NumPy, Pandas
- **PDF**: ReportLab
- **Frontend**: HTML5, Bootstrap 5, Chart.js, Bootstrap Icons
- **Testing**: pytest
