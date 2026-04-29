const express = require('express');
const router = express.Router();
const attendanceController = require('./attendance.controller');
const { authenticate } = require('../../middleware/auth');
const { faceLimiter } = require('../../middleware/rateLimit');

// All attendance routes require authentication
router.use(authenticate);

// GET /api/attendance/today
router.get('/today', attendanceController.getTodayStatus);

// POST /api/attendance/check-in
// Uses faceLimiter to prevent spamming check-ins
router.post('/check-in', faceLimiter, attendanceController.checkIn);

// POST /api/attendance/check-out
router.post('/check-out', attendanceController.checkOut);

// GET /api/attendance/history
router.get('/history', attendanceController.getHistory);

module.exports = router;
