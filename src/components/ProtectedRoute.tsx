import type { ReactNode } from 'react';
import { Navigate } from 'react-router-dom';
import { useAuthStore } from '../store/authStore';
import type { RoleKey } from '../types';

const SUPER_ROLES: RoleKey[] = ['director', 'admin'];

export function ProtectedRoute({ allowedRoles, children }: { allowedRoles?: RoleKey[]; children: ReactNode }) {
  const { currentUser } = useAuthStore();

  if (!currentUser) return <Navigate to="/login" replace />;

  if (allowedRoles && !allowedRoles.includes(currentUser.key) && !SUPER_ROLES.includes(currentUser.key)) {
    return <Navigate to={currentUser.route} replace />;
  }

  return <>{children}</>;
}
