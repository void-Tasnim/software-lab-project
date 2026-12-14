/**
 * Generates database/phpmyadmin_setup.sql from schema + service-catalog.json + 100 Bangladeshi Workers
 * Run: node database/generate-phpmyadmin-setup.js
 */
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const schema = fs.readFileSync(path.join(__dirname, 'schema.sql'), 'utf8');
const catalog = JSON.parse(fs.readFileSync(path.join(__dirname, 'service-catalog.json'), 'utf8'));

function esc(s) {
  if (s === null || s === undefined) return 'NULL';
  return "'" + String(s).replace(/\\/g, '\\\\').replace(/'/g, "''") + "'";
}

// 100 Unique Bangladeshi First Names
const FIRST_NAMES = [
  'Tanvir', 'Shakil', 'Rakib', 'Arif', 'Mehedi', 'Farhan', 'Nayeem', 'Sumon', 'Rashed', 'Jewel',
  'Alamin', 'Sajib', 'Sohel', 'Mahfuz', 'Kamrul', 'Shahadat', 'Mizan', 'Rubel', 'Shuvo', 'Saiful',
  'Bashir', 'Hira', 'Anik', 'Ashik', 'Ripon', 'Zahid', 'Habibur', 'Monir', 'Nasir', 'Tarek',
  'Faisal', 'Belal', 'Enamul', 'Mostafa', 'Shamim', 'Jahangir', 'Delwar', 'Babul', 'Golam', 'Harun',
  'Kabir', 'Masud', 'Liton', 'Mamun', 'Nazmul', 'Palash', 'Rasel', 'Selim', 'Touhid', 'Zakir',
  'Aminul', 'Asif', 'Biplob', 'Dipu', 'Emran', 'Firoz', 'Gias', 'Hashem', 'Ismail', 'Jamil',
  'Khaleq', 'Lokman', 'Mahmud', 'Nabil', 'Osman', 'Parvez', 'Qayyum', 'Rony', 'Sabuj', 'Tipu',
  'Uzzal', 'Wadud', 'Yasin', 'Zia', 'Akram', 'Borhan', 'Chanchal', 'Didar', 'Elias', 'Fazle',
  'Rabbany', 'Helal', 'Iftikhar', 'Jalal', 'Kawsar', 'Lutfor', 'Moin', 'Nurul', 'Obaid', 'Pintu',
  'Quddus', 'Rezaul', 'Shahin', 'Tarikul', 'Utpal', 'Wahid', 'Younus', 'Zillur', 'Anowar', 'Badsha'
];

const LAST_NAMES = [
  'Rahman', 'Hossain', 'Khan', 'Ahmed', 'Islam', 'Chowdhury', 'Begum', 'Ali', 'Akter', 'Uddin',
  'Miah', 'Sarkar', 'Das', 'Khatun', 'Malik', 'Haque', 'Karim', 'Sultana', 'Parvin', 'Jahan',
  'Bhuiyan', 'Talukder', 'Sikder', 'Majumder', 'Dewan', 'Mollah', 'Gazi', 'Bepari', 'Kazi', 'Munshi'
];

const LOCATIONS = [
  { city: 'Dhaka', address: 'Dhanmondi R/A, Road 27' },
  { city: 'Dhaka', address: 'Gulshan 2, Avenue Road' },
  { city: 'Dhaka', address: 'Banani, Block C' },
  { city: 'Dhaka', address: 'Uttara Sector 7' },
  { city: 'Dhaka', address: 'Mirpur 10, DOHS' },
  { city: 'Dhaka', address: 'Mohammadpur, Ring Road' },
  { city: 'Dhaka', address: 'Bashundhara R/A, Block D' },
  { city: 'Dhaka', address: 'Khilgaon, Taltola' },
  { city: 'Dhaka', address: 'Badda, Link Road' },
  { city: 'Dhaka', address: 'Motijheel Commercial Area' },
  { city: 'Chittagong', address: 'GEC Circle, Nasirabad' },
  { city: 'Chittagong', address: 'Agrabad C/A' },
  { city: 'Chittagong', address: 'Halishahar Housing Estate' },
  { city: 'Sylhet', address: 'Zindabazar Point' },
  { city: 'Sylhet', address: 'Shahjalal Upashahar' },
  { city: 'Rajshahi', address: 'Shaheb Bazar Road' },
  { city: 'Khulna', address: 'Shibbari More' },
  { city: 'Gazipur', address: 'Joydebpur Chowrasta' },
  { city: 'Narayanganj', address: 'Chashara Central' }
];

// Flat list of 38 subcategories
const SUBCATS = [];
for (const major of catalog.majors) {
  for (const sub of major.subfeatures) {
    SUBCATS.push({
      majorSlug: major.slug,
      majorName: major.name,
      slug: sub.slug,
      name: sub.name,
      description: sub.description,
      image: sub.image,
      icon: major.icon
    });
  }
}

// Bcrypt hash for password "12345"
const PASSWORD_HASH = '$2b$10$SSnK3fCqvSnnYAxESxEIW.DVjjdk5maEGWrGsR76emB4NQI.m8p/2';

// 1. Categories SQL
const categoryInserts = [];
let sortOrder = 0;
for (const major of catalog.majors) {
  categoryInserts.push(
    `INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order) VALUES\n` +
    `(NULL, ${esc(major.name)}, ${esc(major.slug)}, ${esc(major.icon)}, ${esc(major.description)}, '/images/${major.image}', ${sortOrder++});`
  );
  let subOrder = 0;
  for (const sub of major.subfeatures) {
    categoryInserts.push(
      `INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)\n` +
      `SELECT id, ${esc(sub.name)}, ${esc(sub.slug)}, ${esc(major.icon)}, ${esc(sub.description)}, '/images/${sub.image}', ${subOrder++}\n` +
      `FROM categories WHERE slug = ${esc(major.slug)} LIMIT 1;`
    );
  }
}

// 2. Admin User SQL
const adminInsert = `
-- Admin account: admin@gmail.com / 12345
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES ('admin@gmail.com', '${PASSWORD_HASH}', 'admin', 'WorkSure Administrator', '01700000001', 'Dhaka', 'WorkSure HQ, Gulshan 2, Dhaka', 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), role = 'admin', full_name = VALUES(full_name);
`;

// 3. 100 Workers & Services SQL
const workerInserts = [];
for (let i = 0; i < FIRST_NAMES.length; i++) {
  const firstName = FIRST_NAMES[i];
  const lastName = LAST_NAMES[i % LAST_NAMES.length];
  const fullName = `${firstName} ${lastName}`;
  const email = `${firstName.toLowerCase()}@gmail.com`;
  const loc = LOCATIONS[i % LOCATIONS.length];
  const phone = `017${String(10000000 + (i + 1) * 317).slice(-8)}`;
  
  // Assign to subcategory
  const sub = SUBCATS[i % SUBCATS.length];
  
  const hourlyRate = 350 + (i % 9) * 60;
  const ratingAvg = (4.6 + ((i * 3) % 4) * 0.1).toFixed(1);
  const ratingCount = 18 + ((i * 7) % 75);
  const yearsExp = 3 + (i % 10);
  
  const headline = `${sub.name} Specialist — ${fullName}`;
  const bio = `Certified and trusted professional specializing in ${sub.name.toLowerCase()} and ${sub.majorName.toLowerCase()} services. With over ${yearsExp} years of field experience in ${loc.city}, offering guaranteed satisfaction, verified background, and clean workmanship.`;
  const availability = JSON.stringify({ mon: true, tue: true, wed: true, thu: true, fri: true, sat: true, sun: i % 2 === 0 });
  
  const serviceTitle = `${sub.name} — Professional Service`;
  const serviceSlug = `svc-${sub.slug}-${firstName.toLowerCase()}`;
  const serviceDesc = `Complete on-demand ${sub.name.toLowerCase()} package delivered by verified expert ${fullName}. Includes inspection, standard supplies, safety protocols, and post-service warranty.`;
  const basePrice = (hourlyRate * 2.2).toFixed(0);
  const duration = 60 + (i % 4) * 30;

  workerInserts.push(`
-- Worker #${i + 1}: ${fullName} (${email}) -> ${sub.majorName} / ${sub.name}
INSERT INTO users (email, password_hash, role, full_name, phone, city, address, is_active, is_banned)
VALUES (${esc(email)}, '${PASSWORD_HASH}', 'worker', ${esc(fullName)}, ${esc(phone)}, ${esc(loc.city)}, ${esc(loc.address)}, 1, 0)
ON DUPLICATE KEY UPDATE password_hash = VALUES(password_hash), full_name = VALUES(full_name), phone = VALUES(phone);

INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
SELECT id, ${esc(headline)}, ${esc(bio)}, ${hourlyRate}, ${ratingAvg}, ${ratingCount}, 1, NOW(), 20, ${yearsExp}, '${availability}'
FROM users WHERE email = ${esc(email)} LIMIT 1
ON DUPLICATE KEY UPDATE headline = VALUES(headline), bio = VALUES(bio), hourly_rate = VALUES(hourly_rate), rating_avg = VALUES(rating_avg), rating_count = VALUES(rating_count), is_verified = 1;

INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
SELECT w.id, c.id, ${esc(serviceTitle)}, ${esc(serviceSlug)}, ${esc(serviceDesc)}, ${basePrice}, ${duration}, 1, ${esc(`${sub.slug},${sub.majorSlug},verified,top_rated`)}
FROM workers w
JOIN users u ON u.id = w.user_id AND u.email = ${esc(email)}
JOIN categories c ON c.slug = ${esc(sub.slug)}
LIMIT 1
ON DUPLICATE KEY UPDATE title = VALUES(title), description = VALUES(description), base_price = VALUES(base_price), is_active = 1;
`);
}

const fullSql = `-- ===========================================================================
-- WorkSure Database Setup (MySQL / MariaDB / phpMyAdmin)
-- Database Name: worksure
-- Admin: admin@gmail.com / 12345
-- 100 Workers: <first_name>@gmail.com / 12345
-- Distributed across all 6 majors & 38 sub-services
-- ===========================================================================

CREATE DATABASE IF NOT EXISTS \`worksure\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE \`worksure\`;

${schema}

-- ---------------------------------------------------------------------------
-- Service Categories (6 Majors + 38 Sub-features)
-- ---------------------------------------------------------------------------
${categoryInserts.join('\n\n')}

-- ---------------------------------------------------------------------------
-- Admin Account
-- ---------------------------------------------------------------------------
${adminInsert}

-- ---------------------------------------------------------------------------
-- 100 Fresh Bangladeshi Workers & Specialized Services
-- ---------------------------------------------------------------------------
${workerInserts.join('\n')}

-- Done! Setup complete with 100 workers and 38 service subcategories.
`;

const out = path.join(__dirname, 'phpmyadmin_setup.sql');
fs.writeFileSync(out, fullSql);
console.info(`Generated ${out} (${(fullSql.length / 1024).toFixed(1)} KB, 100 workers, 38 subcategories).`);
