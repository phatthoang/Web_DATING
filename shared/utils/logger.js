/**
 * Shared Logger Utility
 * Centralized logging cho tất cả services
 */

const LOG_LEVELS = {
  ERROR: 'ERROR',
  WARN: 'WARN',
  INFO: 'INFO',
  DEBUG: 'DEBUG',
};

function formatLog(level, service, message, meta = {}) {
  return JSON.stringify({
    timestamp: new Date().toISOString(),
    level,
    service,
    message,
    ...meta,
  });
}

function createLogger(serviceName) {
  return {
    error: (message, meta) => console.error(formatLog(LOG_LEVELS.ERROR, serviceName, message, meta)),
    warn: (message, meta) => console.warn(formatLog(LOG_LEVELS.WARN, serviceName, message, meta)),
    info: (message, meta) => console.log(formatLog(LOG_LEVELS.INFO, serviceName, message, meta)),
    debug: (message, meta) => {
      if (process.env.NODE_ENV === 'development') {
        console.log(formatLog(LOG_LEVELS.DEBUG, serviceName, message, meta));
      }
    },
  };
}

module.exports = { createLogger };
