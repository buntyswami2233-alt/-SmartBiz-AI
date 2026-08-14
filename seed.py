"""
seed.py — Populate the database with realistic sample data for development.
Run: python seed.py
"""
from app import create_app, db
from app.models import Product, Category, Customer, Sale, SaleItem, StockMovement
from decimal import Decimal
from datetime import datetime, timedelta, timezone
import random

app = create_app()

CATEGORIES = [
    {"name": "Bicycle Parts",    "description": "Brakes, gears, cables, chains"},
    {"name": "Electronics",      "description": "Batteries, chargers, accessories"},
    {"name": "Tools",            "description": "Hand tools and workshop equipment"},
    {"name": "Lubricants",       "description": "Oils, greases, and sprays"},
    {"name": "Safety Equipment", "description": "Helmets, pads, gloves"},
]

PRODUCTS = [
    # Bicycle Parts
    {"name": "Brake Cable Wire",    "sku": "BC-001", "cat": "Bicycle Parts",    "cost": 1.50,  "sell": 3.00,   "stock": 8,   "reorder": 20},
    {"name": "Gear Cable",          "sku": "BC-002", "cat": "Bicycle Parts",    "cost": 1.80,  "sell": 3.50,   "stock": 5,   "reorder": 20},
    {"name": "Bike Chain 6-Speed",  "sku": "BC-003", "cat": "Bicycle Parts",    "cost": 6.00,  "sell": 12.00,  "stock": 15,  "reorder": 10},
    {"name": "Brake Pads (Pair)",   "sku": "BC-004", "cat": "Bicycle Parts",    "cost": 3.00,  "sell": 6.50,   "stock": 30,  "reorder": 10},
    {"name": "Handlebar Grip",      "sku": "BC-005", "cat": "Bicycle Parts",    "cost": 2.00,  "sell": 4.00,   "stock": 0,   "reorder": 10},
    # Electronics
    {"name": "AA Battery 4-Pack",   "sku": "EL-001", "cat": "Electronics",      "cost": 1.20,  "sell": 2.50,   "stock": 100, "reorder": 30},
    {"name": "USB-C Charger",       "sku": "EL-002", "cat": "Electronics",      "cost": 8.00,  "sell": 18.00,  "stock": 20,  "reorder": 5},
    {"name": "LED Flashlight",      "sku": "EL-003", "cat": "Electronics",      "cost": 5.00,  "sell": 11.00,  "stock": 7,   "reorder": 10},
    # Tools
    {"name": "Allen Key Set",       "sku": "TL-001", "cat": "Tools",            "cost": 4.00,  "sell": 9.00,   "stock": 25,  "reorder": 10},
    {"name": "Torque Wrench",       "sku": "TL-002", "cat": "Tools",            "cost": 22.00, "sell": 45.00,  "stock": 3,   "reorder": 5},
    {"name": "Tire Lever Set",      "sku": "TL-003", "cat": "Tools",            "cost": 1.50,  "sell": 3.50,   "stock": 50,  "reorder": 15},
    # Lubricants
    {"name": "Chain Lube 100ml",    "sku": "LB-001", "cat": "Lubricants",       "cost": 2.50,  "sell": 6.00,   "stock": 40,  "reorder": 10},
    {"name": "Bike Grease 250g",    "sku": "LB-002", "cat": "Lubricants",       "cost": 3.50,  "sell": 8.00,   "stock": 18,  "reorder": 8},
    # Safety
    {"name": "Cycling Helmet",      "sku": "SF-001", "cat": "Safety Equipment", "cost": 15.00, "sell": 35.00,  "stock": 10,  "reorder": 5},
    {"name": "Knee Pad Set",        "sku": "SF-002", "cat": "Safety Equipment", "cost": 8.00,  "sell": 18.00,  "stock": 12,  "reorder": 5},
]

CUSTOMERS = [
    {"name": "Ahmed Hassan",   "phone": "0501234567", "city": "Dubai"},
    {"name": "Sara Al-Rashid", "phone": "0552345678", "city": "Abu Dhabi"},
    {"name": "Omar Khalid",    "phone": "0563456789", "city": "Sharjah"},
    {"name": "Layla Nasser",   "phone": "0504567890", "city": "Dubai"},
    {"name": "Yusuf Ibrahim",  "phone": "0555678901", "city": "Ajman"},
    {"name": "Hana Samir",     "phone": "0566789012", "city": "Dubai"},
]


def seed():
    with app.app_context():
        db.drop_all()
        db.create_all()
        print("[OK] Tables created")

        # Categories
        cat_map = {}
        for c in CATEGORIES:
            obj = Category(name=c["name"], description=c["description"])
            db.session.add(obj)
            db.session.flush()
            cat_map[c["name"]] = obj.id
        print(f"[OK] {len(CATEGORIES)} categories inserted")

        # Products
        prod_map = {}
        for p in PRODUCTS:
            obj = Product(
                name=p["name"],
                sku=p["sku"],
                category_id=cat_map[p["cat"]],
                cost_price=p["cost"],
                selling_price=p["sell"],
                stock_quantity=p["stock"],
                reorder_level=p["reorder"],
                reorder_quantity=50,
            )
            db.session.add(obj)
            db.session.flush()
            prod_map[p["sku"]] = obj
            if p["stock"] > 0:
                db.session.add(StockMovement(
                    product_id=obj.id, movement_type="IN",
                    quantity=p["stock"], reference="Initial stock"
                ))
        print(f"[OK] {len(PRODUCTS)} products inserted")

        # Customers
        cust_objs = []
        for c in CUSTOMERS:
            obj = Customer(name=c["name"], phone=c["phone"], city=c["city"])
            db.session.add(obj)
            db.session.flush()
            cust_objs.append(obj)
        print(f"[OK] {len(CUSTOMERS)} customers inserted")

        # Sales — 60 days of random history
        inv_seq = 1
        all_prods = list(prod_map.values())
        for days_ago in range(60, 0, -1):
            sale_date = datetime.now(timezone.utc) - timedelta(days=days_ago)
            num_sales = random.randint(0, 3)
            for _ in range(num_sales):
                customer = random.choice(cust_objs + [None])
                today_str = sale_date.strftime("%Y%m")
                inv_no = f"INV-{today_str}-{inv_seq:04d}"
                inv_seq += 1

                sale = Sale(
                    invoice_number=inv_no,
                    customer_id=customer.id if customer else None,
                    sale_date=sale_date,
                    payment_method=random.choice(["CASH", "CARD", "TRANSFER"]),
                    payment_status="PAID",
                )
                db.session.add(sale)
                db.session.flush()

                subtotal = 0
                n_items = random.randint(1, 3)
                chosen = random.sample(all_prods, min(n_items, len(all_prods)))
                for prod in chosen:
                    qty = random.randint(1, 5)
                    unit_price = float(prod.selling_price)
                    total_price = qty * unit_price
                    si = SaleItem(
                        sale_id=sale.id,
                        product_id=prod.id,
                        quantity=qty,
                        unit_price=unit_price,
                        discount=0,
                        total_price=total_price,
                    )
                    db.session.add(si)
                    subtotal += total_price

                sale.subtotal = subtotal
                sale.total_amount = subtotal
                sale.amount_paid = subtotal

                if customer:
                    customer.total_purchases = float(customer.total_purchases or 0) + subtotal

        db.session.commit()
        print("[OK] Sample sales history inserted")
        print("\n[DONE] Database seeded successfully!")
        print("   Run: python run.py   to start the server")


if __name__ == "__main__":
    seed()
