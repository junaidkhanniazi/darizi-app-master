# Database cleanup — keep only the admin(s) + one test user

Purges **all** Firebase users except:

- **every admin** (`users/{uid}.role == 'admin'`) — auto-detected, so you don't
  need to know the admin email, and
- **one test client** (the most recently created `client` account).

For each deleted user it removes their Auth account and all their data:
`users`, `clients` + subcollections, `user_subscriptions`,
`subscription_history`, and `backups`.

> ⚠️ **There is no undo.** Take a Firestore export/backup first if you're unsure.

## Steps

1. **Install deps** (needs [Node.js](https://nodejs.org)):
   ```bash
   cd tools/cleanup
   npm install
   ```

2. **Add your service-account key.** Firebase Console → ⚙️ Project settings →
   *Service accounts* → **Generate new private key**. Save the downloaded file
   as `tools/cleanup/serviceAccountKey.json`.
   **Do not commit it** (already covered by `.gitignore`).

3. **Preview (safe — deletes nothing):**
   ```bash
   npm run dry-run
   ```
   It prints a **KEEPING** list (which admin + which test client survive) and
   everything it *would* delete. Check the KEEPING list is what you want.

4. **Run for real:**
   ```bash
   npm run live
   ```

## Notes

- Dry run is the default; deletion only happens with `--live`.
- The script **aborts** if it finds no `admin`-role account, so it can't wipe
  everyone.
- Want to keep a *specific* extra account? Add its email to the `KEEP_EMAILS`
  array at the top of `cleanup_users.js`.
- If the dry run keeps the "wrong" test client, tell me the email you want and
  I'll pin it.
