// Copy for the feature pages (/features/*/ and /pricing/). Every claim is checked against lib/:
// no offline mode, no notifications, no direct printing and no custom measurement fields are claimed.
import { EMAIL, PLANS, GARMENTS, GARMENT_COUNT, FREE_LIMIT, rupees } from './site';

export type FeatureKey = 'measurements' | 'orders' | 'invoices' | 'urdu' | 'pricing';
export type FaqItem = readonly [string, string];
export type Feature = {
  kicker: string;
  h1: string;
  intro: string; // answer-first, 40-60 words
  shot?: { name: string; alt: string };
  steps: { title: string; text: string }[];
  faq: FaqItem[];
  related: FeatureKey[];
};

const paid = PLANS.slice(1);

export const FEATURES: Record<FeatureKey, Feature> = {
  measurements: {
    kicker: 'Measurements',
    h1: 'A measurement book on your phone',
    intro: `Assan Tailor is a tailor measurement app that replaces the paper naap register. Pick men, women or kids, choose the garment, and its fields open: kameez length, shoulder, chest, shalwar bottom and more, all in inches. There are ready fields for ${GARMENT_COUNT} garments, and every measurement is saved with the customer and the order.`,
    shot: { name: 'mobile-measurements', alt: 'Measurement form in Assan Tailor for a shalwar kameez order, with fields in inches' },
    steps: [
      { title: 'Add the customer', text: 'Type the name and phone number. A returning customer is found by phone number, so you never make a second copy.' },
      { title: 'Choose the garment', text: 'Pick Men, Women or Kids, then the garment. Only the fields that garment needs appear.' },
      { title: 'Type the sizes', text: 'Enter each size in inches. Switch on "Measurement dress given" if the customer left a sample garment.' },
      { title: 'Find it any time', text: 'Open the customer and tap Measurements to see, edit or delete what you saved before.' },
    ],
    faq: [
      ['Which garments does the app have measurement fields for?', `${Object.entries(GARMENTS).map(([g, items]) => `${g}: ${items.join(', ')}`).join('. ')}.`],
      ['Are measurements saved in inches?', 'Yes. Every field is in inches, and the unit is shown next to each box.'],
      ['Can I change a measurement later?', 'Yes. Open the customer, tap Measurements, and you can add a new set, edit an old one or delete it.'],
      ['Can I add my own measurement fields?', `No, each garment has a fixed set of fields. If your shop needs a field that is missing, email us at ${EMAIL}.`],
    ],
    related: ['orders', 'invoices', 'pricing'],
  },
  orders: {
    kicker: 'Orders',
    h1: 'Your order book, sorted by status',
    intro: 'Assan Tailor keeps every stitching order in three tabs: Pending, Ready and Completed. Each order holds the garment, the measurements, the delivery date, the total, the advance and the balance. Urgent orders carry a red badge, and the top of the screen counts the orders due for delivery today.',
    shot: { name: 'mobile-orders', alt: 'All orders screen in Assan Tailor with order counts, search and order cards' },
    steps: [
      { title: 'Create the order', text: 'Save the measurements, the delivery date, the total and the advance. The balance is worked out for you.' },
      { title: 'Mark it urgent', text: 'Switch on Urgent for rush work. It shows a red badge on the order list.' },
      { title: 'Move it along', text: 'Tap an order and update its status from Pending to Ready when stitching is done.' },
      { title: 'Complete it', text: 'Mark it Completed on delivery. The order is then counted as fully paid.' },
    ],
    faq: [
      ['How do I see what is due today?', 'The dashboard shows a "Today\'s" count of orders due for delivery today that are not completed yet. On the All Orders screen you can also filter by delivery date.'],
      ['Can I search for an order?', 'Yes. Search by customer name, phone number or order number. The All Orders screen also filters by status, delivery date range and payment (paid, partial or due), and sorts by delivery date or customer name.'],
      ['What happens to the balance when I mark an order Completed?', 'The order is treated as fully paid: the advance becomes the full amount and the balance becomes zero.'],
      ['Does the app send delivery reminders?', 'No, the app does not send notifications. Use the Today count on the dashboard and the delivery date filter to see what is due.'],
    ],
    related: ['measurements', 'invoices', 'urdu'],
  },
  invoices: {
    kicker: 'Bills',
    h1: 'Send the bill on WhatsApp in one tap',
    intro: "Assan Tailor turns a customer's unpaid orders into a PDF bill with your shop name and logo, each garment, the advance and the balance due. Tap Share on WhatsApp and the bill opens in that customer's chat, ready to send. When the app is set to Urdu, the bill is made in Urdu too.",
    shot: { name: 'mobile-invoice', alt: 'Invoice in Assan Tailor with the balance due and a Share on WhatsApp button' },
    steps: [
      { title: 'Open the bill', text: "Pick the customer. Every order that still has a balance goes on the bill." },
      { title: 'Check it', text: 'See each garment with its total, advance and balance, and the balance due at the bottom.' },
      { title: 'Share it', text: "Tap Share on WhatsApp to open the customer's chat with the PDF attached, or share it to any other app." },
    ],
    faq: [
      ['What is printed on the bill?', 'Your shop logo, name and tagline, the invoice number, the date and the due date, the customer\'s name, phone and address, a line for each garment with its total, advance and balance, and the balance due.'],
      ['Which orders go on the bill?', 'Only orders that still have money due. Orders that are fully paid or completed are left off.'],
      ['Can the bill be in Urdu?', 'Yes. When the app is set to Urdu the PDF is made in Urdu, right to left. Garment names stay in English.'],
      ['Can I export my invoices?', 'Yes. The invoice list can be searched, filtered by date and exported as a CSV file that opens in Excel or Google Sheets.'],
    ],
    related: ['orders', 'urdu', 'pricing'],
  },
  urdu: {
    kicker: 'Urdu',
    h1: 'A tailor app that works in Urdu',
    intro: 'Assan Tailor runs in English or Urdu. Choose Urdu when you first open the app, or later from the login screen or your Profile. The screens switch to Urdu, right to left, in Nastaliq script, and PDF bills are made in Urdu too. Garment and measurement names stay in English.',
    shot: { name: 'mobile-dashboard-ur', alt: 'Assan Tailor orders screen in Urdu, right to left, in Nastaliq script' },
    steps: [
      { title: 'Choose Urdu', text: 'Pick اردو on the language screen the first time you open the app.' },
      { title: 'Work in Urdu', text: 'Tabs, buttons, menus and messages read right to left in Nastaliq.' },
      { title: 'Switch any time', text: 'Change the language from the login screen or from Profile. Your data stays the same.' },
    ],
    faq: [
      ['Can I switch back to English?', 'Yes, at any time from the login screen or from Profile. Changing the language does not change your saved customers or orders.'],
      ['Are the bills in Urdu?', 'Yes. When the app is set to Urdu, the PDF bill uses Urdu headings, right to left. Garment names and the "Rs." amounts stay in English.'],
      ['Are measurement names in Urdu?', 'No. Garment and measurement names stay in English in both languages, and the inch unit is shown in Urdu.'],
      ['Can I type customer names in Urdu?', 'Yes. Name and address boxes take whatever your phone keyboard types, Urdu or English.'],
    ],
    related: ['measurements', 'orders', 'invoices'],
  },
  pricing: {
    kicker: 'Pricing',
    h1: 'Every feature on every plan',
    intro: `Assan Tailor is free for up to ${FREE_LIMIT} customers, with every feature included. Paid plans only raise how many customers you can save: ${paid.map((p) => `${p.name} for ${p.customers} at ${rupees(p.price)} a month`).join(', ')}. Your plan is chosen and paid for inside the app.`,
    steps: [
      { title: 'Start free', text: `Every new account starts on the Free plan, with up to ${FREE_LIMIT} customers.` },
      { title: 'Pick a plan', text: 'When you need more customers, choose a plan in the app and make the payment.' },
      { title: 'Upload the receipt', text: 'Take a photo of the payment receipt or pick it from your gallery and upload it.' },
      { title: 'Get approved', text: 'Your new plan starts once the payment is checked and approved.' },
    ],
    faq: [
      ['Do paid plans have more features?', 'No. Every plan has every feature. Plans differ only by how many customers you can save.'],
      ['What happens when I reach my customer limit?', 'The app asks you to upgrade before you add another customer. Your saved customers, orders and measurements stay as they are.'],
      ['How do I pay?', 'Pick a plan inside the app, make the payment and upload a photo of the receipt. The plan becomes active once the payment is approved.'],
      ['Is the Free plan really free?', `Yes. It costs ${rupees(0)} and includes every feature for up to ${FREE_LIMIT} customers.`],
    ],
    related: ['measurements', 'orders', 'invoices'],
  },
};

// Feature pages linked from the footer (pricing is already in NAV).
export const FEATURE_PAGES = (Object.keys(FEATURES) as FeatureKey[]).filter((k) => k !== 'pricing');
