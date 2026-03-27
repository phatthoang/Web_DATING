/**
 * UUID Generator Utility
 * Tạo UUID v4 chuẩn cho tất cả entities
 */

const { v4: uuidv4 } = require('uuid');

/**
 * Sinh UUID v4 mới
 */
function generateId() {
  return uuidv4();
}

/**
 * Sắp xếp 2 UUID để đảm bảo thứ tự nhất quán (dùng cho matches)
 * user_1_id luôn nhỏ hơn user_2_id theo alphabet
 */
function sortUserPair(userId1, userId2) {
  return userId1 < userId2
    ? { user_1_id: userId1, user_2_id: userId2 }
    : { user_1_id: userId2, user_2_id: userId1 };
}

module.exports = { generateId, sortUserPair };
