import * as React from 'react';
import { MapPin, Navigation, ShieldCheck, Clock, CheckCircle2, Search, ExternalLink } from 'lucide-react';
import { Button } from '@/components/ui/button';
import { Badge } from '@/components/ui/badge';
import { Input } from '@/components/ui/input';

const COVERAGE_HUBS = [
  {
    city: 'Dhaka',
    label: 'Dhaka Metro',
    coverage: 'Dhanmondi, Gulshan 1-2, Banani, Uttara, Mirpur, Mohammadpur, Bashundhara, Khilgaon, Motijheel',
    workers: '45+ Verified Pros',
    responseTime: '25-40 min',
    query: 'Gulshan 2, Dhaka, Bangladesh',
  },
  {
    city: 'Chittagong',
    label: 'Chittagong',
    coverage: 'GEC Circle, Agrabad C/A, Nasirabad, Halishahar, Khulshi, Panchlaish',
    workers: '20+ Verified Pros',
    responseTime: '30-45 min',
    query: 'GEC Circle, Chittagong, Bangladesh',
  },
  {
    city: 'Sylhet',
    label: 'Sylhet',
    coverage: 'Zindabazar, Amberkhana, Shahjalal Upashahar, Shibganj, Subidbazar',
    workers: '15+ Verified Pros',
    responseTime: '30-50 min',
    query: 'Zindabazar, Sylhet, Bangladesh',
  },
  {
    city: 'Rajshahi',
    label: 'Rajshahi',
    coverage: 'Shaheb Bazar, Kazihata, Motihar, Laxmipur, Greater Road',
    workers: '10+ Verified Pros',
    responseTime: '35-50 min',
    query: 'Shaheb Bazar, Rajshahi, Bangladesh',
  },
  {
    city: 'Khulna',
    label: 'Khulna',
    coverage: 'Shibbari More, Boyra, Daulatpur, Sonadanga, Khalishpur',
    workers: '10+ Verified Pros',
    responseTime: '35-50 min',
    query: 'Shibbari More, Khulna, Bangladesh',
  },
];

