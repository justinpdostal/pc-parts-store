from flask import Flask, render_template, request, redirect, url_for, session, flash
import sqlite3
from werkzeug.security import generate_password_hash, check_password_hash

app = Flask(__name__, static_folder="statics", static_url_path="/statics")
app.secret_key = 'your_secret_key'
from flask import Flask, render_template, request, redirect, url_for, session, flash
import sqlite3

def initialize_database():
    conn = sqlite3.connect('computerDatabase.db')
    cursor = conn.cursor()
    with open('create.sql', 'r') as f:
        cursor.executescript(f.read())
    conn.commit()
    conn.close()

def get_db_connection():
    try:
        conn = sqlite3.connect('computerDatabase.db')
        conn.execute('SELECT 1 FROM users LIMIT 1')
    except sqlite3.OperationalError:
        conn.close()
        initialize_database()
        conn = sqlite3.connect('computerDatabase.db')
    conn.row_factory = sqlite3.Row
    return conn

@app.route('/login', methods=['GET', 'POST'])
def login():
    if request.method == 'POST':
        username = request.form['username']
        password = request.form['password']
        
        conn = get_db_connection()
        user = conn.execute('SELECT * FROM users WHERE username = ?', (username,)).fetchone()
        conn.close()

        if user and user['password'] == password:
            session['user'] = username
            return redirect(url_for('homepage'))
        else:
            flash('Invalid username or password')
    
    return render_template('login.html')

@app.route('/signup', methods=['GET', 'POST'])
def signup():
    if request.method == 'POST':
        username = request.form['username']
        password = request.form['password']  # Plain text
        first_name = request.form['first_name']
        last_name = request.form['last_name']
        
        conn = get_db_connection()
        try:
            conn.execute('INSERT INTO users (username, password, first_name, last_name) VALUES (?, ?, ?, ?)',
                         (username, password, first_name, last_name))
            conn.commit()
            flash('Account created! Please login')
            return redirect(url_for('login'))
        except sqlite3.IntegrityError:
            flash('Username already exists')
        finally:
            conn.close()
    
    return render_template('signup.html')

@app.route('/')
def homepage():
    if 'user' not in session:
        return redirect(url_for('login'))

    conn = get_db_connection()
    popular_items = conn.execute('''
         SELECT p.*, (i.quantity - i.reserved) as available 
        FROM parts p
        JOIN inventory i ON p.part_id = i.part_id
        WHERE (i.quantity - i.reserved) > 0
        ORDER BY available ASC
        LIMIT 10  
    ''').fetchall()
    
    categories = conn.execute('SELECT * FROM categories').fetchall()
    conn.close()

    cart = session.get('cart', {})
    cart_items_count = sum(cart.values()) if cart else 0

    return render_template('homepage.html',
                         popular_items=popular_items,
                         categories=categories,
                         cart_items_count=cart_items_count)



@app.route('/logout', methods=['POST'])
def logout():
    session.clear()
    flash('You have been successfully logged out', 'success')
    return redirect(url_for('login'))

@app.route('/category/<int:category_id>')
def category(category_id):
    conn = get_db_connection()
    category = conn.execute('SELECT * FROM categories WHERE category_id = ?', (category_id,)).fetchone()
    parts = conn.execute('''
        SELECT parts.*, inventory.quantity, inventory.reserved 
        FROM parts 
        JOIN inventory ON parts.part_id = inventory.part_id
        WHERE category_id = ?
    ''', (category_id,)).fetchall()
    conn.close()
    return render_template('parts.html', 
                         parts=parts, 
                         category_name=category['category_name'])

@app.route('/search')
def search():
    query = request.args.get('query', '')
    conn = get_db_connection()
    results = conn.execute('''
        SELECT parts.*, inventory.quantity, inventory.reserved 
        FROM parts 
        JOIN inventory ON parts.part_id = inventory.part_id
        WHERE part_name LIKE ?
    ''', ('%'+query+'%',)).fetchall()
    conn.close()
    return render_template('search_results.html', 
                         results=results, 
                         query=query)

@app.route('/add_to_cart/<int:part_id>', methods=['POST'])
def add_to_cart(part_id):
    if 'user' not in session:
        flash('Login required', 'error')
        return redirect(url_for('login'))

    quantity = int(request.form['quantity'])
    conn = get_db_connection()
    try:
        inventory = conn.execute('''
            SELECT quantity, reserved FROM inventory WHERE part_id = ?
        ''', (part_id,)).fetchone()
        available = inventory['quantity'] - inventory['reserved']
        
        if quantity <= 0:
            flash('Invalid quantity', 'error')
        elif quantity > available:
            flash(f'Only {available} available', 'error')
        else:
            conn.execute('''
                UPDATE inventory SET reserved = reserved + ? 
                WHERE part_id = ?''', (quantity, part_id))
            
            if 'cart' not in session:
                session['cart'] = {}
            session['cart'][str(part_id)] = session['cart'].get(str(part_id), 0) + quantity
            session.modified = True
            conn.commit()
            flash('Added to cart', 'success')
    except Exception as e:
        conn.rollback()
        flash('Error adding to cart', 'error')
    finally:
        conn.close()
    return redirect(request.referrer)

