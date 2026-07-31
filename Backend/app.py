from flask import Flask, request, jsonify
from flask_cors import CORS
import psycopg2
from psycopg2.extras import RealDictCursor
import sys

app = Flask(__name__)
CORS(app)

# Konfigurasi koneksi ke Neon DB
connection_string = 'postgresql://neondb_owner:npg_MBAc5x0flyaX@ep-jolly-morning-azrg5geg-pooler.c-3.ap-southeast-1.aws.neon.tech/neondb?sslmode=require&channel_binding=require'

def get_db_connection():
    return psycopg2.connect(connection_string)

def init_db():
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute('''
            CREATE TABLE IF NOT EXISTS users (
                id SERIAL PRIMARY KEY,
                name VARCHAR(100),
                email VARCHAR(100) UNIQUE,
                password VARCHAR(100),
                role VARCHAR(20) DEFAULT 'customer'
            );
            
            CREATE TABLE IF NOT EXISTS categories (
                id SERIAL PRIMARY KEY,
                name VARCHAR(100),
                icon VARCHAR(50)
            );
            
            CREATE TABLE IF NOT EXISTS products (
                id SERIAL PRIMARY KEY,
                name VARCHAR(150),
                description TEXT,
                price NUMERIC,
                category VARCHAR(100),
                image_url TEXT,
                rating NUMERIC DEFAULT 5.0
            );
        ''')
        conn.commit()
        cur.close()
        conn.close()
        print('Database tables initialized (users, categories, products).')
    except Exception as e:
        print(f'Error initializing tables: {e}', file=sys.stderr)

# Inisialisasi database
init_db()

# --- ENDPOINTS ---

@app.route('/api/register', methods=['POST'])
def register():
    data = request.get_json()
    name = data.get('name', '')
    email = data.get('email', '')
    password = data.get('password', '')
    
    # Jika nama kosong tapi ada email, gunakan nama dari email (sebelum @)
    if (not name or name.strip() == '') and email and '@' in email:
        name = email.split('@')[0]
    elif email and email.endswith('@gmail.com'):
        # Jika user secara spesifik mendaftar dengan gmail, sesuaikan nama profil dengan nama gmail
        name = email.split('@')[0]
        
    try:
        conn = get_db_connection()
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute(
            'INSERT INTO users (name, email, password, role) VALUES (%s, %s, %s, %s) RETURNING id, name, email, role',
            (name, email, password, 'customer')
        )
        user = cur.fetchone()
        conn.commit()
        cur.close()
        conn.close()
        
        # Format the numeric/decimal response correctly if needed, though id is integer here.
        return jsonify({'success': True, 'user': user})
    except Exception as e:
        print(e, file=sys.stderr)
        return jsonify({'success': False, 'error': 'Registration failed or email exists.'}), 500

@app.route('/api/login', methods=['POST'])
def login():
    data = request.get_json()
    email = data.get('email')
    password = data.get('password')
    
    try:
        conn = get_db_connection()
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute(
            'SELECT id, name, email, role FROM users WHERE email = %s AND password = %s',
            (email, password)
        )
        user = cur.fetchone()
        cur.close()
        conn.close()
        
        if user:
            return jsonify({'success': True, 'user': user})
        else:
            return jsonify({'success': False, 'error': 'Invalid email or password.'}), 401
    except Exception as e:
        print(e, file=sys.stderr)
        return jsonify({'success': False, 'error': 'Login failed.'}), 500

@app.route('/api/users', methods=['GET'])
def get_users():
    try:
        conn = get_db_connection()
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute('SELECT id, name, email, role FROM users ORDER BY id DESC')
        users = cur.fetchall()
        cur.close()
        conn.close()
        return jsonify(users)
    except Exception as e:
        print(e, file=sys.stderr)
        return jsonify({'error': 'Failed to fetch users.'}), 500

