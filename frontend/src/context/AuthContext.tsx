import { createContext, useCallback, useMemo, useState, type ReactNode } from 'react';
import type { AuthSession, AuthUser, UserRole } from '../types/auth.types';

interface AuthContextValue {
  user: AuthUser | null;
  isAuthenticated: boolean;
  setSession: (session: AuthSession) => void;
  updateUser: (patch: Partial<AuthUser>) => void;
  clearSession: () => void;
  getHomeRouteForRole: (role: UserRole) => string;
}

export const AuthContext = createContext<AuthContextValue | undefined>(undefined);

function loadStoredUser(): AuthUser | null {
  try {
    const raw = localStorage.getItem('cc_user');
    const token = localStorage.getItem('cc_access_token');
    if (!raw || !token) return null;
    return JSON.parse(raw) as AuthUser;
  } catch {
    return null;
  }
}

export function getDashboardPath(role: UserRole): string {
  switch (role) {
    case 'Student':
      return '/student/dashboard';
    case 'Recruiter':
      return '/recruiter/dashboard';
    case 'Admin':
      return '/admin/dashboard';
  }
}

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<AuthUser | null>(loadStoredUser);

  const setSession = useCallback((session: AuthSession) => {
    localStorage.setItem('cc_access_token', session.accessToken);
    localStorage.setItem('cc_refresh_token', session.refreshToken);
    localStorage.setItem('cc_user', JSON.stringify(session.user));
    setUser(session.user);
  }, []);

  const updateUser = useCallback((patch: Partial<AuthUser>) => {
    setUser((prev) => {
      if (!prev) return prev;
      const next = { ...prev, ...patch };
      localStorage.setItem('cc_user', JSON.stringify(next));
      return next;
    });
  }, []);

  const clearSession = useCallback(() => {
    localStorage.removeItem('cc_access_token');
    localStorage.removeItem('cc_refresh_token');
    localStorage.removeItem('cc_user');
    setUser(null);
  }, []);

  const value = useMemo<AuthContextValue>(
    () => ({
      user,
      isAuthenticated: Boolean(user),
      setSession,
      updateUser,
      clearSession,
      getHomeRouteForRole: getDashboardPath,
    }),
    [user, setSession, updateUser, clearSession],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}
