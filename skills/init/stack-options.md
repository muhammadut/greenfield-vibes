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
| Email sending | Q7 ticks emails, or logins use email links |
| SMS | Q7 ticks text messages |
| Payments | Q6 is one-off or subscriptions |
| AI | Q7 ticks AI features |
| Maps | Q7 ticks maps |
| Real-time | Q7 ticks live chat / real-time |
| Scheduled jobs | Q7 ticks reminders/notifications |
| Custom domain | Q12 wants or owns one |
| Data residency | Q15 or Q5 location makes it a rule |
| Commercial use | Q10 is "business" or Q6 takes money (some free tiers forbid commercial use) |

If the needs list is only "Hosting" (no logins, no saved data), propose a **static site** on any free host and skip the database rows entirely.

## 2. Decision rules (apply in order)

1. **Hard requirements win.** A "must use X" rule, a data-residency rule, or an employer/school-provided platform the user wants to use → every option must satisfy it. Residency: pick a region inside the required country for every service that stores personal data, and drop providers that can't offer one.
2. **Must cover every need at the expected scale** (Q9) **within the budget** (Q13). Cost both "to start" and "at the expected 3-month user count".
3. **Commercial use allowed.** If the app is a business or takes money, don't recommend a free tier whose terms forbid commercial use (check: e.g. Vercel's Hobby plan is for personal, non-commercial use, so a business app needs Pro or a different host).
4. **Least friction.** Score each option: +1 per new account, +1 per dashboard the user must configure by hand, +2 if a credit card is needed to start, +2 if deploys aren't automatic on `git push`, +2 if Next.js needs an adapter or extra config on that host. Lower is better.
5. **Fewest moving parts.** Prefer one service that covers database + logins + files over three separate ones.
6. **Reuse what they have** when it ties or wins on rules 2-5. Credits matter only when the app would exceed free tiers (heavy AI, video, big storage) or when the credit platform is also low-friction. Don't push a high-friction platform just because credits exist; say plainly "your credits would save $X but cost you Y extra setup steps."
7. **Avoid paying from day one** unless a need forces it (e.g. SMS, some AI). When something is pay-as-you-go, say how to set a **spending limit or budget alert** and include it as a setup step.

Recommend the option that wins; show 1-2 runner-ups that are meaningfully different (e.g. "uses your Azure credits", "cheapest if it grows big").

## 3. Building blocks, by job

What each is good for and what to check. All of these can host or serve a Next.js app; check the "Next.js support" note for the current state before recommending.

### Hosting
| Service | Good for | Check before recommending |
|---|---|---|
| Vercel | Lowest friction for Next.js (made by the same company); git-push deploys, preview links, one-click rollback | Hobby plan = personal/non-commercial only; Pro price per member |
| Netlify | Similar git-push flow; free tier usable for commercial sites | Next.js runtime support status; free-tier bandwidth/build limits |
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
| Azure Database for PostgreSQL + Entra External ID (or Supabase/Clerk for logins) | Azure-required or credit-funded | Free-account eligibility and duration; Entra External ID setup effort for a beginner |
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
| Azure (App Service or Static Web Apps + Azure PostgreSQL, logins via Supabase/Clerk or Entra External ID) | Azure is required, or Azure credits clearly outweigh the extra setup |
| AWS (Amplify + Cognito + DynamoDB/RDS) | AWS is required, or AWS credits clearly outweigh the extra setup |
| Cloudflare (Workers + D1 + R2 + a login service) | Cost at large scale matters most and they accept more setup |
| Static site on any free host | No logins and no saved data |

Mixing is fine and often best: e.g. hosting on Azure (required) with Supabase for logins and data, if residency rules allow.

## 5. What to write for the agents

The chosen option goes in context.md `## Infrastructure decision` (one row per need, with service, why, cost now, cost at expected users), plus the new accounts in sign-up order, the date prices were checked, and one line per rejected option. The cloud-architect agent treats it as the decision and only reopens it with an open question if it finds a blocker.
