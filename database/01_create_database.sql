-- POS System Database Creation Script
-- Run this first to create the database and user

-- Create database
DROP DATABASE IF EXISTS pos_system;
CREATE DATABASE pos_system CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Use the database
USE pos_system;

-- Create user (for production, change password)
-- Note: In XAMPP, you might need to run this from phpMyAdmin or MySQL command line
-- DROP USER IF EXISTS 'pos_user'@'localhost';
-- CREATE USER 'pos_user'@'localhost' IDENTIFIED BY 'pos_password_2024!';
-- GRANT ALL PRIVILEGES ON pos_system.* TO 'pos_user'@'localhost';
-- FLUSH PRIVILEGES;

-- For XAMPP development, we'll use root user
-- In production, create dedicated user with limited privileges
