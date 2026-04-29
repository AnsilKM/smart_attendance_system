const logger = require('../utils/logger');
const { sendError } = require('../utils/response');

/**
 * Global error handler middleware.
 * Must be registered LAST in Express middleware chain.
 */
const errorHandler = (err, req, res, next) => {
  logger.error(`[Error Handler] ${err.message}`, {
    stack: err.stack,
    path: req.path,
    method: req.method,
    body: req.body,
    user: req.user?.id || 'unauthenticated',
  });

  // Prisma known errors
  if (err.code === 'P2002') {
    const field = err.meta?.target?.[0] || 'field';
    return sendError(res, {
      statusCode: 409,
      message: `A record with this ${field} already exists.`,
    });
  }

  if (err.code === 'P2025') {
    return sendError(res, { statusCode: 404, message: 'Record not found.' });
  }

  // JWT errors
  if (err.name === 'JsonWebTokenError') {
    return sendError(res, { statusCode: 401, message: 'Invalid token.' });
  }

  if (err.name === 'TokenExpiredError') {
    return sendError(res, { statusCode: 401, message: 'Token expired.' });
  }

  // Validation error (custom)
  if (err.name === 'ValidationError') {
    return sendError(res, { statusCode: 422, message: err.message, errors: err.errors });
  }

  // Custom App Error
  if (err.isOperational) {
    return sendError(res, { statusCode: err.statusCode || 400, message: err.message });
  }

  // Unknown / unhandled errors
  return sendError(res, {
    statusCode: 500,
    message:
      process.env.NODE_ENV === 'production'
        ? 'Something went wrong. Please try again later.'
        : err.message,
  });
};

/**
 * 404 handler — must be before errorHandler
 */
const notFoundHandler = (req, res, next) => {
  return sendError(res, {
    statusCode: 404,
    message: `Route not found: ${req.method} ${req.originalUrl}`,
  });
};

/**
 * Custom operational error class
 */
class AppError extends Error {
  constructor(message, statusCode = 400) {
    super(message);
    this.statusCode = statusCode;
    this.isOperational = true;
    Error.captureStackTrace(this, this.constructor);
  }
}

module.exports = { errorHandler, notFoundHandler, AppError };
