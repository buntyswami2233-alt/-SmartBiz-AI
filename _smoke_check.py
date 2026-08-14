from app import create_app
import json

app = create_app()
with app.app_context():
    c = app.test_client()

    summary = json.loads(c.get('/api/dashboard/summary').data)
    print("=== Dashboard Summary ===")
    for k, v in summary.items():
        print(f"  {k}: {v}")

    products = json.loads(c.get('/api/products').data)
    print(f"\n=== Products ({products['total']} total) ===")
    for p in products['items'][:5]:
        low = " [LOW STOCK]" if p['is_low_stock'] else ""
        print(f"  {p['sku']:10} {p['name']:30} stock={p['stock_quantity']}{low}")

    recs = json.loads(c.get('/api/ai/recommendations').data)
    print(f"\n=== Reorder Recommendations ({len(recs)}) ===")
    for r in recs[:5]:
        print(f"  [{r['urgency'].upper():8}] {r['product_name']:28} -> reorder {r['suggested_reorder_qty']} units  est. ${r['estimated_cost']:.2f}")

    search = json.loads(c.get('/api/search?q=low stock').data)
    print(f"\n=== NL Search: 'low stock'  intent={search['intent']} ===")
    for p in search['results'][:5]:
        print(f"  {p['name']} -- {p['stock_quantity']} {p['unit']}")

    sales = json.loads(c.get('/api/sales').data)
    print(f"\n=== Recent Sales ({sales['total']} total) ===")
    for s in sales['items'][:5]:
        print(f"  {s['invoice_number']:18} {s['customer_name']:20} ${s['total_amount']:.2f}  {s['payment_status']}")
