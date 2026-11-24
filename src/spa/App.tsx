import { createContext, lazy, Suspense, useContext, useEffect, useRef, useState } from "react";
import type { ReactNode } from "react";
import { Link, Navigate, Route, Routes, useLocation } from "react-router-dom";
import type { User } from "@supabase/supabase-js";
import { apiFetch } from "@/lib/api";
import { supabase } from "@/lib/supabase/client";
import { Mascot, Wordmark } from "@/spa/components/Brand";
import { LoadingState } from "@/spa/components/LoadingState";

const DashboardPage = lazy(() =>
  import("./pages/DashboardPage").then((module) => ({ default: module.DashboardPage })),
);
const PracticePage = lazy(() =>
  import("./pages/PracticePage").then((module) => ({ default: module.PracticePage })),
);
const ReviewPage = lazy(() =>
  import("./pages/ReviewPage").then((module) => ({ default: module.ReviewPage })),
);
const LoginPage = lazy(() =>
  import("./pages/LoginPage").then((module) => ({ default: module.LoginPage })),
);
const AdminLoginPage = lazy(() =>
  import("./pages/AdminLoginPage").then((module) => ({ default: module.AdminLoginPage })),
);
const ActivationPage = lazy(() =>
  import("./pages/ActivationPage").then((module) => ({ default: module.ActivationPage })),
);
const AdminPage = lazy(() =>
  import("./pages/AdminPage").then((module) => ({ default: module.AdminPage })),
);
const ProgramCatalogPage = lazy(() =>
  import("./pages/ProgramCatalogPage").then((module) => ({ default: module.ProgramCatalogPage })),
);
const ExamSetPage = lazy(() =>
  import("./pages/ExamSetPage").then((module) => ({ default: module.ExamSetPage })),
);

const devBypass = import.meta.env.DEV && import.meta.env.VITE_DEV_BYPASS_AUTH === "true";
type AuthState = { user: User | null; ready: boolean };
const AuthContext = createContext<AuthState | null>(null);

function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [ready, setReady] = useState(false);

  useEffect(() => {
    let active = true;
    void supabase.auth
      .getSession()
      .then(({ data }) => {
        if (active) setUser(data.session?.user ?? null);
      })
      .catch(() => {
        if (active) setUser(null);
      })
      .finally(() => {
        if (active) setReady(true);
      });

    const {
      data: { subscription },
    } = supabase.auth.onAuthStateChange((_event, session) => {
      setUser(session?.user ?? null);
      setReady(true);
    });

    return () => {
      active = false;
      subscription.unsubscribe();
    };
  }, []);

  return <AuthContext.Provider value={{ user, ready }}>{children}</AuthContext.Provider>;
}

export function useAuth() {
  const state = useContext(AuthContext);
  if (!state) throw new Error("useAuth harus dipakai di dalam AuthProvider.");
  return state;
}

function Header({ user }: { user: User | null }) {
  const name = user?.email ?? "Peserta";
  const [signingOut, setSigningOut] = useState(false);
  const [signOutError, setSignOutError] = useState("");

  async function signOut() {
    setSigningOut(true);
    setSignOutError("");
    try {
      const response = await fetch("/api/auth/signout", { method: "POST" });
      if (!response.ok) throw new Error();
      const { error } = await supabase.auth.signOut({ scope: "local" });
      if (error) throw error;
      location.assign("/login");
    } catch {
      setSignOutError("Belum bisa keluar. Coba lagi.");
      setSigningOut(false);
    }
  }
  return (
    <header className="sticky top-0 z-20 border-b border-line bg-paper/95 backdrop-blur">
      <div className="shell flex min-h-[68px] items-center justify-between gap-3 py-2 sm:min-h-[76px]">
        <Link to="/dashboard">
          <Wordmark />
        </Link>
        <nav className="hidden gap-7 text-sm font-semibold text-muted sm:flex">
          <Link to="/dashboard" className="text-accent">
            Beranda
          </Link>
          <a href="/dashboard#riwayat">Riwayat</a>
        </nav>
        <div className="flex items-center gap-3">
          <span className="hidden size-9 place-items-center rounded-full bg-[#f2cfad] text-xs font-bold text-accent md:grid">
            {name.slice(0, 2).toUpperCase()}
          </span>
          {user && (
            <button
              className="text-xs font-bold text-muted"
              disabled={signingOut}
              onClick={signOut}
            >
              Keluar
            </button>
          )}
          {signOutError && <span role="alert">{signOutError}</span>}
        </div>
      </div>
    </header>
  );
}

export function Shell({ children }: { children: ReactNode }) {
  const { user } = useAuth();
  return (
    <>
      <Header user={user} />
      {children}
    </>
  );
}

