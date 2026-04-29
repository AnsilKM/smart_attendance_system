const express = require('express');
const router = express.Router();
const leaveController = require('./leave.controller');
const { authenticate, authorize } = require('../../middleware/auth');
const { apiLimiter } = require('../../middleware/rateLimit');

// All leave routes require authentication
router.use(authenticate);

// ─── Employee Routes ──────────────────────────────────────────────────────
router.post('/apply', apiLimiter, leaveController.applyLeave);
router.get('/history', leaveController.getMyLeaves);

// ─── Admin Routes ─────────────────────────────────────────────────────────
router.get('/pending', authorize('ADMIN'), leaveController.getPendingLeaves);
router.patch('/:id/review', authorize('ADMIN'), leaveController.reviewLeave);

module.exports = router;
