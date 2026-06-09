/**
 * seed.js — create test accounts + data for end-to-end testing of Assan Tailor
 * (project: tailor-management-system-3b2e3).
 *
 * Creates:
 *   • 1 Admin ("Super Admin")   — role: 'admin'   → lands on the admin dashboard
 *   • 1 Shop Owner ("client")   — role: 'client'  → ACTIVE subscription → dashboard
 *   • 3 subscription plans       — Free / Standard / Premium  (in `subscriptions`)
 *   • 1 active user_subscription for the shop owner (so the app lets them in)
 *   • 1 sample customer + measurement + order under the shop owner
 *
 * NOTE on "roles & permissions": this app has NO separate roles/permissions
 * tables. Authorization is the single `role` field on users/{uid} ('admin' |
 * 'client'), now enforced by the Firestore security rules in /firestore.rules.
 * There is also no hardcoded super-admin — an admin is simply a user doc whose
 * role == 'admin'. This seeder creates one with the credentials below.
 *
 * CREDENTIALS (Application Default Credentials) — either:
 *   (a) a service-account key at scripts/serviceAccountKey.json, OR
 *   (b) GOOGLE_APPLICATION_CREDENTIALS pointing at an authorized_user/ADC file.
 *
 * RUN:
 *   cd scripts && npm install firebase-admin
 *   GOOGLE_APPLICATION_CREDENTIALS=./adc.json node seed.js     # (b)
 *   # or just: node seed.js                                    # (a)
 *
 * Idempotent: re-running updates the same users/plans rather than duplicating.
 */

const { initializeApp, applicationDefault, cert } = require("firebase-admin/app");
const { getAuth } = require("firebase-admin/auth");
const { getFirestore, Timestamp } = require("firebase-admin/firestore");

const PROJECT_ID = "tailor-management-system-3b2e3";

let credential;
try {
  credential = cert(require("./serviceAccountKey.json"));
} catch (_) {
  credential = applicationDefault();
}
initializeApp({ credential, projectId: PROJECT_ID });

const db = getFirestore();
const auth = getAuth();

// ----- Credentials you'll use to log in (passwords satisfy the new policy) -----
const ADMIN = {
  email: "admin@assantailor.test",
  password: "Admin@12345",
  shopName: "Assan Tailor HQ (Admin)",
  shopAddress: "Head Office",
  role: "admin",
};
const SHOP = {
  email: "shop@assantailor.test",
  password: "Shop@12345",
  shopName: "Khan Tailors",
  shopAddress: "12 Mall Road, Lahore",
  role: "client",
};

// Plans (planDuration MUST be one of the keys AuthService.getExpiryDate knows).
// All tiers expose the SAME features; they differ ONLY by customer limit.
// Prices below are placeholders — set your real pricing. Enterprise/Custom is
// intentionally NOT a purchasable tile (handle it as a "Contact us" CTA).
const PLANS = [
  { id: "plan_free", planName: "Free", planPrice: "0", planDuration: "1 month",
    customerLimit: 25, planDetails: ["Up to 25 customers", "All features included"] },
  { id: "plan_basic", planName: "Basic", planPrice: "500", planDuration: "1 month",
    customerLimit: 50, planDetails: ["Up to 50 customers", "All features included"] },
  { id: "plan_standard", planName: "Standard", planPrice: "1000", planDuration: "1 month",
    customerLimit: 100, planDetails: ["Up to 100 customers", "All features included"] },
  { id: "plan_premium", planName: "Premium", planPrice: "2000", planDuration: "1 month",
    customerLimit: 200, planDetails: ["Up to 200 customers", "All features included"] },
];

async function upsertAuthUser({ email, password, role }) {
  let user;
  try {
    user = await auth.getUserByEmail(email);
    await auth.updateUser(user.uid, { password, emailVerified: true });
  } catch (e) {
    user = await auth.createUser({ email, password, emailVerified: true });
  }
  // Bonus: mirror role into a custom claim (rules use the Firestore field).
  await auth.setCustomUserClaims(user.uid, { role });
  return user.uid;
}

