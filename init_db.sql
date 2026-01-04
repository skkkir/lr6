-- Создание базы данных магазина техники
DROP DATABASE IF EXISTS tech_store_db;
CREATE DATABASE tech_store_db;

\c tech_store_db;

-- 1. Таблица категорий товаров
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

-- 2. Таблица поставщиков
CREATE TABLE suppliers (
    supplier_id SERIAL PRIMARY KEY,
    supplier_name VARCHAR(200) NOT NULL,
    contact_person VARCHAR(100),
    contact_phone VARCHAR(20),
    contact_email VARCHAR(100),
    country VARCHAR(50),
    city VARCHAR(50),
    rating INTEGER CHECK (rating >= 1 AND rating <= 5) DEFAULT 3
);

-- 3. Таблица товаров
CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    quantity_in_stock INTEGER NOT NULL DEFAULT 0 CHECK (quantity_in_stock >= 0),
    category_id INTEGER REFERENCES categories(category_id) ON DELETE SET NULL,
    supplier_id INTEGER REFERENCES suppliers(supplier_id) ON DELETE SET NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    warranty_months INTEGER DEFAULT 12
);

-- 4. Таблица клиентов
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    registration_date DATE DEFAULT CURRENT_DATE,
    discount_percent DECIMAL(5,2) DEFAULT 0 CHECK (discount_percent >= 0 AND discount_percent <= 100)
);

-- 5. Таблица сотрудников
CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    position VARCHAR(100),
    hire_date DATE NOT NULL,
    salary DECIMAL(10, 2) CHECK (salary >= 0),
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    department VARCHAR(50),
    manager_id INTEGER REFERENCES employees(employee_id) ON DELETE SET NULL
);

-- 6. Таблица заказов
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id) ON DELETE CASCADE,
    employee_id INTEGER REFERENCES employees(employee_id) ON DELETE SET NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10, 2) CHECK (total_amount >= 0),
    status VARCHAR(20) DEFAULT 'Pending' CHECK (status IN ('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled')),
    payment_method VARCHAR(30),
    shipping_address TEXT
);

-- 7. Таблица позиций заказа
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES products(product_id) ON DELETE RESTRICT,
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10, 2) NOT NULL CHECK (unit_price >= 0),
    discount DECIMAL(5,2) DEFAULT 0 CHECK (discount >= 0 AND discount <= 100),
    CONSTRAINT unique_order_product UNIQUE (order_id, product_id)
);

-- Вставка тестовых данных

-- Категории
INSERT INTO categories (category_name, description) VALUES
('Ноутбуки', 'Портативные компьютеры для работы и игр'),
('Смартфоны', 'Мобильные телефоны и коммуникаторы'),
('Телевизоры', 'Телевизоры, мониторы и дисплеи'),
('Аудиотехника', 'Наушники, колонки, звуковые системы'),
('Бытовая техника', 'Холодильники, стиральные машины, пылесосы'),
('Компьютеры', 'Настольные ПК и комплектующие'),
('Фототехника', 'Фотоаппараты, объективы, аксессуары');

-- Поставщики
INSERT INTO suppliers (supplier_name, contact_person, country, city, rating) VALUES
('TechCorp Inc.', 'Иван Петров', 'Россия', 'Москва', 5),
('Global Electronics', 'John Smith', 'США', 'Нью-Йорк', 4),
('Asian Tech Ltd.', 'Zhang Wei', 'Китай', 'Шэньчжэнь', 4),
('EuroTech GmbH', 'Hans Müller', 'Германия', 'Берлин', 5),
('Японские Технологии', 'Танака Сатоши', 'Япония', 'Токио', 5);

