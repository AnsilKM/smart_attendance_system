const leaveService = require('./leave.service');
const { sendSuccess } = require('../../utils/response');

class LeaveController {
  /**
   * POST /api/leave/apply
   * Employee applies for leave
   */
  async applyLeave(req, res, next) {
    try {
      const leave = await leaveService.applyLeave(req.user.id, req.body);
      return sendSuccess(res, {
        statusCode: 201,
        message: 'Leave application submitted successfully',
        data: leave,
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * GET /api/leave/history
   * Employee views their own leave history
   */
  async getMyLeaves(req, res, next) {
    try {
      const leaves = await leaveService.getUserLeaves(req.user.id, req.query);
      return sendSuccess(res, {
        message: 'Leave history fetched',
        data: leaves,
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * GET /api/leave/pending (Admin)
   * Admin viewing all pending leave requests
   */
  async getPendingLeaves(req, res, next) {
    try {
      const requests = await leaveService.getPendingLeaves();
      return sendSuccess(res, {
        message: 'Pending leave requests fetched',
        data: requests,
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * PATCH /api/leave/:id/review (Admin)
   * Admin approves or rejects a leave
   */
  async reviewLeave(req, res, next) {
    try {
      const { id } = req.params;
      const result = await leaveService.reviewLeave(req.user.id, id, req.body);
      
      return sendSuccess(res, {
        message: `Leave request ${result.status.toLowerCase()}`,
        data: result,
      });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = new LeaveController();
