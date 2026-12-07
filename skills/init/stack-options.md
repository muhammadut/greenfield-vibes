# Stack options: how to propose where the app runs

Used by `/greenfield-vibes:init` Step 3 (and by the cloud-architect agent). Provider-neutral: Azure, AWS, Google, Cloudflare and the indie platforms are all first-class. The goal is a **working version live with minimal friction at the lowest cost**, not the "best" architecture.

> **Prices and free-tier limits here are deliberately not stated as numbers.** They change several times a year. Before putting a number in front of the user, check the provider's current pricing page (web search) and write the date checked. Use the notes below only to know *what to check*.

## 1. Build the needs list (from context.md Parts 2-3)

| Need | Present when |
|---|---|
| Hosting | Always |
| Database | Q5 ticks anything besides "nothing" |
| Logins | Q4 is anything but "no accounts" |
| File storage | Q7 ticks uploads |
| Email sending | Q7 ticks emails, or logins use email links. **Production email needs a verified sending domain**: built-in/test senders (e.g. Supabase's default SMTP, Resend's test sender) only deliver to the project's own team/owner, so real users never get their login links. That makes "Custom domain" a need too, and its yearly cost goes in the proposal |
| SMS | Q7 ticks text messages |
| Payments | Q6 is one-off or subscriptions |
| AI | Q7 ticks AI features |
| Maps | Q7 ticks maps |
| Real-time | Q7 ticks live chat / real-time |
| Scheduled jobs | Q7 ticks reminders/notifications |
| Custom domain | Q12 wants or owns one |
| Data residency | Q15 or Q5 location makes it a rule |
| Commercial use | Q10 is "business" or Q6 takes money (some free tiers forbid commercial use) |

If the needs list is only "Hosting" (no logins, no saved data), it's a **static site**: set `## Site type: static`, propose free static hosting, and skip the database rows entirely. The app is still built with Next.js, but as a static export (`output: 'export'`, the host publishes the `out/` folder), which any static host can serve.

## 2. Decision rules (apply in order)

1. **Hard requirements win.** A "must use X" rule, a data-residency rule, or an employer/school-provided platform the user wants to use → every option must satisfy it. Residency: pick a region inside the required country for every service that stores personal data, and drop providers that can't offer one.
2. **Must cover every need at the expected scale** (Q9) **within the budget** (Q13). Cost both "to start" and "at the expected 3-month usage". Price per-use services by **volume × size** (e.g. 300 summaries × 15 pages), not by number of users. Credits: count them only until they expire, and show the cost after.
3. **Commercial use allowed.** If the app is a business or takes money, don't recommend a free tier whose terms forbid commercial use (check: e.g. Vercel's Hobby plan is for personal, non-commercial use, so a business app needs Pro or a different host).
4. **Rank by cost** at the expected 3-month usage, cheapest first. **Friction breaks near-ties** (within about $5/month). Friction score: +1 per new account, +1 per dashboard the user must configure by hand, +2 if a credit card is needed to start, +2 if deploys aren't automatic on `git push`, +2 if Next.js needs an adapter or extra config on that host. Lower is better.
5. **Fewest moving parts.** Prefer one service that covers database + logins + files over three separate ones.
6. **Reuse what they have** when it ties or wins on rules 2-5. Credits matter only when the app would exceed free tiers (heavy AI, video, big storage) or when the credit platform is also low-friction. Don't push a high-friction platform just because credits exist; say plainly "your credits would save $X but cost you Y extra setup steps."
7. **Avoid paying from day one** unless a need forces it (e.g. SMS, some AI).
8. **Alerts are not caps.** A budget alert is only an email; charges keep coming. For a "free only" budget, choose plans with **no overage billing** (the service stops or throttles at the limit) or a provider **hard spending cap**. For every per-use service (AI, SMS, maps, email beyond the free tier): plan an **in-app monthly quota** set below the budget (the app shows "monthly limit reached" instead of spending), a **per-user limit**, and **input size limits** (file size, pages). Add a provider hard cap where one exists, and an alert as extra monitoring.

Recommend the option that wins. Show up to 2 runner-ups only if they're meaningfully different and actually work (e.g. "uses your Azure credits", "cheapest if it grows big"). One option is fine. If none fits the budget or rules, say so and give the smallest change that makes one fit.

## 3. Building blocks, by job

What each is good for and what to check. All of these can host or serve a Next.js app; check the "Next.js support" note for the current state before recommending.

