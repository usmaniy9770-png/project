import { Outlet } from 'react-router-dom';
import { Sidebar } from './Sidebar';
import { Topbar } from './Topbar';
import { useEffect } from 'react';
import { useFactoryStore } from '../../store/factoryStore';

export function AppShell() {
  const tickSimulation = useFactoryStore((s) => s.tickSimulation);

  useEffect(() => {
    const interval = setInterval(tickSimulation, 4000);
    return () => clearInterval(interval);
  }, [tickSimulation]);

  return (
    <div className="flex h-screen w-full overflow-hidden">
      <Sidebar />
      <div className="flex flex-1 flex-col min-w-0">
        <Topbar />
        <main className="flex-1 overflow-y-auto px-6 py-6 2xl:px-10 2xl:py-8">
          <Outlet />
        </main>
      </div>
    </div>
  );
}
