/**
 * Seed (or fix) an ADMIN user for tailor-management-system-3b2e3.
 *
 * Creates a Firebase Auth account that is ALREADY email-verified (so the app
 * never shows the "verify your email" prompt for this admin) and writes the
 * matching Firestore users/{uid} doc with role = "admin".
 *
 * Idempotent: if the email already exists it just flips emailVerified = true,
 * (re)sets the password, and ensures role = "admin" — so you can also use this
 * to un-stick an existing admin that is asking for a verification link.
 *
 * PREREQUISITES (same as the cleanup script):
 *   1. npm install
 *   2. Put your Firebase service-account key next to this file as
 *      `serviceAccountKey.json`  (Console -> Project settings -> Service
 *      accounts -> "Generate new private key"). NEVER commit it.
 *   3. Set the credentials below (edit the constants OR pass env vars), then:
 *        node seed_admin.js
 *      or with env vars:
 *        ADMIN_EMAIL=you@shop.com ADMIN_PASSWORD=Secret123 node seed_admin.js
 */

const admin = require("firebase-admin");
const serviceAccount = require("./serviceAccountKey.json");

// ---------------------------------------------------------------------------
// CONFIG — change these (or override via env vars). The password is what YOU
// will type at login, so pick something you'll remember.
// ---------------------------------------------------------------------------
const ADMIN_EMAIL = process.env.ADMIN_EMAIL || "admin@gmail.com";
const ADMIN_PASSWORD = process.env.ADMIN_PASSWORD || "password1";
const ADMIN_SHOP_NAME = process.env.ADMIN_SHOP_NAME || "TailorBook Admin";
// ---------------------------------------------------------------------------

admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
const auth = admin.auth();
const db = admin.firestore();

async function ensureAuthUser() {
  try {
    const existing = await auth.getUserByEmail(ADMIN_EMAIL);
    // Already there — make sure it's verified and the password is known.
    const updated = await auth.updateUser(existing.uid, {
      emailVerified: true,
      password: ADMIN_PASSWORD,
      disabled: false,
    });
    console.log(`✔ Existing user updated & verified: ${ADMIN_EMAIL}`);
    return updated;
  } catch (e) {
    if (e.code === "auth/user-not-found") {
      const created = await auth.createUser({
        email: ADMIN_EMAIL,
        password: ADMIN_PASSWORD,
        emailVerified: true, // <-- no verification link needed
      });
      console.log(`✔ Admin auth user created (pre-verified): ${ADMIN_EMAIL}`);
      return created;
    }
    throw e;
  }
}

async function main() {
  const user = await ensureAuthUser();

  const now = new Date().toISOString();
  const ref = db.collection("users").doc(user.uid);
  const snap = await ref.get();

  // Mirror the app's UserModel.toJson shape so the app reads it cleanly.
  await ref.set(
    {
      uid: user.uid,
      shopName: ADMIN_SHOP_NAME,
      email: ADMIN_EMAIL,
      shopAddress: null,
      shopTagline: null,
      profileImgUrl: null,
      isTermsAccepted: true,
      role: "admin", // <-- routes straight to the admin dashboard
      createdAt: snap.exists && snap.data().createdAt ? snap.data().createdAt : now,
      updatedAt: now,
      authState: "AuthState.loggedOut",
    },
    { merge: true }
  );

  console.log(`✔ Firestore users/${user.uid} set with role = "admin"`);
  console.log("\n=== Log in with ===");
  console.log(`  email:    ${ADMIN_EMAIL}`);
  console.log(`  password: ${ADMIN_PASSWORD}`);
  console.log("(No email verification will be asked.)");
  process.exit(0);
}

main().catch((e) => {
  console.error("Fatal error:", e);
  process.exit(1);
});
