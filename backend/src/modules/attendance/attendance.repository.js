const { getPrismaInstance } = require('../../config/database');

class AttendanceRepository {
  constructor() {
    this.prisma = getPrismaInstance();
  }

  /**
   * Find today's attendance record for a user
   */
  async findTodayRecord(userId) {
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    return this.prisma.attendance.findUnique({
      where: {
        userId_date: {
          userId,
          date: today,
        },
      },
      include: {
        geofence: true,
      },
    });
  }

  /**
   * Create check-in record
   */
  async createCheckIn({ userId, date, checkInTime, lat, lng, geofenceId, status, faceVerified, gpsVerified }) {
    return this.prisma.attendance.create({
      data: {
        userId,
        date,
        checkInTime,
        checkInLat: lat,
        checkInLng: lng,
        geofenceId,
        status,
        faceVerified,
        gpsVerified,
      },
    });
  }

  /**
   * Update record for check-out
   */
  async updateCheckOut(id, { checkOutTime, lat, lng, workingHours }) {
    return this.prisma.attendance.update({
      where: { id },
      data: {
        checkOutTime,
        checkOutLat: lat,
        checkOutLng: lng,
        workingHours,
      },
    });
  }

  /**
   * Get attendance history for a user
   */
  async findHistory(userId, { limit = 30, skip = 0 }) {
    return this.prisma.attendance.findMany({
      where: { userId },
      orderBy: { date: 'desc' },
      take: limit,
      skip: skip,
      include: { geofence: true },
    });
  }

  /**
   * Find all records for a specific date (Admin)
   */
  async findAllByDate(date) {
    return this.prisma.attendance.findMany({
      where: {
        date: {
          equals: date,
        },
      },
      include: {
        user: {
          select: {
            firstName: true,
            lastName: true,
            employeeId: true,
            department: true,
          },
        },
      },
    });
  }
}

module.exports = new AttendanceRepository();
