const leaveRepository = require('./leave.repository');
const { AppError } = require('../../middleware/errorHandler');

class LeaveService {
  async applyLeave(userId, data) {
    const { startDate, endDate, type, reason } = data;

    // Calculate total days
    const start = new Date(startDate);
    const end = new Date(endDate);
    const diffTime = Math.abs(end - start);
    const totalDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24)) + 1;

    if (totalDays <= 0) {
      throw new AppError('End date must be after or on start date.', 400);
    }

    return await leaveRepository.create({
      userId,
      type,
      startDate: start,
      endDate: end,
      reason,
      totalDays,
    });
  }

  async getUserLeaves(userId, query) {
    const limit = parseInt(query.limit) || 20;
    const skip = parseInt(query.skip) || 0;
    return await leaveRepository.findByUserId(userId, { take: limit, skip });
  }

  async getPendingLeaves() {
    return await leaveRepository.findAllPending();
  }

  async reviewLeave(adminId, leaveId, { status, adminNote }) {
    const leave = await leaveRepository.findById(leaveId);
    if (!leave) throw new AppError('Leave request not found', 404);

    if (leave.status !== 'PENDING') {
      throw new AppError('This leave request has already been reviewed.', 400);
    }

    return await leaveRepository.updateStatus(leaveId, {
      status,
      adminNote,
      reviewedBy: adminId,
    });
  }
}

module.exports = new LeaveService();
