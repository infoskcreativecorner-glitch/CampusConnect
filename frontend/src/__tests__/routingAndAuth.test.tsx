import { render, screen } from '@testing-library/react';
import { MemoryRouter, Route, Routes } from 'react-router-dom';
import { describe, expect, it } from 'vitest';
import { AuthProvider } from '../context/AuthContext';
import { ProtectedRoute } from '../routes/ProtectedRoute';
import { RoleRoute } from '../routes/RoleRoute';

describe('ProtectedRoute and RoleRoute navigation guards', () => {
  it('redirects unauthenticated users to /login', () => {
    render(
      <AuthProvider>
        <MemoryRouter initialEntries={['/student/dashboard']}>
          <Routes>
            <Route path="/login" element={<div>Login View</div>} />
            <Route element={<ProtectedRoute />}>
              <Route path="/student/dashboard" element={<div>Student Home</div>} />
            </Route>
          </Routes>
        </MemoryRouter>
      </AuthProvider>,
    );

    expect(screen.getByText('Login View')).toBeInTheDocument();
  });

  it('blocks Student from accessing Admin routes', () => {
    localStorage.setItem('cc_access_token', 'fake-jwt');
    localStorage.setItem(
      'cc_user',
      JSON.stringify({ id: 2, fullName: 'Student', email: 's@ccit.edu', role: 'Student' }),
    );

    render(
      <AuthProvider>
        <MemoryRouter initialEntries={['/admin/dashboard']}>
          <Routes>
            <Route path="/unauthorized" element={<div>Unauthorized Page</div>} />
            <Route element={<ProtectedRoute />}>
              <Route element={<RoleRoute allowedRoles={['Admin']} />}>
                <Route path="/admin/dashboard" element={<div>Admin Home</div>} />
              </Route>
            </Route>
          </Routes>
        </MemoryRouter>
      </AuthProvider>,
    );

    expect(screen.getByText('Unauthorized Page')).toBeInTheDocument();
  });

  it('allows Student to access Student routes', () => {
    localStorage.setItem('cc_access_token', 'fake-jwt');
    localStorage.setItem(
      'cc_user',
      JSON.stringify({ id: 2, fullName: 'Student', email: 's@ccit.edu', role: 'Student' }),
    );

    render(
      <AuthProvider>
        <MemoryRouter initialEntries={['/student/dashboard']}>
          <Routes>
            <Route path="/unauthorized" element={<div>Unauthorized Page</div>} />
            <Route element={<ProtectedRoute />}>
              <Route element={<RoleRoute allowedRoles={['Student']} />}>
                <Route path="/student/dashboard" element={<div>Student Home</div>} />
              </Route>
            </Route>
          </Routes>
        </MemoryRouter>
      </AuthProvider>,
    );

    expect(screen.getByText('Student Home')).toBeInTheDocument();
  });
});
