-- Update queue services to match QueueServiceEntity.

ALTER TABLE queue_services
    MODIFY COLUMN name VARCHAR(120) NOT NULL,
    MODIFY COLUMN description VARCHAR(255) NOT NULL,
    ADD COLUMN category VARCHAR(60) NOT NULL DEFAULT 'General',
    ADD COLUMN status VARCHAR(20) NOT NULL DEFAULT 'OPEN',
    ADD COLUMN average_wait_minutes INT NOT NULL DEFAULT 5;

UPDATE queue_services
SET
    category = CASE
        WHEN code = 'PAY' THEN 'Payments'
        WHEN code = 'REG' THEN 'Registration'
        WHEN code = 'PRI' THEN 'Priority'
        WHEN code = 'DOC' THEN 'Documents'
        ELSE 'General'
    END,
    status = CASE
        WHEN active = 1 THEN 'OPEN'
        ELSE 'CLOSED'
    END,
    average_wait_minutes = CASE
        WHEN code = 'PAY' THEN 3
        WHEN code = 'SUP' THEN 4
        ELSE 5
    END;

ALTER TABLE queue_services
    DROP COLUMN active;


-- Update queue entries to match QueueEntry.

ALTER TABLE queue_entries
    DROP FOREIGN KEY fk_queue_account,
    DROP INDEX idx_queue_account,
    DROP COLUMN account_id,
    CHANGE COLUMN created_at joined_at
        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHANGE COLUMN called_at started_at
        TIMESTAMP NULL DEFAULT NULL,
    MODIFY COLUMN ticket_number VARCHAR(32) NULL,
    ADD COLUMN user_email VARCHAR(254) NOT NULL AFTER service_id,
    ADD COLUMN active_user_email VARCHAR(254) NULL AFTER user_email,
    ADD UNIQUE KEY uk_queue_active_user (active_user_email),
    ADD UNIQUE KEY uk_queue_ticket_number (ticket_number),
    ADD KEY idx_queue_entry_user_status (user_email, status);
