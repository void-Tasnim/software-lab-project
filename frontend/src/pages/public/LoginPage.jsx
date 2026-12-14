import * as React from 'react';
import { Link, useNavigate, useLocation } from 'react-router-dom';
import { ShieldCheck, Lock, Mail, ArrowRight, UserCheck } from 'lucide-react';
import { useAuth } from '@/context/AuthContext';
import { Button } from '@/components/ui/button';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { useToast } from '@/hooks/useToast';
import api from '@/services/api';

export function LoginPage() {
  const { login } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const toast = useToast();
  const [email, setEmail] = React.useState('');
  const [password, setPassword] = React.useState('');
  const [loading, setLoading] = React.useState(false);

  const from = location.state?.from;

  const submit = async (e) => {
    e.preventDefault();
    setLoading(true);
    try {
      const user = await login(email, password);
      toast({ title: 'Welcome back!', description: `Signed in as ${user.full_name}` });
      if (from) navigate(from);
      else if (user.role === 'admin') navigate('/admin/dashboard');
      else if (user.role === 'worker') navigate('/worker/dashboard');
      else navigate('/customer/dashboard');
    } catch (err) {
      toast({ title: 'Login Failed', description: err.response?.data?.message || 'Invalid email or password' });
    } finally {
      setLoading(false);
    }
  };

  const forgot = async () => {
    if (!email) return toast({ title: 'Enter email first', description: 'Type your account email above to receive a reset link.' });
    try {
      const { data } = await api.post('/auth/forgot-password', { email });
      toast({ title: 'Password Reset', description: data.devResetLink || data.message || 'Check your email for reset instructions.' });
    } catch {
      toast({ title: 'Request failed', description: 'Could not generate reset link.' });
    }
  };

  const fillCredentials = (fillEmail, fillPass) => {
    setEmail(fillEmail);
    setPassword(fillPass);
  };

  return (
    <div className="mx-auto flex max-w-md flex-col gap-6 px-4 py-16 sm:py-24">
      <div className="text-center space-y-1.5">
        <div className="mx-auto flex h-12 w-12 items-center justify-center rounded-2xl bg-primary text-primary-foreground shadow-md">
          <ShieldCheck className="h-6 w-6" />
        </div>
        <h1 className="text-2xl font-bold tracking-tight text-foreground">Sign in to WorkSure</h1>
        <p className="text-xs text-muted-foreground">Access your verified marketplace dashboard</p>
      </div>

      <Card className="rounded-3xl border-border bg-card shadow-lg p-2 sm:p-4">
        <CardContent className="pt-4 space-y-5">
          <form className="space-y-4" onSubmit={submit}>
            <div className="space-y-1.5">
              <Label htmlFor="email" className="text-xs font-semibold">Email Address</Label>
              <div className="relative">
                <Mail className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-muted-foreground" />
                <Input
                  id="email"
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="e.g. admin@gmail.com or tanvir@gmail.com"
                  required
                  className="pl-9 h-11 rounded-xl text-xs"
                />
              </div>
            </div>

            <div className="space-y-1.5">
              <div className="flex items-center justify-between">
                <Label htmlFor="password" className="text-xs font-semibold">Password</Label>
                <button
                  type="button"
                  onClick={forgot}
                  className="text-[11px] font-medium text-primary hover:underline"
                >
                  Forgot password?
                </button>
              </div>
              <div className="relative">
                <Lock className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-muted-foreground" />
                <Input
                  id="password"
                  type="password"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="•••••"
                  required
                  className="pl-9 h-11 rounded-xl text-xs"
                />
              </div>
            </div>

            <Button type="submit" disabled={loading} className="w-full h-11 rounded-xl font-bold text-xs gap-1.5 shadow-sm">
              {loading ? 'Authenticating...' : 'Sign In to Account'} <ArrowRight className="h-4 w-4" />
            </Button>
          </form>

          {/* Quick-fill helpers */}
          <div className="rounded-2xl border border-border/80 bg-muted/40 p-3 space-y-2">
            <span className="text-[11px] font-bold uppercase tracking-wider text-muted-foreground flex items-center gap-1">
              <UserCheck className="h-3.5 w-3.5 text-primary" /> Fast Login Presets
            </span>
            <div className="flex flex-wrap gap-2">
              <button
                type="button"
                onClick={() => fillCredentials('admin@gmail.com', '12345')}
                className="rounded-lg border border-border bg-background px-2.5 py-1 text-[11px] font-medium hover:border-primary hover:text-primary transition-colors text-left"
              >
                🛡️ Admin: <span className="font-semibold text-foreground">admin@gmail.com</span> (12345)
              </button>
              <button
                type="button"
                onClick={() => fillCredentials('tanvir@gmail.com', '12345')}
                className="rounded-lg border border-border bg-background px-2.5 py-1 text-[11px] font-medium hover:border-primary hover:text-primary transition-colors text-left"
              >
                👷 Worker: <span className="font-semibold text-foreground">tanvir@gmail.com</span> (12345)
              </button>
            </div>
          </div>

          <p className="text-center text-xs text-muted-foreground">
            Don&apos;t have an account?{' '}
            <Link className="font-bold text-primary hover:underline" to="/register">
              Create an account
            </Link>
          </p>
        </CardContent>
      </Card>
    </div>
  );
}
