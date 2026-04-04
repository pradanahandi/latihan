from connection import get_connection

SAMPLE_DATA = [
    ("Budi Santoso",  "Laptop",    1, 12500000.00),
    ("Siti Rahayu",   "Mouse",     2,    250000.00),
    ("Ahmad Fauzi",   "Keyboard",  1,    450000.00),
    ("Dewi Lestari",  "Monitor",   1,  3200000.00),
    ("Rudi Hartono",  "Headset",   3,    600000.00),
]

def insert():
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            cur.executemany(
                """
                INSERT INTO orders (customer, product, quantity, total_price)
                VALUES (%s, %s, %s, %s)
                """,
                SAMPLE_DATA,
            )
        conn.commit()
        print(f"{len(SAMPLE_DATA)} baris berhasil diinsert.")
    finally:
        conn.close()

if __name__ == "__main__":
    insert()
