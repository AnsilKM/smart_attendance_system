/*
  Warnings:

  - Made the column `department` on table `users` required. This step will fail if there are existing NULL values in that column.
  - Made the column `designation` on table `users` required. This step will fail if there are existing NULL values in that column.
  - Made the column `companyName` on table `users` required. This step will fail if there are existing NULL values in that column.

*/
-- AlterTable
UPDATE "users" SET "companyName" = 'AttendTrack Default' WHERE "companyName" IS NULL;
UPDATE "users" SET "department" = 'General' WHERE "department" IS NULL;
UPDATE "users" SET "designation" = 'Staff' WHERE "designation" IS NULL;

ALTER TABLE "users" ALTER COLUMN "department" SET NOT NULL,
ALTER COLUMN "designation" SET NOT NULL,
ALTER COLUMN "companyName" SET NOT NULL;
