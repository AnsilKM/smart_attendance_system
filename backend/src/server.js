require('dotenv').config();
const app = require('./app');
const { connectDatabase, disconnectDatabase } = require('./config/database');
const logger = require('./utils/logger');
const fs = require('fs');
const path = require('path');

const PORT = parseInt(process.env.PORT) || 3000;
const NODE_ENV = process.env.NODE_ENV || 'development';

// ─── Ensure Required Directories Exist ────────────────────────────────────
const ensureDirectories = () => {
  const dirs = [
    path.join(process.cwd(), 'uploads'),
    path.join(process.cwd(), 'uploads', 'faces'),
    path.join(process.cwd(), 'logs'),
  ];
  dirs.forEach((dir) => {
    if (!fs.existsSync(dir)) {
      fs.mkdirSync(dir, { recursive: true });
      logger.info(`📁 Created directory: ${dir}`);
    }
  });
};

// ─── Start Server ─────────────────────────────────────────────────────────
const startServer = async () => {
  try {
    ensureDirectories();

    // Connect to database
    await connectDatabase();

    // Run first-time setup logic (Bootstrap Admin)
    const bootstrap = require('./utils/bootstrap');
    await bootstrap();

    // Start HTTP server
    const server = app.listen(PORT, () => {
      logger.info('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      logger.info('   🚀 Attendance Management System — API Server   ');
      logger.info('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
      logger.info(`   Environment : ${NODE_ENV}`);
      logger.info(`   Port        : ${PORT}`);
      logger.info(`   Health      : http://localhost:${PORT}/health`);
      logger.info(`   API Base    : http://localhost:${PORT}/api`);
      logger.info('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    });

    // ─── Graceful Shutdown ─────────────────────────────────────────────
    const shutdown = async (signal) => {
      logger.info(`\n⚡ ${signal} received. Shutting down gracefully...`);
      server.close(async () => {
        await disconnectDatabase();
        logger.info('✅ Server shut down successfully.');
        process.exit(0);
      });

      // Force exit after 10 seconds
      setTimeout(() => {
        logger.error('❌ Forced shutdown after timeout.');
        process.exit(1);
      }, 10_000);
    };

    process.on('SIGTERM', () => shutdown('SIGTERM'));
    process.on('SIGINT', () => shutdown('SIGINT'));

    return server;
  } catch (error) {
    logger.error(`❌ Failed to start server: ${error.message}`);
    process.exit(1);
  }
};

// ─── Unhandled Error Guards ───────────────────────────────────────────────
process.on('uncaughtException', (error) => {
  logger.error(`Uncaught Exception: ${error.message}`, { stack: error.stack });
  process.exit(1);
});

process.on('unhandledRejection', (reason) => {
  logger.error(`Unhandled Rejection: ${reason}`);
  process.exit(1);
});

startServer();