@app.route('/cart')
def view_cart():
    if 'user' not in session:
        return redirect(url_for('login'))

    cart = session.get('cart', {})
    conn = get_db_connection()
    cart_items = []
    total_price = 0

    for part_id, quantity in cart.items():
        part = conn.execute('''
            SELECT parts.*, inventory.quantity, inventory.reserved 
            FROM parts 
            JOIN inventory ON parts.part_id = inventory.part_id 
            WHERE parts.part_id = ?''', (part_id,)).fetchone()
        if part:
            cart_items.append({
    'part_id': part['part_id'],
    'part_name': part['part_name'],
    'price': part['price'],
    'image_url': part['image_url'],  # Add this line
    'quantity': quantity,
    'total': part['price'] * quantity,
    'max_quantity': part['quantity'] - part['reserved'] + quantity
})
           
            total_price += part['price'] * quantity
    conn.close()
    return render_template('cart.html', 
                         cart_items=cart_items, 
                         total_price=total_price)

@app.route('/update_cart/<int:part_id>', methods=['POST'])
def update_cart(part_id):
    if 'user' not in session:
        return redirect(url_for('login'))

    new_quantity = int(request.form['quantity'])
    if new_quantity <= 0:
        return redirect(url_for('remove_from_cart', part_id=part_id))

    conn = get_db_connection()
    try:
        inventory = conn.execute('SELECT quantity, reserved FROM inventory WHERE part_id = ?', (part_id,)).fetchone()
        available = inventory['quantity'] - inventory['reserved'] + session['cart'].get(str(part_id), 0)
        
        if new_quantity > available:
            flash('Not enough stock available', 'error')
        else:
            # Update reserved quantity
            conn.execute('''
                UPDATE inventory 
                SET reserved = reserved - ? + ? 
                WHERE part_id = ?''', 
                (session['cart'].get(str(part_id), 0), new_quantity, part_id))
            
            session['cart'][str(part_id)] = new_quantity
            session.modified = True
            conn.commit()
            flash('Cart updated', 'success')
    except Exception as e:
        conn.rollback()
        flash('Error updating cart', 'error')
    finally:
        conn.close()
    return redirect(url_for('view_cart'))

@app.route('/remove_from_cart/<int:part_id>')
def remove_from_cart(part_id):
    if 'user' not in session:
        return redirect(url_for('login'))

    conn = get_db_connection()
    try:
        quantity = session['cart'].get(str(part_id), 0)
        if quantity > 0:
            conn.execute('''
                UPDATE inventory SET reserved = reserved - ? 
                WHERE part_id = ?''', (quantity, part_id))
            session['cart'].pop(str(part_id), None)
            session.modified = True
            conn.commit()
            flash('Item removed', 'success')
    except Exception as e:
        conn.rollback()
        flash('Error removing item', 'error')
    finally:
        conn.close()
    return redirect(url_for('view_cart'))

@app.route('/checkout', methods=['POST'])
def checkout():
    conn = get_db_connection()
    try:
        # Create main order record
        conn.execute('''
            INSERT INTO orders (username)
            VALUES (?)
        ''', (session['user'],))
        
        # Get the new order ID
        order_id = conn.execute('SELECT last_insert_rowid()').fetchone()[0]
        
        # Process all cart items
        for part_id, quantity in session.get('cart', {}).items():
            # Update inventory
            conn.execute('''
                UPDATE inventory 
                SET quantity = quantity - ?,
                    reserved = reserved - ? 
                WHERE part_id = ?''', 
                (quantity, quantity, part_id))
            
            # Add order details
            conn.execute('''
                INSERT INTO order_details (order_id, part_id, quantity)
                VALUES (?, ?, ?)''',
                (order_id, part_id, quantity))
        
        conn.commit()
        session.pop('cart', None)
        flash('Checkout successful! Thank you for your purchase.', 'success')
    except Exception as e:
        conn.rollback()
        flash('Checkout failed: ' + str(e), 'error')
    finally:
        conn.close()
    return redirect(url_for('homepage'))


@app.route('/orders')
def order_history():
    if 'user' not in session:
        return redirect(url_for('login'))
    
    sort_order = request.args.get('sort', 'desc')  # Get sort parameter
    valid_orders = ['asc', 'desc']
    if sort_order not in valid_orders:
        sort_order = 'desc'  # Default to desc if invalid value
    
    conn = get_db_connection()
    orders = conn.execute(f'''
        SELECT o.order_id, o.order_date,
               p.part_name, p.price, p.image_url,
               od.quantity,
               (p.price * od.quantity) as total
        FROM orders o
        JOIN order_details od ON o.order_id = od.order_id
        JOIN parts p ON od.part_id = p.part_id
        WHERE o.username = ?
        ORDER BY o.order_date {sort_order.upper()}
    ''', (session['user'],)).fetchall()
    
    # Group items by order
    grouped_orders = {}
    for order in orders:
        key = (order['order_id'], order['order_date'])
        if key not in grouped_orders:
            grouped_orders[key] = []
        grouped_orders[key].append(order)
    
    conn.close()
    return render_template('orders.html', 
                         orders=grouped_orders,
                         sort_order=sort_order)
    
   

if __name__ == '__main__':
    app.run(debug=True)