// One source for facts used across the site and its structured data.
// Only claim what the app code does.
// BASE: the live subdomain.
export const BASE = 'https://assantailor.goftechsolutions.com/';
export const absUrl = (path: string) => BASE.replace(/\/$/, '') + path;
export const APP_NAME = 'Assan Tailor';
// Same values as --brand and --bg in app/globals.css (AppColors.primaryColor / scaffoldBackground).
export const BRAND_COLOR = '#1A73E8';
export const BG_COLOR = '#F7F8FC';
export const PLAY = 'https://play.google.com/store/apps/details?id=com.goftech.Assan_Tailor';
export const EMAIL = 'info@goftechsolutions.com'; // AppBranding.email
export const MAKER = 'GOFTECH Solutions';
export const MAKER_URL = 'https://goftechsolutions.com/';
// GOFTECH's public business details (same as on goftechsolutions.com and the Dentela site).
export const PHONE = '+92 335 5265622';
export const PHONE_INTL = '+923355265622';
export const ADDRESS = {
  street: 'F-2, Second Floor, Near Mini Minor, Housing Society, Sector C PWD',
  city: 'Islamabad',
  country: 'Pakistan',
  countryCode: 'PK',
};
// Real GOFTECH profiles only (as linked from goftechsolutions.com). Used for Organization.sameAs.
export const MAKER_SAME_AS = [
  'https://goftechsolutions.com/',
  'https://www.facebook.com/goftech/',
  'https://www.instagram.com/gof_tech',
  'https://www.linkedin.com/company/gof-tech/',
  'https://www.youtube.com/@Goftechpk',
  'https://clutch.co/profile/goftech',
];

// Bump when page content changes: feeds sitemap lastModified and WebPage.dateModified.
export const UPDATED = '2026-10-30';

export const TITLE = 'Assan Tailor: Tailor App for Orders, Measurements and Bills';
export const DESCRIPTION = 'Run your tailor shop from your phone. Customers, measurements, stitching orders and WhatsApp PDF bills, in English or Urdu. Free to start.';
// One quotable sentence for answer engines (also used in llms.txt and the app schema).
export const DEFINITION = 'Assan Tailor is an Android app for tailor shops in Pakistan, made by GOFTECH Solutions, that keeps customers, body measurements, stitching orders, advance and balance payments and PDF invoices in one place, in English or Urdu.';

// Plans from scripts/seed.js (same features on every plan, only the customer limit differs;
// limits enforced by lib/core/constant/plan_limits.dart). Prices in the seed are marked as
// placeholders: confirm them before going live.
export const PLANS = [
  { name: 'Free', price: 0, customers: 25 },
  { name: 'Basic', price: 500, customers: 50 },
  { name: 'Standard', price: 1000, customers: 100 },
  { name: 'Premium', price: 2000, customers: 200 },
];
export const FREE_LIMIT = PLANS[0].customers;
const PAID_LIMITS = PLANS.slice(1).map((p) => p.customers);

// Measurement fields per garment, all in inches, exactly as the app lists them
// (client_measurement_screen.dart / create_measurement_screen.dart). Fixed per garment; no custom fields.
export const MEASUREMENTS: Record<string, Record<string, string[]>> = {
  Men: {
    Kurta: ['Length', 'Shoulder', 'Chest', 'Waist', 'Hip', 'Sleeve Length', 'Bicep', 'Cuff', 'Neck', 'Armhole', 'Front Neck Depth', 'Back Neck Depth', 'Side Slit', 'Pocket Length'],
    'Shalwar Kameez': ['Kameez Length', 'Shoulder', 'Chest', 'Waist', 'Hip', 'Sleeve Length', 'Bicep', 'Cuff', 'Neck', 'Armhole', 'Shalwar Length', 'Thigh', 'Knee', 'Bottom', 'Shalwar Waist'],
    Pant: ['Pant Length', 'Waist', 'Hip', 'Thigh', 'Knee', 'Bottom', 'Front Rise', 'Back Rise', 'Inseam'],
    Coat: ['Coat Length', 'Shoulder', 'Chest', 'Waist', 'Hip', 'Sleeve Length', 'Bicep', 'Cuff', 'Neck', 'Armhole', 'Front Length', 'Back Length'],
    Waistcoat: ['Length', 'Chest', 'Waist', 'Shoulder', 'Armhole', 'Neck'],
    Sherwani: ['Length', 'Shoulder', 'Chest', 'Waist', 'Hip', 'Sleeve Length', 'Neck', 'Armhole', 'Bicep', 'Cuff'],
  },
  Women: {
    'Shirt / Kameez': ['Length', 'Shoulder', 'Bust', 'Waist', 'Hip', 'Sleeve Length', 'Armhole', 'Bicep', 'Cuff', 'Front Neck Depth', 'Back Neck Depth', 'Daman Width'],
    Trouser: ['Length', 'Waist', 'Hip', 'Thigh', 'Knee', 'Bottom', 'Front Rise', 'Back Rise'],
    Lehenga: ['Length', 'Waist', 'Hip', 'Flare'],
    Blouse: ['Length', 'Shoulder', 'Bust', 'Waist', 'Sleeve Length', 'Armhole', 'Front Neck Depth', 'Back Neck Depth'],
    Maxi: ['Length', 'Bust', 'Waist', 'Hip', 'Shoulder', 'Sleeve Length'],
    Abaya: ['Length', 'Shoulder', 'Bust', 'Waist', 'Hip', 'Sleeve Length'],
  },
  Kids: {
    Kurta: ['Length', 'Shoulder', 'Chest', 'Waist', 'Sleeve Length', 'Armhole', 'Neck'],
    Pant: ['Length', 'Waist', 'Hip', 'Thigh', 'Knee', 'Bottom'],
    Frock: ['Length', 'Chest', 'Waist', 'Shoulder', 'Sleeve Length'],
    Shirt: ['Length', 'Shoulder', 'Chest', 'Sleeve Length', 'Neck'],
  },
};
export const GARMENTS = Object.fromEntries(Object.entries(MEASUREMENTS).map(([g, items]) => [g, Object.keys(items)]));
export const GARMENT_COUNT = Object.values(GARMENTS).flat().length;