export function CoverageMap({
  title = 'Service Coverage & Verified Dispatch Area',
  address = 'Dhaka, Bangladesh',
  className = '',
  showControls = true,
}) {
  const [activeHub, setActiveHub] = React.useState(COVERAGE_HUBS[0]);
  const [customSearch, setCustomSearch] = React.useState('');
  const [activeQuery, setActiveQuery] = React.useState(address || 'Dhaka, Bangladesh');

  React.useEffect(() => {
    if (address && address !== 'Dhaka, Bangladesh') {
      setActiveQuery(address);
    }
  }, [address]);

  const handleSelectHub = (hub) => {
    setActiveHub(hub);
    setActiveQuery(hub.query);
  };

  const handleSearch = (e) => {
    e.preventDefault();
    if (customSearch.trim()) {
      setActiveQuery(`${customSearch.trim()}, Bangladesh`);
    }
  };

  // 100% reliable embed URL without API key requirements
  const mapSrc = `https://maps.google.com/maps?q=${encodeURIComponent(activeQuery)}&t=&z=13&ie=UTF8&iwloc=&output=embed`;

  return (
    <div className={`overflow-hidden rounded-2xl border border-border bg-card shadow-sm ${className}`}>
      {/* Header bar */}
      <div className="border-b border-border/80 bg-muted/30 p-4 sm:p-5">
        <div className="flex flex-col gap-2 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <div className="flex items-center gap-2">
              <span className="flex h-7 w-7 items-center justify-center rounded-lg bg-primary/10 text-primary">
                <Navigation className="h-4 w-4" />
              </span>
              <h3 className="text-base font-semibold tracking-tight text-foreground">{title}</h3>
            </div>
            <p className="mt-1 text-xs text-muted-foreground">
              Guaranteed nationwide dispatch with real-time tracking, background-checked workers, and escrow protection.
            </p>
          </div>

          <div className="flex flex-wrap items-center gap-2">
            <Badge variant="outline" className="border-emerald-500/30 bg-emerald-500/10 text-emerald-700 dark:text-emerald-400">
              <span className="mr-1.5 inline-block h-2 w-2 rounded-full bg-emerald-500 animate-pulse" />
              100 Workers Active Online
            </Badge>
          </div>
        </div>

        {/* Hub Selector Tabs */}
        {showControls && (
          <div className="mt-4 flex flex-wrap gap-1.5 pt-2">
            {COVERAGE_HUBS.map((hub) => (
              <button
                key={hub.city}
                type="button"
                onClick={() => handleSelectHub(hub)}
                className={`inline-flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-xs font-medium transition-all ${
                  activeHub.city === hub.city
                    ? 'bg-primary text-primary-foreground shadow-sm'
                    : 'bg-background text-muted-foreground hover:bg-muted hover:text-foreground border border-border/70'
                }`}
              >
                <MapPin className="h-3 w-3" />
                {hub.label}
              </button>
            ))}
          </div>
        )}
      </div>

      {/* Map Content */}
      <div className="relative">
        <div className="h-[320px] w-full sm:h-[380px] bg-muted/20">
          <iframe
            src={mapSrc}
            width="100%"
            height="100%"
            style={{ border: 0 }}
            allowFullScreen=""
            loading="lazy"
            referrerPolicy="no-referrer-when-downgrade"
            title="WorkSure Service Coverage Area"
            className="w-full h-full grayscale-[15%] contrast-[105%]"
          />
        </div>

        {/* Location Quick Overlay */}
        <div className="absolute bottom-3 left-3 right-3 sm:right-auto sm:max-w-md rounded-xl border border-border/90 bg-card/95 p-3.5 shadow-lg backdrop-blur-md">
          <div className="flex items-start gap-2.5">
            <MapPin className="mt-0.5 h-4 w-4 shrink-0 text-primary" />
            <div className="min-w-0 flex-1 text-xs">
              <div className="font-semibold text-foreground">Showing: {activeQuery}</div>
              <p className="mt-0.5 text-muted-foreground line-clamp-2">
                {activeHub.coverage}
              </p>
            </div>
          </div>
        </div>
      </div>

      {/* Footer Metrics */}
      <div className="grid grid-cols-2 gap-3 border-t border-border/80 bg-muted/20 p-4 sm:grid-cols-4 sm:p-4 text-xs">
        <div className="flex items-center gap-2">
          <Clock className="h-4 w-4 text-primary shrink-0" />
          <div>
            <div className="font-medium text-foreground">Avg. Arrival</div>
            <div className="text-muted-foreground">{activeHub.responseTime}</div>
          </div>
        </div>
        <div className="flex items-center gap-2">
          <ShieldCheck className="h-4 w-4 text-emerald-600 dark:text-emerald-400 shrink-0" />
          <div>
            <div className="font-medium text-foreground">Verification</div>
            <div className="text-muted-foreground">100% NID & Police Checked</div>
          </div>
        </div>
        <div className="flex items-center gap-2">
          <CheckCircle2 className="h-4 w-4 text-primary shrink-0" />
          <div>
            <div className="font-medium text-foreground">Active Hub Workers</div>
            <div className="text-muted-foreground">{activeHub.workers}</div>
          </div>
        </div>
        <div className="flex items-center gap-2">
          <Navigation className="h-4 w-4 text-emerald-600 dark:text-emerald-400 shrink-0" />
          <div>
            <div className="font-medium text-foreground">Service Radius</div>
            <div className="text-muted-foreground">Up to 20 km Coverage</div>
          </div>
        </div>
      </div>
    </div>
  );
}

// Backwards compatibility alias
export const GoogleMapPlaceholder = CoverageMap;
export default CoverageMap;
