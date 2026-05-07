/* * TỔNG HỢP LỜI GIẢI BÀI TẬP THỰC HÀNH SQL - RIKKEI EDUCATION
 * Người thực hiện: Nguyễn Trọng Khang
 * MSSV: N25DTCN028
 * ---------------------------------------------------------
 */

-- =========================================================
-- BÀI 1: FIX BUG MODULE "BIỂU ĐỒ DOANH THU THEO THÀNH PHỐ"
-- =========================================================
/* * PHÂN TÍCH LỖI (Execution Order):
 * - Nguyên nhân: Dùng hàm gộp SUM(total_price) trong mệnh đề WHERE.
 * - Giải thích: Thứ tự thực thi của SQL là FROM -> WHERE -> GROUP BY -> HAVING. 
 * WHERE chạy TRƯỚC khi máy tính gom nhóm, nên tại bước này máy chưa biết "Tổng" là bao nhiêu.
 * GIẢI PHÁP: Chuyển điều kiện lọc tổng doanh thu sang mệnh đề HAVING.
 */

SELECT 
    city, 
    SUM(total_price) AS revenue
FROM 
    Bookings
-- Lọc các đơn hàng thô đã hoàn tất
WHERE 
    status = 'COMPLETED'
GROUP BY 
    city
-- Lọc kết quả doanh thu sau khi đã tính toán gom nhóm
HAVING 
    SUM(total_price) > 0;


-- =========================================================
-- BÀI 2: TÍNH NĂNG "GIÁ CHỈ TỪ..." TRÊN DANH SÁCH KHÁCH SẠN
-- =========================================================
/* * PHÂN TÍCH LỖI (ONLY_FULL_GROUP_BY):
 * - Nguyên nhân: Cố tình nhét cột 'room_name' vào SELECT khi GROUP BY hotel_id.
 * - Giải thích: Một khách sạn có nhiều phòng. Nếu không gom nhóm theo tên phòng, 
 * SQL không thể biết phải lấy "tên" phòng nào để hiển thị đi kèm với giá thấp nhất.
 * GIẢI PHÁP: Loại bỏ room_name để đảm bảo tính nhất quán của dữ liệu.
 */

SELECT 
    hotel_id, 
    MIN(price_per_night) AS min_price
FROM 
    Rooms
GROUP BY 
    hotel_id;


-- =========================================================
-- BÀI 3: SỬA LỖI MODULE "KHUYẾN MÃI NGẪU NHIÊN" (ƯU TIÊN TOÁN TỬ)
-- =========================================================
/* * PHÂN TÍCH LỖI (Operator Precedence):
 * - Nguyên nhân: Toán tử AND có độ ưu tiên cao hơn OR.
 * - Giải thích: Câu lệnh cũ bị hiểu là: (Quận 1) HOẶC (Quận 3 VÀ rating > 4.0). 
 * Do đó, các quán ở Quận 1 dù rating thấp vẫn bị lấy ra.
 * GIẢI PHÁP: Sử dụng cặp ngoặc đơn () để nhóm các điều kiện Quận lại với nhau.
 */

SELECT 
    restaurant_name, 
    address, 
    rating
FROM 
    Restaurants
WHERE 
    (district = 'Quận 1' OR district = 'Quận 3') 
    AND rating > 4.0;


-- =========================================================
-- BÀI 4: TOOL "TRUY QUÉT TÀI KHOẢN ĐẦU CƠ" (ANTI-FRAUD)
-- =========================================================
/* * PHÂN TÍCH KỸ THUẬT (Conditional Aggregation):
 * - Logic: Kết hợp SUM với CASE WHEN để đếm riêng số đơn bị hủy.
 * - Giải thích: Ta gán giá trị 1 cho đơn CANCELLED và 0 cho đơn khác, 
 * giúp đếm chính xác vi phạm mà không cần viết nhiều Subquery phức tạp.
 */

SELECT 
    user_id,
    COUNT(*) AS total_bookings,
    SUM(CASE WHEN status = 'CANCELLED' THEN 1 ELSE 0 END) AS cancelled_count
FROM 
    Bookings
GROUP BY 
    user_id
-- Lọc các user thỏa mãn đồng thời cả 2 ngưỡng nghi vấn gian lận
HAVING 
    COUNT(*) >= 10 
    AND SUM(CASE WHEN status = 'CANCELLED' THEN 1 ELSE 0 END) > 5;


-- =========================================================
-- BÀI 5: BÁO CÁO "KHÁCH SẠN ĐẠT CHUẨN" (TỐI ƯU PERFORMANCE)
-- =========================================================
/* * PHÂN TÍCH KỸ THUẬT (Filter Early Strategy):
 * - Chiến thuật: Lọc sớm bằng WHERE luôn tốt hơn lọc trễ bằng HAVING.
 * - Giải thích: Loại bỏ đơn rác ngay từ đầu giúp giảm tải cực lớn cho RAM và CPU 
 * vì máy không phải tính toán trên những dữ liệu không cần thiết.
 */

SELECT 
    hotel_id,
    COUNT(*) AS completed_count,
    AVG(total_price) AS avg_revenue
FROM 
    Bookings
-- Loại bỏ đơn rác trước khi đưa vào tính toán gom nhóm
WHERE 
    status = 'COMPLETED'
GROUP BY 
    hotel_id
HAVING 
    COUNT(*) >= 50 
    AND AVG(total_price) > 3000000;


-- =========================================================
-- BÀI 6: CẢNH BÁO "PHÒNG CHẾT" (ANTI-NULL IN NOT IN)
-- =========================================================
/* * PHÂN TÍCH KỸ THUẬT (NOT IN vs LEFT JOIN):
 * - Cảnh báo: NOT IN sẽ trả về rỗng nếu tập dữ liệu so sánh có chứa NULL.
 * - Giải thích: Sử dụng LEFT JOIN + IS NULL là giải pháp an toàn và 
 * hiệu năng cao nhất để tìm ra các bản ghi "mồ côi" chưa từng có giao dịch.
 */

SELECT 
    R.room_id, 
    R.room_name
FROM 
    Rooms R
-- Kết nối bảng phòng với lịch sử đặt phòng
LEFT JOIN 
    Bookings B ON R.room_id = B.room_id
-- Lấy những phòng không tìm thấy bất kỳ ID đặt phòng nào tương ứng
WHERE 
    B.room_id IS NULL;