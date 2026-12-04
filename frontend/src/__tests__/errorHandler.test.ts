import { AxiosError, type AxiosResponse } from 'axios';
import { describe, expect, it } from 'vitest';
import { extractErrorMessage } from '../utils/errorHandler';

describe('extractErrorMessage', () => {
  it('extracts message from ApiResponse payload', () => {
    const err = new AxiosError('Bad Request', '400', undefined, undefined, {
      status: 400,
      data: { success: false, message: 'Duplicate application not allowed.' },
    } as AxiosResponse);

    expect(extractErrorMessage(err)).toBe('Duplicate application not allowed.');
  });

  it('extracts first FluentValidation dictionary error', () => {
    const err = new AxiosError('Bad Request', '400', undefined, undefined, {
      status: 400,
      data: { errors: { RejectionReason: ['Rejection reason is required.'] } },
    } as AxiosResponse);

    expect(extractErrorMessage(err)).toBe('Rejection reason is required.');
  });

  it('handles 429 rate limit responses cleanly', () => {
    const err = new AxiosError('Too Many Requests', '429', undefined, undefined, {
      status: 429,
      data: {},
    } as AxiosResponse);

    expect(extractErrorMessage(err)).toContain('Too many attempts');
  });
});
