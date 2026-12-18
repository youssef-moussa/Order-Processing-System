USE Order_Processing_System;

DELIMITER $$

-- 1. Block negative stock
CREATE TRIGGER trg_book_no_negative_stock
BEFORE UPDATE ON book
FOR EACH ROW
BEGIN
    IF NEW.quantity < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock quantity cannot be negative!';
    END IF;
END$$

-- 2. Auto-place a publisher order when stock crosses below the threshold
CREATE TRIGGER trg_book_reorder
AFTER UPDATE ON book
FOR EACH ROW
BEGIN
    IF OLD.quantity >= NEW.threshold AND NEW.quantity < NEW.threshold THEN
        INSERT INTO publisher_order (isbn, quantity)
        VALUES (NEW.isbn, 5);
    END IF;
END$$

-- 3. Confirming an order adds its quantity to stock
CREATE TRIGGER trg_porder_confirm
AFTER UPDATE ON publisher_order
FOR EACH ROW
BEGIN
    IF OLD.status = 'Pending' AND NEW.status = 'Confirmed' THEN
        UPDATE book
        SET quantity = quantity + NEW.quantity
        WHERE isbn = NEW.isbn;
    END IF;
END$$

-- 4. Can't change status from confirmed to pending
CREATE TRIGGER trg_no_switch
BEFORE UPDATE ON publisher_order
FOR EACH ROW
BEGIN
    IF OLD.status = 'Confirmed' AND NEW.status = 'Pending' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Cannot change state from Confirmed to Pending!';
    END IF;
END$$

DELIMITER ;