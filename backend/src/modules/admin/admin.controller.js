const userRepository = require('../../modules/auth/user.repository');
const attendanceRepository = require('../../modules/attendance/attendance.repository');
const { sendSuccess } = require('../../utils/response');

class AdminController {
  /**
   * GET /api/admin/dashboard-stats
   * Fetch birds-eye view of todays workforce
   */
  async getDashboardStats(req, res, next) {
    try {
      const today = new Date();
      today.setHours(0, 0, 0, 0);

      // 1. Total Employees
      const { total: totalEmployees } = await userRepository.findAll({ limit: 1 });

      // 2. Present Today
      const attendanceToday = await attendanceRepository.findAllByDate(today);
      const presentCount = attendanceToday.length;

      // 3. Simple Math
      const absentCount = totalEmployees - presentCount;

      return sendSuccess(res, {
        message: 'Admin stats fetched',
        data: {
          totalEmployees,
          presentCount,
          absentCount,
          attendanceRate: totalEmployees > 0 ? ((presentCount / totalEmployees) * 100).toFixed(1) : 0,
        },
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * GET /api/admin/employees
   * List all employees with pagination
   */
  async getAllEmployees(req, res, next) {
    try {
      const { page, limit, search, role, isActive } = req.query;
      const result = await userRepository.findAll({
        page: parseInt(page) || 1,
        limit: parseInt(limit) || 20,
        search,
        role,
        isActive: isActive === 'true' ? true : isActive === 'false' ? false : undefined,
      });

      return sendSuccess(res, {
        message: 'Employee list fetched',
        data: result,
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * GET /api/admin/employees/:id
   */
  async getEmployeeById(req, res, next) {
    try {
      const { id } = req.params;
      const user = await userRepository.findById(id);
      if (!user) return res.status(404).json({ status: 'fail', message: 'Employee not found' });
      return sendSuccess(res, { message: 'Employee fetched', data: user });
    } catch (error) { next(error); }
  }

  /**
   * PATCH /api/admin/employees/:id
   * Update employee profile fields
   */
  async updateEmployee(req, res, next) {
    try {
      const { id } = req.params;
      const { firstName, lastName, phone, department, designation, companyName } = req.body;
      const user = await userRepository.update(id, {
        ...(firstName && { firstName }),
        ...(lastName && { lastName }),
        ...(phone && { phone }),
        ...(department && { department }),
        ...(designation && { designation }),
        ...(companyName && { companyName }),
      });
      return sendSuccess(res, { message: 'Employee updated successfully', data: user });
    } catch (error) { next(error); }
  }

  /**
   * DELETE /api/admin/employees/:id
   * Permanently delete an employee
   */
  async deleteEmployee(req, res, next) {
    try {
      const { id } = req.params;
      const { getPrismaInstance } = require('../../config/database');
      const prisma = getPrismaInstance();
      // Delete refresh tokens first (FK constraint)
      await prisma.refreshToken.deleteMany({ where: { userId: id } });
      await prisma.user.delete({ where: { id } });
      return sendSuccess(res, { message: 'Employee deleted successfully', data: null });
    } catch (error) { next(error); }
  }

  /**
   * DELETE /api/admin/geofences/:id
   */
  async deleteGeofence(req, res, next) {
    try {
      const { id } = req.params;
      const { getPrismaInstance } = require('../../config/database');
      const prisma = getPrismaInstance();
      await prisma.geofence.delete({ where: { id } });
      return sendSuccess(res, { message: 'Geofence deleted', data: null });
    } catch (error) { next(error); }
  }

  /**
   * PATCH /api/admin/employees/:id/status
   * Activate or de-activate an employee account
   */
  async toggleEmployeeStatus(req, res, next) {
    try {
      const { id } = req.params;
      const { isActive } = req.body;
      
      const user = await userRepository.update(id, { isActive });
      
      return sendSuccess(res, {
        message: `Employee was updated successfully`,
        data: user,
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * PATCH /api/admin/employees/:id/role
   * Change an employee's role (e.g. Promote to ADMIN)
   */
  async updateUserRole(req, res, next) {
    try {
      const { id } = req.params;
      const { role } = req.body;
      
      if (!['ADMIN', 'EMPLOYEE'].includes(role)) {
        return res.status(400).json({ status: 'fail', message: 'Invalid role' });
      }

      const user = await userRepository.update(id, { role });
      
      return sendSuccess(res, {
        message: `Employee role updated to ${role}`,
        data: user,
      });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = new AdminController();
