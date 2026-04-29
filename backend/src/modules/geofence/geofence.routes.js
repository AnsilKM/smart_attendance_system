const express = require('express');
const router = express.Router();
const geofenceController = require('./geofence.controller');
const { authenticate, authorize } = require('../../middleware/auth');

// All geofence management routes require authentication
router.use(authenticate);

// Everyone can view geofences
router.get('/', geofenceController.getAll);

// Only ADMINs can create or update geofences
router.post('/', authorize('ADMIN'), geofenceController.create);
router.patch('/:id', authorize('ADMIN'), geofenceController.update);

module.exports = router;
