/**
 * One-off database cleanup for tailor-management-system-3b2e3.
 *
 * Keeps only:
 *   - EVERY admin account   (users/{uid}.role == 'admin')  — so admin access is
 *                             never lost, even if you don't know the email.
 *   - ONE test client        (the most recently created 'client' account).
 *
 * Deletes ALL other users and everything they own:
 *   - Firebase Auth account
 *   - users/{uid}
 *   - clients where userId == uid   (+ subcollections: orders, measurements, invoices)
 *   - user_subscriptions where user_id == uid
 *   - subscription_history where user_id == uid
 *   - backups/{uid}                 (+ all subcollections)
 *   - orphan Auth accounts that have no users/{uid} doc.
 *
 * SAFETY:
 *   - DRY RUN by default: only PRINTS what it would keep/delete. Add `--live`
 *     to actually delete. There is no undo.
 *   - Aborts if it finds ZERO admins (so it can't wipe everyone).
 *   - Optional KEEP_EMAILS below lets you pin specific accounts to keep.
 *
 * PREREQUISITES:
 *   1. npm install
 *   2. Put your Firebase service-account key next to this file as
 *      `serviceAccountKey.json`  (Console → Project settings → Service accounts
 *      → "Generate new private key"). NEVER commit it.
 *   3. Run:  node cleanup_users.js          (dry run — safe preview)
 *            node cleanup_users.js --live    (performs the deletion)
 */

const admin = require("firebase-admin");
const serviceAccount = require("./serviceAccountKey.json");

// ---------------------------------------------------------------------------
// Optional: pin extra accounts to keep by email (leave empty to auto-pick).
const KEEP_EMAILS = [].map((e) => e.trim().toLowerCase());
// ---------------------------------------------------------------------------

const DRY_RUN = !process.argv.includes("--live");

admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
const db = admin.firestore();
const auth = admin.auth();

async function listAllAuthUsers() {
  const users = [];
  let pageToken;
  do {
    const res = await auth.listUsers(1000, pageToken);
    users.push(...res.users);
    pageToken = res.pageToken;
  } while (pageToken);
  return users;
}

async function loadUserDocs() {
  const snap = await db.collection("users").get();
  const byUid = new Map();
  snap.forEach((doc) => {
    const d = doc.data();
    byUid.set(doc.id, {
      uid: doc.id,
      email: (d.email || "").toLowerCase(),
      role: (d.role || "client").toLowerCase(),
      shopName: d.shopName || "",
      createdAt: d.createdAt ? Date.parse(d.createdAt) : 0,
    });
  });
  return byUid;
}

async function deleteQuery(collection, field, value) {
  const snap = await db.collection(collection).where(field, "==", value).get();
  for (const doc of snap.docs) {
    if (DRY_RUN) console.log(`      would delete ${collection}/${doc.id}`);
    else await db.recursiveDelete(doc.ref);
  }
}

async function deleteDoc(path) {
  const ref = db.doc(path);
  if (!(await ref.get()).exists) return;
  if (DRY_RUN) console.log(`      would delete ${path}`);
  else await db.recursiveDelete(ref);
}

async function purgeUser(user) {
  const uid = user.uid;
  console.log(`\n  Purging ${user.email || "(no email)"} — ${uid}`);
  await deleteQuery("clients", "userId", uid);
  await deleteQuery("user_subscriptions", "user_id", uid);
  await deleteQuery("subscription_history", "user_id", uid);
  await deleteDoc(`backups/${uid}`);
  await deleteDoc(`users/${uid}`);
  if (DRY_RUN) console.log(`      would delete Auth account ${uid}`);
  else await auth.deleteUser(uid);
}

async function main() {
  console.log(
    `Mode: ${DRY_RUN ? "DRY RUN (no deletions)" : "🔥 LIVE — DELETING DATA"}\n`
  );

  const authUsers = await listAllAuthUsers();
  const userDocs = await loadUserDocs();

  const admins = [...userDocs.values()].filter((u) => u.role === "admin");
  const clients = [...userDocs.values()].filter((u) => u.role !== "admin");

  // Guard: never proceed if we can't identify at least one admin.
  if (admins.length === 0) {
    console.error(
      "❌ No account with role 'admin' found in users/. Aborting so we don't " +
        "delete everyone. Set an admin role first, or pin one via KEEP_EMAILS."
    );
    process.exit(1);
  }

  // Newest client = the test user to keep.
  const newestClient = clients.sort((a, b) => b.createdAt - a.createdAt)[0];

  const keepUids = new Set();
  admins.forEach((a) => keepUids.add(a.uid));
  if (newestClient) keepUids.add(newestClient.uid);
  // Honour any manual email pins.
  [...userDocs.values()]
    .filter((u) => KEEP_EMAILS.includes(u.email))
    .forEach((u) => keepUids.add(u.uid));

  const kept = [...userDocs.values()].filter((u) => keepUids.has(u.uid));
  console.log("KEEPING:");
  kept.forEach((u) =>
    console.log(`  • [${u.role}] ${u.email || "(no email)"} — ${u.shopName}`)
  );

  const toDelete = authUsers.filter((u) => !keepUids.has(u.uid));
  console.log(
    `\nAuth users: ${authUsers.length} | keeping: ${kept.length} | deleting: ${toDelete.length}`
  );

  for (const user of toDelete) await purgeUser(user);

  console.log(
    `\n✅ ${DRY_RUN ? "Dry run complete — nothing deleted. Review the KEEPING list, then run: node cleanup_users.js --live" : "Cleanup complete."}`
  );
  process.exit(0);
}

main().catch((e) => {
  console.error("Fatal error:", e);
  process.exit(1);
});
