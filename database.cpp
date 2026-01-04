#include "database.hpp"
#include "config.hpp"
#include <iostream>

Database::Database() : conn(nullptr), connected(false) {}

Database::~Database() {
    disconnect();
}

bool Database::connect() {
    try {
        std::string conn_str = "dbname=" + DB_NAME +
                               " user=" + DB_USER +
                               " password=" + DB_PASSWORD +
                               " host=" + DB_HOST +
                               " port=" + DB_PORT;
        conn = new pqxx::connection(conn_str);
        if (conn->is_open()) {
            connected = true;
            std::cout << "✅ Подключение к БД установлено.\n";
            return true;
        } else {
            std::cerr << "❌ Не удалось открыть соединение.\n";
            return false;
        }
    } catch (const std::exception& e) {
        std::cerr << "❌ Ошибка подключения: " << e.what() << "\n";
        return false;
    }
}

void Database::disconnect() {
    if (conn) {
        if (conn->is_open()) {
            conn->close();  // Используем close() вместо disconnect()
        }
        delete conn;
        conn = nullptr;
    }
    connected = false;
}

bool Database::isConnected() const {
    return connected;
}

pqxx::connection& Database::getConnection() {
    return *conn;
}

bool Database::createTables() {
    try {
        pqxx::work txn(*conn);
        
        // Удаляем таблицы если существуют (в обратном порядке из-за foreign keys)
        txn.exec("DROP TABLE IF EXISTS order_items CASCADE;");
        txn.exec("DROP TABLE IF EXISTS orders CASCADE;");
        txn.exec("DROP TABLE IF EXISTS products CASCADE;");
        txn.exec("DROP TABLE IF EXISTS categories CASCADE;");
        txn.exec("DROP TABLE IF EXISTS customers CASCADE;");

        txn.exec(R"(
            CREATE TABLE customers (
                id SERIAL PRIMARY KEY,
                name VARCHAR(100) NOT NULL,
                email VARCHAR(100) UNIQUE NOT NULL,
                phone VARCHAR(20)
            );
        )");

        txn.exec(R"(
            CREATE TABLE categories (
                id SERIAL PRIMARY KEY,
                name VARCHAR(50) NOT NULL
            );
        )");

        txn.exec(R"(
            CREATE TABLE products (
                id SERIAL PRIMARY KEY,
                name VARCHAR(150) NOT NULL,
                category_id INT REFERENCES categories(id),
                price DECIMAL(10,2) NOT NULL,
                stock INT NOT NULL
            );
        )");

        txn.exec(R"(
            CREATE TABLE orders (
                id SERIAL PRIMARY KEY,
                customer_id INT REFERENCES customers(id),
                order_date DATE NOT NULL DEFAULT CURRENT_DATE,
                total_amount DECIMAL(10,2)
            );
        )");

        txn.exec(R"(
            CREATE TABLE order_items (
                id SERIAL PRIMARY KEY,
                order_id INT REFERENCES orders(id),
                product_id INT REFERENCES products(id),
                quantity INT NOT NULL,
                price DECIMAL(10,2) NOT NULL
            );
        )");

        txn.commit();
        std::cout << "✅ Таблицы созданы.\n";
        return true;
    } catch (const std::exception& e) {
        std::cerr << "❌ Ошибка создания таблиц: " << e.what() << "\n";
        return false;
    }
}

bool Database::insertSampleData() {
    try {
        pqxx::work txn(*conn);

        txn.exec(R"(
            INSERT INTO customers (name, email, phone) VALUES
            ('Иван Петров', 'ivan@mail.ru', '+79161234567'),
            ('Мария Сидорова', 'maria@mail.ru', '+79167654321'),
            ('Тест Клиент', 'test@test.ru', '+79160000000');
        )");

        txn.exec(R"(
            INSERT INTO categories (name) VALUES
            ('Ноутбуки'),
            ('Смартфоны'),
            ('Наушники'),
            ('Планшеты');
        )");

        txn.exec(R"(
            INSERT INTO products (name, category_id, price, stock) VALUES
            ('MacBook Pro 16"', 1, 150000.00, 10),
            ('iPhone 15 Pro', 2, 90000.00, 25),
            ('Samsung Galaxy S24', 2, 70000.00, 15),
            ('Sony WH-1000XM5', 3, 30000.00, 30),
            ('iPad Air', 4, 60000.00, 20);
        )");

        txn.exec(R"(
            INSERT INTO orders (customer_id, total_amount) VALUES
            (1, 180000.00),
            (2, 70000.00),
            (1, 30000.00);
        )");

        txn.exec(R"(
            INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
            (1, 1, 1, 150000.00),
            (1, 4, 1, 30000.00),
            (2, 3, 1, 70000.00),
            (3, 4, 1, 30000.00);
        )");

        txn.commit();
        std::cout << "✅ Тестовые данные добавлены.\n";
        return true;
    } catch (const std::exception& e) {
        std::cerr << "❌ Ошибка вставки данных: " << e.what() << "\n";
        return false;
    }
}