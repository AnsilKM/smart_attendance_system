const { getPrismaInstance } = require('../../config/database');

/**
 * User Repository — Data access layer for User model (Prisma)
 */
class UserRepository {
  constructor() {
    this.prisma = getPrismaInstance();
  }

  // ─── Safe user select fields (no password) ────────────────────────────
  get safeSelect() {
    return {
      id: true,
      employeeId: true,
      email: true,
      firstName: true,
      lastName: true,
      phone: true,
      companyName: true,
      role: true,
      department: true,
      designation: true,
      joiningDate: true,
      faceImagePath: true,
      isActive: true,
      createdAt: true,
      updatedAt: true,
    };
  }

  /**
   * Find user by ID (safe — no password)
   */
  async findById(id) {
    return this.prisma.user.findUnique({
      where: { id },
      select: this.safeSelect,
    });
  }

  /**
   * Find user by email (includes password for auth)
   */
  async findByEmailWithPassword(email) {
    return this.prisma.user.findUnique({
      where: { email },
    });
  }

  /**
   * Find user by email (safe — no password)
   */
  async findByEmail(email) {
    return this.prisma.user.findUnique({
      where: { email },
      select: this.safeSelect,
    });
  }

  /**
   * Find user by phone (includes password for auth)
   */
  async findByPhoneWithPassword(phone) {
    return this.prisma.user.findFirst({
      where: { phone },
    });
  }

  /**
   * Find by email OR phone (with password) — used for flexible login
   */
  async findByIdentifierWithPassword(identifier) {
    // Check if it looks like an email
    const isEmail = identifier.includes('@');
    if (isEmail) {
      return this.findByEmailWithPassword(identifier);
    }
    return this.findByPhoneWithPassword(identifier);
  }

  /**
   * Find user by employeeId
   */
  async findByEmployeeId(employeeId) {
    return this.prisma.user.findUnique({
      where: { employeeId },
      select: this.safeSelect,
    });
  }

  /**
   * Create a new user
   */
  async create(data) {
    return this.prisma.user.create({
      data,
      select: this.safeSelect,
    });
  }

  /**
   * Update user by ID
   */
  async update(id, data) {
    return this.prisma.user.update({
      where: { id },
      data,
      select: this.safeSelect,
    });
  }

  /**
   * Update user password
   */
  async updatePassword(id, hashedPassword) {
    return this.prisma.user.update({
      where: { id },
      data: { password: hashedPassword },
    });
  }

  /**
   * Soft-delete: deactivate user
   */
  async deactivate(id) {
    return this.prisma.user.update({
      where: { id },
      data: { isActive: false },
      select: this.safeSelect,
    });
  }

  /**
   * Get all users (paginated)
   */
  async findAll({ page = 1, limit = 20, role, isActive, search } = {}) {
    const skip = (page - 1) * limit;
    const where = {};

    if (role) where.role = role;
    if (isActive !== undefined) where.isActive = isActive;
    if (search) {
      where.OR = [
        { firstName: { contains: search, mode: 'insensitive' } },
        { lastName: { contains: search, mode: 'insensitive' } },
        { email: { contains: search, mode: 'insensitive' } },
        { employeeId: { contains: search, mode: 'insensitive' } },
      ];
    }

    const [data, total] = await this.prisma.$transaction([
      this.prisma.user.findMany({
        where,
        select: this.safeSelect,
        skip,
        take: limit,
        orderBy: { createdAt: 'desc' },
      }),
      this.prisma.user.count({ where }),
    ]);

    return { data, total };
  }

  // ─── Refresh Token Operations ─────────────────────────────────────────

  /**
   * Save refresh token to database
   */
  async saveRefreshToken({ token, userId, expiresAt }) {
    return this.prisma.refreshToken.create({
      data: { token, userId, expiresAt },
    });
  }

  /**
   * Find valid refresh token
   */
  async findRefreshToken(token) {
    return this.prisma.refreshToken.findUnique({
      where: { token },
      include: { user: { select: this.safeSelect } },
    });
  }

  /**
   * Revoke a specific refresh token
   */
  async revokeRefreshToken(token) {
    return this.prisma.refreshToken.update({
      where: { token },
      data: { isRevoked: true },
    });
  }

  /**
   * Revoke all refresh tokens for a user (logout all devices)
   */
  async revokeAllUserTokens(userId) {
    return this.prisma.refreshToken.updateMany({
      where: { userId, isRevoked: false },
      data: { isRevoked: true },
    });
  }

  /**
   * Clean up expired/revoked tokens
   */
  async cleanupTokens() {
    return this.prisma.refreshToken.deleteMany({
      where: {
        OR: [{ isRevoked: true }, { expiresAt: { lt: new Date() } }],
      },
    });
  }
}

module.exports = new UserRepository();
