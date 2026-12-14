import { Link, NavLink, useNavigate } from 'react-router-dom';
import { motion, AnimatePresence } from 'framer-motion';
import { Menu, X, Moon, Sun, LogOut, LayoutDashboard, ShieldCheck, PhoneCall, ArrowRight } from 'lucide-react';
import * as React from 'react';
import { useAuth } from '@/context/AuthContext';
import { useTheme } from '@/context/ThemeContext';
import { UserIdentityBadge } from '@/components/dashboard/dashboardUi';
import { Button } from '@/components/ui/button';
import { cn } from '@/lib/utils';

const links = [
  { to: '/services', label: 'All Services' },
  { to: '/search', label: 'Find Workers' },
  { to: '/about', label: 'About Us' },
  { to: '/contact', label: 'Contact & Support' },
  { to: '/faq', label: 'FAQ' },
];

export function Navbar() {
  const { user, logout } = useAuth();
  const { theme, toggle } = useTheme();
  const navigate = useNavigate();
  const [open, setOpen] = React.useState(false);

  const dash = user?.role === 'admin' ? '/admin/dashboard' : user?.role === 'worker' ? '/worker/dashboard' : '/customer/dashboard';
  const roleLabel = user?.role === 'admin' ? 'Admin Portal' : user?.role === 'worker' ? 'Worker Hub' : 'My Dashboard';

  return (
    <>
      {/* Top Trust & Hotline Bar */}
      <div className="hidden border-b border-border/50 bg-muted/40 py-1.5 text-[11px] sm:block">
        <div className="mx-auto flex max-w-7xl items-center justify-between px-4 text-muted-foreground">
          <div className="flex items-center gap-2">
            <span className="flex h-1.5 w-1.5 rounded-full bg-emerald-500 animate-pulse" />
            <span className="font-medium text-foreground">100 Verified Professionals</span>
            <span>· Active across Dhaka, Chittagong, Sylhet & major divisions</span>
          </div>
          <div className="flex items-center gap-4">
            <div className="flex items-center gap-1 hover:text-foreground">
              <PhoneCall className="h-3 w-3 text-primary" />
              <span>24/7 Hotline: <strong className="font-semibold text-foreground">09612-WORKSURE (16247)</strong></span>
            </div>
            <span>·</span>
            <span className="text-emerald-700 dark:text-emerald-400 font-medium flex items-center gap-1">
              <ShieldCheck className="h-3 w-3" /> NID & Police Checked
            </span>
          </div>
        </div>
      </div>

      <header className="sticky top-0 z-50 border-b border-border/70 bg-background/95 backdrop-blur-md transition-colors">
        <div className="mx-auto flex max-w-7xl items-center justify-between gap-4 px-4 py-3">
          {/* Logo */}
          <Link to="/" className="flex items-center gap-2.5 group">
            <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-primary text-primary-foreground shadow-sm transition-transform duration-200 group-hover:scale-105">
              <ShieldCheck className="h-5 w-5" />
            </div>
            <div className="flex flex-col">
              <span className="text-lg font-bold tracking-tight text-foreground leading-none">WorkSure</span>
              <span className="text-[10px] font-medium uppercase tracking-wider text-muted-foreground">Marketplace</span>
            </div>
          </Link>

          {/* Desktop Links */}
          <nav className="hidden items-center gap-1 md:flex">
            {links.map((l) => (
              <NavLink
                key={l.to}
                to={l.to}
                className={({ isActive }) =>
                  cn(
                    'rounded-lg px-3 py-1.5 text-xs font-semibold tracking-tight transition-all',
                    isActive
                      ? 'bg-primary/10 text-primary font-bold'
                      : 'text-muted-foreground hover:bg-muted/60 hover:text-foreground'
                  )
                }
              >
                {l.label}
              </NavLink>
            ))}
          </nav>

          {/* Right Action Controls */}
          <div className="hidden items-center gap-2.5 md:flex">
            <Button
              type="button"
              variant="ghost"
              size="icon"
              onClick={toggle}
              aria-label="Toggle theme"
              className="h-8 w-8 rounded-lg text-muted-foreground hover:text-foreground"
            >
              {theme === 'dark' ? <Sun className="h-4 w-4" /> : <Moon className="h-4 w-4" />}
            </Button>

            {user ? (
              <div className="flex items-center gap-2">
                <UserIdentityBadge user={user} size="compact" />
                <Button variant="default" size="sm" asChild className="h-8 rounded-lg gap-1.5 text-xs font-medium">
                  <Link to={dash}>
                    <LayoutDashboard className="h-3.5 w-3.5" />
                    {roleLabel}
                  </Link>
                </Button>
                <Button
                  variant="outline"
                  size="sm"
                  className="h-8 rounded-lg text-xs"
                  onClick={() => {
                    logout();
                    navigate('/');
                  }}
                >
                  <LogOut className="h-3.5 w-3.5" />
                </Button>
              </div>
            ) : (
              <div className="flex items-center gap-2">
                <Button variant="ghost" size="sm" asChild className="h-8 rounded-lg text-xs font-medium">
                  <Link to="/login">Sign in</Link>
                </Button>
                <Button size="sm" asChild className="h-8 rounded-lg text-xs font-medium gap-1 shadow-sm">
                  <Link to="/register">
                    Get Started <ArrowRight className="h-3 w-3" />
                  </Link>
                </Button>
              </div>
            )}
          </div>

          {/* Mobile Bar */}
          <div className="flex items-center gap-1.5 md:hidden">
            {user ? <UserIdentityBadge user={user} size="compact" showRole={false} /> : null}
            <Button type="button" variant="ghost" size="icon" onClick={toggle} className="h-8 w-8">
              {theme === 'dark' ? <Sun className="h-4 w-4" /> : <Moon className="h-4 w-4" />}
            </Button>
            <Button variant="ghost" size="icon" onClick={() => setOpen((o) => !o)} className="h-8 w-8">
              {open ? <X className="h-5 w-5" /> : <Menu className="h-5 w-5" />}
            </Button>
          </div>
        </div>

        {/* Mobile Dropdown */}
        <AnimatePresence>
          {open && (
            <motion.div
              initial={{ height: 0, opacity: 0 }}
              animate={{ height: 'auto', opacity: 1 }}
              exit={{ height: 0, opacity: 0 }}
              className="border-t border-border bg-background px-4 py-3 md:hidden"
            >
              <div className="flex flex-col gap-1">
                {user ? (
                  <div className="mb-2 pb-2 border-b border-border">
                    <UserIdentityBadge user={user} className="w-full" />
                  </div>
                ) : null}

                {links.map((l) => (
                  <Link
                    key={l.to}
                    to={l.to}
                    className="rounded-lg px-3 py-2 text-sm font-medium text-foreground hover:bg-muted"
                    onClick={() => setOpen(false)}
                  >
                    {l.label}
                  </Link>
                ))}

                <div className="my-2 border-t border-border pt-2 flex flex-col gap-1.5">
                  {user ? (
                    <>
                      <Link
                        to={dash}
                        className="flex items-center justify-between rounded-lg bg-primary/10 px-3 py-2 text-sm font-semibold text-primary"
                        onClick={() => setOpen(false)}
                      >
                        <span>{roleLabel}</span>
                        <ArrowRight className="h-4 w-4" />
                      </Link>
                      <button
                        type="button"
                        className="rounded-lg px-3 py-2 text-left text-sm font-medium text-red-600 hover:bg-red-50 dark:hover:bg-red-950/30"
                        onClick={() => {
                          logout();
                          setOpen(false);
                          navigate('/');
                        }}
                      >
                        Sign out
                      </button>
                    </>
                  ) : (
                    <>
                      <Link
                        to="/login"
                        className="rounded-lg border border-border px-3 py-2 text-center text-sm font-medium"
                        onClick={() => setOpen(false)}
                      >
                        Sign in
                      </Link>
                      <Link
                        to="/register"
                        className="rounded-lg bg-primary px-3 py-2 text-center text-sm font-medium text-primary-foreground"
                        onClick={() => setOpen(false)}
                      >
                        Create an account
                      </Link>
                    </>
                  )}
                </div>
              </div>
            </motion.div>
          )}
        </AnimatePresence>
      </header>
    </>
  );
}
