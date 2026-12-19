# Aqua2Door Customer App

Flutter customer app based on the supplied TankerGo prototype.

Run with Supabase values supplied at build time:

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://your-project.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=your-publishable-or-anon-key
```

Never supply a `service_role` key to this app. Create the `profiles` table and RLS policies described in `supabase/migrations/001_initial_schema.sql`.
