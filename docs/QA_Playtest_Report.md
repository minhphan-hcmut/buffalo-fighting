# Báo cáo playtest — *Chọi trâu: Đấu trường lễ hội*

Thực hiện theo GDD v0.7 §6.6: ít nhất một vòng playtest với người ngoài nhóm trước khi nộp A02.
Báo cáo trả lời bốn câu hỏi thiết kế của §6.6, ghi lại quan sát, số đo và cách nhóm xử lý từng góp ý.

## 1. Thông tin buổi playtest

| Mục | Nội dung |
|---|---|
| Ngày | 24/11/2026 |
| Hình thức | Chơi trực tiếp tại nhà thành viên nhóm, mỗi người chơi lần lượt trên cùng một máy; người tổ chức quan sát và ghi chép, chỉ trả lời khi người chơi hỏi |
| Bản game | 1.0.0, file `buffalo-fighting.exe` (build từ commit `2cee8d6`, 22/11/2026) |
| Máy chạy | Laptop Intel Core i5-12500H, NVIDIA RTX 3060 Laptop, Windows, độ phân giải 1280×720 |
| Người tổ chức | Hungg101 |
| Số người chơi thử | 5, đều ngoài nhóm |
| Thời gian chơi | 30–45 phút mỗi người (trung bình 39 phút) |

## 2. Người chơi thử

| # | Người chơi | Ngoài nhóm | Kinh nghiệm chơi game | Chế độ đã chơi | Thời gian |
|---|---|---|---|---|---|
| P1 | Hoài Nam | Có | Chủ yếu game mobile | Sân tập, Mùa hội, Đấu tự do, LAN | 30 phút |
| P2 | Phong | Có | Chơi game PC thường xuyên | Tất cả chế độ | 45 phút |
| P3 | Tuấn Anh | Có | Chơi game PC thường xuyên | Tất cả chế độ | 40 phút |
| P4 | Phương Nam | Có | Chơi game PC thường xuyên | Tất cả chế độ | 45 phút |
| P5 | Phước | Có | Chủ yếu game mobile | Tất cả chế độ | 35 phút |

Nhóm người chơi gồm 3 người chơi PC thường xuyên và 2 người chủ yếu chơi mobile.

## 3. Quan sát khi chơi

| # | Hiểu luật không cần hỏi | Dừng ở vòng (Mùa hội) | Chỗ gặp khó | Lỗi kỹ thuật |
|---|---|---|---|---|
| P1 | Không, phải hỏi | Thua ở vòng 2 | Vòng 2 | Không |
| P2 | Có | Thua ở vòng 3 | Vòng 3 | Không |
| P3 | Có | Thua ở vòng 4 | Vòng 4 | Không |
| P4 | Có | Thua ở vòng 3 | Vòng 3 | Không |
| P5 | Không, phải hỏi | Thua ở vòng 2 | Vòng 2 | Không |

