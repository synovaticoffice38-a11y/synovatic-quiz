# Synovatic Quiz backend: setup (about 10 minutes, free tier is enough)

1. Go to https://supabase.com, sign up, click **New project** (pick any name and a database password, region near the Philippines such as Singapore).
2. Open **SQL Editor > New query**, paste everything from `setup.sql`, click **Run**.
3. Open **Project Settings > API**. Copy the **Project URL** and the **anon public** key.
4. Paste them into the `BACKEND` line near the top of the script in BOTH `synovatic-quiz-v4.html` and `admin.html`. (Never use the `service_role` key anywhere in these files.)
5. Create admins: **Authentication > Users > Add user** (email + password, tick "Auto Confirm User"). Then in the SQL Editor run:
   `insert into public.admins (user_id, email) select id, email from auth.users where email = 'you@company.com';`
   Only accounts in the `admins` table can see data. Repeat for each HR/admin.
6. In **Authentication > Providers > Email**, turn OFF "Allow new users to sign up" so nobody can create their own account.
7. Upload the quiz and `admin.html` to any static host (Netlify, Cloudflare Pages, GitHub Pages, Vercel). Give applicants the quiz link only; keep the admin link to yourselves.

Test: open the quiz, finish it, then sign in at admin.html. Your submission should appear.
