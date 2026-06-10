/**
 * diagnose_as_user.js — sign in as a real shop owner with the CLIENT SDK and run
 * the exact queries each screen runs, so we see precisely what the app sees
 * (including any "Missing or insufficient permissions" rule denials).
 *
 *   node diagnose_as_user.js
 */
const { initializeApp } = require("firebase/app");
const {
  getAuth,
  signInWithEmailAndPassword,
} = require("firebase/auth");
const {
  getFirestore,
  collection,
  query,
  where,
  getDocs,
  doc,
  getDoc,
} = require("firebase/firestore");

const firebaseConfig = {
  apiKey: "AIzaSyCm9Lna8bfWgkapF2w2eNuXc2VOIGcbF3A",
  authDomain: "tailor-management-system-3b2e3.firebaseapp.com",
  projectId: "tailor-management-system-3b2e3",
  storageBucket: "tailor-management-system-3b2e3.firebasestorage.app",
  messagingSenderId: "405158572998",
  appId: "1:405158572998:web:1245f36d15c0315e8df8c7",
};

const EMAIL = "shop@assantailor.test";
const PASSWORD = "Shop@12345";

async function run(label, fn) {
  try {
    const r = await fn();
    console.log(`✅ ${label}: ${r}`);
  } catch (e) {
    console.log(`❌ ${label}: ${e.code || e.message}`);
  }
}

(async () => {
  const app = initializeApp(firebaseConfig);
  const auth = getAuth(app);
  const db = getFirestore(app);

  const cred = await signInWithEmailAndPassword(auth, EMAIL, PASSWORD);
  const uid = cred.user.uid;
  console.log(`Signed in as ${EMAIL} (uid=${uid}), emailVerified=${cred.user.emailVerified}\n`);

  // users/{uid}
  await run("read users/{uid}", async () => {
    const s = await getDoc(doc(db, "users", uid));
    return s.exists() ? `role=${s.data().role}, shop=${s.data().shopName}` : "missing";
  });

  // CUSTOMERS — clients where userId == uid  (customer screen / fetchClients)
  let firstClientId = null;
  await run("list clients where userId==uid (Customers screen)", async () => {
    const snap = await getDocs(
      query(collection(db, "clients"), where("userId", "==", uid)));
    if (snap.docs.length) firstClientId = snap.docs[0].id;
    return `${snap.size} clients`;
  });

  // ORDERS — orders subcollection under the first client (Orders screen)
  await run("list clients/{id}/orders (Orders screen)", async () => {
    if (!firstClientId) return "skipped (no client)";
    const snap = await getDocs(collection(db, "clients", firstClientId, "orders"));
    return `${snap.size} orders`;
  });

  // INVOICES — invoices where userId == uid (Invoice screen)
  await run("list invoices where userId==uid (Invoice screen)", async () => {
    const snap = await getDocs(
      query(collection(db, "invoices"), where("userId", "==", uid)));
    return `${snap.size} invoices`;
  });

  // SUBSCRIPTION — active user_subscription (Subscription screen)
  await run("list user_subscriptions where user_id==uid && active", async () => {
    const snap = await getDocs(query(
      collection(db, "user_subscriptions"),
      where("user_id", "==", uid),
      where("subscription_status", "==", "active")));
    const rows = snap.docs.map((d) => {
      const x = d.data();
      return `{plan=${x.plan_name}, price=${x.plan_price}, status=${x.subscription_status}, pay=${x.payment_status}}`;
    });
    return `${snap.size} active → ${rows.join(", ")}`;
  });

  // ALL user_subscriptions (to see duplicates / stale rows)
  await run("list ALL user_subscriptions for user", async () => {
    const snap = await getDocs(query(
      collection(db, "user_subscriptions"), where("user_id", "==", uid)));
    const rows = snap.docs.map((d) => {
      const x = d.data();
      return `${d.id}:{plan=${x.plan_name},price=${x.plan_price},status=${x.subscription_status}}`;
    });
    return `${snap.size} total → ${rows.join(" | ")}`;
  });

  process.exit(0);
})().catch((e) => {
  console.error("FATAL:", e.code || e.message);
  process.exit(1);
});