-- Товары
INSERT INTO products (name, description, price, quantity_in_stock, category_id, supplier_id, warranty_months) VALUES
('Ноутбук Gaming Pro X17', 'Игровой ноутбук с RTX 4070, Intel i9-13900HX', 189999.99, 8, 1, 1, 24),
('Ноутбук Ultrabook Air', 'Ультрабук для работы, 13.3", 16GB RAM', 94999.99, 15, 1, 2, 12),
('iPhone 16 Pro 256GB', 'Смартфон Apple, 6.7" Super Retina XDR', 129999.99, 25, 2, 2, 12),
('Samsung Galaxy S24 Ultra', 'Android смартфон с S-Pen, 512GB', 109999.99, 18, 2, 3, 12),
('OLED TV 77" 4K QD-OLED', 'Телевизор Samsung, HDR10+, Smart TV', 299999.99, 5, 3, 3, 36),
('Наушники Sony WH-1000XM5', 'Беспроводные наушники с шумоподавлением', 34999.99, 30, 4, 4, 12),
('Холодильник LG Side-by-Side', 'Холодильник с Ice Maker, 635L', 159999.99, 6, 5, 4, 60),
('Игровой ПК "Predator"', 'Intel i7-14700K, RTX 4080, 32GB RAM', 249999.99, 4, 6, 1, 24),
('Камера Sony Alpha A7IV', 'Зеркальная камера, 33MP, 4K видео', 199999.99, 7, 7, 5, 12),
('Ноутбук Lenovo ThinkPad', 'Бизнес-ноутбук, Intel i7, 16GB RAM', 89999.99, 12, 1, 1, 36);

-- Клиенты
INSERT INTO customers (first_name, last_name, email, phone, address, discount_percent) VALUES
('Алексей', 'Иванов', 'alex.ivanov@mail.ru', '+79161234567', 'Москва, ул. Тверская, 15', 5.0),
('Мария', 'Сидорова', 'maria.sidorova@gmail.com', '+79262345678', 'Санкт-Петербург, Невский пр., 45', 0.0),
('Дмитрий', 'Петров', 'dmitry.petrov@yandex.ru', '+79373456789', 'Екатеринбург, ул. Ленина, 78', 10.0),
('Екатерина', 'Смирнова', 'ekaterina.smirnova@mail.ru', '+79484567890', 'Новосибирск, Красный пр., 120', 0.0),
('Иван', 'Козлов', 'ivan.kozlov@gmail.com', '+79595678901', 'Казань, ул. Баумана, 34', 3.0),
('Анна', 'Морозова', 'anna.morozova@yandex.ru', '+79606789012', 'Ростов-на-Дону, пр. Ворошиловский, 56', 0.0);

-- Сотрудники
INSERT INTO employees (first_name, last_name, position, hire_date, salary, email, department) VALUES
('Ольга', 'Козлова', 'Менеджер по продажам', '2023-01-15', 120000, 'olga.kozlova@techstore.ru', 'Продажи'),
('Сергей', 'Новиков', 'Старший продавец', '2023-03-20', 95000, 'sergey.novikov@techstore.ru', 'Продажи'),
('Анна', 'Морозова', 'Управляющий магазином', '2022-11-10', 180000, 'anna.morozova@techstore.ru', 'Управление'),
('Максим', 'Волков', 'Технический специалист', '2023-05-10', 80000, 'maxim.volkov@techstore.ru', 'Техподдержка'),
('Елена', 'Соколова', 'Маркетолог', '2023-02-01', 110000, 'elena.sokolova@techstore.ru', 'Маркетинг');

-- Заказы
INSERT INTO orders (customer_id, employee_id, total_amount, status, payment_method) VALUES
(1, 1, 189999.99, 'Delivered', 'Credit Card'),
(2, 2, 234999.98, 'Processing', 'Bank Transfer'),
(3, 1, 34999.99, 'Shipped', 'Cash'),
(4, 2, 299999.99, 'Pending', 'Credit Card'),
(5, 1, 129999.99, 'Delivered', 'Online Payment'),
(1, 2, 89999.99, 'Delivered', 'Credit Card'),
(6, 1, 199999.99, 'Processing', 'Bank Transfer');

-- Позиции заказов
INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount) VALUES
(1, 1, 1, 189999.99, 0),
(2, 3, 1, 129999.99, 0),
(2, 5, 1, 104999.99, 0),
(3, 6, 1, 34999.99, 0),
(4, 5, 1, 299999.99, 5.0),
(5, 4, 1, 109999.99, 0),
(5, 2, 1, 20000.00, 0),
(6, 10, 1, 89999.99, 0),
(7, 9, 1, 199999.99, 0);

