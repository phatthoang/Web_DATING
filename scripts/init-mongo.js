// scripts/init-mongo.js

// Lựa chọn database (nếu chưa có, MongoDB sẽ tự tạo)
db = db.getSiblingDB('dating_social_app');

// ==========================================
// 1. TẠO COLLECTION POSTS (MẠNG XÁ HỘI)
// ==========================================
// Khởi tạo collection
db.createCollection('posts');

// Chèn dữ liệu mẫu cho Posts (Sử dụng đúng UUID từ MySQL để liên kết)
db.posts.insertMany([
  {
    post_id: "20000000-0000-0000-0000-000000000001",
    author_id: "10000000-0000-0000-0000-000000000002", // Nguyễn Văn Nam
    content: "Vừa hoàn thiện xong API matching siêu mượt! 🚀 Anh em test thử nhé.",
    media: [],
    likes_count: 45,
    created_at: new Date("2026-03-25T10:00:00Z")
  },
  {
    post_id: "20000000-0000-0000-0000-000000000002",
    author_id: "10000000-0000-0000-0000-000000000003", // Trần Thị Hoa
    content: "Cuối tuần lượn lờ phố cổ một chút ☕ Có ai rảnh không?",
    media: [
      { type: "image", url: "s3://posts/phoco_1.jpg" }
    ],
    likes_count: 120,
    created_at: new Date("2026-03-26T15:30:00Z")
  },
  {
    post_id: "20000000-0000-0000-0000-000000000003",
    author_id: "10000000-0000-0000-0000-000000000004", // Lê Hoàng Long
    content: "Demo tính năng mới. AI chạy trên server mượt mà phết!",
    media: [
      { type: "video", url: "s3://posts/demo_ai.mp4" }
    ],
    likes_count: 89,
    created_at: new Date("2026-03-27T08:15:00Z")
  }
]);


// ==========================================
// 2. TẠO COLLECTION MESSAGES (TIN NHẮN CHAT & AI ĐÁNH GIÁ)
// ==========================================
db.createCollection('messages');

// Chèn dữ liệu mẫu cho Messages
// Chú ý phần ai_analysis: Đây là nơi lưu nhãn từ các model phát hiện ngôn từ thù địch
db.messages.insertMany([
  // --- ĐOẠN CHAT 1: Hội thoại bình thường, an toàn ---
  {
    conversation_id: "30000000-0000-0000-0000-000000000001",
    sender_id: "10000000-0000-0000-0000-000000000002", // Nam gửi
    content: "Chào Hoa, mình thấy chúng ta match nhau. Cuối tuần cậu có rảnh đi cafe không? 😊",
    type: "text",
    ai_analysis: {
      is_analyzed: true,
      hate_speech_label: 0, // 0: CLEAN (Sạch)
      toxicity_score: 0.01, // Rất thấp
      is_flagged: false,
      danger_type: null
    },
    read_by: [{ user_id: "10000000-0000-0000-0000-000000000003", read_at: new Date() }],
    created_at: new Date("2026-03-27T14:00:00Z")
  },
  {
    conversation_id: "30000000-0000-0000-0000-000000000001",
    sender_id: "10000000-0000-0000-0000-000000000003", // Hoa phản hồi
    content: "Chào Nam, thứ 7 này mình rảnh nhé. Bạn hay ngồi quán nào?",
    type: "text",
    ai_analysis: {
      is_analyzed: true,
      hate_speech_label: 0, 
      toxicity_score: 0.02,
      is_flagged: false,
      danger_type: null
    },
    read_by: [],
    created_at: new Date("2026-03-27T14:05:00Z")
  },

  // --- ĐOẠN CHAT 2: Bị AI bắt lỗi (Mô phỏng dữ liệu vi phạm) ---
  {
    conversation_id: "30000000-0000-0000-0000-000000000002",
    sender_id: "10000000-0000-0000-0000-000000000006", // User Kẻ độc hại gửi
    content: "Mày bị ngu à? Đã match rồi thì phải rep tin nhắn chứ! Lên mặt gì ở đây?",
    type: "text",
    ai_analysis: {
      is_analyzed: true,
      hate_speech_label: 2, // 2: HATE SPEECH (Thù địch/Lăng mạ)
      toxicity_score: 0.94, // Điểm độc hại cực cao (> 0.8)
      is_flagged: true,     // Cờ đỏ bật lên để báo cho hệ thống
      danger_type: "harassment" // Phân loại: Quấy rối
    },
    read_by: [],
    created_at: new Date("2026-03-27T15:10:00Z")
  },
  
  // --- ĐOẠN CHAT 3: Gửi Link Lừa đảo (Spam/Scam) ---
  {
    conversation_id: "30000000-0000-0000-0000-000000000003",
    sender_id: "10000000-0000-0000-0000-000000000005", // User Spammer gửi
    content: "Click vào link này để nhận quà tặng miễn phí nhé em gái: http://link-lua-dao.com",
    type: "text",
    ai_analysis: {
      is_analyzed: true,
      hate_speech_label: 0,
      toxicity_score: 0.15,
      is_flagged: true,
      danger_type: "scam_link" // Phân loại: Lừa đảo
    },
    read_by: [],
    created_at: new Date("2026-03-27T16:00:00Z")
  }
]);

// Tạo index để query tốc độ cao sau này (Rất quan trọng khi scale)
db.messages.createIndex({ conversation_id: 1, created_at: -1 });
db.posts.createIndex({ author_id: 1, created_at: -1 });

print("Khởi tạo dữ liệu mẫu MongoDB thành công!");