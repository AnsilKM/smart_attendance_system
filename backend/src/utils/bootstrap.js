const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcrypt');
const prisma = new PrismaClient();

/**
 * Automatically creates the initial admin if no users exist in the system.
 * This ensures the app is never "locked out" on first deployment.
 */
async function bootstrap() {
  try {
    const userCount = await prisma.user.count();
    
    if (userCount === 0) {
      console.log('🚀 No users found in database. Initializing first-time setup...');
      
      const email = process.env.INITIAL_ADMIN_EMAIL || 'admin@company.com';
      const password = process.env.INITIAL_ADMIN_PASSWORD || 'password123';
      const hashedPassword = await bcrypt.hash(password, 10);

      await prisma.user.create({
        data: {
          email: email,
          password: hashedPassword,
          firstName: 'System',
          lastName: 'Admin',
          employeeId: 'ADM-001',
          role: 'ADMIN',
          department: 'Management',
          joiningDate: new Date(),
          isActive: true,
        },
      });

      console.log(`✅ Root Admin created: ${email}`);
      console.log('💡 You can now login and create more users via the Admin Panel.');
    }
  } catch (error) {
    console.error('❌ Bootstrap Error:', error);
  }
}

module.exports = bootstrap;
