const authService = require('./auth.service');
const { sendSuccess, sendError } = require('../../utils/response');
const logger = require('../../utils/logger');

/**
 * Auth Controller — HTTP layer (thin, delegates all logic to service)
 */
class AuthController {
  /**
   * POST /api/auth/register
   * Register a new employee or admin account
   */
  async register(req, res, next) {
    try {
      const result = await authService.register(req.body);
      return sendSuccess(res, {
        statusCode: 201,
        message: 'Account created successfully.',
        data: {
          user: result.user,
          accessToken: result.accessToken,
          refreshToken: result.refreshToken,
        },
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * POST /api/auth/login
   * Email/password login
   */
  async login(req, res, next) {
    try {
      const result = await authService.login(req.body);
      return sendSuccess(res, {
        statusCode: 200,
        message: 'Logged in successfully.',
        data: {
          user: result.user,
          accessToken: result.accessToken,
          refreshToken: result.refreshToken,
        },
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * POST /api/auth/forgot-password
   * Request a password reset password
   */
  async forgotPassword(req, res, next) {
    try {
      const { email } = req.body;
      await authService.forgotPassword(email);
      return sendSuccess(res, {
        message: 'If an account exists with that email, a reset code was sent.',
        data: null,
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * POST /api/auth/refresh
   * Issue a new access token using a valid refresh token
   */
  async refresh(req, res, next) {
    try {
      const { refreshToken } = req.body;
      const result = await authService.refreshToken(refreshToken);
      return sendSuccess(res, {
        statusCode: 200,
        message: 'Token refreshed successfully.',
        data: {
          user: result.user,
          accessToken: result.accessToken,
          refreshToken: result.refreshToken,
        },
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * POST /api/auth/logout
   * Revoke the current refresh token
   */
  async logout(req, res, next) {
    try {
      const { refreshToken } = req.body;
      await authService.logout(refreshToken);
      return sendSuccess(res, { message: 'Logged out successfully.', data: null });
    } catch (error) {
      next(error);
    }
  }

  /**
   * POST /api/auth/logout-all
   * Revoke all tokens — logout from all devices
   */
  async logoutAll(req, res, next) {
    try {
      await authService.logoutAll(req.user.id);
      return sendSuccess(res, { message: 'Logged out from all devices.', data: null });
    } catch (error) {
      next(error);
    }
  }

  /**
   * PATCH /api/auth/change-password
   * Change authenticated user's password
   */
  async changePassword(req, res, next) {
    try {
      await authService.changePassword(req.user.id, req.body);
      return sendSuccess(res, {
        message: 'Password changed successfully. Please log in again.',
        data: null,
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * GET /api/auth/me
   * Get current authenticated user profile
   */
  async getMe(req, res, next) {
    try {
      const user = await authService.getMe(req.user.id);
      return sendSuccess(res, { message: 'Profile fetched.', data: { user } });
    } catch (error) {
      next(error);
    }
  }

  /**
   * PATCH /api/auth/profile
   * Update current user profile
   */
  async updateProfile(req, res, next) {
    try {
      const user = await authService.updateProfile(req.user.id, req.body);
      return sendSuccess(res, { message: 'Profile updated.', data: { user } });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = new AuthController();
