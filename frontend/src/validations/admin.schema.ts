import { z } from 'zod';

export const departmentSchema = z.object({
  name: z.string().min(2, 'Department name is required').max(150),
  code: z.string().min(2, 'Department code is required').max(30),
  isActive: z.boolean().default(true),
});

export const courseSchema = z.object({
  departmentId: z.coerce.number().int().positive('Select a department'),
  name: z.string().min(2, 'Course name is required').max(150),
  code: z.string().min(2, 'Course code is required').max(30),
  degreeLevel: z.enum(['Diploma', 'UG', 'PG', 'PhD']),
  durationYears: z.coerce.number().int().min(1).max(6),
  isActive: z.boolean().default(true),
});

export const skillSchema = z.object({
  name: z.string().min(1, 'Skill name is required').max(100),
  category: z.enum(['Technical', 'Soft']),
  isActive: z.boolean().default(true),
});

export type DepartmentFormValues = z.infer<typeof departmentSchema>;
export type CourseFormValues = z.infer<typeof courseSchema>;
export type SkillFormValues = z.infer<typeof skillSchema>;
