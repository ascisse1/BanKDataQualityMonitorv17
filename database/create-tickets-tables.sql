-- Create Tickets and Related Tables for MySQL
-- Run this to set up the ticket system

-- Create users table if not exists
CREATE TABLE IF NOT EXISTS `users` (
                                       `id` int NOT NULL AUTO_INCREMENT,
                                       `username` varchar(50) NOT NULL,
    `email` varchar(100) NOT NULL,
    `password_hash` varchar(255) NOT NULL,
    `full_name` varchar(100) DEFAULT NULL,
    `role` varchar(50) NOT NULL,
    `department` varchar(50) DEFAULT NULL,
    `agency_code` varchar(5) DEFAULT NULL,
    `status` varchar(50) NOT NULL,
    `last_login` timestamp NULL DEFAULT NULL,
    `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `username` (`username`),
    UNIQUE KEY `email` (`email`),
    KEY `idx_users_role` (`role`),
    KEY `idx_users_status` (`status`),
    KEY `idx_users_agency_code` (`agency_code`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create tickets table
CREATE TABLE IF NOT EXISTS `tickets` (
                                         `id` bigint NOT NULL AUTO_INCREMENT,
                                         `agency_code` varchar(5) NOT NULL,
    `assigned_at` datetime(6) DEFAULT NULL,
    `cli` varchar(15) NOT NULL,
    `client_name` varchar(200) DEFAULT NULL,
    `client_type` varchar(1) DEFAULT NULL,
    `closed_at` datetime(6) DEFAULT NULL,
    `created_at` datetime(6) NOT NULL,
    `priority` enum('LOW','MEDIUM','HIGH','CRITICAL') NOT NULL,
    `resolved_incidents` int DEFAULT NULL,
    `sla_breached` bit(1) DEFAULT NULL,
    `sla_deadline` datetime(6) DEFAULT NULL,
    `status` enum('DETECTED','ASSIGNED','IN_PROGRESS','PENDING_VALIDATION','VALIDATED','UPDATED_CBS','CLOSED','REJECTED') NOT NULL,
    `ticket_number` varchar(50) NOT NULL,
    `total_incidents` int DEFAULT NULL,
    `updated_at` datetime(6) DEFAULT NULL,
    `validated_at` datetime(6) DEFAULT NULL,
    `assigned_by` int DEFAULT NULL,
    `assigned_to` int DEFAULT NULL,
    `closed_by` int DEFAULT NULL,
    `validated_by` int DEFAULT NULL,
    PRIMARY KEY (`id`),
    UNIQUE KEY `ticket_number` (`ticket_number`),
    KEY `FKe8sjfncw99u9isfyab3xlk499` (`assigned_by`),
    KEY `FKmwsov8q6vll6krbx1co2ifp6t` (`assigned_to`),
    KEY `FKb5og2vu5sundwphri47gb6qcd` (`closed_by`),
    KEY `FK66yo3vj7xegxqxa9l31ucfyta` (`validated_by`),
    CONSTRAINT `FK66yo3vj7xegxqxa9l31ucfyta` FOREIGN KEY (`validated_by`) REFERENCES `users` (`id`),
    CONSTRAINT `FKb5og2vu5sundwphri47gb6qcd` FOREIGN KEY (`closed_by`) REFERENCES `users` (`id`),
    CONSTRAINT `FKe8sjfncw99u9isfyab3xlk499` FOREIGN KEY (`assigned_by`) REFERENCES `users` (`id`),
    CONSTRAINT `FKmwsov8q6vll6krbx1co2ifp6t` FOREIGN KEY (`assigned_to`) REFERENCES `users` (`id`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Create ticket_incidents table
CREATE TABLE IF NOT EXISTS `ticket_incidents` (
                                                  `id` bigint NOT NULL AUTO_INCREMENT,
                                                  `ticket_id` bigint NOT NULL,
                                                  `incident_type` varchar(50) NOT NULL,
    `category` varchar(50) NOT NULL,
    `field_name` varchar(50) NOT NULL,
    `field_label` varchar(100) DEFAULT NULL,
    `old_value` text,
    `new_value` text,
    `status` varchar(20) DEFAULT 'pending',
    `resolved` bit(1) DEFAULT b'0',
    `resolved_at` datetime(6) DEFAULT NULL,
    `notes` text,
    `created_at` datetime(6) DEFAULT CURRENT_TIMESTAMP(6),
    `updated_at` datetime(6) DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`id`),
    KEY `idx_ticket_incidents_ticket_id` (`ticket_id`),
    KEY `idx_ticket_incidents_type` (`incident_type`),
    KEY `idx_ticket_incidents_category` (`category`),
    KEY `idx_ticket_incidents_status` (`status`),
    CONSTRAINT `fk_ticket_incidents_ticket` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Create ticket_comments table
CREATE TABLE IF NOT EXISTS `ticket_comments` (
                                                 `id` bigint NOT NULL AUTO_INCREMENT,
                                                 `ticket_id` bigint NOT NULL,
                                                 `user_id` int NOT NULL,
                                                 `comment` text NOT NULL,
                                                 `comment_type` varchar(20) DEFAULT 'general',
    `is_internal` bit(1) DEFAULT b'0',
    `created_at` datetime(6) DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`id`),
    KEY `idx_ticket_comments_ticket_id` (`ticket_id`),
    KEY `idx_ticket_comments_user_id` (`user_id`),
    KEY `idx_ticket_comments_created_at` (`created_at`),
    CONSTRAINT `fk_ticket_comments_ticket` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_ticket_comments_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Create ticket_documents table
CREATE TABLE IF NOT EXISTS `ticket_documents` (
                                                  `id` bigint NOT NULL AUTO_INCREMENT,
                                                  `ticket_id` bigint NOT NULL,
                                                  `document_name` varchar(255) NOT NULL,
    `document_path` varchar(500) NOT NULL,
    `document_type` varchar(50) DEFAULT NULL,
    `file_size` int DEFAULT NULL,
    `mime_type` varchar(100) DEFAULT NULL,
    `uploaded_by` int NOT NULL,
    `uploaded_at` datetime(6) DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`id`),
    KEY `idx_ticket_documents_ticket_id` (`ticket_id`),
    KEY `idx_ticket_documents_uploaded_by` (`uploaded_by`),
    CONSTRAINT `fk_ticket_documents_ticket` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_ticket_documents_user` FOREIGN KEY (`uploaded_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Create ticket_history table
CREATE TABLE IF NOT EXISTS `ticket_history` (
                                                `id` bigint NOT NULL AUTO_INCREMENT,
                                                `ticket_id` bigint NOT NULL,
                                                `action` varchar(100) NOT NULL,
    `previous_status` enum('DETECTED','ASSIGNED','IN_PROGRESS','PENDING_VALIDATION','VALIDATED','UPDATED_CBS','CLOSED','REJECTED') DEFAULT NULL,
    `new_status` enum('DETECTED','ASSIGNED','IN_PROGRESS','PENDING_VALIDATION','VALIDATED','UPDATED_CBS','CLOSED','REJECTED') DEFAULT NULL,
    `previous_value` text,
    `new_value` text,
    `performed_by` int NOT NULL,
    `notes` text,
    `timestamp` datetime(6) DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`id`),
    KEY `idx_ticket_history_ticket_id` (`ticket_id`),
    KEY `idx_ticket_history_performed_by` (`performed_by`),
    KEY `idx_ticket_history_timestamp` (`timestamp`),
    CONSTRAINT `fk_ticket_history_ticket` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_ticket_history_user` FOREIGN KEY (`performed_by`) REFERENCES `users` (`id`) ON DELETE CASCADE
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Create kpis table
CREATE TABLE IF NOT EXISTS `kpis` (
                                      `id` bigint NOT NULL AUTO_INCREMENT,
                                      `date` date NOT NULL,
                                      `metric_name` varchar(100) NOT NULL,
    `metric_value` decimal(10,2) NOT NULL,
    `agency_code` varchar(5) DEFAULT NULL,
    `user_id` int DEFAULT NULL,
    `created_at` datetime(6) DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`id`),
    KEY `idx_kpis_date` (`date`),
    KEY `idx_kpis_metric_name` (`metric_name`),
    KEY `idx_kpis_agency_code` (`agency_code`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Create rpa_jobs table
CREATE TABLE IF NOT EXISTS `rpa_jobs` (
                                          `id` bigint NOT NULL AUTO_INCREMENT,
                                          `job_id` varchar(100) NOT NULL,
    `ticket_id` bigint DEFAULT NULL,
    `robot_name` varchar(100) DEFAULT NULL,
    `status` varchar(20) DEFAULT 'pending',
    `started_at` datetime(6) DEFAULT NULL,
    `completed_at` datetime(6) DEFAULT NULL,
    `error_message` text,
    `execution_details` json DEFAULT NULL,
    `created_at` datetime(6) DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`id`),
    UNIQUE KEY `job_id` (`job_id`),
    KEY `idx_rpa_jobs_ticket_id` (`ticket_id`),
    KEY `idx_rpa_jobs_status` (`status`),
    CONSTRAINT `fk_rpa_jobs_ticket` FOREIGN KEY (`ticket_id`) REFERENCES `tickets` (`id`) ON DELETE SET NULL
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Create validation_rules table
CREATE TABLE IF NOT EXISTS `validation_rules` (
                                                  `id` bigint NOT NULL AUTO_INCREMENT,
                                                  `rule_name` varchar(100) NOT NULL,
    `rule_type` enum('FORMAT','REQUIRED','RANGE','CUSTOM','CONSISTENCY') NOT NULL,
    `field_name` varchar(50) NOT NULL,
    `rule_config` json DEFAULT NULL,
    `error_message` varchar(255) DEFAULT NULL,
    `active` bit(1) DEFAULT b'1',
    `created_at` datetime(6) DEFAULT CURRENT_TIMESTAMP(6),
    `updated_at` datetime(6) DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (`id`),
    KEY `idx_validation_rules_field_name` (`field_name`),
    KEY `idx_validation_rules_active` (`active`)
    ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
