const { sendError } = require('../utils/response');

/**
 * Zod schema validation middleware factory
 * @param {import('zod').ZodSchema} schema - Zod schema to validate against
 * @param {'body'|'query'|'params'} source - Which part of req to validate
 */
const validate = (schema, source = 'body') => {
  return (req, res, next) => {
    const result = schema.safeParse(req[source]);

    if (!result.success) {
      const errors = result.error.errors.map((e) => ({
        field: e.path.join('.'),
        message: e.message,
      }));

      return sendError(res, {
        statusCode: 422,
        message: 'Validation failed. Please check your input.',
        errors,
      });
    }

    // Replace req[source] with parsed (sanitized) data
    req[source] = result.data;
    next();
  };
};

module.exports = { validate };
