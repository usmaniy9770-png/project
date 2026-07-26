import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import { ROLE_DEFINITIONS, type RoleDefinition } from '../config/roles';

interface AuthState {
  currentUser: RoleDefinition | null;
  loginError: string | null;
  login: (login: string, password: string) => boolean;
  logout: () => void;
}

export const useAuthStore = create<AuthState>()(
  persist(
    (set) => ({
      currentUser: null,
      loginError: null,
      login: (login, password) => {
        const normalized = login.trim().toLowerCase();
        const found = ROLE_DEFINITIONS.find((r) => r.login === normalized);
        if (!found || found.password !== password) {
          set({ loginError: "Login yoki parol noto'g'ri" });
          return false;
        }
        set({ currentUser: found, loginError: null });
        return true;
      },
      logout: () => set({ currentUser: null }),
    }),
    { name: 'foundry-auth' },
  ),
);
