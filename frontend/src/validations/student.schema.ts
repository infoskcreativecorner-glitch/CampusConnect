import { z } from 'zod';

const optionalUrl = z
  .string()
  .trim()
  .refine((val) => val === '' || /^https?:\/\/.+/.test(val), 'Enter a valid URL starting with http:// or https://')
  .optional()
  .or(z.literal(''));

export const studentProfileSchema = z.object({
  fullName: z.string().min(2, 'Full name is required').max(150),
  phoneNumber: z.string().max(25).optional().or(z.literal('')),
  registerNumber: z.string().max(60).optional().or(z.literal('')),
  gender: z.enum(['', 'Male', 'Female', 'Other', 'PreferNotToSay']).optional(),
  dateOfBirth: z.string().optional().or(z.literal('')),
  address: z.string().max(500).optional().or(z.literal('')),
  linkedInUrl: optionalUrl,
  gitHubUrl: optionalUrl,
  portfolioUrl: optionalUrl,
  experienceMonths: z.coerce.number().int().min(0).max(240),
});

export const academicRecordSchema = z
  .object({
    qualificationLevel: z.enum(['Class10', 'Class12', 'Diploma', 'UG', 'PG']),
    institutionName: z.string().min(2, 'Institution name is required').max(200),
    boardOrUniversity: z.string().max(200).optional().or(z.literal('')),
    cgpa: z.union([z.coerce.number().min(0).max(10), z.literal('')]).optional(),
    percentage: z.union([z.coerce.number().min(0).max(100), z.literal('')]).optional(),
    activeArrears: z.coerce.number().int().min(0).max(50),
    totalBacklogsHistory: z.coerce.number().int().min(0).max(100),
    passingYear: z.union([z.coerce.number().int().min(2000).max(2035), z.literal('')]).optional(),
    isCurrent: z.boolean().default(false),
  })
  .refine((d) => d.cgpa !== '' || d.percentage !== '', {
    message: 'Enter either CGPA or Percentage',
    path: ['cgpa'],
  });

export type StudentProfileFormValues = z.infer<typeof studentProfileSchema>;
export type AcademicRecordFormValues = z.infer<typeof academicRecordSchema>;
