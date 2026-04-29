const { verifyAccessToken } = require('../utils/jwt');
const { sendError } = require('../utils/response');
const { getPrismaInstance } = require('../config/database');
const logger = require('../utils/logger');

/**
 * Middleware: Authenticate JWT access token
 * Attaches decoded user payload to req.user
 */
const authenticate = async (req, res, next) => {
  try {
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return sendError(res, {
        statusCode: 401,
        message: 'Authentication required. No token provided.',
      });
    }

    const token = authHeader.split(' ')[1];

    let decoded;
    try {
      decoded = verifyAccessToken(token);
    } catch (err) {
      if (err.name === 'TokenExpiredError') {
        return sendError(res, { statusCode: 401, message: 'Token expired. Please refresh.' });
      }
      return sendError(res, { statusCode: 401, message: 'Invalid token.' });
    }

    // Verify user still exists and is active
    const prisma = getPrismaInstance();
    const user = await prisma.user.findUnique({
      where: { id: decoded.id },
      select: { id: true, email: true, role: true, employeeId: true, isActive: true },
    });

    if (!user || !user.isActive) {
      return sendError(res, { statusCode: 401, message: 'User not found or deactivated.' });
    }

    req.user = user;
    next();
  } catch (error) {
    logger.error(`[Auth Middleware] ${error.message}`);
    return sendError(res, { statusCode: 500, message: 'Authentication error.' });
  }
};

/**
 * Middleware: Role-Based Access Control (RBAC)
 * @param {...string} roles - Allowed roles (e.g., 'ADMIN', 'EMPLOYEE')
 */
const authorize = (...roles) => {
  return (req, res, next) => {
    if (!req.user) {
      return sendError(res, { statusCode: 401, message: 'Not authenticated.' });
    }
    if (!roles.includes(req.user.role)) {
      return sendError(res, {
        statusCode: 403,
        message: `Access denied. Required role: ${roles.join(' or ')}.`,
      });
    }
    next();
  };
};

module.exports = { authenticate, authorize };
