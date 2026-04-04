import os
import psycopg2
from dotenv import load_dotenv

load_dotenv()

def get_connection():
    """Buat koneksi ke AWS Redshift."""
    return psycopg2.connect(
        host=os.getenv("REDSHIFT_HOST"),
        port=int(os.getenv("REDSHIFT_PORT", 5439)),
        dbname=os.getenv("REDSHIFT_DB", "dev"),
        user=os.getenv("REDSHIFT_USER"),
        password=os.getenv("REDSHIFT_PASSWORD"),
        connect_timeout=10,
    )


if __name__ == "__main__":
    try:
        conn = get_connection()
        print("Koneksi ke Redshift berhasil!")
        conn.close()
    except Exception as e:
        print(f"Koneksi gagal: {e}")
