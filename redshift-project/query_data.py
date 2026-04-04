from connection import get_connection

def query_all():
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            cur.execute("SELECT order_id, customer, product, quantity, total_price, created_at FROM orders ORDER BY created_at DESC LIMIT 20;")
            rows = cur.fetchall()
            print(f"{'ID':<5} {'Customer':<20} {'Product':<12} {'Qty':<5} {'Total':>14}  {'Created At'}")
            print("-" * 70)
            for row in rows:
                print(f"{row[0]:<5} {row[1]:<20} {row[2]:<12} {row[3]:<5} {row[4]:>14,.2f}  {row[5]}")
    finally:
        conn.close()

def query_summary():
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT
                    product,
                    COUNT(*)          AS total_orders,
                    SUM(quantity)     AS total_qty,
                    SUM(total_price)  AS total_revenue
                FROM orders
                GROUP BY product
                ORDER BY total_revenue DESC;
            """)
            rows = cur.fetchall()
            print(f"\n{'Product':<12} {'Orders':<8} {'Qty':<6} {'Revenue':>16}")
            print("-" * 46)
            for row in rows:
                print(f"{row[0]:<12} {row[1]:<8} {row[2]:<6} {row[3]:>16,.2f}")
    finally:
        conn.close()

if __name__ == "__main__":
    print("=== Semua Order ===")
    query_all()
    print("\n=== Ringkasan per Produk ===")
    query_summary()
