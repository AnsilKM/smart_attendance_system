const geofenceRepository = require('./geofence.repository');
const { sendSuccess } = require('../../utils/response');

class GeofenceController {
  /**
   * GET /api/geofences
   * Fetch all geofences
   */
  async getAll(req, res, next) {
    try {
      const geofences = await geofenceRepository.findAllActive();
      return sendSuccess(res, {
        message: 'Geofences fetched',
        data: geofences,
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * POST /api/geofences
   * Create a new geofence (Admin only)
   */
  async create(req, res, next) {
    try {
      const geofence = await geofenceRepository.create(req.body);
      return sendSuccess(res, {
        statusCode: 201,
        message: 'Geofence created successfully',
        data: geofence,
      });
    } catch (error) {
      next(error);
    }
  }

  /**
   * PATCH /api/geofences/:id
   * Update a geofence (Admin only)
   */
  async update(req, res, next) {
    try {
      const geofence = await geofenceRepository.update(req.params.id, req.body);
      return sendSuccess(res, {
        message: 'Geofence updated',
        data: geofence,
      });
    } catch (error) {
      next(error);
    }
  }
}

module.exports = new GeofenceController();
