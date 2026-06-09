# Reset data + deploy security rules — owner steps

These steps need the **Google account that owns the Firebase project
`tailor-management-system-3b2e3`**. The machine that produced these changes was
logged into a different account (it could only see `attendance-system`,
`brand-s-market`, `rent-anything`, `shoot-ledger`), so it could not do these
for you. Run them yourself, or `firebase login` with the owning account first.

## 0. Point the CLI at the right account/project
```bash
firebase login          # log in as the project owner
firebase use tailor-management-system-3b2e3
```

## 1. Deploy the security rules (NEW — do this before launch)
The repo now contains `firestore.rules`, `storage.rules`, `database.rules.json`,
and `firebase.json` wires them up.
```bash
firebase deploy --only firestore:rules,storage,database
```
> After deploying, set your admin account's role. Security rules read
> `users/{uid}.role == 'admin'`. In the Firestore console, open your admin
> user's doc and set `role: "admin"` (clients can no longer self-assign admin).

## 2. Wipe all current users + data (you have no real users yet)

**Firestore data** (easiest, via CLI):
```bash
firebase firestore:delete --all-collections -r --project tailor-management-system-3b2e3
```

**Auth users + (optionally) everything in one go** — use the included script,
because there is no CLI command to bulk-delete Auth users:
```bash
# one-time setup
cd scripts
# Console → Project settings → Service accounts → Generate new private key
#   → save as scripts/serviceAccountKey.json  (already gitignored)
npm init -y && npm install firebase-admin

node wipe_all_data.js            # DRY RUN — prints what would be deleted
node wipe_all_data.js --confirm  # actually deletes ALL auth users + Firestore docs
```

## 3. Verify the rules work (recommended)
```bash
# from repo root, with emulators installed
firebase emulators:start --only firestore
# then run rules tests, or manually confirm in the console that:
#  - a signed-in user cannot read another user's /clients
#  - a non-admin cannot write their own users/{uid}.role
```
