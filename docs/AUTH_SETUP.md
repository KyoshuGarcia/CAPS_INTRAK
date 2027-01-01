# Authentication and authorization setup

The app now uses Supabase Auth. The previous local accounts, password bypasses,
and special admin email are removed. **A real Supabase project must be configured
before registration or login can work.** No migration has been applied remotely
by this implementation alone.

## 1. Prepare the Supabase project

1. Apply `supabase/migrations/202612280001_account_access.sql` in the project's
   SQL editor (or with your linked Supabase CLI migration workflow). Review existing
   tables before running: the migration creates a new `account_profiles` table.
2. In Authentication, enable email/password signup and **Confirm email**. Keep
   anonymous sign-ins disabled. Public signup always creates a student profile.
3. Set the **server-side** minimum password length to 12. The Flutter form also
   checks 12–128 characters, but the server setting is the enforcement boundary.
   Enable leaked-password protection if available on your plan. See
   [Supabase password security](https://supabase.com/docs/guides/auth/password-security).
4. Configure custom SMTP for delivery to real student addresses. The default
   mail service is restricted and unsuitable for production delivery. See
   [SMTP setup](https://supabase.com/docs/guides/auth/auth-smtp).
5. Update **Confirm signup** and **Reset password** email templates to display
   the code using `{{ .Token }}`. This app uses code entry, not deep-link callbacks.
   Example body: `<p>Your INTRAK verification code is <strong>{{ .Token }}</strong>.</p>`.
   Use a short OTP lifetime such as 10 minutes. See
   [email templates](https://supabase.com/docs/guides/auth/auth-email-templates).
6. Keep provider authentication rate limits enabled and review them for your
   deployment. The app handles rate-limit errors; its resend cooldown is only a
   usability measure. See [rate limits](https://supabase.com/docs/guides/auth/rate-limits).

## 2. Connect Flutter

Copy `config/example.json` to `config/local.json` and fill in your HTTPS project
URL and **publishable** key (`sb_publishable_...`). The local file is gitignored.
Never put a service-role key, secret key, or database password in a mobile app.

```powershell
flutter pub get
flutter devices
flutter run --dart-define-from-file=config/local.json -d <device-id>
```

The application refuses access if configuration, server identity verification,
or the database profile lookup fails. No demo fallback is available. Sessions
and pending PKCE flow data stay in memory; users sign in after an app restart.
Passwords are sent only to Supabase Auth over HTTPS and are not persisted by
the app. Old preview email-to-role mappings are removed at startup.

## 3. Registration and sign-in

- Register with a real email, profile details, and matching passwords.
- Enter the code emailed by Supabase; then sign in with your password.
- Sign-in verifies the user with the Auth server, requires confirmed email, and
  reads the assigned role and active status from the database.
- Student accounts open Student; provisioned administrator accounts open Admin.
- Faculty/HTE dashboards are not implemented and do not fall back to Admin.
- Forgot password sends a recovery code. A valid code is required before the
  password update, after which the user must sign in again.
- Sign-out clears local access and requests revocation of refresh sessions.
  Already issued access JWTs can remain valid until expiry; do not treat client
  logout as immediate revocation of every copied token.

## 4. Provision an administrator

Create and verify the intended user's real Auth account. A trusted project
operator can promote that specific UUID in the Supabase SQL editor:

```sql
update public.account_profiles
set role = 'administrator'
where id = 'REPLACE_WITH_VERIFIED_AUTH_USER_UUID';
```

Do not expose this SQL operation through a public endpoint. There is no special
admin email/password and no public admin signup. Roles and `is_active` are
server-owned; authenticated clients have SELECT access only, subject to RLS.
To suspend access, set `is_active = false` from the trusted server/SQL editor.
The database checks active status on every protected profile read. Dashboard
guards recheck on resume and every minute; they are not the security boundary.

## 5. Verify before launch

```powershell
flutter analyze
flutter test
```

Flutter tests use controlled HTTP responses to exercise the real auth adapter
and check rejection of wrong passwords, unverified/inactive/missing-role
accounts, and unauthorized dashboard routes. They also cover verification,
recovery, logout, signup, and the existing layouts.

Run `supabase/tests/account_access.sql` with pgTAP in a disposable local/staging
Supabase database after applying migrations. It checks metadata privilege
escalation, anonymous access, role mutation grants, cross-user reads, unverified
users, and disabled accounts. These database tests require a running Supabase
database and are not replaced by the Flutter HTTP mocks.

Then test real email delivery, expired/wrong OTPs, wrong passwords, duplicate
registration, password recovery, and both student/admin routing on a device.

## Scope

Authentication is integrated; internship, attendance, reports, and admin metrics
still use illustrative UI records. This migration protects account profiles.
Every future business table, storage bucket, and privileged endpoint needs its
own role/ownership policies before real data is added. See
[Supabase RLS](https://supabase.com/docs/guides/database/postgres/row-level-security).
