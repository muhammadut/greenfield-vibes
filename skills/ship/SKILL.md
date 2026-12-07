---
name: ship
description: Put the beginner's app on the internet with a shareable link, using GitHub + Vercel (free tier), click by click. Runs a pre-launch safety check, connects the live site to Supabase (and Stripe if used), confirms the live link works, and explains how updates go live from then on. Use when the user says "ship", "deploy", "put it online", "go live", "share it", or when the roadmap reaches the "on the internet" milestone.
user-invocable: true
---

# /greenfield-vibes:ship

Take the app from "only on my computer" to "anyone with the link can use it". Vercel hosts it; GitHub is how Vercel gets the code. After the first time, every save point that's backed up to GitHub goes live automatically.

```
 Your computer ──save point + push──▶ GitHub ──automatic──▶ Vercel ──▶ yourapp.vercel.app
```

## Step 1: Ready check (do it yourself)

1. `npm run build` passes. If not, fix it first (`stuck` approach).
2. Everything is saved: run the `save` skill if `git status --short` shows changes.
3. GitHub backup exists (`git remote -v`). If not, run the `save` skill's online-backup step (needs `gh auth status` logged in; otherwise `/greenfield-vibes:setup` Step 3).
4. **Pre-launch safety check.** Go through this list and fix what you can; show the result as a table (✅ / ⚠️ fixed / ❌ needs them):
   - No secret keys in any saved file (search tracked files for `sk_live_`, `sk_test_`, `service_role`, `-----BEGIN`). `.env*` is git-ignored.
   - Every Supabase table has Row Level Security on with a policy (check `supabase/migrations/` and the plan).
   - Every server action / API route that touches user data checks who's logged in.
   - If personal data is collected: a simple Privacy page exists (what's collected, why, how to get it deleted, contact email). Draft it from `.vibes/research/security-privacy.md` if missing, and say plainly: "This is a starting point, not legal advice."
   - If people have accounts: a way to delete your account (or at least a contact to request it).
   - Page title and description are the app's, not "Create Next App".
   - It looks OK on a phone (check at 390px wide with a browser tool if available).

## Step 2: Create the Vercel project (they click, you guide)

Walk them through it one step at a time, waiting for "done" after each:

1. "Go to **https://vercel.com/signup** and choose **Continue with GitHub**. It's free. (Already have an account? Just log in.)"
2. "Go to **https://vercel.com/new**. You'll see a list of your GitHub projects. Find **{repo name}** and click **Import**." If it isn't listed: they need to click **Adjust GitHub App Permissions** / **Configure GitHub App** and allow access to that repo.
3. "Don't click Deploy yet. Open the **Environment Variables** section." List every variable name from `.env.example` that the app needs, one by one. For each: name to type, and where they get the value (e.g. "open your `.env.local` file, copy the value after `NEXT_PUBLIC_SUPABASE_URL=`"). Never ask them to paste values into the chat.
4. "Now click **Deploy**. It takes 1-2 minutes. When you see the confetti, copy the link it gives you (it ends in `.vercel.app`) and paste it here."

Alternative if they're comfortable typing one command: they can run `! npx vercel` and follow its prompts. Default to the dashboard; it also sets up automatic updates.

## Step 3: Connect the live site to its services

1. **Supabase logins** (if the app has accounts): "In Supabase, go to **Authentication → URL Configuration**. Set **Site URL** to your new link, and add `{link}/**` under **Redirect URLs**. Click Save." Without this, login emails send people to localhost.
2. **Google sign-in** (if used): add the live URL where the Google provider setup requires it, following Supabase's current docs.
3. **Stripe** (if used): add the live webhook endpoint (`{link}/api/...` from the code) in the Stripe dashboard, then put its signing secret into Vercel's Environment Variables and redeploy. Stay in **test mode** until they explicitly say they're ready for real money.

## Step 4: Check the live site

1. Fetch the URL yourself (e.g. `curl -sI {link}`) and confirm it answers with 200.
2. If a browser tool is available, open it, run the most important "How to check it" steps from the roadmap on the live site, and take a screenshot.
3. Ask them to try it on their phone: "Open the link on your phone and {main action}. Does it work?"
4. Anything broken online but fine locally → usually a missing environment variable or Supabase URL setting. Use the `stuck` approach.

## Step 5: Record it

1. Write `.vibes/SHIPPED` with the date and the live URL.
2. Set the "on the internet" milestone's `Status:` to `DONE` in the roadmap.
3. Append to `.vibes/progress.md`: `- {date}: 🚀 Live at {link}`.
4. Save point: "Save point: app is live".

## Step 6: Celebrate and explain what's next

> "🚀 **Your app is live at {link}.** Anyone with the link can use it.
>
> **How updates work from now on:** every time we make a save point and it's backed up to GitHub, Vercel puts the new version online by itself within a couple of minutes. If an update ever breaks the live site, Vercel can switch back to the previous version in one click (**Deployments** → the last good one → **⋯ → Instant Rollback**), or just tell me.
>
> **Your own web address** (like `myapp.com`): optional, about $10-20 a year. Ask me any time and I'll walk you through it.
>
> **Next:** type **/greenfield-vibes:build** to keep adding features from your 'later' list."

## Constraints

- **The user clicks every account/dashboard button; you never ask for their passwords or secret values in chat.**
- **Don't ship with an ❌** on secrets, Row Level Security or login checks. Fix first.
- **Stripe stays in test mode** until the user explicitly asks for live payments, and only after explaining what changes.
- **Never set a GitHub repo to public** as part of shipping. Vercel works with private repos.
