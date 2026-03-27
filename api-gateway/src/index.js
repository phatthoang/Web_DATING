require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const { setupProxyRoutes } = require('./routes/proxy');
const { rateLimiter } = require('./middlewares/rateLimiter');

const app = express();
const PORT = process.env.PORT || 4000;

// ===================== GLOBAL MIDDLEWARES =====================
app.use(helmet());
app.use(cors({
  origin: process.env.FRONTEND_URL || 'http://localhost:3000',
  credentials: true,
}));
app.use(morgan('combined'));
app.use(rateLimiter);

// ===================== HEALTH CHECK =====================
app.get('/health', (req, res) => {
  res.json({
    service: 'api-gateway',
    status: 'healthy',
    timestamp: new Date().toISOString(),
  });
});

// ===================== PROXY ROUTES =====================
setupProxyRoutes(app);

// ===================== 404 HANDLER =====================
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: `Route ${req.method} ${req.url} not found`,
  });
});

// ===================== ERROR HANDLER =====================
app.use((err, req, res, next) => {
  console.error('Gateway Error:', err.message);
  res.status(500).json({
    success: false,
    message: 'Internal Gateway Error',
  });
});

app.listen(PORT, () => {
  console.log(`🚀 API Gateway running on port ${PORT}`);
  console.log(`📡 Environment: ${process.env.NODE_ENV}`);
});

module.exports = app;
