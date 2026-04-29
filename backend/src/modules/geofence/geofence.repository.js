const { getPrismaInstance } = require('../../config/database');

class GeofenceRepository {
  constructor() {
    this.prisma = getPrismaInstance();
  }

  async findAllActive() {
    return this.prisma.geofence.findMany({
      where: { isActive: true },
    });
  }

  async findById(id) {
    return this.prisma.geofence.findUnique({
      where: { id },
    });
  }

  async create(data) {
    if (data.isMain) {
      await this.prisma.geofence.updateMany({
        where: { isMain: true },
        data: { isMain: false },
      });
    }
    return this.prisma.geofence.create({ data });
  }

  async update(id, data) {
    if (data.isMain) {
      await this.prisma.geofence.updateMany({
        where: { isMain: true },
        data: { isMain: false },
      });
    }
    return this.prisma.geofence.update({
      where: { id },
      data,
    });
  }
}

module.exports = new GeofenceRepository();
