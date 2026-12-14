import * as React from 'react';
import { Link, useParams } from 'react-router-dom';
import {
  ShieldCheck,
  Star,
  MapPin,
  Clock,
  Briefcase,
  CheckCircle2,
  Calendar,
  ArrowRight,
  User,
  Phone
} from 'lucide-react';
import api from '@/services/api';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import { CoverageMap } from '@/components/CoverageMap';

export function WorkerDetailPage() {
  const { id } = useParams();
  const [payload, setPayload] = React.useState(null);
  const [loading, setLoading] = React.useState(true);

  React.useEffect(() => {
    setLoading(true);
    api
      .get(`/workers/public/${id}`)
      .then(({ data }) => setPayload(data))
      .catch(() => setPayload(null))
      .finally(() => setLoading(false));
  }, [id]);

  if (loading) {
    return (
      <div className="mx-auto max-w-5xl px-4 py-20 text-center">
        <div className="inline-block h-8 w-8 animate-spin rounded-full border-4 border-solid border-primary border-r-transparent" />
        <p className="mt-3 text-sm text-muted-foreground">Loading professional profile...</p>
      </div>
    );
  }

  if (!payload || !payload.worker) {
    return (
      <div className="mx-auto max-w-2xl px-4 py-20 text-center space-y-4">
        <h2 className="text-2xl font-bold">Worker Profile Not Found</h2>
        <p className="text-sm text-muted-foreground">This worker profile may be temporarily inactive or moved.</p>
        <Button asChild>
          <Link to="/search">Find Other Professionals</Link>
        </Button>
      </div>
    );
  }

  const { worker, services = [], reviews = [] } = payload;
  const initial = worker.full_name ? worker.full_name.charAt(0) : 'W';

  return (
    <div className="mx-auto max-w-6xl space-y-10 px-4 py-10 sm:py-14">
      {/* Profile Header Card */}
      <div className="rounded-3xl border border-border bg-card p-6 sm:p-8 shadow-sm">
        <div className="flex flex-col gap-6 md:flex-row md:items-start md:justify-between">
          <div className="flex flex-col sm:flex-row items-start sm:items-center gap-5">
            <div className="flex h-20 w-20 sm:h-24 sm:w-24 shrink-0 items-center justify-center rounded-3xl bg-primary/10 text-primary font-black text-3xl shadow-inner border border-primary/20">
              {initial}
            </div>

            <div className="space-y-1.5">
              <div className="flex flex-wrap items-center gap-2">
                <h1 className="text-2xl font-extrabold tracking-tight text-foreground sm:text-3xl">
                  {worker.full_name}
                </h1>
                {worker.is_verified ? (
                  <Badge variant="outline" className="border-emerald-500/40 bg-emerald-500/10 text-emerald-700 dark:text-emerald-400 gap-1 text-xs">
                    <ShieldCheck className="h-3.5 w-3.5" /> NID Verified Professional
                  </Badge>
                ) : (
                  <Badge variant="outline">Verification Pending</Badge>
                )}
              </div>

              <p className="text-sm sm:text-base font-medium text-foreground">
                {worker.headline || 'Verified Service Provider'}
              </p>

              <div className="flex flex-wrap items-center gap-4 text-xs text-muted-foreground pt-1">
                <span className="flex items-center gap-1">
                  <MapPin className="h-3.5 w-3.5 text-primary" /> {worker.city || 'Dhaka, Bangladesh'}
                </span>
                <span>·</span>
                <span className="flex items-center gap-1 font-semibold text-foreground">
                  <Star className="h-3.5 w-3.5 fill-amber-500 text-amber-500" /> {worker.rating_avg} ({worker.rating_count} verified reviews)
                </span>
                <span>·</span>
                <span className="flex items-center gap-1">
                  <Briefcase className="h-3.5 w-3.5 text-primary" /> {worker.years_experience || 5} Years Field Experience
                </span>
              </div>
            </div>
          </div>

          <div className="rounded-2xl border border-border/80 bg-muted/30 p-4 min-w-[200px] text-center sm:text-right space-y-1">
            <span className="text-[11px] font-bold uppercase tracking-wider text-muted-foreground">Standard Hourly Rate</span>
            <div className="text-2xl font-black text-foreground">৳{Number(worker.hourly_rate).toFixed(0)} <span className="text-xs font-normal text-muted-foreground">/ hr</span></div>
            <div className="text-[11px] text-emerald-600 dark:text-emerald-400 font-medium flex items-center justify-center sm:justify-end gap-1">
              <CheckCircle2 className="h-3 w-3" /> Available for On-Demand Dispatch
            </div>
          </div>
        </div>

        {/* Bio */}
        {worker.bio && (
          <div className="mt-6 border-t border-border/70 pt-5 text-xs sm:text-sm leading-relaxed text-muted-foreground">
            <h4 className="text-xs font-bold uppercase tracking-wider text-foreground mb-1.5">Professional Overview</h4>
            <p>{worker.bio}</p>
          </div>
        )}

        {/* Trust verification pills */}
        <div className="mt-6 grid grid-cols-2 sm:grid-cols-4 gap-3 pt-4 border-t border-border/70 text-xs">
          <div className="flex items-center gap-2">
            <ShieldCheck className="h-4 w-4 text-emerald-600 shrink-0" />
            <span>National NID Verified</span>
          </div>
          <div className="flex items-center gap-2">
            <CheckCircle2 className="h-4 w-4 text-emerald-600 shrink-0" />
            <span>Police Record Cleared</span>
          </div>
          <div className="flex items-center gap-2">
            <Clock className="h-4 w-4 text-primary shrink-0" />
            <span>Punctual Arrival</span>
          </div>
          <div className="flex items-center gap-2">
            <CheckCircle2 className="h-4 w-4 text-primary shrink-0" />
            <span>100% Escrow Protected</span>
          </div>
        </div>
      </div>

      {/* Services Offered By This Professional */}
      <div className="space-y-4">
        <div className="flex items-center justify-between">
          <div>
            <h2 className="text-xl font-bold tracking-tight text-foreground">Services Offered by {worker.full_name}</h2>
            <p className="text-xs text-muted-foreground">Fixed-scope visit packages ready for instant online booking.</p>
          </div>
          <Badge variant="secondary">{services.length} Packages Available</Badge>
        </div>

        <div className="grid gap-4 sm:grid-cols-2">
          {services.map((s) => (
            <Link key={s.id} to={`/offer/${s.id}`} className="group block">
              <Card className="card-lift h-full rounded-2xl border-border bg-card p-5 flex flex-col justify-between">
                <div className="space-y-2">
                  <div className="flex items-start justify-between gap-2">
                    <CardTitle className="text-base font-bold group-hover:text-primary transition-colors">
                      {s.title}
                    </CardTitle>
                    <div className="text-lg font-black text-foreground shrink-0">
                      ৳{Number(s.base_price).toFixed(0)}
                    </div>
                  </div>
                  <CardDescription className="text-xs leading-relaxed line-clamp-2">
                    {s.description}
                  </CardDescription>
                </div>

                <div className="mt-4 pt-3 border-t border-border/60 flex items-center justify-between text-xs">
                  <span className="text-muted-foreground flex items-center gap-1">
                    <Clock className="h-3.5 w-3.5" /> Approx. {s.duration_minutes || 60} mins
                  </span>
                  <span className="font-semibold text-primary inline-flex items-center gap-1 group-hover:translate-x-1 transition-transform">
                    Book This Service <ArrowRight className="h-3.5 w-3.5" />
                  </span>
                </div>
              </Card>
            </Link>
          ))}
        </div>
      </div>

      {/* Verified Reviews Section */}
      <div className="space-y-4">
        <h2 className="text-xl font-bold tracking-tight text-foreground">Verified Client Reviews</h2>
        {reviews?.length ? (
          <div className="grid gap-4 sm:grid-cols-2">
            {reviews.map((r) => (
              <Card key={r.id} className="rounded-2xl border-border bg-card p-5 space-y-2">
                <div className="flex items-center justify-between">
                  <div className="font-bold text-xs text-foreground flex items-center gap-2">
                    <span className="flex h-6 w-6 items-center justify-center rounded-full bg-primary/10 text-primary text-xs">
                      {r.reviewer_name?.charAt(0) || 'C'}
                    </span>
                    {r.reviewer_name}
                  </div>
                  <div className="flex items-center gap-1 text-amber-500 font-bold text-xs">
                    <Star className="h-3.5 w-3.5 fill-amber-500" /> {r.rating}.0
                  </div>
                </div>
                <p className="text-xs leading-relaxed text-muted-foreground">&ldquo;{r.comment}&rdquo;</p>
              </Card>
            ))}
          </div>
        ) : (
          <Card className="rounded-2xl border-border bg-card p-6 text-center space-y-2">
            <Star className="mx-auto h-6 w-6 text-amber-500/60" />
            <h4 className="text-sm font-semibold text-foreground">New Verified Professional</h4>
            <p className="text-xs text-muted-foreground max-w-sm mx-auto">
              This provider has completed strict NID and background checks. Be the first customer to book and leave a review!
            </p>
          </Card>
        )}
      </div>

      {/* Coverage Map Section */}
      <div className="space-y-4 pt-2">
        <CoverageMap
          title={`Service Coverage for ${worker.full_name} (${worker.city || 'Dhaka'})`}
          address={`${worker.city || 'Dhaka'}, Bangladesh`}
          showControls={false}
        />
      </div>
    </div>
  );
}
