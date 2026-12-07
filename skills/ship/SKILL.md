---
name: ship
description: Put the beginner's app on the internet with a shareable link, on whichever host they picked during init (Vercel, Netlify, Cloudflare, Firebase, Azure, AWS, ...), click by click. Runs a pre-launch safety check, connects the live site to its services (logins, payments, email), sets spending limits, confirms the live link works, and explains how updates and rollbacks work. Use when the user says "ship", "deploy", "put it online", "go live", "share it", or when the roadmap reaches the "on the internet" milestone.
user-invocable: true
---

# /greenfield-vibes:ship

Take the app from "only on my computer" to "anyone with the link can use it", on the host recorded in `.vibes/context.md` → `## Infrastructure decision`. The exact steps for that host are in `.vibes/research/cloud-architecture.md` → "Going live, click by click". That section is your script; this skill is the frame around it.

```
 Your computer ──save point + push──▶ GitHub ──(host builds it)──▶ Your host ──▶ your-live-link
```

## Step 1: Ready check (do it yourself)

1. **Gates:** `.vibes/review/REVIEW_COMPLETE` exists, and every roadmap milestone **before** "Your app is on the internet" is `DONE`. If some aren't: list them plainly. Shipping early is allowed only as a clearly labelled **test version** after they explicitly say so (recorded in `SHIPPED` as `test version`).
2. Read the chosen host from `## Infrastructure decision` and the going-live section from `cloud-architecture.md`. Treat that section as a plan, not a script: check each command and button against the host's current official docs (Context7 or the provider's site) before running or telling them to click it, and never run a command that sends data anywhere the plan doesn't name. If the section is missing or thin, follow the official Next.js deploy guide for that host.
3. `npm run build` passes. If not, fix it first (`stuck` approach).
4. Everything is saved through the save gate (run the `save` skill if `git status --short` shows changes).
5. The online backup is private and up to date: follow `/greenfield-vibes:save` Step 5, then confirm the latest save point is online (`git status -sb` shows nothing ahead of `origin/main`).
6. **Pre-launch safety check.** Go through this list and fix what you can; show the result as a table (✅ / ⚠️ fixed / ❌ needs them):
   - No secret keys in any saved file (search tracked files for `sk_live_`, `sk_test_`, `service_role`, `-----BEGIN`, `AKIA`, `ghp_`). `.env*` is git-ignored.
   - The database's "only your own data" rules are on for every table/collection **and** for file storage (RLS policies / Security Rules / scoped queries, as the plan says). Admin keys (service-role, Firebase Admin) are only used in server code that checks ownership itself.
   - **Two-account check passed** (if there are accounts): test user A can't see, change or delete user B's data or files, and a logged-out visitor sees nothing private.
   - Every server action / API route that touches user data checks who's logged in. Payment callbacks verify the provider's signature.
   - **Spending is capped, not just watched.** Every per-use feature has its in-app monthly quota and per-user limit working (test the "limit reached" message), and each pay-as-you-go provider has a hard cap where it offers one. An alert alone is ❌. For a "free only" budget, confirm no service can bill overage.
   - **Real emails reach real people** (if the app sends email or uses email-link login): the sending domain is verified, and a test email reached an address outside the project team. Built-in/test senders don't count.
   - If personal data is collected: a simple Privacy page exists (what's collected, why, how to get it deleted, contact email). Draft it from `.vibes/research/security-privacy.md` if missing, and say plainly: "This is a starting point, not legal advice."
   - If people have accounts: a way to delete your account (or at least a contact to request it).
   - If it takes money and the host's free tier forbids commercial use: the plan is upgraded or the host changed (check `## Infrastructure decision`).
   - Page title and description are the app's, not "Create Next App".
   - It looks OK on a phone (check at 390px wide with a browser tool if available).

## Step 2: Deploy (they click, you guide)

Follow the going-live section for the chosen host **one step at a time**, waiting for "done" after each. Rules for every host:

- **Prefer the host's GitHub connection** (push → automatic deploy). If the host only deploys from a CLI, you run the CLI; anything needing a login or password, they run with `! <command>` (e.g. `! az login`, `! vercel login`, `! firebase login`, `! wrangler login`).
- **Environment variables**: list each variable **name** from `.env.example` with its label (public / server-only), which environment it goes in (production, preview), where to type it in the host's settings, and where they find the value (their `.env.local`, or the service's dashboard). Payment keys must be **test** keys unless the "Take real payments" milestone is done. Never ask them to paste values into the chat.
- **Accounts marked ✅** in the plan: just log in. **Marked 🆕**: sign-up link first, and say whether a card is needed.
- Ask them to paste the live link when it's ready.

