-- Database: demo_db (create manually if not already created)
-- CREATE DATABASE demo_db;

\c demo_db;

CREATE TABLE IF NOT EXISTS products (
    id    BIGSERIAL PRIMARY KEY,
    name  VARCHAR(255) NOT NULL,
    price DOUBLE PRECISION NOT NULL
);

-- Sample data (optional)
-- INSERT INTO products (name, price) VALUES ('Laptop', 999.99);
-- INSERT INTO products (name, price) VALUES ('Mouse', 29.99);
