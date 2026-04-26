import { IsBoolean, IsInt, IsOptional } from 'class-validator';

export class UpdateNotificationPrefsDto {
  @IsOptional()
  @IsBoolean()
  pushEnabled?: boolean;

  @IsOptional()
  @IsBoolean()
  dailyReminderEnabled?: boolean;

  @IsOptional()
  @IsInt()
  @IsOptional()
  dailyReminderHourLocal?: number;

  @IsOptional()
  @IsBoolean()
  streakRiskAlertsEnabled?: boolean;

  @IsOptional()
  @IsBoolean()
  unfinishedTrailNudgeEnabled?: boolean;

  @IsOptional()
  @IsInt()
  @IsOptional()
  unfinishedTrailNudgeHour?: number;
}