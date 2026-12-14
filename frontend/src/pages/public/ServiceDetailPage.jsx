import * as React from 'react';
import { Link, useParams, useNavigate } from 'react-router-dom';
import {
  ShieldCheck,
  Clock,
  MapPin,
  Calendar,
  CheckCircle2,
  User,
  Heart,
  ShoppingCart,
  ArrowRight,
  Sparkles
} from 'lucide-react';
import api from '@/services/api';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { CoverageMap } from '@/components/CoverageMap';
import { useAuth } from '@/context/AuthContext';
import { useToast } from '@/hooks/useToast';

export function ServiceDetailPage() {
  const { id } = useParams();
  const { user } = useAuth();
  const navigate = useNavigate();
  const toast = useToast();
  const [service, setService] = React.useState(null);
  const [scheduled, setScheduled] = React.useState('');
  const [address, setAddress] = React.useState('');
  const [loading, setLoading] = React.useState(true);

  React.useEffect(() => {
    (async () => {
      setLoading(true);
      try {
        const { data } = await api.get(`/services/${id}`);
        setService(data.service);
        if (data.service?.worker_city) {
          setAddress(`${data.service.worker_city}, Bangladesh`);
        }
      } catch {
        setService(null);
      } finally {
        setLoading(false);
      }
    })();
  }, [id]);

  const book = async () => {
    if (!user) return navigate('/login');
    if (user.role !== 'customer') {
      toast({ title: 'Customer Account Required', description: 'Please sign in or switch to a customer account to make bookings.' });
      return;
    }
    try {
      const scheduled_at = scheduled ? new Date(scheduled).toISOString() : new Date(Date.now() + 86400000).toISOString();
      await api.post('/bookings', {
        service_id: Number(id),
        scheduled_at,
        address: address || 'Dhaka Metro, Bangladesh',
      });
      toast({ title: 'Booking Confirmed!', description: 'Your booking has been placed. Track status in your orders dashboard.' });
      navigate('/customer/orders');
    } catch (e) {
      toast({ title: 'Could not book', description: e.response?.data?.message || e.message || 'Error occurred' });
    }
  };

  const addWishlist = async () => {
    if (!user) return navigate('/login');
    try {
      await api.post('/wishlist', { service_id: Number(id) });
      toast({ title: 'Saved to Wishlist' });
    } catch (e) {
      toast({ title: 'Wishlist error', description: e.response?.data?.message || 'Error' });
    }
  };

  const addCart = async () => {
    if (!user) return navigate('/login');
    try {
      const scheduled_at = scheduled ? new Date(scheduled).toISOString() : null;
      await api.post('/cart/items', { service_id: Number(id), quantity: 1, scheduled_at });
      toast({ title: 'Added to Cart' });
    } catch (e) {
      toast({ title: 'Cart error', description: e.response?.data?.message || 'Error' });
    }
  };

  if (loading) {
    return (
      <div className="mx-auto max-w-5xl px-4 py-20 text-center">
        <div className="inline-block h-8 w-8 animate-spin rounded-full border-4 border-solid border-primary border-r-transparent" />
        <p className="mt-3 text-sm text-muted-foreground">Loading service package...</p>
      </div>
    );
  }

  if (!service) {
    return (
      <div className="mx-auto max-w-2xl px-4 py-20 text-center space-y-4">
        <h2 className="text-2xl font-bold">Service Not Found</h2>
        <p className="text-sm text-muted-foreground">This service package may have been updated or moved.</p>
        <Button asChild>
          <Link to="/services">Browse All Services</Link>
        </Button>
      </div>
    );
  }

  const basePrice = Number(service.base_price) || 0;
  const platformFee = Math.round(basePrice * 0.1);
  const totalPrice = basePrice + platformFee;

  return (
    <div className="mx-auto max-w-6xl space-y-10 px-4 py-10 sm:py-14">
      {/* Top Breadcrumb & Title */}
      <div className="flex flex-col gap-6 lg:flex-row lg:items-start lg:justify-between">
        {/* Left: Info */}
        <div className="flex-1 space-y-4">
          <div className="flex flex-wrap items-center gap-2">
            <Badge variant="secondary" className="font-semibold text-xs px-3 py-1">
              {service.category_name}
            </Badge>
            {service.is_verified ? (
              <Badge variant="outline" className="border-emerald-500/30 bg-emerald-500/10 text-emerald-700 dark:text-emerald-400 gap-1 text-xs">
                <ShieldCheck className="h-3.5 w-3.5" /> 100% NID Verified Provider
              </Badge>
            ) : null}
          </div>

          <h1 className="text-3xl font-extrabold tracking-tight text-foreground sm:text-4xl">
            {service.title}
          </h1>

          <p className="text-sm sm:text-base leading-relaxed text-muted-foreground max-w-2xl">
            {service.description}
          </p>

          {/* Assigned Worker Info Card */}
          <div className="rounded-2xl border border-border bg-card p-4 sm:p-5 max-w-2xl shadow-sm">
            <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4">
              <div className="flex items-center gap-3">
                <div className="flex h-12 w-12 items-center justify-center rounded-2xl bg-primary/10 text-primary font-bold text-base shadow-inner">
                  {service.worker_name ? service.worker_name.charAt(0) : <User className="h-6 w-6" />}
                </div>
                <div>
                  <div className="flex items-center gap-2">
                    <Link
                      to={`/workers/${service.worker_id}`}
                      className="font-bold text-foreground hover:text-primary hover:underline text-base"
                    >
                      {service.worker_name}
                    </Link>
                    <Badge variant="outline" className="text-[10px] text-emerald-600 border-emerald-500/30 py-0">
                      Top Rated
                    </Badge>
                  </div>
                  <p className="text-xs text-muted-foreground">
                    Verified Field Specialist · {service.worker_city || 'Dhaka, Bangladesh'}
                  </p>
                </div>
              </div>

              <Button variant="outline" size="sm" asChild className="rounded-xl text-xs font-semibold">
                <Link to={`/workers/${service.worker_id}`}>
                  View Worker Profile <ArrowRight className="h-3 w-3 ml-1" />
                </Link>
              </Button>
            </div>
          </div>

          {/* Package Inclusions */}
          <div className="space-y-3 pt-2">
            <h4 className="text-xs font-bold uppercase tracking-wider text-muted-foreground">
              What Is Included In This Package
            </h4>
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-2.5 text-xs text-foreground">
              <div className="flex items-center gap-2">
                <CheckCircle2 className="h-4 w-4 text-emerald-600 shrink-0" />
                <span>Thorough on-site assessment & scope review</span>
              </div>
              <div className="flex items-center gap-2">
                <CheckCircle2 className="h-4 w-4 text-emerald-600 shrink-0" />
                <span>Standard equipment, consumables & safety gear</span>
              </div>
              <div className="flex items-center gap-2">
                <CheckCircle2 className="h-4 w-4 text-emerald-600 shrink-0" />
                <span>Post-service cleanup & quality walkthrough</span>
              </div>
              <div className="flex items-center gap-2">
                <CheckCircle2 className="h-4 w-4 text-emerald-600 shrink-0" />
                <span>7-Day WorkSure satisfaction warranty</span>
              </div>
            </div>
          </div>
        </div>

        {/* Right: Booking Summary Card */}
        <div className="w-full lg:w-96 shrink-0">
          <Card className="rounded-2xl border-border bg-card shadow-lg sticky top-24">
            <CardHeader className="p-6 pb-4 border-b border-border/70 bg-muted/20">
              <div className="flex items-baseline justify-between">
                <div>
                  <span className="text-xs text-muted-foreground font-medium uppercase tracking-wider">Service Fee</span>
                  <div className="text-3xl font-black text-foreground tracking-tight">৳{basePrice}</div>
                </div>
                <Badge variant="secondary" className="text-xs font-semibold">
                  Standard Visit
                </Badge>
              </div>
            </CardHeader>

            <CardContent className="p-6 space-y-4">
              <div className="space-y-1.5">
                <Label className="text-xs font-semibold flex items-center gap-1.5">
                  <Calendar className="h-3.5 w-3.5 text-primary" />
                  Select Date & Time
                </Label>
                <Input
                  type="datetime-local"
                  value={scheduled}
                  onChange={(e) => setScheduled(e.target.value)}
                  className="h-10 text-xs rounded-xl"
                />
              </div>

              <div className="space-y-1.5">
                <Label className="text-xs font-semibold flex items-center gap-1.5">
                  <MapPin className="h-3.5 w-3.5 text-primary" />
                  Service Location
                </Label>
                <Input
                  value={address}
                  onChange={(e) => setAddress(e.target.value)}
                  placeholder="e.g. House 12, Road 4, Dhanmondi, Dhaka"
                  className="h-10 text-xs rounded-xl"
                />
              </div>

              {/* Price Breakdown */}
              <div className="rounded-xl border border-border/80 bg-muted/30 p-3 space-y-2 text-xs">
                <div className="flex justify-between text-muted-foreground">
                  <span>Base Package</span>
                  <span>৳{basePrice}</span>
                </div>
                <div className="flex justify-between text-muted-foreground">
                  <span>Platform Escrow Fee (10%)</span>
                  <span>৳{platformFee}</span>
                </div>
                <div className="flex justify-between font-bold text-foreground border-t border-border/60 pt-2 text-sm">
                  <span>Total Payable</span>
                  <span className="text-primary font-black">৳{totalPrice}</span>
                </div>
              </div>

              <div className="space-y-2 pt-2">
                <Button className="w-full h-11 rounded-xl font-bold text-sm shadow-sm" onClick={book}>
                  Book Verified Worker Now
                </Button>
                <div className="grid grid-cols-2 gap-2">
                  <Button variant="outline" className="h-9 rounded-xl text-xs gap-1.5" onClick={addCart}>
                    <ShoppingCart className="h-3.5 w-3.5" /> Add to Cart
                  </Button>
                  <Button variant="ghost" className="h-9 rounded-xl text-xs gap-1.5" onClick={addWishlist}>
                    <Heart className="h-3.5 w-3.5" /> Wishlist
                  </Button>
                </div>
              </div>

              <p className="text-[11px] text-center text-muted-foreground leading-tight">
                🔒 Escrow Guarantee: You are only charged once the service is completed to your satisfaction.
              </p>
            </CardContent>
          </Card>
        </div>
      </div>

      {/* Coverage Map Section */}
      <div className="pt-4">
        <CoverageMap
          title={`Dispatch Coverage for ${service.worker_city || 'Dhaka'}, Bangladesh`}
          address={address || `${service.worker_city || 'Dhaka'}, Bangladesh`}
          showControls={true}
        />
      </div>
    </div>
  );
}
