/*
  Warnings:

  - Made the column `phone` on table `users` required. This step will fail if there are existing NULL values in that column.

*/
-- AlterTable
UPDATE "users" SET "phone" = '0000000000' WHERE "phone" IS NULL;

ALTER TABLE "users" ADD COLUMN     "companyName" TEXT,
ALTER COLUMN "phone" SET NOT NULL;
