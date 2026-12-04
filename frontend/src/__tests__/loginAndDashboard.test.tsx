import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it, vi } from 'vitest';
import { AuthProvider } from '../context/AuthContext';
import { ToastProvider } from '../context/ToastContext';
import { AdminDashboardPage } from '../pages/admin/AdminDashboardPage';
import { LoginPage } from '../pages/auth/LoginPage';
import { adminReader } from '../services/adminReader';

describe('LoginPage and AdminDashboardPage UI', () => {
  it('validates LoginPage form inputs on empty submit', async () => {
    render(
      <ToastProvider>
        <AuthProvider>
          <MemoryRouter>
            <LoginPage />
          </MemoryRouter>
        </AuthProvider>
      </ToastProvider>,
    );

    fireEvent.click(screen.getByRole('button', { name: /sign in/i }));

    await waitFor(() => {
      expect(screen.getByText('Enter a valid email address')).toBeInTheDocument();
      expect(screen.getByText('Password must be at least 6 characters')).toBeInTheDocument();
    });
  });

  it('renders live AdminDashboardPage metrics from adminReader', async () => {
    const spy = vi.spyOn(adminReader, 'getDashboardStats').mockResolvedValue({
      totalStudents: 120,
      registeredCompanies: 18,
      pendingRecruiterApprovals: 3,
      activeJobPostings: 9,
      totalApplications: 240,
      totalPlacedStudents: 60,
      unplacedStudents: 60,
      placementPercentage: 50,
    });

    render(
      <MemoryRouter>
        <AdminDashboardPage />
      </MemoryRouter>,
    );

    await waitFor(() => {
      expect(screen.getByText('120')).toBeInTheDocument();
      expect(screen.getByText('50%')).toBeInTheDocument();
      expect(screen.getByText('18')).toBeInTheDocument();
    });

    spy.mockRestore();
  });
});
