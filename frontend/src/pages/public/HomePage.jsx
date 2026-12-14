import { Link, useNavigate } from 'react-router-dom';
import { motion } from 'framer-motion';
import * as React from 'react';
import {
  ArrowRight,
  BadgeCheck,
  CheckCircle2,
  CircleDollarSign,
  Clock,
  Layers,
  MapPin,
  MessageSquare,
  Search,
  Shield,
  ShieldCheck,
  Star,
  Users,
  Zap,
  Sparkles,
  PhoneCall
} from 'lucide-react';
import api from '@/services/api';
import { getCategoryIcon } from '@/lib/categoryIcons';
import { FALLBACK_MAJORS } from '@/lib/serviceCatalog';
import { HOW_IT_WORKS, PLATFORM_FEATURES } from '@/lib/sectorCopy';
import { SectionHeader } from '@/components/marketing/SectionHeader';
import { CoverageMap } from '@/components/CoverageMap';
import { Button } from '@/components/ui/button';
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card';
import { Badge } from '@/components/ui/badge';
import { Input } from '@/components/ui/input';

const FEATURE_ICONS = {
  Shield,
  CircleDollarSign,
  Zap,
  Layers,
  Star,
  MapPin,
};

const stats = [
  { label: 'Verified Workers', value: '100 Active', detail: 'NID & Police Background Checked', icon: Users },
  { label: 'Specialized Services', value: '38 Categories', detail: 'Across 6 Core Major Sectors', icon: CheckCircle2 },
  { label: 'Customer Rating', value: '4.9 ★ / 5.0', detail: 'Based on Verified Service Reviews', icon: Star },
  { label: 'Service Coverage', value: 'All Divisions', detail: 'Dhaka, Chittagong, Sylhet & Beyond', icon: ShieldCheck },
];

const trustBadges = ['Government NID Verification', 'Secure Escrow Payments', 'Direct In-App Chat', '100% Satisfaction Guarantee'];

const testimonials = [
  {
    name: 'Ayesha Rahman',
    role: 'Homeowner · Dhanmondi, Dhaka',
    quote:
      'We booked a deep cleaning team through WorkSure. The workers arrived right on time, fully equipped, and were extremely polite and thorough. Having upfront pricing with bKash payment made it completely stress-free.',
    rating: 5,
  },
  {
    name: 'Engr. Tanvir Ahmed',
    role: 'Facility Manager · Gulshan 2, Dhaka',
    quote:
      'We hire on-demand electricians and security guards for our corporate properties. Every worker profile has transparent verification and ratings. It has become our primary vendor platform.',
    rating: 5,
  },
  {
    name: 'Dr. Nusrat Jahan',
    role: 'Physician & Parent · Uttara Sector 7',
    quote:
      'Finding a reliable, background-checked babysitter in Dhaka used to be difficult. WorkSure gave us complete peace of mind with documented experience and clear communication.',
    rating: 5,
  },
];

const pricing = [
  {
    name: 'Standard Customer',
    price: 'Free',
    period: 'pay per booking',
    desc: 'For households and individuals seeking verified on-demand services.',
    features: ['Access 100 verified workers', 'Browse 38 specialized services', 'Direct in-app booking & chat', 'bKash, Nagad & Card payment'],
    cta: 'Get Started Free',
    href: '/register',
    highlighted: false,
  },
  {
    name: 'Priority Residential',
    price: '৳1,999',
    period: '/ month',
    desc: 'For busy families needing recurring assistance with dedicated support.',
    features: ['Priority dispatch & worker matching', 'Zero platform service fees', 'Dedicated support line (16247)', 'Monthly itemized expense reports'],
    cta: 'Explore Priority',
    href: '/contact',
    highlighted: true,
  },
  {
    name: 'Enterprise Facility',
    price: 'Custom',
    period: 'annual agreements',
    desc: 'For offices, commercial sites, and residential buildings with bulk staffing needs.',
    features: ['Dedicated corporate account manager', 'Bulk worker pools & shift scheduling', 'Custom NID compliance audits', 'Consolidated monthly invoicing'],
    cta: 'Contact Corporate Sales',
    href: '/contact',
    highlighted: false,
  },
];

