# Firebase test-account setup

1. Open Firebase Console → Authentication → Sign-in method and enable **Email/Password**.
2. Create two users under Authentication → Users:
   - `admin@airvault.demo` — use a strong temporary password.
   - `warehouse@airvault.demo` — use a strong temporary password.
3. Copy each generated UID.
4. Open Firestore Database and create `users/{uid}` documents:

```text
name: "AirVault Admin"       (string)
email: "admin@airvault.demo" (string)
role: "admin"                (string)
accountStatus: "active"      (string)
registrationDate: <timestamp>
```

For the warehouse user, use `role: "warehouseStaff"`.

5. Deploy `firestore.rules` from the Firebase CLI:

```bash
firebase deploy --only firestore:rules
```

Do not let public registration write `admin` or `warehouseStaff`; the rules enforce `customer` for new profiles.
