      
USE rikkeiclinicdb;

-- 1. Viết lệnh CALL để tái hiện lỗi:
-- (Giả sử chúng cho bệnh nhân có ID là 1, thanh toán 500,000)
CALL PayHospitalFee(1, 500000.00);

-- 2. Lệnh SELECT để kiểm tra tình trạng dữ liệu sau khi xảy ra lỗi:
-- Kiểm tra xem tiền trong ví đã bị trừ hay chưa
SELECT * FROM Wallets WHERE patient_id = 1;
-- Kiểm tra xem công nợ đã được giảm hay chưa 
SELECT * FROM Patient_Invoices WHERE patient_id = 1;

DELIMITER //

CREATE PROCEDURE PayHospitalFee(IN p_patient_id INT, IN p_amount DECIMAL(18,2))
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        -- Gặp sự cố -> HOÀN TÁC lại toàn bộ các thao tác đã chạy trước đó
        ROLLBACK;
        -- Trả lại thông báo lỗi nguyên bản để ứng dụng (app/web) biết hệ thống vừa có lỗi
        RESIGNAL;
    END;

    START TRANSACTION;

        -- Bước 1: Trừ tiền trong ví
        UPDATE Wallets 
        SET balance = balance - p_amount 
        WHERE patient_id = p_patient_id;

        -- test
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Hệ thống gặp sự cố mạng đột ngột!';

        -- Bước 2: Giảm trừ công nợ
        UPDATE Patient_Invoices 
        SET total_due = total_due - p_amount 
        WHERE patient_id = p_patient_id;

    COMMIT;

END //

DELIMITER ;

    