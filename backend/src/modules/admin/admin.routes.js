const express = require('express');
const router = express.Router();
const adminController = require('./admin.controller');
const { authenticate, authorize } = require('../../middleware/auth');

// All admin routes require authentication and ADMIN role
router.use(authenticate);
router.use(authorize('ADMIN'));

// Analytics
router.get('/dashboard-stats', adminController.getDashboardStats);

// Employee Management
router.get('/employees', adminController.getAllEmployees);
router.get('/employees/:id', adminController.getEmployeeById);
router.patch('/employees/:id', adminController.updateEmployee);
router.delete('/employees/:id', adminController.deleteEmployee);
router.patch('/employees/:id/status', adminController.toggleEmployeeStatus);
router.patch('/employees/:id/role', adminController.updateUserRole);

// Geofence Management
router.delete('/geofences/:id', adminController.deleteGeofence);

module.exports = router;
