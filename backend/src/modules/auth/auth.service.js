const bcrypt = require('bcrypt');
const { v4: uuidv4 } = require('uuid');
const userRepository = require('./user.repository');
const {
  generateAccessToken,
  generateRefreshToken,
  verifyRefreshToken,
  getRefreshTokenExpiry,
} = require('../../utils/jwt');
const { AppError } = require('../../middleware/errorHandler');
const logger = require('../../utils/logger');

const BCRYPT_SALT_ROUNDS = parseInt(process.env.BCRYPT_SALT_ROUNDS) || 12;

/**
 * Auth Service — Business logic layer
 */
class AuthService {
  /**
   * Generate a unique employee ID
   * Format: EMP-YYYYMM-XXXX
   */
  async generateEmployeeId() {
    const date = new Date();
    const year = date.getFullYear();
    const month = String(date.getMonth() + 1).padStart(2, '0');
    const random = Math.floor(1000 + Math.random() * 9000);
    return `EMP-${year}${month}-${random}`;
  }

  /**
   * Register a new user
   */
  async register(data) {
    const { email, password, firstName, lastName, phone, companyName, department, designation, role } = data;

    // Check if email already exists
    const existingUser = await userRepository.findByEmail(email);
    if (existingUser) {
      throw new AppError('An account with this email already exists.', 409);
    }

    if (!phone || phone.trim() === '') {
      throw new AppError('Phone number is required.', 400);
    }

    if (!companyName || companyName.trim() === '') {
      throw new AppError('Company name is required.', 400);
    }

    if (!department || department.trim() === '') {
      throw new AppError('Department is required.', 400);
    }

    if (!designation || designation.trim() === '') {
      throw new AppError('Designation is required.', 400);
    }

    // Hash password
    const hashedPassword = await bcrypt.hash(password, BCRYPT_SALT_ROUNDS);

    // Generate unique employee ID
    const employeeId = await this.generateEmployeeId();

    // Create user
    const user = await userRepository.create({
      email,
      password: hashedPassword,
      firstName,
      lastName,
      phone,
      companyName,
      department,
      designation,
      role: role || 'EMPLOYEE',
      employeeId,
    });

    logger.info(`[Auth] New user registered: ${user.email} (${user.employeeId})`);

    // Generate tokens
    const tokens = await this._generateAndSaveTokens(user);

    return { user, ...tokens };
  }

  /**
   * Login with email or phone and password
   */
  async login({ email, password }) {
    const identifier = email; // field reused for email or phone

    // Get user including password — supports email OR phone
    const user = await userRepository.findByIdentifierWithPassword(identifier);

    if (!user) {
      // Timing-safe: still run bcrypt to prevent timing attacks
      await bcrypt.compare(password, '$2b$12$invalid.hash.for.timing.safety.xxxxxxxxxxxxxx');
      throw new AppError('Invalid credentials.', 401);
    }

    if (!user.isActive) {
      throw new AppError('Your account has been deactivated. Contact admin.', 403);
    }

    // Verify password
    const isPasswordValid = await bcrypt.compare(password, user.password);
    if (!isPasswordValid) {
      throw new AppError('Invalid credentials.', 401);
    }

    // Strip password before sending
    const { password: _, ...safeUser } = user;

    logger.info(`[Auth] User logged in: ${safeUser.email}`);

    const tokens = await this._generateAndSaveTokens(safeUser);

    return { user: safeUser, ...tokens };
  }

  /**
   * Refresh access token using refresh token
   */
  async refreshToken(refreshToken) {
    // Verify JWT signature
    let decoded;
    try {
      decoded = verifyRefreshToken(refreshToken);
    } catch {
      throw new AppError('Invalid or expired refresh token.', 401);
    }

    // Check token exists and not revoked
    const storedToken = await userRepository.findRefreshToken(refreshToken);
    if (!storedToken || storedToken.isRevoked || new Date() > storedToken.expiresAt) {
      throw new AppError('Refresh token is invalid or expired.', 401);
    }

    const { user } = storedToken;

    if (!user.isActive) {
      throw new AppError('User account deactivated.', 403);
    }

    // Rotate: revoke old token and issue new pair
    await userRepository.revokeRefreshToken(refreshToken);
    const tokens = await this._generateAndSaveTokens(user);

    logger.info(`[Auth] Token refreshed for user: ${user.email}`);

    return { user, ...tokens };
  }

  /**
   * Logout: revoke the used refresh token
   */
  async logout(refreshToken) {
    if (refreshToken) {
      const stored = await userRepository.findRefreshToken(refreshToken);
      if (stored && !stored.isRevoked) {
        await userRepository.revokeRefreshToken(refreshToken);
      }
    }
  }

  /**
   * Logout from all devices
   */
  async logoutAll(userId) {
    await userRepository.revokeAllUserTokens(userId);
    logger.info(`[Auth] All tokens revoked for userId: ${userId}`);
  }

  /**
   * Change password
   */
  async changePassword(userId, { currentPassword, newPassword }) {
    const userWithPassword = await userRepository.findByEmailWithPassword(
      (await userRepository.findById(userId)).email
    );

    const isValid = await bcrypt.compare(currentPassword, userWithPassword.password);
    if (!isValid) {
      throw new AppError('Current password is incorrect.', 400);
    }

    const hashed = await bcrypt.hash(newPassword, BCRYPT_SALT_ROUNDS);
    await userRepository.updatePassword(userId, hashed);

    // Revoke all refresh tokens (force re-login)
    await userRepository.revokeAllUserTokens(userId);

    logger.info(`[Auth] Password changed for userId: ${userId}`);
  }

  /**
   * Request password reset
   */
  async forgotPassword(email) {
    const user = await userRepository.findByEmail(email);
    if (!user) {
      // Return success anyway to prevent email enumeration
      return;
    }

    // Generate a temporary reset token (in real app, save this to DB)
    const resetToken = uuidv4().substring(0, 8).toUpperCase();
    
    logger.info(`[Auth] Password reset requested for: ${email}. Simulated Reset Code: ${resetToken}`);
    
    // In a real production app, you would send an email here using AWS SES or SendGrid.
    return resetToken;
  }

  /**
   * Get current user profile
   */
  async getMe(userId) {
    const user = await userRepository.findById(userId);
    if (!user) throw new AppError('User not found.', 404);
    return user;
  }

  /**
   * Update User Profile
   */
  async updateProfile(userId, data) {
    const allowedFields = ['firstName', 'lastName', 'phone', 'department', 'designation'];
    const updateData = {};

    Object.keys(data).forEach((key) => {
      if (allowedFields.includes(key)) {
        updateData[key] = data[key];
      }
    });

    return await userRepository.update(userId, updateData);
  }

  // ─── Private Helpers ────────────────────────────────────────────────────

  async _generateAndSaveTokens(user) {
    const accessToken = generateAccessToken({
      id: user.id,
      email: user.email,
      role: user.role,
      employeeId: user.employeeId,
    });

    const { token: refreshToken } = generateRefreshToken(user.id);
    const expiresAt = getRefreshTokenExpiry();

    await userRepository.saveRefreshToken({
      token: refreshToken,
      userId: user.id,
      expiresAt,
    });

    return { accessToken, refreshToken };
  }
}

module.exports = new AuthService();
