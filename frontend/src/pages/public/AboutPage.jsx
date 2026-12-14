import { motion } from 'framer-motion';
import { Target, HeartHandshake, ShieldCheck, Award, Users, CheckCircle2 } from 'lucide-react';
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card';

export function AboutPage() {
  return (
    <div className="mx-auto max-w-5xl space-y-12 px-4 py-16 sm:py-20">
      <motion.div initial={{ opacity: 0, y: 12 }} animate={{ opacity: 1, y: 0 }} className="space-y-4 text-center max-w-3xl mx-auto">
        <span className="text-xs font-bold uppercase tracking-widest text-primary">About WorkSure Platform</span>
        <h1 className="text-4xl font-extrabold tracking-tight sm:text-5xl text-foreground">
          Setting the Standard for Service Reliability in Bangladesh.
        </h1>
        <p className="text-base sm:text-lg leading-relaxed text-muted-foreground">
          WorkSure was created to bring trust, safety, and price transparency to on-demand services. By verifying worker identities, providing transparent escrow payments, and guaranteeing quality workmanship, we empower households and businesses to hire with absolute confidence.
        </p>
      </motion.div>

      {/* Pillars */}
      <div className="grid gap-6 md:grid-cols-3">
        {[
          {
            icon: ShieldCheck,
            title: '100% Verified Supply',
            body: 'Every single worker on WorkSure is vetted with verified National ID (NID), police background clearance, and documented professional skill audits.',
          },
          {
            icon: HeartHandshake,
            title: 'Fair Escrow Protection',
            body: 'Payments are held safely in escrow. Professionals are remunerated promptly only when customers confirm satisfaction with the completed service.',
          },
          {
            icon: Target,
            title: 'Nationwide Quality SLA',
            body: 'From emergency repairs to scheduled corporate facilities, our network operates with standardized service checklists and responsive customer support.',
          },
        ].map((item, i) => (
          <motion.div
            key={item.title}
            initial={{ opacity: 0, y: 12 }}
            whileInView={{ opacity: 1, y: 0 }}
            viewport={{ once: true }}
            transition={{ delay: i * 0.05 }}
          >
            <Card className="h-full rounded-2xl border-border bg-card p-2 shadow-sm">
              <CardHeader className="p-5 pb-3">
                <span className="mb-2 flex h-11 w-11 items-center justify-center rounded-xl bg-primary/10 text-primary">
                  <item.icon className="h-6 w-6" />
                </span>
                <CardTitle className="text-lg font-bold">{item.title}</CardTitle>
              </CardHeader>
              <CardContent className="p-5 pt-0 text-xs leading-relaxed text-muted-foreground">
                {item.body}
              </CardContent>
            </Card>
          </motion.div>
        ))}
      </div>

      {/* Standards List */}
      <div className="rounded-3xl border border-border/80 bg-muted/30 p-8 sm:p-10 space-y-6">
        <h3 className="text-xl font-bold tracking-tight text-foreground text-center">
          Our Operational Commitments to Every Customer
        </h3>
        <div className="grid gap-4 sm:grid-cols-2 text-xs text-foreground">
          <div className="flex items-start gap-3">
            <CheckCircle2 className="h-5 w-5 text-emerald-600 shrink-0 mt-0.5" />
            <div>
              <strong className="font-semibold block text-sm">Direct National ID Verification</strong>
              <span className="text-muted-foreground">No unverified or anonymous workers are allowed to accept bookings on our platform.</span>
            </div>
          </div>
          <div className="flex items-start gap-3">
            <CheckCircle2 className="h-5 w-5 text-emerald-600 shrink-0 mt-0.5" />
            <div>
              <strong className="font-semibold block text-sm">Transparent Itemized Estimates</strong>
              <span className="text-muted-foreground">Clear upfront hourly rates and fixed-scope pricing without unexpected hidden surcharges.</span>
            </div>
          </div>
          <div className="flex items-start gap-3">
            <CheckCircle2 className="h-5 w-5 text-emerald-600 shrink-0 mt-0.5" />
            <div>
              <strong className="font-semibold block text-sm">7-Day Service Warranty</strong>
              <span className="text-muted-foreground">If a job is not completed to standard, we dispatch a supervisor or refund the booking fee.</span>
            </div>
          </div>
          <div className="flex items-start gap-3">
            <CheckCircle2 className="h-5 w-5 text-emerald-600 shrink-0 mt-0.5" />
            <div>
              <strong className="font-semibold block text-sm">Dedicated 24/7 Support Desk</strong>
              <span className="text-muted-foreground">Real humans available on hotline 16247 to assist with tracking, schedule adjustments, or inquiries.</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