export function HomePage() {
  const navigate = useNavigate();
  const [categories, setCategories] = React.useState(FALLBACK_MAJORS);
  const [searchQuery, setSearchQuery] = React.useState('');
  const [searchCity, setSearchCity] = React.useState('Dhaka');

  React.useEffect(() => {
    api
      .get('/services/categories')
      .then(({ data }) => {
        const list = data.majors || data.categories || [];
        if (list.length) setCategories(list);
      })
      .catch(() => setCategories(FALLBACK_MAJORS));
  }, []);

  const totalSubs = categories.reduce((n, c) => n + (c.subfeatures?.length || 0), 0);

  const handleHeroSearch = (e) => {
    e.preventDefault();
    const params = new URLSearchParams();
    if (searchQuery.trim()) params.set('q', searchQuery.trim());
    if (searchCity) params.set('city', searchCity);
    navigate(`/search?${params.toString()}`);
  };

  return (
    <div className="pb-12 space-y-16 sm:space-y-24">
      {/* Hero Section */}
      <section className="relative overflow-hidden border-b border-border/60 bg-gradient-to-b from-primary/5 via-background to-background py-16 sm:py-24 lg:py-28">
        <div className="relative mx-auto max-w-7xl px-4">
          <div className="grid gap-12 lg:grid-cols-12 lg:items-center">
            {/* Left Content */}
            <motion.div
              initial={{ opacity: 0, y: 16 }}
              animate={{ opacity: 1, y: 0 }}
              transition={{ duration: 0.5 }}
              className="space-y-6 lg:col-span-7"
            >
              <div className="flex flex-wrap items-center gap-2">
                <Badge variant="secondary" className="gap-1.5 px-3 py-1 text-xs font-semibold">
                  <ShieldCheck className="h-3.5 w-3.5 text-primary" />
                  Bangladesh&apos;s Verified Service Network
                </Badge>
                <Badge variant="outline" className="gap-1 border-emerald-500/30 bg-emerald-500/10 text-emerald-700 dark:text-emerald-400 px-3 py-1 text-xs">
                  <span className="h-1.5 w-1.5 rounded-full bg-emerald-500 animate-pulse" />
                  100 Background-Checked Pros Ready
                </Badge>
              </div>

              <div className="space-y-3">
                <h1 className="text-4xl font-extrabold tracking-tight text-foreground sm:text-5xl lg:text-6xl leading-[1.1]">
                  Hire Verified, Skilled Professionals for Home & Office.
                </h1>
                <p className="max-w-2xl text-base leading-relaxed text-muted-foreground sm:text-lg">
                  Connecting you with 100% background-checked workers across Bangladesh for cleaning, electrical, security, catering, childcare, and pet care. Transparent hourly rates, instant booking, and guaranteed escrow protection.
                </p>
              </div>

              {/* Instant Search Widget */}
              <form onSubmit={handleHeroSearch} className="rounded-2xl border border-border bg-card p-2 sm:p-2.5 shadow-lg max-w-2xl">
                <div className="flex flex-col sm:flex-row gap-2">
                  <div className="relative flex-1">
                    <Search className="absolute left-3.5 top-1/2 -translate-y-1/2 h-4 w-4 text-muted-foreground" />
                    <Input
                      value={searchQuery}
                      onChange={(e) => setSearchQuery(e.target.value)}
                      placeholder="Service (e.g. AC wiring, deep cleaning, chef)"
                      className="pl-9 h-11 border-0 bg-transparent text-sm focus-visible:ring-0 focus-visible:ring-offset-0 shadow-none"
                    />
                  </div>

                  <div className="relative sm:w-44 border-t sm:border-t-0 sm:border-l border-border pt-2 sm:pt-0 sm:pl-2 flex items-center">
                    <MapPin className="h-4 w-4 text-primary ml-1 mr-1 shrink-0" />
                    <select
                      value={searchCity}
                      onChange={(e) => setSearchCity(e.target.value)}
                      className="h-11 w-full bg-transparent text-sm font-medium text-foreground focus:outline-none cursor-pointer"
                    >
                      <option value="Dhaka">Dhaka</option>
                      <option value="Chittagong">Chittagong</option>
                      <option value="Sylhet">Sylhet</option>
                      <option value="Rajshahi">Rajshahi</option>
                      <option value="Khulna">Khulna</option>
                      <option value="Gazipur">Gazipur</option>
                      <option value="Narayanganj">Narayanganj</option>
                    </select>
                  </div>

                  <Button type="submit" size="lg" className="h-11 px-6 rounded-xl font-semibold gap-1.5 shadow-sm">
                    Find Worker <ArrowRight className="h-4 w-4" />
                  </Button>
                </div>
              </form>

              {/* Trust Micro-Bullets */}
              <div className="flex flex-wrap gap-x-5 gap-y-2 text-xs text-muted-foreground pt-1">
                {trustBadges.map((badge) => (
                  <span key={badge} className="flex items-center gap-1.5">
                    <CheckCircle2 className="h-3.5 w-3.5 text-emerald-600 dark:text-emerald-400 shrink-0" />
                    {badge}
                  </span>
                ))}
              </div>
            </motion.div>

            {/* Right Metric Card */}
            <motion.div
              initial={{ opacity: 0, scale: 0.98 }}
              animate={{ opacity: 1, scale: 1 }}
              transition={{ delay: 0.1, duration: 0.5 }}
              className="lg:col-span-5"
            >
              <div className="rounded-3xl border border-border/80 bg-card p-6 shadow-xl space-y-6">
                <div className="flex items-center justify-between pb-3 border-b border-border/60">
                  <div>
                    <span className="text-xs font-bold uppercase tracking-wider text-primary">Live Platform Overview</span>
                    <h3 className="text-base font-bold text-foreground">Verified Worker Network</h3>
                  </div>
                  <Badge variant="outline" className="border-emerald-500/30 text-emerald-700 dark:text-emerald-400">
                    Active 24/7
                  </Badge>
                </div>

                <div className="grid grid-cols-2 gap-3.5">
                  {stats.map((s) => (
                    <div key={s.label} className="rounded-2xl border border-border/70 bg-muted/30 p-3.5 space-y-1">
                      <div className="flex items-center justify-between">
                        <span className="text-xs text-muted-foreground font-medium">{s.label}</span>
                        <s.icon className="h-4 w-4 text-primary" />
                      </div>
                      <div className="text-xl font-extrabold text-foreground tracking-tight">{s.value}</div>
                      <p className="text-[11px] text-muted-foreground leading-tight">{s.detail}</p>
                    </div>
                  ))}
                </div>

                <div className="rounded-2xl bg-primary/5 border border-primary/15 p-4 flex items-center justify-between">
                  <div className="space-y-0.5">
                    <div className="text-xs font-bold text-foreground">Need urgent assistance?</div>
                    <div className="text-[11px] text-muted-foreground">Call our verified emergency dispatch desk.</div>
                  </div>
                  <Button variant="outline" size="sm" asChild className="rounded-xl border-primary/30 text-xs font-semibold gap-1">
                    <a href="tel:16247">
                      <PhoneCall className="h-3 w-3 text-primary" /> 16247
                    </a>
                  </Button>
                </div>
              </div>
            </motion.div>
          </div>
        </div>
      </section>

      {/* 6 Core Service Sectors Showcase */}
      <section className="mx-auto max-w-7xl px-4">
        <SectionHeader
          eyebrow="Specialized Service Directory"
          title="Explore Our Six Major Service Sectors"
          description="Every sector is powered by verified Bangladeshi professionals. Browse 38 specialized sub-services with transparent pricing and guaranteed satisfaction."
        />

        <div className="mt-10 grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
          {categories.slice(0, 6).map((c, idx) => {
            const Icon = getCategoryIcon(c.icon);
            const cover = c.image_url?.startsWith('/') ? c.image_url : null;
            const subCount = c.subfeatures?.length ?? 0;
            return (
              <motion.div
                key={c.id || c.slug}
                initial={{ opacity: 0, y: 14 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true }}
                transition={{ delay: idx * 0.05 }}
              >
                <Link to={`/services/${c.slug}`} className="group block h-full">
                  <Card className="card-lift h-full overflow-hidden border-border/80 bg-card rounded-2xl">
                    <div className="relative h-44 w-full overflow-hidden bg-muted">
                      {cover ? (
                        <img
                          src={cover}
                          alt={c.name}
                          className="h-full w-full object-cover transition-transform duration-500 group-hover:scale-105"
                          loading="lazy"
                        />
                      ) : (
                        <div className="flex h-full items-center justify-center bg-muted">
                          <Icon className="h-12 w-12 text-primary/40" />
                        </div>
                      )}
                      <div className="absolute inset-0 bg-gradient-to-t from-background/90 via-background/25 to-transparent" />
                      <div className="absolute bottom-3 left-3 right-3 flex items-end justify-between gap-2">
                        <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-primary text-primary-foreground shadow-md">
                          <Icon className="h-5 w-5" />
                        </span>
                        {subCount > 0 ? (
                          <Badge className="bg-background/90 text-foreground font-semibold border border-border/60 backdrop-blur-md">
                            {subCount} Sub-Services
                          </Badge>
                        ) : null}
                      </div>
                    </div>

                    <CardHeader className="p-5 pb-3">
                      <CardTitle className="text-lg font-bold group-hover:text-primary transition-colors">
                        {c.name}
                      </CardTitle>
                      <CardDescription className="line-clamp-2 text-xs leading-relaxed">
                        {c.description}
                      </CardDescription>
                    </CardHeader>

                    <CardContent className="p-5 pt-0 flex items-center justify-between text-xs">
                      <span className="font-semibold text-primary inline-flex items-center gap-1">
                        Browse verified workers <ArrowRight className="h-3.5 w-3.5 transition-transform group-hover:translate-x-1" />
                      </span>
                      <span className="text-muted-foreground font-medium">From ৳350/hr</span>
                    </CardContent>
                  </Card>
                </Link>
              </motion.div>
            );
          })}
        </div>

        <div className="mt-8 flex justify-center">
          <Button asChild size="lg" variant="outline" className="rounded-xl px-8 font-semibold text-sm">
            <Link to="/services">
              View Complete 38 Sub-Service Catalog <ArrowRight className="h-4 w-4 ml-1.5" />
            </Link>
          </Button>
        </div>
      </section>

      {/* Real-time Interactive Coverage Map Section */}
      <section className="mx-auto max-w-7xl px-4">
        <div className="space-y-6">
          <SectionHeader
            eyebrow="Nationwide Dispatch Network"
            title="Service Coverage Across Major Cities"
            description="Our 100 background-checked professionals operate with an average 30–45 minute arrival time. Select a division below to check coverage."
          />
          <CoverageMap address="Dhaka, Bangladesh" showControls={true} />
        </div>
      </section>

      {/* How It Works */}
      <section className="border-y border-border/60 bg-muted/30 py-16 sm:py-20">
        <div className="mx-auto max-w-7xl px-4 space-y-12">
          <SectionHeader
            eyebrow="Simple & Transparent Workflow"
            title="How WorkSure Works in 4 Clear Steps"
            description="Book skilled help in minutes without phone-tag or hidden costs. Track work progress and pay only after satisfaction."
            align="center"
          />

          <div className="grid gap-6 md:grid-cols-2 lg:grid-cols-4">
            {HOW_IT_WORKS.map((item, idx) => (
              <motion.div
                key={item.step}
                initial={{ opacity: 0, y: 12 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true }}
                transition={{ delay: idx * 0.06 }}
                className="rounded-2xl border border-border bg-card p-6 shadow-sm space-y-3"
              >
                <div className="flex items-center justify-between">
                  <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-primary/10 text-primary font-bold text-sm">
                    {item.step}
                  </span>
                  <span className="text-xs font-semibold text-muted-foreground uppercase tracking-wider">Step {item.step}</span>
                </div>
                <h3 className="text-base font-bold text-foreground">{item.title}</h3>
                <p className="text-xs leading-relaxed text-muted-foreground">{item.description}</p>
              </motion.div>
            ))}
          </div>
        </div>
      </section>

      {/* Why WorkSure - Enterprise Grade Trust */}
      <section className="mx-auto max-w-7xl px-4">
        <SectionHeader
          eyebrow="Trust & Security Guarantee"
          title="Why Thousands Choose WorkSure"
          description="Every service booking is backed by national identity checks, price transparency, and real-time support."
          align="center"
        />

        <div className="mt-10 grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
          {PLATFORM_FEATURES.map((f) => {
            const Icon = FEATURE_ICONS[f.icon] || Shield;
            return (
              <Card key={f.title} className="rounded-2xl border-border bg-card p-5 space-y-3">
                <span className="flex h-11 w-11 items-center justify-center rounded-xl bg-primary/10 text-primary">
                  <Icon className="h-5 w-5" />
                </span>
                <CardTitle className="text-base font-bold text-foreground">{f.title}</CardTitle>
                <CardContent className="p-0 text-xs leading-relaxed text-muted-foreground">
                  {f.description}
                </CardContent>
              </Card>
            );
          })}
        </div>
      </section>

      {/* Customer Testimonials */}
      <section className="border-t border-border/60 bg-muted/20 py-16 sm:py-20">
        <div className="mx-auto max-w-7xl px-4 space-y-12">
          <SectionHeader
            eyebrow="Verified Client Feedback"
            title="Trusted by Homeowners and Businesses"
            description="Real feedback from families and business managers who rely on WorkSure verified workers."
            align="center"
          />

          <div className="grid gap-6 md:grid-cols-3">
            {testimonials.map((t, idx) => (
              <motion.div
                key={t.name}
                initial={{ opacity: 0, y: 12 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true }}
                transition={{ delay: idx * 0.06 }}
              >
                <Card className="h-full rounded-2xl border-border/80 bg-card p-6 flex flex-col justify-between shadow-sm">
                  <div className="space-y-4">
                    <div className="flex gap-1 text-amber-500">
                      {Array.from({ length: t.rating }).map((_, i) => (
                        <Star key={i} className="h-4 w-4 fill-amber-500" />
                      ))}
                    </div>
                    <p className="text-xs leading-relaxed text-foreground italic">&ldquo;{t.quote}&rdquo;</p>
                  </div>
                  <div className="pt-4 border-t border-border/60 mt-4">
                    <p className="font-bold text-xs text-foreground">{t.name}</p>
                    <p className="text-[11px] text-muted-foreground">{t.role}</p>
                  </div>
                </Card>
              </motion.div>
            ))}
          </div>
        </div>
      </section>

      {/* Pricing / Plan Options */}
      <section className="mx-auto max-w-7xl px-4">
        <SectionHeader
          eyebrow="Transparent Service Plans"
          title="Flexible Options for Individuals and Teams"
          description="Book on-demand anytime with zero subscription fees, or upgrade your household or business for priority scheduling."
          align="center"
        />

        <div className="mt-10 grid gap-8 lg:grid-cols-3">
          {pricing.map((p) => (
            <Card
              key={p.name}
              className={`flex flex-col rounded-2xl ${p.highlighted ? 'border-primary shadow-xl ring-2 ring-primary/20 bg-card' : 'border-border bg-card'}`}
            >
              {p.highlighted ? (
                <div className="rounded-t-xl bg-primary px-4 py-2 text-center text-xs font-bold text-primary-foreground">
                  Recommended for Regular Service
                </div>
              ) : null}
              <CardHeader className="p-6 pb-2">
                <CardTitle className="text-lg font-bold">{p.name}</CardTitle>
                <CardDescription className="text-xs leading-relaxed">{p.desc}</CardDescription>
              </CardHeader>
              <CardContent className="flex flex-1 flex-col justify-between p-6 pt-2 space-y-6">
                <div>
                  <div className="flex items-baseline gap-1 my-3">
                    <span className="text-3xl font-extrabold text-foreground">{p.price}</span>
                    <span className="text-xs text-muted-foreground font-medium">/{p.period}</span>
                  </div>
                  <ul className="space-y-2.5 text-xs text-muted-foreground">
                    {p.features.map((f) => (
                      <li key={f} className="flex items-center gap-2">
                        <CheckCircle2 className="h-3.5 w-3.5 text-primary shrink-0" />
                        <span>{f}</span>
                      </li>
                    ))}
                  </ul>
                </div>
                <Button asChild className="w-full rounded-xl font-semibold text-xs h-10" variant={p.highlighted ? 'default' : 'outline'}>
                  <Link to={p.href}>{p.cta}</Link>
                </Button>
              </CardContent>
            </Card>
          ))}
        </div>
      </section>

      {/* Final Call To Action */}
      <section className="mx-auto max-w-7xl px-4">
        <div className="rounded-3xl border border-primary/20 bg-gradient-to-br from-primary/10 via-background to-emerald-500/10 p-8 sm:p-14 text-center space-y-6 shadow-sm">
          <div className="max-w-2xl mx-auto space-y-3">
            <h2 className="text-2xl font-bold tracking-tight text-foreground sm:text-3xl">
              Ready to Hire a Verified Professional?
            </h2>
            <p className="text-sm leading-relaxed text-muted-foreground">
              Discover 100 vetted workers across cleaning, electrician, security, catering, babysitting, and pet care with guaranteed satisfaction.
            </p>
          </div>

          <div className="flex flex-wrap justify-center gap-3">
            <Button asChild size="lg" className="rounded-xl px-7 text-sm font-semibold h-11 shadow-sm">
              <Link to="/search">Find a Professional Now</Link>
            </Button>
            <Button asChild size="lg" variant="outline" className="rounded-xl px-7 text-sm font-semibold h-11">
              <Link to="/contact">Contact Support</Link>
            </Button>
          </div>
        </div>
      </section>
    </div>
  );
}