@app.route('/api/categories', methods=['GET'])
def get_categories():
    try:
        conn = get_db_connection()
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute('SELECT * FROM categories ORDER BY id')
        categories = cur.fetchall()
        cur.close()
        conn.close()
        return jsonify(categories)
    except Exception as e:
        print(e, file=sys.stderr)
        return jsonify({'error': 'Failed to fetch categories.'}), 500

@app.route('/api/categories', methods=['POST'])
def add_category():
    data = request.get_json()
    name = data.get('name')
    icon = data.get('icon')
    try:
        conn = get_db_connection()
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute(
            'INSERT INTO categories (name, icon) VALUES (%s, %s) RETURNING *',
            (name, icon)
        )
        category = cur.fetchone()
        conn.commit()
        cur.close()
        conn.close()
        return jsonify(category)
    except Exception as e:
        print(e, file=sys.stderr)
        return jsonify({'error': 'Failed to add category.'}), 500

@app.route('/api/categories/<int:cat_id>', methods=['DELETE'])
def delete_category(cat_id):
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute('DELETE FROM categories WHERE id = %s', (cat_id,))
        conn.commit()
        cur.close()
        conn.close()
        return jsonify({'success': True})
    except Exception as e:
        print(e, file=sys.stderr)
        return jsonify({'error': str(e)}), 500

@app.route('/api/categories/<int:cat_id>', methods=['PUT'])
def update_category(cat_id):
    data = request.get_json()
    name = data.get('name')
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute('UPDATE categories SET name = %s WHERE id = %s', (name, cat_id))
        conn.commit()
        cur.close()
        conn.close()
        return jsonify({'success': True})
    except Exception as e:
        print(e, file=sys.stderr)
        return jsonify({'error': str(e)}), 500

@app.route('/api/products/<int:prod_id>', methods=['DELETE'])
def delete_product(prod_id):
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute('DELETE FROM products WHERE id = %s', (prod_id,))
        conn.commit()
        cur.close()
        conn.close()
        return jsonify({'success': True})
    except Exception as e:
        print(e, file=sys.stderr)
        return jsonify({'error': str(e)}), 500

@app.route('/api/products', methods=['GET'])
def get_products():
    try:
        conn = get_db_connection()
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute('SELECT * FROM products ORDER BY id DESC')
        products = cur.fetchall()
        cur.close()
        conn.close()
        
        # Convert Decimals to float for JSON serialization
        for p in products:
            if p.get('price') is not None:
                p['price'] = float(p['price'])
            if p.get('rating') is not None:
                p['rating'] = float(p['rating'])
                
        return jsonify(products)
    except Exception as e:
        print(e, file=sys.stderr)
        return jsonify({'error': 'Failed to fetch products.'}), 500

@app.route('/api/products', methods=['POST'])
def add_product():
    data = request.get_json()
    name = data.get('name')
    description = data.get('description')
    price = data.get('price')
    category = data.get('category')
    image_url = data.get('imageUrl')
    rating = data.get('rating', 5.0)
    
    try:
        conn = get_db_connection()
        cur = conn.cursor(cursor_factory=RealDictCursor)
        cur.execute(
            'INSERT INTO products (name, description, price, category, image_url, rating) VALUES (%s, %s, %s, %s, %s, %s) RETURNING *',
            (name, description, price, category, image_url, rating)
        )
        product = cur.fetchone()
        conn.commit()
        cur.close()
        conn.close()
        
        if product.get('price') is not None:
            product['price'] = float(product['price'])
        if product.get('rating') is not None:
            product['rating'] = float(product['rating'])
            
        return jsonify(product)
    except Exception as e:
        print(e, file=sys.stderr)
        return jsonify({'error': 'Failed to add product.'}), 500