### Hosting
| Service | Good for | Check before recommending |
|---|---|---|
| Vercel | Lowest friction for Next.js (made by the same company); git-push deploys, preview links, one-click rollback | Hobby plan = personal/non-commercial only; Pro price per member |
| Netlify | Similar git-push flow; free tier usable for commercial sites | Next.js runtime support status; free-plan credit limits (the site can be paused when credits run out) |
| Cloudflare (Workers / Pages) | Very cheap at large scale; global | Next.js needs the OpenNext Cloudflare adapter (extra config); free-tier request limits |
| Firebase App Hosting | Google ecosystem; pairs with Firestore/Firebase Auth | Requires the pay-as-you-go (Blaze) plan with a card; set a budget alert |
| Azure Static Web Apps / Azure App Service | Organisations on Microsoft; Azure credits; Canadian regions | Next.js support on Static Web Apps (hybrid rendering limits) vs App Service with `output: 'standalone'`; free tier limits; region list |
| AWS Amplify Hosting | AWS credits or AWS-mandated orgs | Next.js SSR support level; free-tier duration; IAM setup friction |
| Render / Railway / Fly.io | Apps needing a long-running server or background worker | Free tiers sleep or are trial-only; cold starts |

### Database + logins + files
| Service | Covers | Check |
|---|---|---|
| Supabase | Postgres + logins + file storage + real-time, one dashboard; Row Level Security | Free-tier project limit, inactivity pausing, storage size; region list (incl. Canada) |
| Firebase (Firestore + Auth + Storage) | NoSQL + logins + files; real-time | Security Rules required; Blaze plan for some features |
| Neon (Postgres) + Clerk or Auth.js | Postgres + separate logins | Two services instead of one; Clerk free-tier user cap |
| Azure Database for PostgreSQL + Azure Blob Storage (private container) + logins: **Entra ID (workforce)** via App Service built-in authentication when users are employees with work accounts; Entra External ID or Supabase/Clerk for public users | Azure-required or credit-funded | Which subscription (employer's or personal) and who approves; credit eligibility and expiry; free-account limits; restrict sign-in to the organisation's tenant for internal apps |
| AWS (Cognito + DynamoDB or RDS) | AWS-required or credit-funded | High friction for beginners; free-tier duration |
| Cloudflare D1 + R2 | Cheap SQLite database + file storage | Logins need a separate service |

### Extras
| Job | Common choices | Check |
|---|---|---|
| Email | Resend, Postmark, Amazon SES, Azure Communication Services, SendGrid | Free sends per month; needs a domain for good delivery |
| SMS | Twilio, Vonage | Always paid per message; sender registration rules (e.g. A2P 10DLC in the US) |
| Payments | Stripe; Paddle or Lemon Squeezy (merchant of record: they handle sales tax/VAT) | Per-transaction fees; MoR fee is higher but removes tax work |
| AI | OpenAI, Anthropic, Google Gemini, Azure OpenAI, AWS Bedrock | Price per use; set a monthly spend limit; rate-limit per user |
| Maps | Mapbox, Google Maps Platform | Free monthly quota; key restrictions |
| Scheduled jobs / reminders | Host's cron (Vercel Cron, Netlify Scheduled Functions), Supabase cron, Cloud Scheduler | Frequency limits on free tiers |
| Domain | Cloudflare Registrar, Porkbun, Namecheap, or where they already own it | Yearly price; renewal price |

## 4. Typical packages (starting points, not a menu)

| Package | When it usually wins |
|---|---|
| Vercel + Supabase (+ Resend) | Default for personal/hobby apps: $0, ~2 new accounts, lowest friction |
| Netlify + Supabase (+ Resend) | Same simplicity, when the app is commercial and must stay free to start |
| Firebase (App Hosting + Firestore + Auth) | They already live in Google/Firebase, or want real-time features with one vendor |
| Azure (App Service + Azure PostgreSQL + private Blob Storage; employees sign in with Entra ID work accounts, public users via Entra External ID or Supabase/Clerk) | Azure is required, or Azure credits clearly outweigh the extra setup. For workplace apps, confirm the approved subscription and where code must live (GitHub or Azure DevOps) first |
| AWS (Amplify + Cognito + DynamoDB/RDS) | AWS is required, or AWS credits clearly outweigh the extra setup |
| Cloudflare (Workers + D1 + R2 + a login service) | Cost at large scale matters most and they accept more setup |
| Static site on any free host | No logins and no saved data |

Mixing is fine and often best: e.g. hosting on Azure (required) with Supabase for logins and data, if residency rules allow.

## 5. What to write for the agents

The chosen option goes in context.md `## Infrastructure decision` (one row per need, with service, why, cost now, cost at expected users), plus the new accounts in sign-up order, the date prices were checked, and one line per rejected option. The cloud-architect agent treats it as the decision and only reopens it with an open question if it finds a blocker.