// Section links shared by the header and the footer.
export const NAV = [
  ['/#features', 'Features'],
  ['/#screens', 'Screens'],
  ['/pricing/', 'Pricing'],
  ['/#faq', 'FAQ'],
] as const;

// Every indexable page: metadata, JSON-LD, sitemap.ts and llms.txt all read this.
export type Page = { path: string; title: string; description: string; priority: number };
export const PAGES = {
  home: { path: '/', title: TITLE, description: DESCRIPTION, priority: 1 },
  about: {
    path: '/about/', priority: 0.6,
    title: 'About Assan Tailor and GOFTECH Solutions',
    description: 'Who makes Assan Tailor, the tailor shop app for Pakistan, why it was built and how to reach us.',
  },
  privacy: {
    path: '/privacy/', priority: 0.3,
    title: 'Privacy policy | Assan Tailor',
    description: 'What data the Assan Tailor app collects, why, where it is stored and how to delete it.',
  },
  measurements: {
    path: '/features/measurements/', priority: 0.8,
    title: `Tailor Measurement App: Naap Book for ${GARMENT_COUNT} Garments`,
    description: `Save customer measurements on your phone instead of a naap register. Ready fields for shalwar kameez, kurta, sherwani, lehenga and ${GARMENT_COUNT - 4} more garments, in inches.`,
  },
  orders: {
    path: '/features/orders/', priority: 0.8,
    title: 'Tailor Order Book App: Track Every Stitching Order',
    description: 'Keep every stitching order in Pending, Ready and Completed tabs with delivery dates, urgent badges, balances, search and filters. Free to start on Android.',
  },
  invoices: {
    path: '/features/invoices/', priority: 0.8,
    title: 'Tailor Bill App: PDF Bills Shared on WhatsApp',
    description: 'Make a PDF bill with your shop name and logo, the advance and the balance due, and send it to the customer on WhatsApp in one tap. In English or Urdu.',
  },
  urdu: {
    path: '/features/urdu/', priority: 0.7,
    title: 'Urdu Tailor App: Screens and Bills in Urdu',
    description: 'Run your tailor shop app in Urdu: right-to-left screens in Nastaliq and PDF bills in Urdu. Switch between Urdu and English at any time.',
  },
  pricing: {
    path: '/pricing/', priority: 0.8,
    title: 'Assan Tailor Pricing: Free Plan and Paid Plans',
    description: `Start free with up to ${FREE_LIMIT} customers. Every plan has every feature; paid plans only raise how many customers you can save. See prices and how payment works.`,
  },
  deleteAccount: {
    path: '/delete-account/', priority: 0.3,
    title: 'Delete your account | Assan Tailor',
    description: 'How to delete your Assan Tailor account from the app or by email.',
  },
} satisfies Record<string, Page>;


export const rupees = (n: number) => 'Rs ' + n.toLocaleString('en-US');

// "Assan Tailor at a glance": short, extractable facts for readers and answer engines.
export const GLANCE: [string, string][] = [
  ['What it is', 'A tailor shop management app for Android'],
  ['Made by', MAKER + ', Pakistan'],
  ['Get it', 'Google Play'],
  ['Languages', 'English and Urdu (right to left, Nastaliq)'],
  ['Price', `Free for up to ${FREE_LIMIT} customers. Paid plans from ${rupees(PLANS[1].price)} a month`],
  ['Customer limits', PLANS.map((p) => `${p.name} ${p.customers}`).join(', ')],
  ['Garments', `Measurement fields for men, women and kids, ${GARMENT_COUNT} garment types`],
  ['Bills', 'PDF invoices shared on WhatsApp or any app'],
  ['Data', 'Saved to your account in the cloud (Google Firebase)'],
  ['iPhone', 'Not available yet'],
];

