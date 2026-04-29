const { PrismaClient } = require('@prisma/client');
const logger = require('../utils/logger');

// ─── Singleton Prisma Instance ────────────────────────────────────────────
let prisma;

const getPrismaInstance = () => {
  if (!prisma) {
    prisma = new PrismaClient({
      log: [
        { level: 'error', emit: 'event' },
        { level: 'warn', emit: 'event' },
      ],
    });

    // Query logging disabled — enable temporarily for debugging:
    // prisma.$on('query', (e) => {
    //   logger.debug(`[DB Query] ${e.query} | Duration: ${e.duration}ms`);
    // });

    prisma.$on('error', (e) => {
      logger.error(`[DB Error] ${e.message}`);
    });

    prisma.$on('warn', (e) => {
      logger.warn(`[DB Warning] ${e.message}`);
    });
  }
  return prisma;
};

/**
 * Connect to database and verify connection
 */
const connectDatabase = async () => {
  const client = getPrismaInstance();
  try {
    await client.$connect();
    logger.info('✅ Database connected successfully');
    return client;
  } catch (error) {
    logger.error(`❌ Database connection failed: ${error.message}`);
    throw error;
  }
};

/**
 * Gracefully disconnect from database
 */
const disconnectDatabase = async () => {
  if (prisma) {
    await prisma.$disconnect();
    logger.info('🔌 Database disconnected');
  }
};

module.exports = {
  getPrismaInstance,
  connectDatabase,
  disconnectDatabase,
};
