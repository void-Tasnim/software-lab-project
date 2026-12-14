import * as React from 'react';
import { Mail, PhoneCall, MapPin, Clock, Send, ShieldCheck } from 'lucide-react';
import api from '@/services/api';
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import { useToast } from '@/hooks/useToast';

export function ContactPage() {
  const toast = useToast();
  const [name, setName] = React.useState('');
  const [email, setEmail] = React.useState('');
  const [company, setCompany] = React.useState('');
  const [message, setMessage] = React.useState('');
  const [loading, setLoading] = React.useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    try {
      await api.post('/contact', { name, email, company, message });
      toast({ title: 'Message Received!', description: 'Thank you for reaching out. A representative will contact you within 2 hours.' });
      setName('');
      setEmail('');
      setCompany('');
      setMessage('');
    } catch (error) {
      toast({ title: 'Submission Error', description: error.response?.data?.message || 'Failed to deliver message' });
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="mx-auto max-w-5xl space-y-12 px-4 py-16 sm:py-20">
      <div className="text-center space-y-3 max-w-2xl mx-auto">
        <Badge variant="secondary" className="px-3 py-1 text-xs font-semibold gap-1.5">
          <PhoneCall className="h-3.5 w-3.5 text-primary" /> Support Desk
        </Badge>
        <h1 className="text-3xl font-extrabold tracking-tight sm:text-4xl text-foreground">
          Contact WorkSure Customer Care
        </h1>
        <p className="text-sm text-muted-foreground leading-relaxed">
          Need help with an ongoing booking, corporate inquiries, or worker onboarding? Reach our dedicated support team 24/7.
        </p>
      </div>

      <div className="grid gap-8 lg:grid-cols-12 items-start">
        {/* Left: Office & Contact Info */}
        <div className="lg:col-span-5 space-y-4">
          <Card className="rounded-2xl border-border bg-card p-6 shadow-sm space-y-6">
            <h3 className="font-bold text-base text-foreground pb-2 border-b border-border/70">
              Corporate Headquarters
            </h3>

            <div className="space-y-4 text-xs">
              <div className="flex items-start gap-3">
                <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-xl bg-primary/10 text-primary">
                  <MapPin className="h-4 w-4" />
                </div>
                <div>
                  <strong className="block text-foreground text-sm font-semibold">Registered Office</strong>
                  <span className="text-muted-foreground leading-relaxed">
                    House 42, Road 27, Dhanmondi R/A, Dhaka 1209, Bangladesh
                  </span>
                </div>
              </div>

              <div className="flex items-start gap-3">
                <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-xl bg-primary/10 text-primary">
                  <PhoneCall className="h-4 w-4" />
                </div>
                <div>
                  <strong className="block text-foreground text-sm font-semibold">Toll-Free Hotline</strong>
                  <span className="text-muted-foreground">16247 · (+880 9612-WORKSURE)</span>
                </div>
              </div>

              <div className="flex items-start gap-3">
                <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-xl bg-primary/10 text-primary">
                  <Mail className="h-4 w-4" />
                </div>
                <div>
                  <strong className="block text-foreground text-sm font-semibold">Official Email</strong>
                  <span className="text-muted-foreground">support@worksure.com · corporate@worksure.com</span>
                </div>
              </div>

              <div className="flex items-start gap-3">
                <div className="flex h-8 w-8 shrink-0 items-center justify-center rounded-xl bg-primary/10 text-primary">
                  <Clock className="h-4 w-4" />
                </div>
                <div>
                  <strong className="block text-foreground text-sm font-semibold">Support Hours</strong>
                  <span className="text-muted-foreground">24 Hours a Day · 7 Days a Week</span>
                </div>
              </div>
            </div>

            <div className="rounded-xl border border-emerald-500/30 bg-emerald-500/10 p-3 text-xs text-emerald-800 dark:text-emerald-300 flex items-center gap-2">
              <ShieldCheck className="h-4 w-4 shrink-0" />
              <span>Priority dispatch desk active in all 8 divisions.</span>
            </div>
          </Card>
        </div>

        {/* Right: Message Form */}
        <div className="lg:col-span-7">
          <Card className="rounded-2xl border-border bg-card shadow-sm p-6 sm:p-8">
            <CardHeader className="p-0 pb-6">
              <CardTitle className="text-lg font-bold">Send an Official Inquiry</CardTitle>
              <CardDescription className="text-xs">
                Fill in your details below and a service coordinator will get in touch with you shortly.
              </CardDescription>
            </CardHeader>
            <CardContent className="p-0">
              <form onSubmit={handleSubmit} className="grid gap-4 sm:grid-cols-2">
                <div className="sm:col-span-2 space-y-1.5">
                  <Label htmlFor="name" className="text-xs font-semibold">Your Name *</Label>
                  <Input
                    id="name"
                    value={name}
                    onChange={(e) => setName(e.target.value)}
                    placeholder="e.g. Shakib Ahmed"
                    required
                    className="h-11 rounded-xl text-xs"
                  />
                </div>

                <div className="space-y-1.5">
                  <Label htmlFor="email" className="text-xs font-semibold">Email Address *</Label>
                  <Input
                    id="email"
                    type="email"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    placeholder="you@domain.com"
                    required
                    className="h-11 rounded-xl text-xs"
                  />
                </div>

                <div className="space-y-1.5">
                  <Label htmlFor="company" className="text-xs font-semibold">Organization / City (Optional)</Label>
                  <Input
                    id="company"
                    value={company}
                    onChange={(e) => setCompany(e.target.value)}
                    placeholder="e.g. Dhaka or Company Name"
                    className="h-11 rounded-xl text-xs"
                  />
                </div>

                <div className="sm:col-span-2 space-y-1.5">
                  <Label htmlFor="message" className="text-xs font-semibold">Your Message *</Label>
                  <textarea
                    id="message"
                    value={message}
                    onChange={(e) => setMessage(e.target.value)}
                    placeholder="Please describe how we can assist you..."
                    required
                    className="min-h-[130px] w-full rounded-xl border border-border bg-background p-3 text-xs focus:outline-none focus:ring-2 focus:ring-primary/30"
                  />
                </div>

                <Button type="submit" disabled={loading} className="sm:col-span-2 h-11 rounded-xl font-bold text-xs gap-1.5 shadow-sm mt-2">
                  <Send className="h-4 w-4" />
                  {loading ? 'Transmitting...' : 'Send Message'}
                </Button>
              </form>
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  );
}
