-- CreateEnum
CREATE TYPE "AnalyticsEventType" AS ENUM ('USER_CREATED', 'TRAIL_GENERATED', 'TRAIL_APPROVED', 'LESSON_STARTED', 'LESSON_COMPLETED', 'QUIZ_STARTED', 'QUIZ_PASSED', 'QUIZ_FAILED', 'XP_EARNED', 'STREAK_MAINTAINED', 'STREAK_LOST', 'BADGE_UNLOCKED', 'NOTIFICATION_SENT', 'NOTIFICATION_OPENED', 'PUSH_OPTED_IN');

-- CreateTable
CREATE TABLE "AnalyticsEvent" (
    "id" TEXT NOT NULL,
    "userId" TEXT,
    "eventType" "AnalyticsEventType" NOT NULL,
    "trailId" TEXT,
    "sourceId" TEXT,
    "metadata" JSONB,
    "timestamp" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "AnalyticsEvent_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "AnalyticsEvent_eventType_timestamp_idx" ON "AnalyticsEvent"("eventType", "timestamp");

-- CreateIndex
CREATE INDEX "AnalyticsEvent_userId_timestamp_idx" ON "AnalyticsEvent"("userId", "timestamp");
