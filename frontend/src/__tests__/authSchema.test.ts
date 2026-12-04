import { describe, expect, it } from 'vitest';
import {
  loginSchema,
  recruiterRegisterSchema,
  resetPasswordSchema,
  studentRegisterSchema,
} from '../validations/auth.schema';

describe('Auth Zod Schemas', () => {
  it('validates login credentials', () => {
    expect(loginSchema.safeParse({ email: 'student@ccit.edu', password: 'Password@123' }).success).toBe(true);
    expect(loginSchema.safeParse({ email: 'bad-email', password: '123' }).success).toBe(false);
  });

  it('requires valid college, department, and course IDs for student registration', () => {
    const valid = studentRegisterSchema.safeParse({
      fullName: 'Aarav Kumar',
      email: 'aarav@ccit.edu',
      password: 'Password@123',
      phoneNumber: '9876543210',
      collegeId: 1,
      departmentId: 1,
      courseId: 1,
      graduationYear: 2026,
    });
    expect(valid.success).toBe(true);

    const invalid = studentRegisterSchema.safeParse({
      fullName: 'Aarav',
      email: 'aarav@ccit.edu',
      password: 'Password@123',
      phoneNumber: '9876543210',
      collegeId: 0,
      departmentId: 1,
      courseId: 1,
      graduationYear: 2026,
    });
    expect(invalid.success).toBe(false);
  });

  it('validates recruiter company website URL', () => {
    const bad = recruiterRegisterSchema.safeParse({
      recruiterName: 'Priya',
      officialEmail: 'priya@acme.com',
      password: 'Password@123',
      phone: '9876543210',
      companyName: 'Acme Corp',
      designation: 'HR',
      companyWebsite: 'not-a-url',
    });
    expect(bad.success).toBe(false);
  });

  it('rejects mismatched passwords on resetPasswordSchema', () => {
    const res = resetPasswordSchema.safeParse({
      token: '1234567890abcdef',
      newPassword: 'Password@123',
      confirmPassword: 'Different@123',
    });
    expect(res.success).toBe(false);
  });
});