function userDoc({ uid, email, shopName, shopAddress, role }) {
  const nowIso = new Date().toISOString();
  return {
    uid,
    shopName,
    email,
    shopAddress,
    profileImgUrl: null,
    isTermsAccepted: true,
    role,
    createdAt: nowIso,
    updatedAt: nowIso,
    authState: "AuthState.loggedIn", // matches UserModel.fromJson
  };
}

(async () => {
  console.log("🌱 Seeding…");

  const adminUid = await upsertAuthUser(ADMIN);
  await db.collection("users").doc(adminUid).set(userDoc({ uid: adminUid, ...ADMIN }));
  console.log(`  ✔ admin   ${ADMIN.email}  (uid=${adminUid})`);

  const shopUid = await upsertAuthUser(SHOP);
  await db.collection("users").doc(shopUid).set(userDoc({ uid: shopUid, ...SHOP }));
  console.log(`  ✔ client  ${SHOP.email}  (uid=${shopUid})`);

  for (const p of PLANS) {
    await db.collection("subscriptions").doc(p.id).set({
      userId: "",
      planName: p.planName,
      planPrice: p.planPrice,
      planDuration: p.planDuration,
      planDetails: p.planDetails,
      customerLimit: p.customerLimit,
    });
  }
  console.log(`  ✔ ${PLANS.length} subscription plans`);

  const start = new Date();
  const end = new Date(start); end.setMonth(end.getMonth() + 1);
  // Deterministic id so re-running the seeder updates (not duplicates) the row.
  const usRef = db.collection("user_subscriptions").doc(`seed_${shopUid}`);
  await usRef.set({
    user_subscription_id: usRef.id,
    user_id: shopUid,
    subscription_id: "plan_standard",
    plan_name: "Standard",
    plan_price: "1500",
    plan_duration: "1 month",
    subscription_status: "active",
    payment_status: "approved",
    start_date: Timestamp.fromDate(start),
    end_date: Timestamp.fromDate(end),
    created_at: Timestamp.fromDate(start),
  });
  console.log("  ✔ active user_subscription for shop owner");

  const clientRef = db.collection("clients").doc(`seed_${shopUid}`);
  await clientRef.set({
    id: clientRef.id,
    name: "Ali Raza",
    phone: "03001234567",
    address: "5 Gulberg, Lahore",
    userId: shopUid,
    orderCounter: 1,
  });

  const measRef = clientRef.collection("measurements").doc("seed_meas");
  await measRef.set({
    id: measRef.id,
    gender: "Men",
    clothingType: "Men - Shalwar Kameez",
    measurements: { Length: 42.0, Chest: 40.0, Shoulder: 18.0, Sleeve: 24.0 },
    createdAt: Date.now(),
  });

  const due = new Date(); due.setDate(due.getDate() + 14);
  const dd = String(due.getDate()).padStart(2, "0");
  const mm = String(due.getMonth() + 1).padStart(2, "0");
  const dueDateStr = `${dd}-${mm}-${due.getFullYear()}`;

  const orderRef = clientRef.collection("orders").doc("seed_order_1");
  await orderRef.set({
    orderId: orderRef.id,
    clientId: clientRef.id,
    measurementId: measRef.id,
    clothingType: "Men - Shalwar Kameez",
    isUrgent: false,
    measurementGiven: true,
    armLengthType: "Full",
    totalAmount: 5000.0,
    advancedAmount: 2000.0,
    dueAmount: 3000.0,
    dueDate: dueDateStr,
    userName: "Ali Raza",
    phoneNumber: "03001234567",
    address: "5 Gulberg, Lahore",
    specialInstruction: "Double stitching on collar.",
    orderNumber: "Khan Tailors#1",
    status: "Received",
  });
  console.log("  ✔ sample customer + measurement + order");

  console.log("\n✅ Seed complete. Log in with:");
  console.log(`   ADMIN  →  ${ADMIN.email} / ${ADMIN.password}`);
  console.log(`   SHOP   →  ${SHOP.email} / ${SHOP.password}`);
  console.log("   (emails are pre-verified, so login works immediately)");
  process.exit(0);
})().catch((e) => {
  console.error("❌ Seed failed:", e);
  process.exit(1);
});
