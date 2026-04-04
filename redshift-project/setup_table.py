from connection import get_connection

CREATE_TABLE_SQL = """
CREATE TABLE IF NOT EXISTS orders (
    order_id    INT IDENTITY(1,1) PRIMARY KEY,
    customer    VARCHAR(100)   NOT NULL,
    product     VARCHAR(100)   NOT NULL,
    quantity    INT            NOT NULL,
    total_price DECIMAL(10, 2) NOT NULL,
    created_at  TIMESTAMP      DEFAULT GETDATE()
)
DISTSTYLE AUTO
SORTKEY (created_at);
"""

def setup():
    conn = get_connection()
    try:
        with conn.cursor() as cur:
            cur.execute(CREATE_TABLE_SQL)
        conn.commit()
        print("Tabel 'orders' siap.")
    finally:
        conn.close()

if __name__ == "__main__":
    setup()
