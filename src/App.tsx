import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom';
import { LoginPage } from './pages/LoginPage';
import { AppShell } from './components/layout/AppShell';
import { ProtectedRoute } from './components/ProtectedRoute';
import { DirectorDashboard } from './pages/DirectorDashboard';
import { LiveFactoryDashboard } from './pages/LiveFactoryDashboard';
import { AdminDashboard } from './pages/AdminDashboard';
import { RecipesPage } from './pages/RecipesPage';
import { AIAssistantPage } from './pages/AIAssistantPage';
import { GenericDepartmentPage } from './pages/GenericDepartmentPage';
import { MoldingPage } from './pages/departments/MoldingPage';
import { MeltingPage } from './pages/departments/MeltingPage';
import { CastingPage } from './pages/departments/CastingPage';
import { CleaningPage } from './pages/departments/CleaningPage';
import { CNCPage } from './pages/departments/CNCPage';
import { QualityPage } from './pages/departments/QualityPage';
import { WarehousePage } from './pages/departments/WarehousePage';
import { useAuthStore } from './store/authStore';

function RootRedirect() {
  const { currentUser } = useAuthStore();
  return <Navigate to={currentUser ? currentUser.route : '/login'} replace />;
}

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/login" element={<LoginPage />} />

        <Route element={<ProtectedRoute><AppShell /></ProtectedRoute>}>
          <Route path="/" element={<RootRedirect />} />

          <Route path="/admin" element={<ProtectedRoute allowedRoles={['admin']}><AdminDashboard /></ProtectedRoute>} />
          <Route path="/direktor" element={<ProtectedRoute allowedRoles={['director']}><DirectorDashboard variant="director" /></ProtectedRoute>} />
          <Route path="/ishlab-chiqarish-boshligi" element={<ProtectedRoute allowedRoles={['production_head']}><DirectorDashboard variant="production_head" /></ProtectedRoute>} />
          <Route path="/live-factory" element={<ProtectedRoute allowedRoles={['director', 'admin', 'production_head', 'planning']}><LiveFactoryDashboard /></ProtectedRoute>} />

          <Route path="/planlash" element={<ProtectedRoute allowedRoles={['planning']}><GenericDepartmentPage role="planning" /></ProtectedRoute>} />
          <Route path="/texnolog" element={<ProtectedRoute allowedRoles={['technologist']}><GenericDepartmentPage role="technologist" /></ProtectedRoute>} />
          <Route path="/konstruktor" element={<ProtectedRoute allowedRoles={['designer']}><GenericDepartmentPage role="designer" /></ProtectedRoute>} />
          <Route path="/simulyatsiya" element={<ProtectedRoute allowedRoles={['simulation']}><GenericDepartmentPage role="simulation" /></ProtectedRoute>} />
          <Route path="/model-sexi" element={<ProtectedRoute allowedRoles={['pattern_shop']}><GenericDepartmentPage role="pattern_shop" /></ProtectedRoute>} />
          <Route path="/3d-sand-printing" element={<ProtectedRoute allowedRoles={['sand_printing']}><GenericDepartmentPage role="sand_printing" /></ProtectedRoute>} />

          <Route path="/qoliplash" element={<ProtectedRoute allowedRoles={['molding']}><MoldingPage /></ProtectedRoute>} />
          <Route path="/eritish" element={<ProtectedRoute allowedRoles={['melting']}><MeltingPage /></ProtectedRoute>} />
          <Route path="/quyish" element={<ProtectedRoute allowedRoles={['casting']}><CastingPage /></ProtectedRoute>} />
          <Route path="/tozalash" element={<ProtectedRoute allowedRoles={['cleaning']}><CleaningPage /></ProtectedRoute>} />
          <Route path="/issiqlik-ishlovi" element={<ProtectedRoute allowedRoles={['heat_treatment']}><GenericDepartmentPage role="heat_treatment" /></ProtectedRoute>} />
          <Route path="/cnc" element={<ProtectedRoute allowedRoles={['cnc']}><CNCPage /></ProtectedRoute>} />
          <Route path="/frezalash" element={<ProtectedRoute allowedRoles={['milling']}><GenericDepartmentPage role="milling" /></ProtectedRoute>} />

          <Route path="/sifat-nazorati" element={<ProtectedRoute allowedRoles={['quality']}><QualityPage /></ProtectedRoute>} />
          <Route path="/laboratoriya" element={<ProtectedRoute allowedRoles={['laboratory']}><GenericDepartmentPage role="laboratory" /></ProtectedRoute>} />
          <Route path="/olchash" element={<ProtectedRoute allowedRoles={['cmm']}><GenericDepartmentPage role="cmm" /></ProtectedRoute>} />

          <Route path="/ombor" element={<ProtectedRoute allowedRoles={['warehouse']}><WarehousePage /></ProtectedRoute>} />
          <Route path="/xarid" element={<ProtectedRoute allowedRoles={['procurement']}><GenericDepartmentPage role="procurement" /></ProtectedRoute>} />
          <Route path="/sotuv" element={<ProtectedRoute allowedRoles={['sales']}><GenericDepartmentPage role="sales" /></ProtectedRoute>} />

          <Route path="/retseptlar" element={<RecipesPage />} />
          <Route path="/ai-yordamchi" element={<AIAssistantPage />} />
        </Route>

        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </BrowserRouter>
  );
}

export default App;
