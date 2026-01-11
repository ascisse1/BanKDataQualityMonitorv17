-- =====================================================
-- BSIC Data Quality Platform - MySQL Initialization
-- =====================================================
-- This script initializes the MySQL database for Docker
-- It will be executed automatically on first container start

-- Create database if it doesn't exist
CREATE DATABASE IF NOT EXISTS bank_data_quality CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE bank_data_quality;

-- Grant privileges to application user
GRANT ALL PRIVILEGES ON bank_data_quality.* TO 'bsic_user'@'%';
FLUSH PRIVILEGES;

-- Note: Tables will be created by Flyway migrations in the Spring Boot backend
-- This script only ensures the database exists and the user has proper permissions

SELECT 'MySQL database initialized successfully' AS Status;
