/* 
 * BÀI TẬP: FIX BUG MODULE "BIỂU ĐỒ DOANH THU THEO THÀNH PHỐ"
 * --------------------------------------------------------
 * PHÂN TÍCH LỖI:
 * 1. SQL tuân thủ thứ tự thực thi (Execution Order): FROM -> WHERE -> GROUP BY -> HAVING -> SELECT.
 * 2. Mệnh đề WHERE lọc dữ liệu THÔ (từng dòng) trước khi gom nhóm. 
 * 3. SUM() là hàm gộp (Aggregate), chỉ có giá trị SAU KHI đã GROUP BY.
 * 4. Do đó, không thể dùng SUM() trong WHERE. Phải dùng HAVING để lọc dữ liệu sau khi đã nhóm.
 */

-- [Thực thi]: Câu lệnh SQL chuẩn mực để cung cấp dữ liệu cho biểu đồ
SELECT 
    city, 
    SUM(total_price) AS revenue
FROM 
    Bookings
-- Bước 1: Lọc bỏ các đơn hàng chưa hoàn tất ở tầng dữ liệu thô
WHERE 
    status = 'COMPLETED'
-- Bước 2: Nhóm dữ liệu theo từng thành phố
GROUP BY 
    city
-- Bước 3: Lọc các nhóm có tổng doanh thu lớn hơn 0 (Dùng HAVING thay vì WHERE)
HAVING 
    SUM(total_price) > 0;

/* 
 * KẾT QUẢ: Truy vấn sẽ trả về đúng tổng doanh thu thực tế của từng thành phố,
 * đảm bảo không bị lỗi cú pháp và đáp ứng yêu cầu của Ban Giám đốc.
 */