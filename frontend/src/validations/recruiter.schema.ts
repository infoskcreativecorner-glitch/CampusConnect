import { z } from 'zod';

export const recruiterCompanySchema = z.object({
  recruiterName: z.string().min(2, 'Recruiter name is required').max(150),
  phoneNumber: z.string().max(25).optional().or(z.literal('')),
  designation: z.string().min(2, 'Designation is required').max(120),
  companyName: z.string().min(2, 'Company name is required').max(200),
  registrationNumber: z.string().max(100).optional().or(z.literal('')),
  website: z
    .string()
    .trim()
    .refine((val) => val === '' || /^https?:\/\/.+/.test(val), 'Enter a valid URL')
    .optional()
    .or(z.literal('')),
  industry: z.string().max(120).optional().or(z.literal('')),
  location: z.string().max(200).optional().or(z.literal('')),
  description: z.string().max(2000).optional().or(z.literal('')),
});

export type RecruiterCompanyFormValues = z.infer<typeof recruiterCompanySchema>;
