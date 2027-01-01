# Temporary local preview

Run `flutter run` in debug mode without Supabase configuration. The sign-in
form accepts these fixed preview accounts:

| Username / student ID | Password | Destination |
| --- | --- | --- |
| Admin1 | 12345 | Admin dashboard |
| 24-1-00507 | 1234 | Student dashboard |

Admin1 uses administrator access; the student ID uses student access.
Sessions live only in memory. These are
prototype credentials, not production authentication or database accounts.
Registration and password recovery require the future authentication service.

Temporary access is disabled in profile/release builds and when backend
configuration is supplied. Disable it explicitly with
`--dart-define=TEMPORARY_ACCESS=false`. The existing Supabase login remains
available when configured; see AUTH_SETUP.md.
