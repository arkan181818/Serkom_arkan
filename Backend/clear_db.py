import psycopg2

connection_string = 'postgresql://neondb_owner:npg_MBAc5x0flyaX@ep-jolly-morning-azrg5geg-pooler.c-3.ap-southeast-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require'

def clear_db():
    conn = psycopg2.connect(connection_string)
    cur = conn.cursor()
    cur.execute('TRUNCATE TABLE products RESTART IDENTITY CASCADE;')
    cur.execute('TRUNCATE TABLE categories RESTART IDENTITY CASCADE;')
    conn.commit()
    cur.close()
    conn.close()
    print("Database products and categories have been cleared successfully!")

if __name__ == '__main__':
    clear_db()