@app.route('/')
def admin_dashboard():
    html_content = """
    <!DOCTYPE html>
    <html lang="id">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Admin Dashboard - Toko Tas</title>
        <style>
            body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #f4f7f6; margin: 0; padding: 20px; }
            .container { max-width: 1000px; margin: 0 auto; background: white; padding: 20px; border-radius: 10px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); }
            h1 { color: #333; text-align: center; }
            h2 { color: #D94A6A; border-bottom: 2px solid #D94A6A; padding-bottom: 5px; }
            .form-group { margin-bottom: 15px; }
            .form-group label { display: block; font-weight: bold; margin-bottom: 5px; }
            .form-group input, .form-group select { width: 100%; padding: 10px; border: 1px solid #ccc; border-radius: 5px; box-sizing: border-box; }
            button { background-color: #D94A6A; color: white; padding: 10px 15px; border: none; border-radius: 5px; cursor: pointer; font-size: 16px; }
            button:hover { background-color: #b83856; }
            table { width: 100%; border-collapse: collapse; margin-top: 15px; }
            table, th, td { border: 1px solid #ddd; }
            th, td { padding: 12px; text-align: left; }
            th { background-color: #f2f2f2; }
            .grid { display: grid; grid-template-columns: 1fr 1fr; gap: 20px; }
        </style>
    </head>
    <body>
        <div class="container">
            <h1>🎒 Admin Dashboard - Toko Tas</h1>
            
            <div class="grid">
                <!-- Tambah Kategori -->
                <div>
                    <h2>Tambah Kategori</h2>
                    <form id="formKategori">
                        <div class="form-group">
                            <label>Nama Kategori</label>
                            <input type="text" id="catName" required placeholder="Contoh: Tote Bag">
                        </div>
                        <button type="submit">Simpan Kategori</button>
                    </form>
                </div>

                <!-- Tambah Produk -->
                <div>
                    <h2>Tambah Produk</h2>
                    <form id="formProduk">
                        <div class="form-group">
                            <label>Nama Produk</label>
                            <input type="text" id="prodName" required placeholder="Contoh: Tas Kulit Premium">
                        </div>
                        <div class="form-group">
                            <label>Nama Kategori</label>
                            <select id="prodCat" required>
                                <option value="">Pilih Kategori...</option>
                            </select>
                        </div>
                        <div class="form-group">
                            <label>Harga (Rp)</label>
                            <input type="number" id="prodPrice" required placeholder="Contoh: 150000">
                        </div>
                        <div class="form-group">
                            <label>Link Google Buat Gambar (URL)</label>
                            <input type="text" id="prodImg" required placeholder="https://...">
                        </div>
                        <div class="form-group">
                            <label>Deskripsi</label>
                            <textarea id="prodDesc" required placeholder="Masukkan deskripsi produk..." style="width: 100%; padding: 8px;" rows="3"></textarea>
                        </div>
                        <button type="submit">Simpan Produk</button>
                    </form>
                </div>
            </div>

            <hr style="margin: 40px 0;">

            <h2>Daftar Kategori</h2>
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Nama Kategori</th>
                        <th>Aksi</th>
                    </tr>
                </thead>
                <tbody id="tableKategori"></tbody>
            </table>

            <br><br>

            <h2>Daftar Produk</h2>
            <table>
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Nama</th>
                        <th>Kategori</th>
                        <th>Harga</th>
                        <th>Aksi</th>
                    </tr>
                </thead>
                <tbody id="tableProduk"></tbody>
            </table>
        </div>

        <script>
            // Ambil data produk
            function loadProducts() {
                fetch('/api/products').then(r => r.json()).then(data => {
                    const tbody = document.getElementById('tableProduk');
                    tbody.innerHTML = '';
                    data.forEach(p => {
                        tbody.innerHTML += `<tr>
                            <td>${p.id}</td>
                            <td>${p.name}</td>
                            <td>${p.category}</td>
                            <td>Rp ${p.price}</td>
                            <td>
                                <button onclick="deleteProduct(${p.id})" style="background:#dc3545; color:white; padding:5px 10px; border:none; border-radius:4px; cursor:pointer;">Hapus</button>
                            </td>
                        </tr>`;
                    });
                });
            }
            
            // Ambil data kategori untuk dropdown dan tabel
            function loadCategoriesForDropdown() {
                fetch('/api/categories').then(r => r.json()).then(data => {
                    const select = document.getElementById('prodCat');
                    const tbody = document.getElementById('tableKategori');
                    select.innerHTML = '<option value="">Pilih Kategori...</option>';
                    tbody.innerHTML = '';
                    data.forEach(c => {
                        // Dropdown
                        select.innerHTML += `<option value="${c.name}">${c.name}</option>`;
                        // Tabel
                        tbody.innerHTML += `<tr>
                            <td>${c.id}</td>
                            <td>${c.name}</td>
                            <td>
                                <button onclick="editCategory(${c.id}, '${c.name}')" style="background:#ffc107; color:black; padding:5px 10px; border:none; border-radius:4px; margin-right:5px; cursor:pointer;">Edit</button>
                                <button onclick="deleteCategory(${c.id})" style="background:#dc3545; color:white; padding:5px 10px; border:none; border-radius:4px; cursor:pointer;">Hapus</button>
                            </td>
                        </tr>`;
                    });
                });
            }
            
            function editCategory(id, oldName) {
                const newName = prompt('Masukkan nama kategori baru:', oldName);
                if (newName && newName.trim() !== '' && newName !== oldName) {
                    fetch(`/api/categories/${id}`, {
                        method: 'PUT',
                        headers: {'Content-Type': 'application/json'},
                        body: JSON.stringify({name: newName.trim()})
                    }).then(r => r.json()).then(res => {
                        if (res.success) {
                            alert('Kategori berhasil diupdate!');
                            loadCategoriesForDropdown();
                        } else { alert('Gagal mengupdate kategori.'); }
                    });
                }
            }

            function deleteCategory(id) {
                if (confirm('Apakah Anda yakin ingin menghapus kategori ini? (Catatan: Produk dalam kategori ini mungkin tidak memiliki kategori jika dihapus)')) {
                    fetch(`/api/categories/${id}`, { method: 'DELETE' })
                    .then(r => r.json()).then(res => {
                        if (res.success) {
                            alert('Kategori berhasil dihapus!');
                            loadCategoriesForDropdown();
                        } else { alert('Gagal menghapus kategori.'); }
                    });
                }
            }

            function deleteProduct(id) {
                if (confirm('Apakah Anda yakin ingin menghapus produk ini?')) {
                    fetch(`/api/products/${id}`, { method: 'DELETE' })
                    .then(r => r.json()).then(res => {
                        if (res.success) {
                            alert('Produk berhasil dihapus!');
                            loadProducts();
                        } else { alert('Gagal menghapus produk.'); }
                    });
                }
            }
            
            loadProducts();
            loadCategoriesForDropdown();

            // Submit Kategori
            document.getElementById('formKategori').addEventListener('submit', function(e) {
                e.preventDefault();
                const name = document.getElementById('catName').value;
                const icon = 'shopping_bag_outlined'; // Hardcode icon karena dihapus dari form
                fetch('/api/categories', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/json'},
                    body: JSON.stringify({name: name, icon: icon})
                }).then(r => r.json()).then(data => {
                    alert('Kategori berhasil ditambahkan!');
                    document.getElementById('formKategori').reset();
                    loadCategoriesForDropdown();
                });
            });

            // Submit Produk
            document.getElementById('formProduk').addEventListener('submit', function(e) {
                e.preventDefault();
                const data = {
                    name: document.getElementById('prodName').value,
                    price: parseFloat(document.getElementById('prodPrice').value),
                    category: document.getElementById('prodCat').value,
                    imageUrl: document.getElementById('prodImg').value,
                    description: document.getElementById('prodDesc').value,
                    rating: 5.0
                };
                fetch('/api/products', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/json'},
                    body: JSON.stringify(data)
                }).then(r => r.json()).then(res => {
                    alert('Produk berhasil ditambahkan!');
                    document.getElementById('formProduk').reset();
                    loadProducts();
                });
            });
        </script>
    </body>
    </html>
    """
    return html_content

if __name__ == '__main__':
    # Menjalankan di port 3000
    app.run(port=3000, debug=True)
