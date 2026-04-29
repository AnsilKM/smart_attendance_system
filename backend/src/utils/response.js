/**
 * Standardized API Response Utilities
 * Enforces consistent response shape across all endpoints:
 * { success, data, message, [meta] }
 */

/**
 * Send a success response
 * @param {import('express').Response} res
 * @param {object} options
 */
const sendSuccess = (res, { statusCode = 200, message = 'Success', data = null, meta = null }) => {
  const response = {
    success: true,
    message,
    data,
  };
  if (meta) response.meta = meta;
  return res.status(statusCode).json(response);
};

/**
 * Send an error response
 * @param {import('express').Response} res
 * @param {object} options
 */
const sendError = (res, { statusCode = 500, message = 'Internal Server Error', errors = null }) => {
  const response = {
    success: false,
    message,
    data: null,
  };
  if (errors) response.errors = errors;
  return res.status(statusCode).json(response);
};

/**
 * Paginated response helper
 */
const sendPaginatedSuccess = (res, { data, total, page, limit, message = 'Success' }) => {
  return res.status(200).json({
    success: true,
    message,
    data,
    meta: {
      total,
      page: Number(page),
      limit: Number(limit),
      totalPages: Math.ceil(total / limit),
      hasNextPage: page * limit < total,
      hasPreviousPage: page > 1,
    },
  });
};

module.exports = { sendSuccess, sendError, sendPaginatedSuccess };
