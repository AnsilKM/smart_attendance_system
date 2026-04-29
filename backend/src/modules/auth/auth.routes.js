const express = require('express');
const router = express.Router();

const authController = require('./auth.controller');
const { authenticate } = require('../../middleware/auth');
const { authLimiter } = require('../../middleware/rateLimit');
const { validate } = require('../../middleware/validate');
const {
  registerSchema,
  loginSchema,
  refreshTokenSchema,
  changePasswordSchema,
} = require('./auth.model');

// ─── Public Routes (rate limited) ─────────────────────────────────────────

// POST /api/auth/register
router.post('/register', authLimiter, validate(registerSchema), authController.register);

// POST /api/auth/login
router.post('/login', authLimiter, validate(loginSchema), authController.login);

// POST /api/auth/forgot-password
router.post('/forgot-password', authLimiter, authController.forgotPassword);

// POST /api/auth/refresh
router.post('/refresh', validate(refreshTokenSchema), authController.refresh);

// POST /api/auth/logout (no auth required — token may be expired)
router.post('/logout', authController.logout);

// ─── Protected Routes ─────────────────────────────────────────────────────

// GET /api/auth/me
router.get('/me', authenticate, authController.getMe);

// POST /api/auth/logout-all
router.post('/logout-all', authenticate, authController.logoutAll);

// PATCH /api/auth/change-password
router.patch(
  '/change-password',
  authenticate,
  validate(changePasswordSchema),
  authController.changePassword
);

// PATCH /api/auth/profile
router.patch('/profile', authenticate, authController.updateProfile);

module.exports = router;
