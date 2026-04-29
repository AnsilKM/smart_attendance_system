const { z } = require('zod');

// ─── Register Schema ───────────────────────────────────────────────────────
const registerSchema = z.object({
  email: z.string().email('Invalid email format').toLowerCase(),
  password: z
    .string()
    .min(8, 'Password must be at least 8 characters')
    .regex(/[A-Z]/, 'Password must contain at least one uppercase letter')
    .regex(/[0-9]/, 'Password must contain at least one number')
    .regex(/[^A-Za-z0-9]/, 'Password must contain at least one special character'),
  firstName: z.string().min(2, 'First name must be at least 2 characters').max(50).trim(),
  lastName: z.string().min(2, 'Last name must be at least 2 characters').max(50).trim(),
  phone: z.string().min(10, 'Phone number must be at least 10 digits'),
  companyName: z.string().min(1, 'Company name is required').max(100).trim(),
  department: z.string().min(1, 'Department is required').max(100).trim(),
  designation: z.string().min(1, 'Designation is required').max(100).trim(),
  role: z.enum(['ADMIN', 'EMPLOYEE']).default('EMPLOYEE'),
});

// ─── Login Schema ──────────────────────────────────────────────────────────
// Accepts email OR phone number as the identifier
const loginSchema = z.object({
  email: z.string().min(1, 'Email or phone is required'),
  password: z.string().min(1, 'Password is required'),
});

// ─── Refresh Token Schema ──────────────────────────────────────────────────
const refreshTokenSchema = z.object({
  refreshToken: z.string().min(1, 'Refresh token is required'),
});

// ─── Change Password Schema ────────────────────────────────────────────────
const changePasswordSchema = z.object({
  currentPassword: z.string().min(1, 'Current password is required'),
  newPassword: z
    .string()
    .min(8, 'New password must be at least 8 characters')
    .regex(/[A-Z]/, 'Must contain uppercase')
    .regex(/[0-9]/, 'Must contain number')
    .regex(/[^A-Za-z0-9]/, 'Must contain special character'),
});

module.exports = {
  registerSchema,
  loginSchema,
  refreshTokenSchema,
  changePasswordSchema,
};
