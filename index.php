<?php

require_once __DIR__ . '/autoload.php';

use App\Tables\Shop;
use App\Tables\Client;
use App\Tables\Product;
use App\Tables\Order;
use App\Tables\OrderProduct;

// Подключение к базе
$pdo = new PDO('sqlite:' . __DIR__ . '/database.db');
$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

// ========== SHOP ==========
$shop = new Shop($pdo);

echo "<h2>Shop find(1)</h2>";
print_r($shop->find(1));

echo "<h2>Shop insert</h2>";
$inserted = $shop->insert(['name', 'address'], ['Новый магазин', 'ул. Новая, 1']);
print_r($inserted);

echo "<h2>Shop update</h2>";
$updated = $shop->update($inserted['id'], ['name' => 'Обновлённый магазин']);
print_r($updated);

echo "<h2>Shop get (фильтр по name)</h2>";
print_r($shop->get(['name' => 'Обновлённый магазин']));

echo "<h2>Shop delete</h2>";
var_dump($shop->delete($inserted['id']));

echo "<h2>Shop find после удаления</h2>";
print_r($shop->find($inserted['id']));

// ========== ОСТАЛЬНЫЕ ТАБЛИЦЫ ==========
$client = new Client($pdo);
$product = new Product($pdo);
$order = new Order($pdo);
$orderProduct = new OrderProduct($pdo);

echo "<h2>Client find(1)</h2>";
print_r($client->find(1));

echo "<h2>Product find(1)</h2>";
print_r($product->find(1));

echo "<h2>Order find(1)</h2>";
print_r($order->find(1));

echo "<h2>OrderProduct find(1)</h2>";
print_r($orderProduct->find(1));