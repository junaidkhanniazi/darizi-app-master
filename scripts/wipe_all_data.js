/**
 * wipe_all_data.js — DELETE ALL Auth users + ALL Firestore/RTDB data for the
 * Assan Tailor project (tailor-management-system-3b2e3).
 *
 * ⚠️ DESTRUCTIVE AND IRREVERSIBLE. Only run against the test project while it
 * has no real users/data.
 *
 * Why a script? The Firebase CLI can delete Firestore data, but there is no CLI
 * command to bulk-delete Auth users — that requires the Admin SDK + a service
 * account key. This script does both.
 *
 * SETUP (one time):
 *   1. Firebase Console → Project settings → Service accounts →
 *      "Generate new private key". Save the JSON next to this file as
 *      serviceAccountKey.json  (already in .gitignore — never commit it).
 *   2. cd scripts && npm init -y && npm install firebase-admin
 *
 * RUN:
 *   node wipe_all_data.js            # dry run: prints what WOULD be deleted
 *   node wipe_all_data.js --confirm  # actually deletes everything
 */

const admin = require("firebase-admin");
const serviceAccount = require("./serviceAccountKey.json");

const CONFIRM = process.argv.includes("--confirm");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  // Set databaseURL only if you also want to clear the Realtime Database.
  // databaseURL: "https://tailor-management-system-3b2e3-default-rtdb.firebaseio.com",
});

const db = admin.firestore();
const auth = admin.auth();

// Recursively delete a collection (and any subcollections) in batches.
async function deleteCollection(collRef) {
  const snap = await collRef.limit(300).get();
  if (snap.empty) return 0;
  let count = 0;
  for (const doc of snap.docs) {
    // Recurse into subcollections first.
    const subs = await doc.ref.listCollections();
    for (const sub of subs) count += await deleteCollection(sub);
    if (CONFIRM) await doc.ref.delete();
    count++;
  }
  // Keep going until the collection is empty.
  return count + (CONFIRM ? await deleteCollection(collRef) : 0);
}

async function deleteAllAuthUsers(nextPageToken) {
  const list = await auth.listUsers(1000, nextPageToken);
  const uids = list.users.map((u) => u.uid);
  if (uids.length && CONFIRM) {
    const res = await auth.deleteUsers(uids);
    console.log(`  deleted ${res.successCount} auth users (${res.failureCount} failed)`);
  } else {
    console.log(`  ${uids.length} auth users would be deleted`);
  }
  if (list.pageToken) await deleteAllAuthUsers(list.pageToken);
}

(async () => {
  console.log(CONFIRM ? "🔥 DELETING ALL DATA…" : "🧪 DRY RUN (no --confirm) …");

  const topLevel = await db.listCollections();
  for (const coll of topLevel) {
    const n = await deleteCollection(coll);
    console.log(`Firestore '${coll.id}': ${n} docs`);
  }

  console.log("Auth users:");
  await deleteAllAuthUsers();

  console.log(CONFIRM ? "✅ Done." : "ℹ️  Re-run with --confirm to delete.");
  process.exit(0);
})().catch((e) => {
  console.error("❌ Error:", e);
  process.exit(1);
});
