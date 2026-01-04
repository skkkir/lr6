#include "queries.hpp"
#include <iostream>
#include <iomanip>

void executeQueries(pqxx::connection& conn) {
    try {
        std::cout << "\n=== ВЫПОЛНЕНИЕ ЗАПРОСОВ ===\n";

        // 1. Простой SELECT
        {
            pqxx::work txn(conn);
            std::cout << "1. Все клиенты:\n";
            auto res = txn.exec("SELECT id, name, email FROM customers;");
            for (const auto& row : res) {
                std::cout << row["id"].as<int>() << " | "
                          << row["name"].as<std::string>() << " | "
                          << row["email"].as<std::string>() << "\n";
            }
        }

        // 2. >80000
        {
            pqxx::work txn(conn);
            std::cout << "\n2. Товары дороже 80000:\n";
            auto res = txn.exec("SELECT name, price FROM products WHERE price > 80000;");
            for (const auto& row : res) {
                std::cout << row["name"].as<std::string>() << " | "
                          << row["price"].as<double>() << "\n";
            }
        }

        // 3. JOIN
        {
            pqxx::work txn(conn);
            std::cout << "\n3. Товары с категориями (INNER JOIN):\n";
            auto res = txn.exec(R"(
                SELECT p.name, c.name as category, p.price
                FROM products p
                INNER JOIN categories c ON p.category_id = c.id;
            )");
            for (const auto& row : res) {
                std::cout << row["name"].as<std::string>() << " | "
                          << row["category"].as<std::string>() << " | "
                          << row["price"].as<double>() << "\n";
            }
        }

        // 4. LEFT JOIN
        {
            pqxx::work txn(conn);
            std::cout << "\n4. Все категории и товары (LEFT JOIN):\n";
            auto res = txn.exec(R"(
                SELECT c.name as category, p.name as product
                FROM categories c
                LEFT JOIN products p ON c.id = p.category_id;
            )");
            for (const auto& row : res) {
                std::cout << row["category"].as<std::string>() << " | "
                          << (row["product"].is_null() ? "Нет товаров" : row["product"].as<std::string>()) << "\n";
            }
        }

        // 5. GROUP BY + агрегатная функция
        {
            pqxx::work txn(conn);
            std::cout << "\n5. Сумма заказов по клиентам:\n";
            auto res = txn.exec(R"(
                SELECT c.name, SUM(o.total_amount) as total
                FROM customers c
                JOIN orders o ON c.id = o.customer_id
                GROUP BY c.id;
            )");
            for (const auto& row : res) {
                std::cout << row["name"].as<std::string>() << " | "
                          << row["total"].as<double>() << "\n";
            }
        }

        // 6. >1 товара
        {
            pqxx::work txn(conn);
            std::cout << "\n6. Категории с более чем 1 товаром:\n";
            auto res = txn.exec(R"(
                SELECT c.name, COUNT(p.id) as product_count
                FROM categories c
                LEFT JOIN products p ON c.id = p.category_id
                GROUP BY c.id
                HAVING COUNT(p.id) > 1;
            )");
            for (const auto& row : res) {
                std::cout << row["name"].as<std::string>() << " | "
                          << row["product_count"].as<int>() << "\n";
            }
        }

        // 7. 
        {
            pqxx::work txn(conn);
            std::cout << "\n7. Товары с ценой выше средней:\n";
            auto res = txn.exec(R"(
                SELECT name, price
                FROM products
                WHERE price > (SELECT AVG(price) FROM products);
            )");
            for (const auto& row : res) {
                std::cout << row["name"].as<std::string>() << " | "
                          << row["price"].as<double>() << "\n";
            }
        }

        // 8. 
        {
            pqxx::work txn(conn);
            std::cout << "\n8. Все имена клиентов и названия товаров:\n";
            auto res = txn.exec(R"(
                SELECT name FROM customers
                UNION
                SELECT name FROM products;
            )");
            for (const auto& row : res) {
                std::cout << row["name"].as<std::string>() << "\n";
            }
        }

        // 9. UPDATE
        {
            pqxx::work txn(conn);
            txn.exec("UPDATE products SET price = price * 1.1 WHERE category_id = 2;");
            txn.commit();
            std::cout << "\n9. Цены на смартфоны увеличены на 10%.\n";
        }

        // 10. DELETE
        {
            pqxx::work txn(conn);
            txn.exec("DELETE FROM customers WHERE email LIKE '%test%';");
            txn.commit();
            std::cout << "10. Тестовые клиенты удалены.\n";
        }

        std::cout << "\n✅ Все запросы выполнены.\n";
    } catch (const std::exception& e) {
        std::cerr << "❌ Ошибка в запросах: " << e.what() << "\n";
    }
}