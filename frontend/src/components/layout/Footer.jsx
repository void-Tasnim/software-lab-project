import { Link } from 'react-router-dom';
import { ShieldCheck, PhoneCall, Mail, MapPin, CheckCircle2, Lock } from 'lucide-react';

export function Footer() {
  return (
    <footer className="border-t border-border/80 bg-muted/30 pt-14 pb-8">
      <div className="mx-auto max-w-7xl px-4">
        {/* Main Columns */}
        <div className="grid gap-10 md:grid-cols-2 lg:grid-cols-5 pb-12 border-b border-border/70">
          {/* Brand Column */}
          <div className="lg:col-span-2 space-y-4">
            <div className="flex items-center gap-2.5">
              <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-primary text-primary-foreground shadow-sm">
                <ShieldCheck className="h-5 w-5" />
              </div>
              <span className="text-xl font-bold tracking-tight text-foreground">WorkSure</span>
            </div>
            <p className="text-sm leading-relaxed text-muted-foreground max-w-sm">
              Bangladesh&apos;s verified on-demand marketplace connecting households and businesses with 100% background-checked, insured professionals. Transparent escrow payments, guaranteed workmanship.
            </p>

            <div className="pt-2 space-y-2 text-xs text-muted-foreground">
              <div className="flex items-center gap-2">
                <MapPin className="h-3.5 w-3.5 text-primary shrink-0" />
                <span>House 42, Road 27, Dhanmondi R/A, Dhaka 1209, Bangladesh</span>
              </div>
              <div className="flex items-center gap-2">
                <PhoneCall className="h-3.5 w-3.5 text-primary shrink-0" />
                <span>Hotline: +880 9612-WORKSURE (16247) · 24/7 Support</span>
              </div>
              <div className="flex items-center gap-2">
                <Mail className="h-3.5 w-3.5 text-primary shrink-0" />
                <span>support@worksure.com · info@worksure.com</span>
              </div>
            </div>
          </div>

          {/* Service Categories */}
          <div>
            <div className="mb-3 text-xs font-bold uppercase tracking-wider text-foreground">Core Services</div>
            <ul className="space-y-2 text-xs text-muted-foreground">
              <li>
                <Link to="/services/cleaning" className="hover:text-primary transition-colors">
                  Cleaning & Deep Sanitization
                </Link>
              </li>
              <li>
                <Link to="/services/electrician" className="hover:text-primary transition-colors">
                  Electrical & Troubleshooting
                </Link>
              </li>
              <li>
                <Link to="/services/security" className="hover:text-primary transition-colors">
                  Security & Personal Guards
                </Link>
              </li>
              <li>
                <Link to="/services/catering" className="hover:text-primary transition-colors">
                  Catering & Private Home Chef
                </Link>
              </li>
              <li>
                <Link to="/services/babysitting" className="hover:text-primary transition-colors">
                  Babysitting & Childcare
                </Link>
              </li>
              <li>
                <Link to="/services/pet-care" className="hover:text-primary transition-colors">
                  Pet Care & Veterinary Escort
                </Link>
              </li>
            </ul>
          </div>

          {/* Coverage Cities */}
          <div>
            <div className="mb-3 text-xs font-bold uppercase tracking-wider text-foreground">Active Hubs</div>
            <ul className="space-y-2 text-xs text-muted-foreground">
              <li className="flex items-center gap-1.5">
                <span className="h-1.5 w-1.5 rounded-full bg-emerald-500" />
                <span>Dhaka (All Zones)</span>
              </li>
              <li className="flex items-center gap-1.5">
                <span className="h-1.5 w-1.5 rounded-full bg-emerald-500" />
                <span>Chittagong Metropolitan</span>
              </li>
              <li className="flex items-center gap-1.5">
                <span className="h-1.5 w-1.5 rounded-full bg-emerald-500" />
                <span>Sylhet City Corporation</span>
              </li>
              <li className="flex items-center gap-1.5">
                <span className="h-1.5 w-1.5 rounded-full bg-emerald-500" />
                <span>Rajshahi & Khulna</span>
              </li>
              <li className="flex items-center gap-1.5">
                <span className="h-1.5 w-1.5 rounded-full bg-emerald-500" />
                <span>Gazipur & Narayanganj</span>
              </li>
            </ul>
          </div>

          {/* Security & Guarantee */}
          <div>
            <div className="mb-3 text-xs font-bold uppercase tracking-wider text-foreground">Trust & Security</div>
            <div className="space-y-3 text-xs text-muted-foreground">
              <div className="rounded-xl border border-border/80 bg-background/80 p-3 space-y-1.5 shadow-sm">
                <div className="flex items-center gap-1.5 font-semibold text-foreground text-xs">
                  <Lock className="h-3.5 w-3.5 text-emerald-600 dark:text-emerald-400" />
                  <span>Escrow Safe Payments</span>
                </div>
                <p className="text-[11px] leading-relaxed">
                  Funds held securely until job completion is verified by both parties.
                </p>
              </div>

              <div className="flex flex-wrap gap-1.5 pt-1 text-[11px]">
                <span className="rounded bg-muted px-2 py-0.5 font-medium">bKash</span>
                <span className="rounded bg-muted px-2 py-0.5 font-medium">Nagad</span>
                <span className="rounded bg-muted px-2 py-0.5 font-medium">Visa</span>
                <span className="rounded bg-muted px-2 py-0.5 font-medium">Mastercard</span>
              </div>
            </div>
          </div>
        </div>

        {/* Bottom Bar */}
        <div className="mt-8 flex flex-col items-center justify-between gap-4 text-xs text-muted-foreground sm:flex-row">
          <p>© {new Date().getFullYear()} WorkSure Unified Service Platform. All rights reserved.</p>
          <div className="flex gap-4">
            <Link to="/about" className="hover:text-foreground">About WorkSure</Link>
            <Link to="/contact" className="hover:text-foreground">Contact Support</Link>
            <Link to="/faq" className="hover:text-foreground">Frequently Asked Questions</Link>
          </div>
        </div>
      </div>
    </footer>
  );
}
