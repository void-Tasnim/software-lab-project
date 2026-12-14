// Local fallback catalog used when ../../../database/service-catalog.json or the backend API is unavailable.
const catalog = {
  majors: [
    {
      slug: 'cleaning',
      name: 'Cleaning',
      icon: 'Sparkles',
      description: 'Home, office, sofa, kitchen, and post-construction cleaning by verified specialists.',
      image: 'cleaning.jpg',
      subfeatures: [
        { slug: 'full-home-deep-cleaning', name: 'Full Home Deep Cleaning', description: 'Room-by-room deep sanitation, floor scrubbing, and fixture detailing.', image: 'full_home_deep_cleaning.jpg' },
        { slug: 'kitchen-deep-degreasing', name: 'Kitchen Deep Degreasing', description: 'Hood, chimney, stove, tile, and cabinet grease removal.', image: 'kitchen_deep_degreasing.jpg' },
        { slug: 'office-workspace-cleaning', name: 'Office & Workspace Cleaning', description: 'Desks, meeting rooms, glass partitions, and washroom upkeep.', image: 'office_workspace_cleaning.jpg' },
        { slug: 'sofa-upholstery-shampooing', name: 'Sofa & Upholstery Shampooing', description: 'Foam extraction and stain removal for sofas, mattresses, and carpets.', image: 'sofa_upholstery_shampooing.jpg' },
        { slug: 'post-construction-cleaning', name: 'Post-Construction Cleaning', description: 'Paint spot, cement dust, and debris cleanup before handover.', image: 'post_construction_cleaning.jpg' },
        { slug: 'backyard-and-garden-cleaning', name: 'Backyard & Garden Cleaning', description: 'Outdoor patio washing, leaf clearing, and garden tidying.', image: 'backyard_and_garden_cleaning.jpg' },
      ],
    },
    {
      slug: 'electrician',
      name: 'Electrician',
      icon: 'Zap',
      description: 'Certified electrical installation, troubleshooting, IPS/generator servicing, and smart-home setup.',
      image: 'electrician.jpg',
      subfeatures: [
        { slug: 'air-conditioner-electrical-wiring', name: 'AC Electrical Wiring', description: 'Dedicated breaker, heavy-duty cabling, and safe power point setup.', image: 'air_conditioner_electrical_wiring.jpg' },
        { slug: 'ceiling-fan-and-light-installation', name: 'Ceiling Fan & Light Installation', description: 'Mounting, regulator fitting, and LED fixture replacement.', image: 'ceiling_fan_and_light_installation.jpg' },
        { slug: 'complete-house-re-wiring', name: 'Complete House Re-Wiring', description: 'Full distribution board, earthing, and concealed wiring overhaul.', image: 'complete_house_re_wiring.jpg' },
        { slug: 'ips-and-generator-maintenance', name: 'IPS & Generator Maintenance', description: 'Backup changeover wiring, battery checks, and load balancing.', image: 'ips_and_generator_maintenance.jpg' },
        { slug: 'short-circuit-troubleshooting', name: 'Short Circuit Troubleshooting', description: 'Rapid fault finding, tripping breaker repair, and safety testing.', image: 'short_circuit_troubleshooting.jpg' },
        { slug: 'smart-home-device-setup', name: 'Smart Home Device Setup', description: 'Smart switches, relays, and automated lighting installation.', image: 'smart_home_device_setup.jpg' },
      ],
    },
    {
      slug: 'security',
      name: 'Security',
      icon: 'Shield',
      description: 'Vetted guards, event protection, CCTV systems, and biometric access control.',
      image: 'security.jpg',
      subfeatures: [
        { slug: 'cctv-camera-system-installation', name: 'CCTV Camera Installation', description: 'IP/analog camera mounting, DVR/NVR setup, and mobile viewing.', image: 'cctv_camera_system_installation.jpg' },
        { slug: 'biometric-access-control-setup', name: 'Biometric Access Control', description: 'Fingerprint, RFID door locks, and attendance terminal setup.', image: 'biometric_access_control_setup.jpg' },
        { slug: 'smart-alarm-infrastructure', name: 'Smart Alarm Infrastructure', description: 'Motion sensors, door contacts, and siren integration.', image: 'smart_alarm_infrastructure.jpg' },
        { slug: 'night-shift-residential-guard', name: 'Night-Shift Residential Guard', description: 'Trained overnight gate and perimeter patrol for homes.', image: 'night_shift_residential_guard.jpg' },
        { slug: 'commercial-store-security', name: 'Commercial & Store Security', description: 'Uniformed loss-prevention and entry screening for shops and offices.', image: 'commercial_store_security.jpg' },
        { slug: 'private-event-security-guard', name: 'Private Event Security Guard', description: 'Crowd management and guest verification for weddings and functions.', image: 'private_event_security_guard.jpg' },
        { slug: 'personal-bodyguard-protection', name: 'Personal Bodyguard Protection', description: 'Discreet close protection for VIPs and executive travel.', image: 'personal_bodyguard_protection.jpg' },
      ],
    },
    {
      slug: 'catering',
      name: 'Catering',
      icon: 'UtensilsCrossed',
      description: 'Professional chefs and catering teams for weddings, corporate lunches, and home feasts.',
      image: 'catering.jpg',
      subfeatures: [
        { slug: 'wedding-buffet-catering', name: 'Wedding Buffet Catering', description: 'Full-course traditional and continental spreads with serving staff.', image: 'wedding_buffet_catering.jpg' },
        { slug: 'corporate-lunch-catering', name: 'Corporate Lunch Catering', description: 'Scheduled office meal boxes and executive buffet service.', image: 'corporate_lunch_catering.jpg' },
        { slug: 'private-home-chef-experience', name: 'Private Home Chef', description: 'Custom multi-course dinner prepared fresh in your kitchen.', image: 'private_home_chef_experience.jpg' },
        { slug: 'birthday-party-finger-food', name: 'Birthday Party Finger Food', description: 'Kid-friendly platters, snacks, and live dessert stations.', image: 'birthday_party_finger_food.jpg' },
        { slug: 'religious-festival-feast', name: 'Religious Festival Feast', description: 'Traditional biryani, tehari, and festive platters cooked to order.', image: 'religious_festival_feast.jpg' },
        { slug: 'barbecue-grill-special', name: 'Barbecue & Grill Special', description: 'Live rooftop or lawn charcoal grill setup with marinades.', image: 'barbecue_grill_special.jpg' },
      ],
    },
    {
      slug: 'babysitting',
      name: 'Babysitting',
      icon: 'Baby',
      description: 'Background-checked nannies, infant specialists, and after-school helpers.',
      image: 'babysitting.jpg',
      subfeatures: [
        { slug: 'infant-care-specialist', name: 'Infant Care Specialist', description: 'Experienced newborn feeding, hygiene, and sleep routine support.', image: 'infant_care_specialist.jpg' },
        { slug: 'full-time-daytime-nanny', name: 'Full-Time Daytime Nanny', description: 'Reliable daily supervision, meal prep, and play activities.', image: 'full_time_daytime_nanny.jpg' },
        { slug: 'after-school-homework-helper', name: 'After-School Homework Helper', description: 'School pickup supervision, snacks, and study assistance.', image: 'after_school_homework_helper.jpg' },
        { slug: 'weekend-night-babysitter', name: 'Weekend & Night Babysitter', description: 'Evening and weekend coverage so parents can step out worry-free.', image: 'weekend_night_babysitter.jpg' },
        { slug: 'special-needs-child-care', name: 'Special Needs Child Care', description: 'Patient, trained caregivers tailored to individual support plans.', image: 'special_needs_child_care.jpg' },
        { slug: 'emergency-on-call-care', name: 'Emergency On-Call Care', description: 'Same-day backup sitter coverage for unexpected schedule changes.', image: 'emergency_on_call_care.jpg' },
      ],
    },
    {
      slug: 'pet-care',
      name: 'Pet Care',
      icon: 'PawPrint',
      description: 'Trusted dog walkers, groomers, pet sitters, and vet escort specialists.',
      image: 'pet_caring.jpg',
      subfeatures: [
        { slug: 'dog-walking-and-exercise', name: 'Dog Walking & Exercise', description: 'Scheduled neighborhood walks with GPS/photo check-ins.', image: 'dog_walking_and_exercise.jpg' },
        { slug: 'basic-pet-grooming-and-bathing', name: 'Pet Grooming & Bathing', description: 'Gentle wash, brushing, ear cleaning, and nail trimming at home.', image: 'basic_pet_grooming_and_bathing.jpg' },
        { slug: 'at-home-pet-sitting', name: 'At-Home Pet Sitting', description: 'In-home feeding, litter care, and companionship while you are away.', image: 'at_home_pet_sitting.jpg' },
        { slug: 'overnight-pet-boarding', name: 'Overnight Pet Boarding', description: 'Safe overnight stay with a vetted pet sitter and daily updates.', image: 'overnight_pet_boarding.jpg' },
        { slug: 'puppy-training-companion', name: 'Puppy Training Companion', description: 'Basic obedience, leash manners, and socialization sessions.', image: 'puppy_training_companion.jpg' },
        { slug: 'pet-vet-appointment-escort', name: 'Vet Appointment Escort', description: 'Safe transport and assistance for routine clinic visits.', image: 'pet_vet_appointment_escort.jpg' },
        { slug: 'aquarium-and-exotic-care', name: 'Aquarium & Exotic Care', description: 'Tank cleaning, water checks, and specialized feeding routines.', image: 'aquarium_and_exotic_care.jpg' },
      ],
    },
  ],
};

export const FALLBACK_MAJORS = catalog.majors.map((major, index) => ({
  id: index + 1,
  slug: major.slug,
  name: major.name,
  icon: major.icon,
  description: major.description,
  image_url: `/images/${major.image}`,
  subfeatures: major.subfeatures.map((sub, subIndex) => ({
    id: index * 100 + subIndex + 1,
    slug: sub.slug,
    name: sub.name,
    description: sub.description,
    image_url: `/images/${sub.image}`,
  })),
}));

export function getMajorMeta(slug) {
  const major = catalog.majors.find((m) => m.slug === slug);
  if (!major) return null;
  return {
    ...major,
    image_url: `/images/${major.image}`,
    subfeatures: major.subfeatures.map((sub) => ({
      ...sub,
      image_url: `/images/${sub.image}`,
    })),
  };
}

export function getSubfeatureMeta(majorSlug, subSlug) {
  const major = getMajorMeta(majorSlug);
  if (!major) return null;
  const sub = major.subfeatures.find((s) => s.slug === subSlug);
  if (!sub) return null;
  return { major, sub };
}

export function imageSrc(path) {
  if (!path) return null;
  if (path.startsWith('http') || path.startsWith('/')) return path;
  return `/images/${path}`;
}