// Product tour: one entry per rendered screenshot (store_assets/web_screens/mobile-<id>.html).
// Copy only claims what that screen shows.
export const TOUR = [
  {
    id: 'mobile-dashboard', tab: 'Orders',
    title: 'Every order in the right tab',
    text: 'Pending, Ready and Completed tabs show what to stitch, what to hand over and what is done.',
    points: ['Urgent orders marked in red', "Today's deliveries counted at the top", 'Search by name, phone or order number'],
    alt: 'Assan Tailor orders screen with Pending, Ready and Completed tabs',
  },
  {
    id: 'mobile-newcustomer', tab: 'New customer',
    title: 'Add a customer in seconds',
    text: 'Type the name, phone and address, then pick Men, Women or Kids and the garment.',
    points: ['Garments for men, women and kids', 'Shalwar kameez, sherwani, lehenga and more', 'Returning customers keep their details'],
    alt: 'New customer form with gender and clothing type selection',
  },
  {
    id: 'mobile-measurements', tab: 'Measurements',
    title: 'Measurements saved with the order',
    text: 'Each garment opens its own measurement fields, so the diary is never needed again.',
    points: ['Delivery date on every order', 'Mark an order as urgent', 'Every size saved in inches'],
    alt: 'Measurement form for a shalwar kameez order',
  },
  {
    id: 'mobile-customers', tab: 'Customers',
    title: 'Your whole customer book',
    text: 'Every customer with their phone number, one tap away from their profile.',
    points: ['Search by name or phone', 'Open any customer in one tap', 'No more flipping through registers'],
    alt: 'Customer list with names and phone numbers',
  },
  {
    id: 'mobile-customer', tab: 'Customer profile',
    title: 'One page for every customer',
    text: 'Orders, money collected and money still due, all on the customer page.',
    points: ['Past measurements one tap away', 'Full order history', 'New order without retyping their details'],
    alt: 'Customer profile with order totals and history',
  },
  {
    id: 'mobile-orders', tab: 'All orders',
    title: 'All orders, filtered your way',
    text: 'Filter by status, payment or date and sort the list the way you work.',
    points: ['Balance due on every order', 'Filter by delivery date', 'Sort by due date or name'],
    alt: 'All orders screen with order counts, search and order cards',
  },
  {
    id: 'mobile-invoice', tab: 'Invoice',
    title: 'Send the bill on WhatsApp',
    text: 'Assan Tailor turns open orders into a PDF invoice with your shop name on it.',
    points: ['Share straight to WhatsApp', 'Advance and balance shown clearly', 'Add your shop logo to the bill'],
    alt: 'Invoice with balance due and a Share on WhatsApp button',
  },
  {
    id: 'mobile-analytics', tab: 'Analytics',
    title: 'Know where the money is',
    text: 'Total revenue, collected and outstanding amounts, with a month by month chart.',
    points: ['Today, this week and this month', 'Collected and still to collect', 'Revenue month by month'],
    alt: 'Analytics screen with revenue cards and a monthly bar chart',
  },
];

export const FAQ = [
  ['What is Assan Tailor?', 'Assan Tailor is a tailor shop app for Android. It keeps your customers, their measurements, stitching orders, advance and balance payments and PDF invoices in one place on your phone.'],
  ['Is Assan Tailor free?', `Yes, you can start free. The Free plan includes every feature for up to ${FREE_LIMIT} customers. Paid plans only raise the customer limit, to ${PAID_LIMITS.slice(0, -1).join(', ')} or ${PAID_LIMITS.at(-1)} customers.`],
  ['Can I use the app in Urdu?', 'Yes. Choose Urdu in the app and the screens switch to Urdu, written right to left in Nastaliq, and your PDF bills are made in Urdu too. Garment and measurement names stay in English. You can switch back to English at any time.'],
  ['Can I send the bill to my customer on WhatsApp?', 'Yes. Assan Tailor makes a PDF invoice with your shop name, the garments, the advance and the balance, and you can share it straight to WhatsApp or any other app.'],
  ['How do I pay for a plan?', 'Pick a plan inside the app, make the payment and upload a photo of the payment receipt. Your plan becomes active once the payment is approved.'],
  ['What happens to my data if I change my phone?', 'Your customers, measurements and orders are saved to your Assan Tailor account in the cloud. Log in on the new phone with the same email and they are there.'],
  ['Is there an iPhone version?', 'Not yet. Assan Tailor is available on Android from Google Play.'],
] as const;
