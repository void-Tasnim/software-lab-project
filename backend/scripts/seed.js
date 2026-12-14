import 'dotenv/config';
import bcrypt from 'bcryptjs';
import mysql from 'mysql2/promise';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));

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

const catalogPath = path.join(__dirname, '../../database/service-catalog.json');
const catalog = JSON.parse(fs.readFileSync(catalogPath, 'utf8'));

// 38 subcategories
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

async function main() {
  const conn = await mysql.createConnection({
    host: process.env.DB_HOST || 'localhost',
    port: Number(process.env.DB_PORT) || 3306,
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    multipleStatements: true,
  });

  const dbName = process.env.DB_NAME || 'worksure';
  await conn.query(`CREATE DATABASE IF NOT EXISTS \`${dbName}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci`);
  await conn.query(`USE \`${dbName}\``);

  const schemaPath = path.join(__dirname, '../../database/schema.sql');
  const schema = fs.readFileSync(schemaPath, 'utf8');
  await conn.query(schema);

  console.info('Applied base database schema.');

  // Insert categories
  let sortOrder = 0;
  for (const major of catalog.majors) {
    const [majorRes] = await conn.query(
      `INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
       VALUES (NULL, ?, ?, ?, ?, ?, ?)`,
      [major.name, major.slug, major.icon, major.description, `/images/${major.image}`, sortOrder++]
    );
    const majorId = majorRes.insertId;
    let subOrder = 0;
    for (const sub of major.subfeatures) {
      await conn.query(
        `INSERT INTO categories (parent_id, name, slug, icon, description, image_url, sort_order)
         VALUES (?, ?, ?, ?, ?, ?, ?)`,
        [majorId, sub.name, sub.slug, major.icon, sub.description, `/images/${sub.image}`, subOrder++]
      );
    }
  }

  // Password for admin & all 100 workers is "12345"
  const password = await bcrypt.hash('12345', 10);

  // Admin Account: admin@gmail.com / 12345
  await conn.query(
    `INSERT INTO users (email, password_hash, role, full_name, phone, city, address)
     VALUES (?, ?, 'admin', 'WorkSure Administrator', '01700000001', 'Dhaka', 'WorkSure HQ, Gulshan 2, Dhaka')`,
    ['admin@gmail.com', password]
  );

  const [catRows] = await conn.query(`SELECT id, slug, name FROM categories`);
  const slugToId = Object.fromEntries(catRows.map((c) => [c.slug, c.id]));

  // Seed 100 Fresh Bangladeshi Workers
  for (let i = 0; i < FIRST_NAMES.length; i++) {
    const firstName = FIRST_NAMES[i];
    const lastName = LAST_NAMES[i % LAST_NAMES.length];
    const fullName = `${firstName} ${lastName}`;
    const email = `${firstName.toLowerCase()}@gmail.com`;
    const loc = LOCATIONS[i % LOCATIONS.length];
    const phone = `017${String(10000000 + (i + 1) * 317).slice(-8)}`;

    const sub = SUBCATS[i % SUBCATS.length];
    const hourlyRate = 350 + (i % 9) * 60;
    const ratingAvg = (4.6 + ((i * 3) % 4) * 0.1).toFixed(1);
    const ratingCount = 18 + ((i * 7) % 75);
    const yearsExp = 3 + (i % 10);

    const headline = `${sub.name} Specialist — ${fullName}`;
    const bio = `Certified and trusted professional specializing in ${sub.name.toLowerCase()} and ${sub.majorName.toLowerCase()} services. With over ${yearsExp} years of field experience in ${loc.city}, offering guaranteed satisfaction, verified background, and clean workmanship.`;
    const availability = JSON.stringify({ mon: true, tue: true, wed: true, thu: true, fri: true, sat: true, sun: i % 2 === 0 });

    const [uRes] = await conn.query(
      `INSERT INTO users (email, password_hash, role, full_name, phone, city, address)
       VALUES (?, ?, 'worker', ?, ?, ?, ?)`,
      [email, password, fullName, phone, loc.city, loc.address]
    );
    const userId = uRes.insertId;

    const [wRes] = await conn.query(
      `INSERT INTO workers (user_id, headline, bio, hourly_rate, rating_avg, rating_count, is_verified, verified_at, service_radius_km, years_experience, availability)
       VALUES (?, ?, ?, ?, ?, ?, 1, NOW(), 20, ?, ?)`,
      [userId, headline, bio, hourlyRate, ratingAvg, ratingCount, yearsExp, availability]
    );
    const workerId = wRes.insertId;

    const serviceTitle = `${sub.name} — Professional Service`;
    const serviceSlug = `svc-${sub.slug}-${firstName.toLowerCase()}`;
    const serviceDesc = `Complete on-demand ${sub.name.toLowerCase()} package delivered by verified expert ${fullName}. Includes inspection, standard supplies, safety protocols, and post-service warranty.`;
    const basePrice = (hourlyRate * 2.2).toFixed(0);
    const duration = 60 + (i % 4) * 30;

    await conn.query(
      `INSERT INTO services (worker_id, category_id, title, slug, description, base_price, duration_minutes, is_active, tags)
       VALUES (?, ?, ?, ?, ?, ?, ?, 1, ?)`,
      [workerId, slugToId[sub.slug], serviceTitle, serviceSlug, serviceDesc, basePrice, duration, `${sub.slug},${sub.majorSlug},verified,top_rated`]
    );
  }

  console.info('✔ Database seed finished successfully:');
  console.info('  - Database: worksure');
  console.info('  - 6 Major Categories & 38 Subcategories');
  console.info('  - Admin: admin@gmail.com (Password: 12345)');
  console.info('  - 100 Bangladeshi Workers: <first_name>@gmail.com (Password: 12345)');
  console.info('  - Distributed across all 38 subcategories (2-3 workers each)');
  console.info('  - Customers: None seeded (Ready for real registration/orders)');
  await conn.end();
}

main().catch((err) => {
  console.error('Seed error:', err);
  process.exit(1);
});
