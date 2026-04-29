const rateLimit = require('express-rate-limit');
const { sendError } = require('../utils/response');

/**
 * General API rate limiter
 */
const apiLimiter = rateLimit({
  windowMs: parseInt(process.env.RATE_LIMIT_WINDOW_MS) || 15 * 60 * 1000, // 15 minutes
  max: parseInt(process.env.RATE_LIMIT_MAX) || 100,
  standardHeaders: true,
  legacyHeaders: false,
  handler: (req, res) => {
    return sendError(res, {
      statusCode: 429,
      message: 'Too many requests. Please try again later.',
    });
  },
});

/**
 * Stricter limiter for auth endpoints
 */
const authLimiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 10, // max 10 login/register attempts per 15 mins
  standardHeaders: true,
  legacyHeaders: false,
  handler: (req, res) => {
    return sendError(res, {
      statusCode: 429,
      message: 'Too many authentication attempts. Please wait 15 minutes.',
    });
  },
});

/**
 * Face upload limiter — prevent abuse
 */
const faceLimiter = rateLimit({
  windowMs: 60 * 1000, // 1 minute
  max: 5, // 5 face verifications per minute
  handler: (req, res) => {
    return sendError(res, {
      statusCode: 429,
      message: 'Too many face verification attempts. Please wait.',
    });
  },
});

module.exports = { apiLimiter, authLimiter, faceLimiter };
