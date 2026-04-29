const { getPrismaInstance } = require('../../config/database');

class LeaveRepository {
  constructor() {
    this.prisma = getPrismaInstance();
  }

  async create(data) {
    return this.prisma.leave.create({
      data,
      include: { user: { select: { firstName: true, lastName: true } } },
    });
  }

  async findByUserId(userId, { take = 20, skip = 0 } = {}) {
    return this.prisma.leave.findMany({
      where: { userId },
      take,
      skip,
      orderBy: { appliedAt: 'desc' },
    });
  }

  async findAllPending() {
    return this.prisma.leave.findMany({
      where: { status: 'PENDING' },
      include: {
        user: {
          select: {
            id: true,
            firstName: true,
            lastName: true,
            employeeId: true,
            department: true,
          },
        },
      },
      orderBy: { appliedAt: 'asc' },
    });
  }

  async findById(id) {
    return this.prisma.leave.findUnique({
      where: { id },
      include: { user: true },
    });
  }

  async updateStatus(id, { status, adminNote, reviewedBy }) {
    return this.prisma.leave.update({
      where: { id },
      data: {
        status,
        adminNote,
        reviewedBy,
        reviewedAt: new Date(),
      },
    });
  }
}

module.exports = new LeaveRepository();
