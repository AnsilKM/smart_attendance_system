const attendanceService = require('./attendance.service');
const { sendSuccess } = require('../../utils/response');

class AttendanceController {
  async checkIn(req, res, next) {
    try {
      // req.user is populated by authenticate middleware
      const record = await attendanceService.checkIn(req.user.id, req.body);
      return sendSuccess(res, {
        message: 'Check-in successful',
        data: record,
      });
    } catch (error) {
      next(error);
    }
  }

  async checkOut(req, res, next) {
    try {
      const record = await attendanceService.checkOut(req.user.id, req.body);
      return sendSuccess(res, {
        message: 'Check-out successful',
        data: record,
      });
    } catch (error) {
      next(error);
    }
  }

  async getTodayStatus(req, res, next) {
    try {
      const status = await attendanceService.getTodayStatus(req.user.id);
      return sendSuccess(res, {
        message: 'Status fetched',
        data: status,
      });
    } catch (error) {
      next(error);
    }
  }

  async getHistory(req, res, next) {
    try {
      const { limit, skip } = req.query;
      const history = await attendanceService.getHistory(req.user.id, {
        limit: parseInt(limit) || 30,
        skip: parseInt(skip) || 0,
      });
      return sendSuccess(res, {
        message: 'History fetched',
        data: history,
      });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = new AttendanceController();