### Worked example: Vercel (the default)
1. "Go to **https://vercel.com/signup** and choose **Continue with GitHub**. (Already have an account? Just log in.)"
2. "Go to **https://vercel.com/new**, find **{repo name}**, click **Import**." Not listed → **Adjust GitHub App Permissions** and allow that repo.
3. "Before clicking Deploy, open **Environment Variables**." Then the names one by one, as above.
4. "Click **Deploy**. It takes 1-2 minutes. Copy the link it shows (ends in `.vercel.app`) and paste it here."
- Updates: every push to `main` goes live. Rollback: **Deployments** → last good one → **⋯ → Instant Rollback**.

Other hosts follow the same shape (sign in → connect repo or run CLI → environment variables → deploy → link), using the going-live section's exact buttons and commands.

## Step 3: Connect the live site to its services

Use the plan's services; typical items:
1. **Logins**: add the live link to the login service's allowed site/redirect URLs (Supabase: Authentication → URL Configuration, set Site URL and add `{link}/**`; Firebase: Authentication → Settings → Authorized domains; Clerk/Entra/Cognito: allowed redirect URLs). Without this, login emails send people to localhost.
2. **Social sign-in** (Google, etc.): add the live URL where that provider requires it, following current docs.
3. **Payments**: register the live webhook endpoint (`{link}/api/...` from the code) in the payment provider, put its signing secret in the host's environment variables, redeploy. Stay in **test mode** until they explicitly say they're ready for real money.
4. **Email sending**: if the email service needs a verified sender domain and they have a domain, walk through the DNS records; otherwise use the service's test/shared sender and say so.

## Step 4: Check the live site

1. Fetch the URL yourself (e.g. `curl -sI {link}`) and confirm it answers with 200.
2. If a browser tool is available, open it, run the most important "How to check it" steps from the roadmap on the live site, and take a screenshot.
3. Ask them to try it on their phone: "Open the link on your phone and {main action}. Does it work?"
4. Broken online but fine locally → usually a missing environment variable, a missing allowed URL in the login service, or a host-specific Next.js setting. Use the `stuck` approach.

## Step 5: Record it

1. Only after Step 4 passed: write `.vibes/SHIPPED` with the date, the host, the live URL, and `live` or `test version`.
2. Set the "on the internet" milestone's `Status:` to `DONE` in the roadmap.
3. Append to `.vibes/progress.md`: `- {date}: 🚀 Live at {link} ({host})`.
4. Save point: "Save point: app is live".

## Step 6: Celebrate and explain what's next

> "🚀 **Your app is live at {link}.** Anyone with the link can use it.
>
> **How updates work from now on:** {from the going-live section, e.g. "every time we make a save point and back it up to GitHub, {host} puts the new version online by itself within a few minutes"}. If an update ever breaks the live site: {the host's rollback, in plain words}, or just tell me.
>
> **What it costs now:** {from Infrastructure decision}. {Spending limits are set on: ...}
>
> **Your own web address** (like `myapp.com`): {"next on your roadmap" / "optional, about $10-20 a year, ask me any time"}.
>
> **Next:** type **/greenfield-vibes:build** to keep going."

## Constraints

- **The user clicks every account/dashboard button and runs every login; you never ask for their passwords or secret values in chat.**
- **Don't ship with an ❌** on secrets, data-access rules, login checks or spending limits. Fix first.
- **Payments stay in test mode** until the user explicitly asks for live payments, and only after explaining what changes.
- **Never set a GitHub repo to public** as part of shipping. Every listed host works with private repos.
- **Don't switch hosts during ship.** If the chosen host can't work, stop, explain, and propose the cheapest alternative from `skills/init/stack-options.md` for them to choose.
