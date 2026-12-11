# Niyansh Real Estates

1. Create a project at supabase.com (Mumbai region).
2. SQL Editor: run `setup.sql` once, then `upgrade.sql` once.
3. In `index.html`, replace `YOUR_SUPABASE_URL` and `YOUR_SUPABASE_ANON_KEY` (Project Settings > API). Use the anon key only, never the service_role key.
4. Deploy this folder to Netlify, Vercel or GitHub Pages.
5. Authentication > URL Configuration: set Site URL to your live address.
6. Sign up on the site, confirm the email, then run:
   `update profiles set role='admin' where id=(select id from auth.users where email='YOUR_EMAIL');`
7. Log in again and add real properties.

Not included yet: password reset, analytics, custom domain, deleting old photos from storage.
Before launch: add your RERA numbers, set up your own email sender (the built-in one is heavily rate limited), and have the privacy text checked.
