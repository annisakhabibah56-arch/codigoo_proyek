# Codigoo (Flutter + Supabase)

Interactive learning app for Software Engineering (RPL) vocational students and teachers. The app has an English / Indonesian language switch (EN | ID button in the top bar, login screen and Profile).

## 1. Set up Supabase (once)
0. **If you ran an older schema before** (errors such as `materials.position does not exist` or `Could not find the 'address' column`), first run `supabase/reset.sql`. It deletes all accounts and old tables. Then register again.
1. Supabase Dashboard > **SQL Editor**: run `supabase/schema.sql`, then `supabase/seed.sql`, then (optional but recommended) `supabase/seed_demo.sql`.
   `seed_demo.sql` adds 12 demo students with full profiles, streaks, studied modules, pre/post test results, BP and project submissions, so the teacher dashboard is filled right away. Re-running it is safe.
2. **Authentication > Providers > Email**: for easy testing turn off "Confirm email".
3. Teacher sign-up needs an access code. Default: `RPL-TEACHER-2026`. Change it with:
   `update app_settings set value = 'YOUR-NEW-CODE' where key = 'teacher_code';`
4. **AI Assistant** (optional): install the Supabase CLI, then
   ```
   supabase login
   supabase link --project-ref gllxvdaaxifmozlkjybl
   supabase secrets set ANTHROPIC_API_KEY=your_anthropic_key
   supabase functions deploy ai-chat --no-verify-jwt
   ```
   (The function verifies the user's JWT itself through your project's JWKS.)

## 2. Run (VS Code)
```
flutter create . --project-name codigoo --platforms=web,windows,android
flutter pub get
flutter run -d chrome
```
If the generated `test/widget_test.dart` shows errors, delete the `test` folder.

## Security
- `lib/config.dart` contains ONLY the publishable key. The `sb_secret_...` key must never be placed in a Flutter app
  (anyone can extract it). Because it was shared in chat, **rotate it** in Dashboard > Settings > API Keys.
- Scores are calculated on the server (`submit_attempt`), streaks/BP/remedial tickets run in database functions.

## Structure (lib/)
main, config, theme, data (models), repo (Supabase calls), app_state, widgets, media (rich text, YouTube, PDF),
auth_screens, shell (nav + streak popup), pages (student home/materials/projects), tests_pages (pre/post test),
dino_game, bp_page, ai_page, lab3d (3D engine + 5 models), profile_page, guru_pages (home/reports), guru_content (materials/tests/projects).

## BP rules
Module completed +5 BP (25 BP across all five modules), Pre Test +35 BP, each Post Test +40 BP (first attempt only; remedial attempts give no BP). Redeeming a remedial ticket costs 100 BP.

## Language
`lib/i18n.dart` holds the Indonesian dictionary (`_id`) and regex patterns for dynamic sentences. Any text not found there stays in English. Add new strings to `_id`.
Module catalogue labels and topics are seeded in Bahasa Indonesia. Lesson body text currently includes the original English explanations; update the materials through the teacher dashboard or SQL if you want a fully Indonesian lesson body.

## Materials from teachers
Teachers can upload PDF, Word, PowerPoint, Excel, image, zip, txt and mp4 files besides text and a YouTube link (stored in the public `materials` bucket).
After pulling these changes run `flutter pub get` (new dependency: shared_preferences).

## Updated Codigoo learning flow (October 2026)
- Pre Test opens an instruction screen first, then launches the Dino activity with five questions drawn across the five modules.
- Each completed module awards 5 BP, Pre Test awards 35 BP, and each first Post Test attempt awards 40 BP. The demo seed uses the same reward values.
- `seed.sql` now seeds five project tasks and updates the five module titles, topics and YouTube URLs. Run `schema.sql`, then `seed.sql`, then `seed_demo.sql` in Supabase SQL Editor to populate/update the app data.
- The AI assistant requires the `ai-chat` Edge Function to be deployed and `ANTHROPIC_API_KEY` configured as a Supabase secret. Without the server function and key, the AI cannot generate live responses; do not put the secret key in Flutter code.
