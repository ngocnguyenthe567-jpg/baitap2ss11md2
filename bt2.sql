
USE md2;


DELIMITER //

CREATE PROCEDURE sp_execute_withdrawal(
    IN p_wallet_id INT, 
    IN p_withdraw_amount DECIMAL(15,2)
)
BEGIN
    DECLARE v_remaining_balance DECIMAL(15,2);
    START TRANSACTION;


    UPDATE user_wallets 
    SET current_balance = current_balance - p_withdraw_amount 
    WHERE wallet_id = p_wallet_id;


    SELECT current_balance INTO v_remaining_balance 
    FROM user_wallets 
    WHERE wallet_id = p_wallet_id;

 
    IF v_remaining_balance < 0 THEN
        -- Kịch bản lỗi: Số dư không đủ điều kiện khống chế -> Hoàn tác
        ROLLBACK;
        SELECT CONCAT('Thao tác không thành công! Quỹ dư không khả dụng. Hạn mức hiện tại: ', 
                      (v_remaining_balance + p_withdraw_amount)) AS notification_message;
    ELSE
        -- Kịch bản chuẩn: Giao dịch đáp ứng quy định -> Ghi nhận dữ liệu
        COMMIT;
        SELECT CONCAT('Yêu cầu rút tiền hoàn tất! Quỹ dư khả dụng mới là: ', v_remaining_balance) AS notification_message;
    END IF;

END //

DELIMITER ;



CALL sp_execute_withdrawal(2, 500000);

SELECT * FROM user_wallets WHERE wallet_id = 2;



UPDATE user_wallets SET current_balance = 300000 WHERE wallet_id = 2;

CALL sp_execute_withdrawal(2, 100000);


SELECT * FROM user_wallets WHERE wallet_id = 2;