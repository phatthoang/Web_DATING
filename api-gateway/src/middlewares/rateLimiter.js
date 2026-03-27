const rateLimit = require('express-rate-limit');

/**
 * Rate Limiter Middleware
 * Giới hạn số request từ mỗi IP để chống DDoS
 */
const rateLimiter = rateLimit({
  windowMs: parseInt(process.env.RATE_LIMIT_WINDOW_MS) || 15 * 60 * 1000, // 15 phút
  max: parseInt(process.env.RATE_LIMIT_MAX) || 100, // tối đa 100 request / window
  message: {
    success: false,
    message: 'Too many requests, please try again later.',
  },
  standardHeaders: true,
  legacyHeaders: false,
});

module.exports = { rateLimiter };
