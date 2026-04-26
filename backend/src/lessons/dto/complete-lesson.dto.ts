import { IsInt, IsOptional, Min } from 'class-validator';

export class CompleteLessonDto {
  @IsOptional()
  @IsInt()
  @Min(0)
  timeSpentSeconds?: number = 0;
}
