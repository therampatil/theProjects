import { BrowserRouter, Route, Routes, Navigate } from "react-router-dom"
import { StoreProvider } from "./store"
import { AuthProvider, RequireAuth } from "./auth"
import Layout from "./components/Layout"
import Dashboard from "./pages/Dashboard"
import { CarParkingList, CarParkingDetail } from "./pages/CarParkings"
import { BikeParkingList, BikeParkingDetail } from "./pages/BikeParkings"
import AuthorityForm from "./pages/AuthorityForm"
import { Settings, Login } from "./pages/Misc"

export default function App() {
  return (
    <BrowserRouter>
      <AuthProvider>
        <Routes>
          <Route path="/login" element={<Login />} />
          <Route
            element={
              <RequireAuth>
                <StoreProvider>
                  <Layout />
                </StoreProvider>
              </RequireAuth>
            }
          >
            <Route index element={<Dashboard />} />

            {/* Dedicated Car Parkings Routes */}
            <Route path="car-parkings" element={<CarParkingList />} />
            <Route path="car-parkings/new" element={<AuthorityForm />} />
            <Route path="car-parkings/:id" element={<CarParkingDetail />} />
            <Route
              path="car-parkings/:id/edit"
              element={<AuthorityForm key="edit-car" />}
            />

            {/* Dedicated Bike Parkings Routes */}
            <Route path="bike-parkings" element={<BikeParkingList />} />
            <Route path="bike-parkings/new" element={<AuthorityForm />} />
            <Route path="bike-parkings/:id" element={<BikeParkingDetail />} />
            <Route
              path="bike-parkings/:id/edit"
              element={<AuthorityForm key="edit-bike" />}
            />

            {/* Backward-compatibility aliases for /authorities */}
            <Route
              path="authorities"
              element={<Navigate to="/car-parkings" replace />}
            />
            <Route path="authorities/new" element={<AuthorityForm />} />
            <Route path="authorities/:id" element={<CarParkingDetail />} />
            <Route
              path="authorities/:id/edit"
              element={<AuthorityForm key="edit-auth" />}
            />

            <Route path="settings" element={<Settings />} />
          </Route>
        </Routes>
      </AuthProvider>
    </BrowserRouter>
  )
}
