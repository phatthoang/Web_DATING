const { createProxyMiddleware } = require('http-proxy-middleware');
const { authMiddleware } = require('../middlewares/auth');

/**
 * Setup proxy routes to backend microservices
 * Mỗi path prefix được proxy tới service tương ứng
 */
function setupProxyRoutes(app) {
  const proxyOptions = {
    changeOrigin: true,
    timeout: 30000,
    proxyTimeout: 30000,
    on: {
      error: (err, req, res) => {
        console.error('Proxy Error:', err.message);
        res.status(502).json({
          success: false,
          message: 'Service unavailable',
        });
      },
    },
  };

  // ===================== PUBLIC ROUTES (No Auth) =====================
  // Auth routes - Đăng ký, đăng nhập không cần JWT
  app.use('/api/users/register', createProxyMiddleware({
    target: process.env.USER_SERVICE_URL,
    ...proxyOptions,
  }));

  app.use('/api/users/login', createProxyMiddleware({
    target: process.env.USER_SERVICE_URL,
    ...proxyOptions,
  }));

  // ===================== PROTECTED ROUTES (Require Auth) =====================
  
  // User Service - /api/users/*
  app.use('/api/users', authMiddleware, createProxyMiddleware({
    target: process.env.USER_SERVICE_URL,
    ...proxyOptions,
  }));

  // Dating Service - /api/dating/*
  app.use('/api/dating', authMiddleware, createProxyMiddleware({
    target: process.env.DATING_SERVICE_URL,
    ...proxyOptions,
  }));

  // Social Service - /api/social/*
  app.use('/api/social', authMiddleware, createProxyMiddleware({
    target: process.env.SOCIAL_SERVICE_URL,
    ...proxyOptions,
  }));

  // Chat Service - /api/chat/*
  app.use('/api/chat', authMiddleware, createProxyMiddleware({
    target: process.env.CHAT_SERVICE_URL,
    ...proxyOptions,
  }));

  // Media Service - /api/media/*
  app.use('/api/media', authMiddleware, createProxyMiddleware({
    target: process.env.MEDIA_SERVICE_URL,
    ...proxyOptions,
  }));

  // Notification Service - /api/notifications/*
  app.use('/api/notifications', authMiddleware, createProxyMiddleware({
    target: process.env.NOTIFICATION_SERVICE_URL,
    ...proxyOptions,
  }));
}

module.exports = { setupProxyRoutes };
