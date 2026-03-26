SELECT
    u.id,
    u.name,
    SUM(o.amount) AS total_amount
FROM users u
         JOIN orders o ON u.id = o.user_id
GROUP BY u.id, u.name
HAVING SUM(o.amount) > 1000;  2.   CREATE INDEX idx_orders_user_amount ON orders(user_id, amount);   EXPLAIN SELECT u.id, u.name, SUM(o.amount) AS total_amount
FROM users u
JOIN orders o ON u.id = o.user_id
GROUP BY u.id, u.name
HAVING SUM(o.amount) > 1000;  



DROP INDEX idx_orders_user_amount ON orders;

SHOW INDEX FROM orders;



DROP PROCEDURE IF EXISTS create_order_with_check;
DELIMITER $$
CREATE PROCEDURE create_order_with_check_two(
    IN p_user_id INT,
    IN p_amount DECIMAL(10,2)
)
BEGIN
    DECLARE total_sum DECIMAL(10,2);
    DECLARE exit handler for sqlexception
        BEGIN
            ROLLBACK;
            SELECT 'Ошибка, транзакция откачена' AS message;
        END;

    START TRANSACTION;

    INSERT INTO orders (user_id, amount, order_date, status)
    VALUES (p_user_id, p_amount, NOW(), 'completed');

    SELECT SUM(amount) INTO total_sum
    FROM orders
    WHERE user_id = p_user_id;

    IF total_sum > 10000 THEN
        ROLLBACK;
        SELECT CONCAT('Превышен лимит (10000 руб.). Текущая сумма: ', total_sum) AS message;
    ELSE
        COMMIT;
        SELECT CONCAT('Заказ оформлен. Общая сумма: ', total_sum) AS message;
    END IF;
END$$
DELIMITER ;

CALL create_order_with_check(2, 12500.00);
