# Student design preview

The Flutter UI follows the six supplied student design boards. Sample names,
dates, hours, records, and statuses are illustrative. Authentication now uses
Supabase; follow [AUTH_SETUP.md](AUTH_SETUP.md) before running the app.

## Run

From the `intrak` folder:

```powershell
flutter pub get
flutter devices
flutter run --dart-define-from-file=config/local.json -d <device-id>
```

Use the device ID currently listed by `flutter devices`. If an emulator disappears,
restart it from Android Studio's Device Manager, wait for its home screen, and list
devices again before running. Stop and restart the application to load the new logo
and updated asset manifest.

## Explore the screens

- First launch: animated splash → welcome → create student account → verify email → sign in.
- Dashboard access requires a verified, active Supabase account. Its server-owned
  role selects the student or admin dashboard. No preview login bypass remains.
- Faculty/HTE dashboards are not implemented and do not fall back to Admin.
- Floating navigation opens Home, Internship, Attendance, Reports, and Profile.
- Internship links to HTE discovery, placement details, application tracking,
  requirements, document upload, and completion/portfolio.
- Attendance links to verification, history, and a manual correction request.
- Reports links to the editor, draft review, performance, and career suggestions.
- The home notification button opens notifications; supervisor cards open messages.
- Profile includes editing, preferences, and **Preview another stage** for the
  pre-deployment and completion examples.

Search, filters, navigation, password visibility, form validation, skill chips, and
local message previews are interactive. Report edits survive navigation for the
current student session. Uploads, camera/GPS verification, AI generation,
submission, and portfolio export remain UI placeholders. Authentication,
verification, and password recovery require the configured Supabase backend.

## Structure

- `lib/brand.dart`: existing shared branding, page body, and primary action.
- `lib/account_access.dart`: shared account role definitions.
- `lib/auth/`: authentication service, verification/recovery UI, and access guards.
- `lib/forms.dart`: shared account entry point for existing navigation routes.
- `lib/shared/ui.dart`: shared floating navigation, cards, fields, rows, badges,
  filters, and informational notes; reused by the student UI and admin navigation.
- `lib/student/student_dashboard.dart`: navigation shell and session draft ownership.
- `lib/student/student_view.dart`: screen identities and navigation metadata.
- `lib/student/*_pages.dart`: small groups of related presentation screens.
- `lib/student/widgets.dart`: reusable internship progress and timeline components.

The presentation layer uses callbacks for navigation and shared widgets for
repeated UI. Authentication is isolated from the student presentation screens.

## Checks

```powershell
flutter analyze
flutter test
```

Tests cover authentication/authorization, welcome/registration navigation, empty sign-in validation,
all student views at 320 and 390 logical pixels, and existing admin interactions.
