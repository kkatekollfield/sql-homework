PRAGMA foreign_keys = ON;

-- Задание 2. Создание таблиц

DROP TABLE IF EXISTS order_product;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS product;
DROP TABLE IF EXISTS client;
DROP TABLE IF EXISTS shop;

CREATE TABLE shop (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    address TEXT
);

CREATE TABLE client (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    phone TEXT,
    birthday TEXT
);

CREATE TABLE product (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    price REAL NOT NULL,
    count INTEGER NOT NULL,
    shop_id INTEGER,
    FOREIGN KEY (shop_id) REFERENCES shop(id)
);

CREATE TABLE orders (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    created_at TEXT NOT NULL,
    shop_id INTEGER,
    client_id INTEGER,
    FOREIGN KEY (shop_id) REFERENCES shop(id),
    FOREIGN KEY (client_id) REFERENCES client(id)
);

CREATE TABLE order_product (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id INTEGER,
    product_id INTEGER,
    price REAL NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES product(id)
);

INSERT INTO shop (name, address) VALUES
('Магазин 1', 'ул. Ленина, 1'),
('Магазин 2', 'ул. Пушкина, 2'),
('Магазин 3', 'ул. Гоголя, 3'),
('Магазин 4', 'ул. Чехова, 4'),
('Магазин 5', 'ул. Толстого, 5');

INSERT INTO client (name, phone, birthday) VALUES
('Иван Иванов', '+7-900-111-11-11', '1990-05-15'),
('Петр Петров', '+7-900-222-22-22', '1985-10-20'),
('Анна Аннова', '+7-900-333-33-33', '1995-03-08'),
('Мария Марова', '+7-900-444-44-44', '1992-07-01'),
('Сидор Сидоров', '+7-900-555-55-55', '1988-12-25');

INSERT INTO product (name, price, count, shop_id) VALUES
('Хлеб', 30.50, 100, 1),
('Молоко', 80.00, 50, 1),
('Сыр', 250.00, 20, 2),
('Масло', 120.00, 30, 2),
('Яйца', 90.00, 40, 3);

INSERT INTO orders (created_at, shop_id, client_id) VALUES
('2024-01-10 10:00:00', 1, 1),
('2024-01-15 12:30:00', 1, 2),
('2024-03-06 10:00:00', 2, 3),
('2024-02-20 14:00:00', 3, 4),
('2024-03-05 16:45:00', 4, 5);

INSERT INTO order_product (order_id, product_id, price) VALUES
(1, 1, 25.00),
(1, 2, 80.00),
(2, 3, 250.00),
(3, 4, 135.00),
(4, 5, 90.00);


-- Задание 2.1. Дополнительное задание со звёздочкой

SELECT 
    client.name,
    SUM(order_product.price) AS total
FROM client
JOIN orders ON client.id = orders.client_id
JOIN order_product ON orders.id = order_product.order_id
WHERE ABS(
    julianday(date(orders.created_at)) - 
    julianday(strftime('%Y', orders.created_at) || '-' || strftime('%m-%d', client.birthday))
) <= 3
GROUP BY client.id;

-- Задание 2.2. Дополнительное задание со звёздочкой

SELECT 
    order_product.order_id,
    product.name,
    order_product.price AS old_price,
    product.price AS current_price,
    order_product.price - product.price AS difference
FROM order_product
JOIN product ON order_product.product_id = product.id
WHERE order_product.price != product.price;

-- Задание 2.3. Дополнительное задание со звёздочкой

SELECT shop.name, SUM(order_product.price) AS profit
FROM shop
JOIN orders ON shop.id = orders.shop_id
JOIN order_product ON orders.id = order_product.order_id
GROUP BY shop.id
ORDER BY profit DESC
LIMIT 1;

SELECT shop.name, COUNT(orders.id) AS order_count
FROM shop
JOIN orders ON shop.id = orders.shop_id
GROUP BY shop.id
ORDER BY order_count DESC
LIMIT 1;


-- Задание 3. PHP и SQLite

-- Классы-обертки для таблиц (App/Tables/Shop.php и др.)
-- реализуют интерфейс DatabaseWrapper (App/DatabaseWrapper.php)
-- через базовый класс BaseTable (App/BaseTable.php).
--
-- Примеры SQL-запросов, которые генерирует BaseTable:
--
-- insert:
--   INSERT INTO shop (name, address) VALUES (:name, :address)
--
-- update:
--   UPDATE shop SET name = :name, address = :address WHERE id = :id
--
-- find:
--   SELECT * FROM shop WHERE id = :id
--
-- delete:
--   DELETE FROM shop WHERE id = :id
--
-- get (фильтр):
--   SELECT * FROM shop WHERE name = :name AND address = :address