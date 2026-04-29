const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcrypt');
const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Seeding database...');

  // 1. Create a default Geofence (The Office)
  const office = await prisma.geofence.upsert({
    where: { id: 'default-office-id' },
    update: {},
    create: {
      id: 'default-office-id',
      name: 'Main Office',
      address: '123 Business St, Tech City',
      latitude: 12.9716, 
      longitude: 77.5946,
      radiusMeters: 500, 
      isActive: true,
    },
  });
  console.log(`✅ Default Geofence created: ${office.name}`);

  // 2. Hash default password
  const defaultPassword = await bcrypt.hash('password123', 10);

  // 3. Create Admin User
  const admin = await prisma.user.upsert({
    where: { email: 'admin@company.com' },
    update: {},
    create: {
      email: 'admin@company.com',
      password: defaultPassword,
      firstName: 'Super',
      lastName: 'Admin',
      employeeId: 'ADM-001',
      role: 'ADMIN',
      department: 'Management',
      designation: 'System Administrator',
      joiningDate: new Date(),
      isActive: true,
    },
  });
  console.log(`✅ Default Admin created: ${admin.email} (Password: password123)`);

  // 4. Create Employee User
  const employee = await prisma.user.upsert({
    where: { email: 'employee@company.com' },
    update: {},
    create: {
      email: 'employee@company.com',
      password: defaultPassword,
      firstName: 'John',
      lastName: 'Doe',
      employeeId: 'EMP-001',
      role: 'EMPLOYEE',
      department: 'Engineering',
      designation: 'Software Engineer',
      joiningDate: new Date(),
      isActive: true,
    },
  });
  console.log(`✅ Default Employee created: ${employee.email} (Password: password123)`);

  console.log('🚀 Seeding complete.');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