function RouteLoadingIndicator() {
  const location = useLocation();
  const [active, setActive] = useState(false);
  const startTime = useRef(0);
  const lastLocationKey = useRef(location.key);
  const safetyTimer = useRef<number | null>(null);

  useEffect(() => {
    function onDocumentClick(event: MouseEvent) {
      if (event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey)
        return;
      const target = event.target;
      if (!(target instanceof Element)) return;
      const anchor = target.closest<HTMLAnchorElement>("a[href]");
      if (!anchor || anchor.target === "_blank") return;

      const destination = new URL(anchor.href, window.location.href);
      if (destination.origin !== window.location.origin) return;
      if (
        destination.pathname === window.location.pathname &&
        destination.search === window.location.search
      )
        return;

      startTime.current = Date.now();
      setActive(true);
      if (safetyTimer.current !== null) window.clearTimeout(safetyTimer.current);
      safetyTimer.current = window.setTimeout(() => setActive(false), 15000);
    }

    document.addEventListener("click", onDocumentClick);
    return () => {
      document.removeEventListener("click", onDocumentClick);
      if (safetyTimer.current !== null) window.clearTimeout(safetyTimer.current);
    };
  }, []);

  useEffect(() => {
    if (lastLocationKey.current === location.key) return;
    lastLocationKey.current = location.key;
    if (!active) return;

    const remaining = Math.max(180 - (Date.now() - startTime.current), 0);
    const timer = window.setTimeout(() => {
      setActive(false);
      if (safetyTimer.current !== null) window.clearTimeout(safetyTimer.current);
      safetyTimer.current = null;
    }, remaining);
    return () => window.clearTimeout(timer);
  }, [location.key, active]);

  return active ? (
    <div className="route-loading-bar" role="progressbar" aria-label="Memuat halaman" />
  ) : null;
}

function Protected({ children, admin = false }: { children: ReactNode; admin?: boolean }) {
  const { user, ready } = useAuth();
  const [allowed, setAllowed] = useState<boolean | null>(devBypass ? true : null);

  useEffect(() => {
    let active = true;
    if (devBypass) {
      setAllowed(true);
      return () => {
        active = false;
      };
    }
    if (!ready) return;
    if (!user) {
      setAllowed(false);
      return;
    }

    setAllowed(null);
    void apiFetch("/api/auth/session")
      .then((response) => {
        if (active) setAllowed(response.ok);
      })
      .catch(() => {
        if (active) setAllowed(false);
      });
    return () => {
      active = false;
    };
  }, [user, ready]);

  if (!ready || allowed === null) {
    return (
      <main className="shell py-10">
        <LoadingState label="Memeriksa sesi masuk…" className="card min-h-56 p-8" />
      </main>
    );
  }
  if (!user && !devBypass) return <Navigate to="/login" replace />;
  if (allowed === false) return <Navigate to="/login?error=session" replace />;
  return admin && !devBypass ? <AdminGate>{children}</AdminGate> : <>{children}</>;
}

function AdminGate({ children }: { children: ReactNode }) {
  const [allowed, setAllowed] = useState<boolean | null>(null);
  useEffect(() => {
    let active = true;
    void apiFetch("/api/admin/check")
      .then((response) => {
        if (active) setAllowed(response.ok);
      })
      .catch(() => {
        if (active) setAllowed(false);
      });
    return () => {
      active = false;
    };
  }, []);

  if (allowed === null)
    return (
      <main className="shell py-10">
        <LoadingState label="Memeriksa akses admin…" />
      </main>
    );
  return allowed ? <>{children}</> : <Navigate to="/dashboard" replace />;
}

export default function App() {
  return (
    <AuthProvider>
      <RouteLoadingIndicator />
      <Suspense
        fallback={
          <main className="shell py-10">
            <LoadingState label="Memuat halaman…" className="card min-h-56 p-8" />
          </main>
        }
      >
        <Routes>
          <Route path="/login" element={<LoginPage />} />
          <Route path="/admin/login" element={<AdminLoginPage />} />
          <Route path="/aktivasi" element={<ActivationPage />} />
          <Route path="/auth/callback" element={<LoginPage callback />} />
          <Route path="/" element={<Navigate to="/dashboard" replace />} />
          <Route
            path="/dashboard"
            element={
              <Protected>
                <DashboardPage />
              </Protected>
            }
          />
          <Route
            path="/exams/:programCode"
            element={
              <Protected>
                <ProgramCatalogPage />
              </Protected>
            }
          />
          <Route
            path="/exams/sets/:setId"
            element={
              <Protected>
                <ExamSetPage />
              </Protected>
            }
          />
          <Route
            path="/practice/section/:sectionId"
            element={
              <Protected>
                <PracticePage />
              </Protected>
            }
          />
          <Route
            path="/practice/:slug"
            element={
              <Protected>
                <PracticePage />
              </Protected>
            }
          />
          <Route
            path="/review/:attemptId"
            element={
              <Protected>
                <ReviewPage />
              </Protected>
            }
          />
          <Route
            path="/admin"
            element={
              <Protected admin>
                <AdminPage />
              </Protected>
            }
          />
          <Route
            path="*"
            element={
              <main className="shell py-16">
                <Mascot pose="think" size={96} className="mb-4" />
                <h1 className="text-3xl font-bold">Halaman tidak ditemukan</h1>
                <Link className="button-primary mt-5" to="/dashboard">
                  Kembali ke beranda
                </Link>
              </main>
            }
          />
        </Routes>
      </Suspense>
    </AuthProvider>
  );
}
