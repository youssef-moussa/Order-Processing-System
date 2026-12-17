DROP DATABASE IF EXISTS Order_Processing_System;
CREATE DATABASE Order_Processing_System;

USE Order_Processing_System;

CREATE TABLE admin (
    admin_id INT PRIMARY KEY AUTO_INCREMENT,
    `name` VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hashed VARCHAR(255) NOT NULL
);

CREATE TABLE customer (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hashed VARCHAR(255) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone_number VARCHAR(15) NOT NULL,
    shipping_address VARCHAR(255) NOT NULL
);

CREATE TABLE publisher (
    pub_id INT PRIMARY KEY AUTO_INCREMENT,
    `name` VARCHAR(50) NOT NULL,
    `address` VARCHAR(255) NOT NULL,
    phone_number VARCHAR(15) NOT NULL
);

CREATE TABLE author (
    author_id INT PRIMARY KEY AUTO_INCREMENT,
    `name` VARCHAR(50) NOT NULL
);

CREATE TABLE book (
    isbn VARCHAR(17) PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    pub_id INT NOT NULL,
    publication_year YEAR NOT NULL,
    selling_price DECIMAL(10,2) NOT NULL CHECK (selling_price > 0),
    category VARCHAR(10) NOT NULL 
      CHECK (category IN ('Science', 'Art', 'Religion', 'History', 'Geography')),
    quantity INT NOT NULL DEFAULT 0 CHECK (quantity >= 0),
    threshold INT NOT NULL CHECK (threshold >= 0),
    FOREIGN KEY (pub_id) REFERENCES publisher (pub_id) ON DELETE RESTRICT
);

CREATE TABLE book_author (
    isbn VARCHAR(17) NOT NULL,
    author_id INT NOT NULL,
    PRIMARY KEY (isbn, author_id),
    FOREIGN KEY (isbn) REFERENCES book (isbn) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES author (author_id) ON DELETE CASCADE
);

CREATE TABLE publisher_order (
    porder_id INT PRIMARY KEY AUTO_INCREMENT,
    isbn VARCHAR(17) NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `status` VARCHAR(10) NOT NULL DEFAULT 'Pending' CHECK (`status` IN ('Pending', 'Confirmed')),
    FOREIGN KEY (isbn) REFERENCES book (isbn) ON DELETE RESTRICT
);

CREATE TABLE cart (
    cart_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL UNIQUE,
    FOREIGN KEY (customer_id) REFERENCES customer (customer_id) ON DELETE CASCADE
);

CREATE TABLE cart_item (
    cart_id INT NOT NULL,
    isbn VARCHAR(17) NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (cart_id, isbn),
    FOREIGN KEY (cart_id) REFERENCES cart (cart_id) ON DELETE CASCADE,
    FOREIGN KEY (isbn) REFERENCES book (isbn) ON DELETE CASCADE
);

CREATE TABLE sale_order (
    sale_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_price DECIMAL(10,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (customer_id) REFERENCES customer (customer_id) ON DELETE RESTRICT
);

CREATE TABLE sale_order_item (
    sale_id INT NOT NULL,
    isbn VARCHAR(17) NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (sale_id, isbn),
    FOREIGN KEY (sale_id) REFERENCES sale_order (sale_id) ON DELETE RESTRICT,
    FOREIGN KEY (isbn) REFERENCES book (isbn) ON DELETE RESTRICT
);
