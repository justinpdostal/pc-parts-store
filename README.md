# PC Parts E-Commerce Store

**Author:** Justin Dostal  
**Technologies:** Python · Flask · SQLite · JavaScript · HTML/CSS

---

## Overview

A full-stack e-commerce web application for browsing, searching, and purchasing computer hardware components. Users can explore products across 11 categories, manage a shopping cart, and track their order history — all backed by a normalized relational database and a Flask REST backend.

Built entirely from scratch without third-party authentication or cart libraries.

---

## Features

- **User authentication** — sign up, log in, and log out with session management
- **Product browsing** — browse 55+ products across 11 categories (CPU, GPU, Motherboard, RAM, Storage, PSU, Cooler, Monitor, Keyboard, Mouse, and more)
- **Product search** — search by name across the full catalog
- **Shopping cart** — session-based cart with add, update, and remove functionality
- **Inventory validation** — prevents purchasing negative quantities or more than what is in stock; uses a reserved-quantity column to prevent overselling across concurrent sessions
- **Checkout pipeline** — atomically updates inventory and persists order records on purchase
- **Order history** — view past orders with line items, totals, and sortable date ordering
- **Client-side validation** — JavaScript input validation on quantity fields before form submission
- **Product images** — every product has a corresponding image

---

## Project Structure
```
shopping-cart/
│
├── main.py              # Flask application — all routes and backend logic
├── create.sql           # Database schema and seed data
├── computerDatabase.db  # SQLite database (auto-created on first run)
├── templates/           # Jinja2 HTML templates
├── statics/             # Product images and stylesheets
└── README.md
```

---

## Database Schema

| Table | Description |
|---|---|
| `users` | Stores username, password, first and last name |
| `categories` | Product category definitions |
| `parts` | Product catalog with name, price, category, and image |
| `inventory` | Stock levels with a `reserved` column to handle concurrent cart sessions |
| `orders` | Order records tied to a user with timestamp |
| `order_details` | Line items linking orders to parts and quantities |

The `reserved` column in `inventory` is updated when a user adds an item to their cart and released on checkout or removal — preventing two users from purchasing the same last unit simultaneously.

---

## Installation & Running
```bash
git clone https://github.com/justinpdostal/shopping-cart.git
cd shopping-cart
pip install flask
python main.py
```

Then open `http://127.0.0.1:5000` in your browser.

A test account is pre-loaded:
- **Username:** `testuser`
- **Password:** `testpass`

---

## Design Decisions

**Session-based cart** — the cart is stored entirely in the Flask session rather than the database. This keeps the database clean and ensures the cart is user-specific without requiring a separate cart table.

**Reserved inventory** — rather than decrementing stock when a user adds to cart, the app increments a `reserved` counter. This accurately reflects available stock to other users browsing simultaneously, and only commits the final deduction on checkout.

**Atomic checkout** — the checkout route inserts the order, inserts all order detail rows, and decrements inventory in a single database transaction, ensuring no partial orders are recorded if something fails mid-checkout.

**Per-user order numbering** — each user sees their own sequential order numbers (Order #1, #2, etc.) rather than global database IDs, which is more intuitive from a user experience perspective.