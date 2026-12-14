import * as React from 'react';
import { HelpCircle, ChevronDown, ShieldCheck, CreditCard, Clock, MessageSquare } from 'lucide-react';
import { Badge } from '@/components/ui/badge';

const faqs = [
  {
    q: 'How does worker verification work on WorkSure?',
    a: 'Every professional undergoes a 3-tier vetting process: National ID (NID) biometric document verification, criminal history clearance check, and field skills assessment. Approved workers receive the green "Verified" badge visible on their public profile.',
  },
  {
    q: 'What payment methods are supported in Bangladesh?',
    a: 'WorkSure supports seamless digital payments through bKash, Nagad, Visa, and Mastercard. All transactions are protected via automated escrow — your funds are only released to the worker once you confirm satisfactory completion of the job.',
  },
  {
    q: 'Can I track my worker and communicate in real time?',
    a: 'Yes. Every confirmed booking includes a live in-app chat thread and status timeline. You can message your professional directly, share special instructions or gate passes, and receive arrival updates.',
  },
  {
    q: 'What areas and cities does WorkSure currently cover?',
    a: 'We offer active on-demand coverage across Dhaka (including Dhanmondi, Gulshan, Banani, Uttara, Mirpur, Mohammadpur, Bashundhara), Chittagong, Sylhet, Rajshahi, Khulna, Gazipur, and Narayanganj. Check our Coverage Map for live local dispatch times.',
  },
  {
    q: 'What happens if I am not satisfied with the completed work?',
    a: 'Every WorkSure service is backed by our 7-day workmanship guarantee. If an issue arises, you can submit a report directly from your orders dashboard, and our quality assurance team will arrange a free revision visit or process an escrow refund.',
  },
  {
    q: 'How do I hire professionals for a corporate office or event?',
    a: 'For commercial facilities, corporate lunch catering, or private event security, you can book multi-worker teams through our services directory or contact our corporate desk at support@worksure.com for consolidated billing.',
  },
];

export function FAQPage() {
  return (
    <div className="mx-auto max-w-4xl space-y-10 px-4 py-16 sm:py-20">
      <div className="text-center space-y-3 max-w-2xl mx-auto">
        <Badge variant="secondary" className="px-3 py-1 text-xs font-semibold gap-1.5">
          <HelpCircle className="h-3.5 w-3.5 text-primary" /> Help & Support
        </Badge>
        <h1 className="text-3xl font-extrabold tracking-tight sm:text-4xl text-foreground">
          Frequently Asked Questions
        </h1>
        <p className="text-sm text-muted-foreground leading-relaxed">
          Everything you need to know about booking, verified worker credentials, payments, and our customer satisfaction guarantee.
        </p>
      </div>

      <div className="space-y-4">
        {faqs.map((f, i) => (
          <div
            key={f.q}
            className="rounded-2xl border border-border bg-card p-6 shadow-sm space-y-2.5 transition-all hover:border-primary/40"
          >
            <h3 className="font-bold text-base text-foreground flex items-center justify-between gap-3">
              <span>{f.q}</span>
            </h3>
            <p className="text-xs sm:text-sm leading-relaxed text-muted-foreground">
              {f.a}
            </p>
          </div>
        ))}
      </div>

      <div className="rounded-3xl border border-primary/20 bg-primary/5 p-6 sm:p-8 text-center space-y-3">
        <h4 className="text-base font-bold text-foreground">Still have questions?</h4>
        <p className="text-xs text-muted-foreground max-w-md mx-auto">
          Our customer support team is available 24/7 to assist you with customized requirements or urgent bookings.
        </p>
        <div className="pt-2">
          <a
            href="tel:16247"
            className="inline-flex items-center gap-2 rounded-xl bg-primary px-5 py-2.5 text-xs font-bold text-primary-foreground shadow-sm hover:opacity-95 transition-opacity"
          >
            Call Support: 16247
          </a>
        </div>
      </div>
    </div>
  );
}
