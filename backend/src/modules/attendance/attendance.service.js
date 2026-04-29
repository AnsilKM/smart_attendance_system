const attendanceRepository = require('./attendance.repository');
const geofenceRepository = require('../../modules/geofence/geofence.repository');
const { AppError } = require('../../middleware/errorHandler');
const logger = require('../../utils/logger');

class AttendanceService {
  /**
   * Calculate distance between two coordinates in meters (Haversine formula)
   */
  calculateDistance(lat1, lon1, lat2, lon2) {
    const R = 6371e3; // Earth radius in meters
    const phi1 = (lat1 * Math.PI) / 180;
    const phi2 = (lat2 * Math.PI) / 180;
    const deltaPhi = ((lat2 - lat1) * Math.PI) / 180;
    const deltaLambda = ((lon2 - lon1) * Math.PI) / 180;

    const a =
      Math.sin(deltaPhi / 2) * Math.sin(deltaPhi / 2) +
      Math.cos(phi1) * Math.cos(phi2) * Math.sin(deltaLambda / 2) * Math.sin(deltaLambda / 2);
    
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));

    return R * c; // Distance in meters
  }

  /**
   * Check-In Logic
   */
  async checkIn(userId, { lat, lng, faceVerified = false }) {
    // 1. Check if already checked in today
    const existingRecord = await attendanceRepository.findTodayRecord(userId);
    if (existingRecord && existingRecord.checkInTime) {
      throw new AppError('You have already checked in for today.', 400);
    }

    // 2. Find the nearest active geofence
    const geofences = await geofenceRepository.findAllActive();
    if (geofences.length === 0) {
      throw new AppError('No active office geofences found. Please contact admin.', 404);
    }

    let nearestGeofence = null;
    let minDistance = Infinity;

    for (const gf of geofences) {
      const distance = this.calculateDistance(lat, lng, gf.latitude, gf.longitude);
      if (distance < minDistance) {
        minDistance = distance;
        nearestGeofence = gf;
      }
    }

    // 3. Distance Validation (Geofencing)
    const isInside = nearestGeofence && minDistance <= nearestGeofence.radiusMeters;
    if (!isInside) {
      throw new AppError(
        `You are too far from the office (${Math.round(minDistance)}m). Required distance: ${nearestGeofence?.radiusMeters || 100}m`,
        403
      );
    }

    // 4. Face Verification check (Requirement from system logic)
    // Note: In Phase 3, the photo will be sent and verified. For Phase 2, we assume verified from client.
    if (!faceVerified) {
      throw new AppError('Face verification is required for check-in.', 403);
    }

    // 5. Determine Status (e.g., Late check)
    // In a real app, you compare checkInTime with shiftStartTime.
    // For now, we'll mark as PRESENT.
    const now = new Date();
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    const record = await attendanceRepository.createCheckIn({
      userId,
      date: today,
      checkInTime: now,
      lat,
      lng,
      geofenceId: nearestGeofence.id,
      status: 'PRESENT',
      faceVerified: true,
      gpsVerified: true,
    });

    logger.info(`[Attendance] Check-in successful for user ${userId} at ${nearestGeofence.name}`);
    return record;
  }

  /**
   * Check-Out Logic
   */
  async checkOut(userId, { lat, lng }) {
    const record = await attendanceRepository.findTodayRecord(userId);

    if (!record || !record.checkInTime) {
      throw new AppError('No check-in record found for today.', 404);
    }

    if (record.checkOutTime) {
      throw new AppError('You have already checked out for today.', 400);
    }

    const now = new Date();
    const diffMs = now - record.checkInTime;
    const workingHours = parseFloat((diffMs / (1000 * 60 * 60)).toFixed(2));

    const updated = await attendanceRepository.updateCheckOut(record.id, {
      checkOutTime: now,
      lat,
      lng,
      workingHours,
    });

    logger.info(`[Attendance] Check-out successful for user ${userId}. Hours: ${workingHours}`);
    return updated;
  }

  /**
   * Get Today's Status
   */
  async getTodayStatus(userId) {
    const record = await attendanceRepository.findTodayRecord(userId);
    return record || { status: 'ABSENT', checkInTime: null, checkOutTime: null };
  }

  /**
   * Get History
   */
  async getHistory(userId, options) {
    return attendanceRepository.findHistory(userId, options);
  }
}

module.exports = new AttendanceService();