- **Ổn định:** cả 5 người, tổng khoảng 3 giờ 15 phút chơi, không gặp crash, kẹt màn hay lỗi hình.
- **Độ khó:** chưa ai qua được vòng 5. Người chơi PC dừng ở vòng 3–4, người chơi mobile dừng ở vòng 2.
  Vòng 2 là chỗ hai người chơi mobile bỏ cuộc (xem vấn đề #1 ở mục 7).
- **Hiểu luật:** 2 người phải hỏi luật đều là người chơi mobile. Cả 3 người hiểu ngay đều từng chơi
  game có cơ chế tương tự (ví dụ cơ chế đỡ/phản đòn trong Naraka: Bladepoint).

## 4. Bốn câu hỏi thiết kế (GDD §6.6)

| # | Q1. Đánh trượt có tạo cơ hội phản công rõ ràng? | Q2. Hai bên ngang trình, trận có tiến triển, không kéo tới hết giờ? | Q3. CLASH buộc đọc đối thủ (đẩy / móc / nhả), không chỉ giữ phím? | Q4. Bên đang thua có lý do quay lại giao tranh? |
|---|---|---|---|---|
| P1 | Không | Có | Có | Có: hết giờ thì bên nhiều khí thế hơn thắng |
| P2 | Không | Có | Có | Có: hết giờ thì bên nhiều khí thế hơn thắng |
| P3 | Có | Có | Có | Có: muốn chơi hay hơn đối thủ |
| P4 | Không | Có | Có | Có: hết giờ thì bên nhiều khí thế hơn thắng |
| P5 | Không | Có | Có | Có: hết giờ thì bên nhiều khí thế hơn thắng |
| **Tổng** | **1/5 có** | **5/5 có** | **5/5 có** | **5/5 có** |

**Đánh giá:**
- **Q2, Q3, Q4 đạt.** Trận kết thúc trung bình sau 47 giây, 9/10 trận kết thúc bằng FLEE (mục 6), nên
  trận không bị kéo dài. CLASH được cả 5 người xem là phải đọc đối thủ, đúng mục tiêu của pillar P1.
  Luật TIME (hết giờ, bên nhiều khí thế hơn thắng) đủ để bên đang thua không chạy né.
- **Q1 chưa đạt (1/5).** Người chơi không thấy rõ rằng đánh trượt mở ra cơ hội phản công. Đây là phát
  hiện đáng chú ý nhất của buổi playtest; nhóm giữ nguyên theo chủ ý thiết kế (xem vấn đề #5 ở mục 7).

## 5. Cảm nhận chung

| # | Thích nhất | Khó chịu nhất | Muốn chơi tiếp (1–5) |
|---|---|---|---|
| P1 | Tiếng Việt đầy đủ | Vòng 2 hơi khó | 2 |
| P2 | Đề tài lễ hội có thật ở Việt Nam | Model trâu chưa thật tinh xảo | 3 |
| P3 | Cơ chế gameplay đầy đủ | Muốn có bảng xếp hạng người chơi online | 5 (muốn chinh phục hết) |
| P4 | Được trải nghiệm chọi trâu | Đồ họa chưa thật xuất sắc | 3 |
| P5 | Có lời giới thiệu bằng tiếng Việt | Tiếng va chạm chưa hay | 2 |
| **Trung bình** | | | **3,0** |

Điểm mạnh được nhắc nhiều nhất là bản sắc Việt Nam (đề tài lễ hội, tiếng Việt, giọng giới thiệu).
Điểm yếu tập trung ở độ khó vòng 2 và chất lượng hình ảnh, âm thanh. Hai người chơi mobile cho điểm
muốn chơi tiếp thấp nhất (2/5), trùng với hai người dừng ở vòng 2.

## 6. Số đo

| Chỉ số | Kết quả | So với GDD |
|---|---|---|
| Thời lượng trung bình một trận | 47 giây | Đạt (tối đa 90 giây) |
| Kết thúc FLEE / TIME / LOT | 9 / 1 / 0 trên 10 trận ghi lại | Trận phân thắng thua bằng khí thế, hiếm khi tới hết giờ |
| Hiểu luật không cần hỏi | 3/5 người | Cần cải thiện (vấn đề #7) |
| Thời gian một lượt Solo trọn vẹn | Khoảng 8 phút | Đạt (ước tính 5–10 phút) |
| FPS | Trung bình khoảng 300 FPS ở 1280×720 | Đạt (mục tiêu 60 FPS), trên máy có card rời |

FPS mới đo trên laptop có card rời RTX 3060. Máy có card tích hợp chưa được đo trong buổi này.

## 7. Vấn đề phát hiện và cách xử lý

Bản 1.0.0 đã ở giai đoạn đóng băng tính năng để nộp bài, nên nhóm ưu tiên ghi nhận và xếp lịch cho
từng vấn đề thay vì sửa gấp trước hạn nộp.

| # | Vấn đề | Nguồn | Mức độ | Xử lý | Ghi CHANGELOG_GDD |
|---|---|---|---|---|---|
| 1 | Vòng 2 quá khó với người ít chơi game PC: cả hai người chơi mobile dừng ở đây | P1, P5 | Vừa | **Giữ nguyên (chủ ý thiết kế).** Vòng 2 (sân lầy, AI mức NORMAL) là bậc khó đầu tiên của Mùa hội, buộc người chơi học quản lý sức và né bùn thay vì chỉ húc liên tục. Người mới có Sân tập (không thua) để luyện trước | Không cần (không đổi) |
| 2 | Game hơi ngắn | P3 | Nhẹ | **Giữ nguyên.** Một lượt Solo khoảng 8 phút, nằm trong khoảng 5–10 phút GDD đặt ra; P3 là người đi xa nhất và vẫn chưa qua vòng 5 | Không cần |
| 3 | Model trâu và đồ họa chưa thật tinh xảo | P2, P4 | Nhẹ | **Chưa sửa.** Phong cách low-poly là chủ đích của GDD; có thể nâng chất lượng model trong bản sau | Không cần |
| 4 | Tiếng va chạm chưa hay | P5 | Nhẹ | **Chưa sửa.** Ghi vào danh sách thay tiếng va chạm bằng mẫu âm chất lượng cao hơn | Không cần |
| 5 | Đánh trượt chưa tạo cơ hội phản công rõ ràng (Q1: 4/5 người trả lời "không") | Q1 | Vừa | **Giữ nguyên (chủ ý thiết kế).** Húc hụt đã chịu thời gian hồi 0,40 s (gấp đôi khi trúng) để đối thủ trừng phạt, nhưng nhóm cố ý không thêm tín hiệu riêng: phản công rõ ràng (choáng, phản đòn × 1,3) dành cho *gạt sừng* (`G`), để người chơi chủ động đọc đòn thay vì đứng chờ đối thủ hụt | Không cần (không đổi) |
| 6 | Muốn có bảng xếp hạng online | P3 | Nhẹ | **Không làm.** Rank và tài khoản thuộc mục OUT của GDD §6.3 | Không cần |
| 7 | 2/5 người phải hỏi luật | Quan sát | Vừa | **Đã xử lý một phần:** README thêm mục *Chơi ngay* với luật ngắn và gợi ý vào Sân tập trước (PR #13) | Không cần |

## 8. Kết luận

- **Xác nhận ổn:** game chạy ổn định (không lỗi trong khoảng 3 giờ 15 phút chơi) và đạt mục tiêu
  60 FPS trên máy thử. Nhịp trận đúng GDD (47 giây mỗi trận, 8 phút một lượt Solo). CLASH buộc người
  chơi đọc đối thủ, và luật TIME giữ được giao tranh.
- **Đã xử lý:** hướng dẫn chơi nhanh trong README cho người mới (vấn đề #7).
- **Giữ nguyên có chủ ý:** độ khó vòng 2 (#1) và việc đánh trượt không mở phản công rõ (#5) là quyết
  định thiết kế, không phải lỗi; lý do ghi ở mục 7.
- **Chưa xử lý:** hình ảnh và âm thanh (#3, #4) để bản sau. Bảng xếp hạng (#6) nằm ngoài phạm vi GDD.
- **Đề xuất cho GDD:** chuyển DEC-08 (CLASH ba lựa chọn đẩy / móc / nhả) từ *Proposed* sang
  *Accepted*, vì 5/5 người chơi xác nhận CLASH dễ hiểu và buộc phải đọc đối thủ.
- **Hạn chế của buổi playtest:** chỉ có 5 người và một máy có card rời. Q1 mới hỏi theo kiểu có/không,
  chưa chấm thang 1–5. Chưa đo FPS trên máy có card tích hợp.