-- Обновление общей суммы заказов
UPDATE orders o
SET total_amount = (
    SELECT SUM(oi.quantity * oi.unit_price * (1 - oi.discount/100))
    FROM order_items oi
    WHERE oi.order_id = o.order_id
)
WHERE EXISTS (
    SELECT 1 FROM order_items oi WHERE oi.order_id = o.order_id
);

-- Создание индексов для оптимизации
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_products_supplier ON products(supplier_id);
CREATE INDEX idx_products_price ON products(price);
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orders_employee ON orders(employee_id);
CREATE INDEX idx_orders_date ON orders(order_date);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_order_items_product ON order_items(product_id);
CREATE INDEX idx_customers_email ON customers(email);

-- Создание представлений
CREATE VIEW v_product_details AS
SELECT 
    p.product_id,
    p.name as product_name,
    p.price,
    p.quantity_in_stock,
    c.category_name,
    s.supplier_name,
    s.country
FROM products p
JOIN categories c ON p.category_id = c.category_id
JOIN suppliers s ON p.supplier_id = s.supplier_id;

CREATE VIEW v_monthly_sales_report AS
SELECT 
    EXTRACT(YEAR FROM o.order_date) as year,
    EXTRACT(MONTH FROM o.order_date) as month,
    COUNT(DISTINCT o.order_id) as order_count,
    COUNT(oi.order_item_id) as item_count,
    SUM(o.total_amount) as total_sales,
    AVG(o.total_amount) as avg_order_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'Delivered'
GROUP BY EXTRACT(YEAR FROM o.order_date), EXTRACT(MONTH FROM o.order_date)
ORDER BY year DESC, month DESC;

CREATE VIEW v_top_customers AS
SELECT 
    c.customer_id,
    c.first_name || ' ' || c.last_name as customer_name,
    COUNT(o.order_id) as total_orders,
    SUM(o.total_amount) as total_spent,
    AVG(o.total_amount) as avg_order_value,
    MAX(o.order_date) as last_order_date
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.status = 'Delivered'
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING SUM(o.total_amount) > 100000
ORDER BY total_spent DESC;

-- Создание функции для расчета скидки
CREATE OR REPLACE FUNCTION calculate_discount(customer_id INTEGER, product_price DECIMAL)
RETURNS DECIMAL AS $$
DECLARE
    customer_discount DECIMAL;
    final_price DECIMAL;
BEGIN
    -- Получаем скидку клиента
    SELECT discount_percent INTO customer_discount
    FROM customers WHERE customer_id = $1;
    
    -- Если скидка не найдена, используем 0
    IF customer_discount IS NULL THEN
        customer_discount := 0;
    END IF;
    
    -- Рассчитываем финальную цену
    final_price := product_price * (1 - customer_discount / 100);
    
    RETURN final_price;
END;
$$ LANGUAGE plpgsql;

-- Создание триггера для обновления времени изменения товара
CREATE OR REPLACE FUNCTION update_product_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.last_updated = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER product_update_timestamp
BEFORE UPDATE ON products
FOR EACH ROW
EXECUTE FUNCTION update_product_timestamp();

-- Комментарии к таблицам
COMMENT ON TABLE categories IS 'Категории товаров магазина техники';
COMMENT ON TABLE products IS 'Товары с ценами и остатками на складе';
COMMENT ON TABLE customers IS 'Клиенты магазина';
COMMENT ON TABLE employees IS 'Сотрудники магазина';
COMMENT ON TABLE orders IS 'Заказы клиентов';
COMMENT ON TABLE order_items IS 'Позиции в заказах';

-- Проверка данных
SELECT '✅ База данных успешно создана!' as message;
SELECT COUNT(*) as total_categories FROM categories;
SELECT COUNT(*) as total_products FROM products;
SELECT COUNT(*) as total_customers FROM customers;
SELECT COUNT(*) as total_orders FROM orders;