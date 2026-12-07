# Stack options: how to propose where the app runs

Used by `/greenfield-vibes:init` Step 3 (and by the cloud-architect agent). Provider-neutral: Azure, AWS, Google, Cloudflare and the indie platforms are all first-class. The goal is a **working version live with minimal friction at the lowest cost**, not the "best" architecture.

> **Prices and free-tier limits here are deliberately not stated as numbers.** They change several times a year. Before putting a number in front of the user, check the provider's current pricing page (web search) and write the date checked. Use the notes below only to know *what to check*.
>
> **Sources, best first:** the provider's own pricing page or docs → the provider's official forum/Q&A → a third-party price list (label the number "approx., third-party"). **Currency:** most providers bill in US dollars; show USD and, if their budget is in another currency, a rough conversion ("about CA$28") using a rate you looked up today. **Terms** (commercial use, data location): quote the provider's own terms page; if you can't find it, say so and prefer an option whose terms clearly allow it. **Azure** pricing pages often show blank prices to search tools; the official Azure Retail Prices API (`prices.azure.com`) has the numbers.

## 1. Build the needs list (from context.md Parts 2-3)

| Need | Present when |
|---|---|
| Hosting | Always |
| Database | Q5 ticks anything besides "nothing" |
| Logins | Q4 is anything but "no accounts". **Claude picks the login method** (email link, password, Google/Microsoft sign-in, work accounts) as part of each option. Email links and passwords need email sending; Google-only sign-in avoids it but means people without a Google account can't join. If the cheaper method limits who can sign up, say so in "Good to know" |
| File storage | Q7 ticks uploads. Estimate **growth** (uploads per month × size): it adds up every month. If it would outgrow a free tier, propose a retention rule (e.g. "original PDFs are deleted after 30 days; summaries stay"), never for records that must be kept (receipts, invoices, anything tax-related: keep as long as tax rules require). If retention changes what users can do, say it in plain words in the proposal so they can object |
| Email sending | Q7 ticks emails, or logins use email links. **Production email usually needs a verified sending domain**: many built-in/test senders (e.g. Supabase's default SMTP, Resend's test sender) only deliver to the project's own team/owner, so real users never get their login links. That makes "Custom domain" a need too, and its yearly cost goes in the proposal. Exceptions to check in current docs: some login services send sign-in emails to real users themselves (e.g. Firebase Authentication), and a workplace app can often send through the organisation's existing Microsoft 365 / Google Workspace mailbox. Check **daily and monthly** limits against the expected volume |
| SMS | Q7 ticks text messages |
| Payments | Q6 is one-off or subscriptions |
| AI | Q7 ticks AI features |
| Maps | Q7 ticks maps |
| Real-time | Q7 ticks live chat / real-time |
| Scheduled jobs | Q7 ticks reminders/notifications |
| Custom domain | Q12 wants or owns one. Wants one: check availability with the official registry lookup (RDAP/WHOIS, e.g. `https://rdap.org/domain/<name>`), not a web search, and any rules (e.g. `.ca` needs a Canadian presence); if it's taken, suggest 2-3 free alternatives in the proposal. Owns one: connecting it is a hands-on step at their registrar. **If the domain already has email** (e.g. you@yourdomain), moving its nameservers can silently break that email unless every existing record (especially MX) is copied first; prefer adding records over moving nameservers |
| Data residency | Q15 or Q5 location makes it a rule |
| Commercial use | Q10 is "business", Q6 takes money **or "maybe later"**, a LATER item takes money (shop, paid plan), or the site promotes paid work or services (portfolio, freelancer, small business). Some free tiers forbid commercial use; choosing one now means moving later |

If the needs list is only "Hosting" (no logins, no saved data), it's a **static site**: set `## Site type: static`, propose free static hosting, and skip the database rows entirely. The app is still built with Next.js, but as a static export (`output: 'export'`, the host publishes the `out/` folder), which any static host can serve. Images need `images: { unoptimized: true }` (or a loader), because static hosts can't resize images on the fly, so store web-sized copies of every image (especially for portfolios, where images are the product).

## 2. Decision rules (apply in order)

1. **Hard requirements win.** A "must use X" rule, a data-residency rule, or an employer/school-provided platform the user wants to use → every option must satisfy it. Residency: pick a region inside the required country for every service that stores personal data, and drop providers that can't offer one.
2. **Must cover every need at the expected scale** (Q9) **within the budget** (Q13). Cost both "to start" and "at the expected 3-month usage". Price per-use services by **volume × size** (e.g. 300 summaries × 15 pages), not by number of users. **Credits:** check the program's published terms for amount and expiry (people often remember them wrong); plan with the shorter of what they said and what the terms say, count credits only until then, and always show the cost after. If the published terms differ by offer, ask them to read the expiry date shown in their portal, and record it. Ask (or make an open question) whether the credit subscription **stops** when credits run out (common with spending limits: the app goes offline) or switches to card billing; for an app people rely on, plan the switch before expiry.
3. **Commercial use allowed** (see the needs list for when this applies). Don't recommend a free tier whose terms forbid it (check: e.g. Vercel's Hobby plan is for personal, non-commercial use). Check LATER items too: a host whose terms forbid a planned shop is a future move.
4. **Reliability matches Q10.** "People rely on it" or "business-critical": avoid parts that sleep, pause or switch off by themselves (servers that scale to zero and load slowly after a quiet spell, free databases that pause after a week without visitors, sites paused when free credits run out, credit subscriptions that stop), unless the saving is meaningful and you say so in "Good to know". Also note whether daily backups are included; if not, plan a free scheduled export. If the budget can't buy "never pauses" or backups, say so plainly and give the smallest change that would (e.g. "about $25/month more"). "Hobby": these are fine; mention them once.
5. **Rank by cost** at the expected 3-month usage **once any credits are used up**, cheapest first (credits change when they start paying, not which option is cheaper). **Friction breaks near-ties** (within about $5/month). Friction counts only what **the beginner** has to do:
   - +1 per new account (count every one: GitHub, host, database, email, payments, domain seller). Switching on a product inside an account they already have = 0.
   - +1 per dashboard they configure by hand; +1 per hands-on DNS/registrar change (+2 if it means moving nameservers); +1 per step that waits on someone else (IT, an approver); +1 per sign-up that needs business paperwork (e.g. activating payments: business details, bank account).
   - +2 if a card is needed to start (buying a domain counts only when this option needs one and others don't). Switching on Firebase/Google Cloud in a personal Google account is 0 new accounts but needs a card.
   - +3 if billing has **no hard stop** (card on file, pay-as-you-go, no cap). In-app caps are still required either way (rule 9). Score only what differs between options (an AI key they use in every option doesn't count).
   - +2 if the code would have to be public; +2 if deploys aren't automatic on `git push`.
   - Extra config Claude does (an adapter, `output: 'standalone'`) is 0 here; mention it under "How hard to set up" only if it adds risk.
6. **Fewest moving parts.** Prefer one service that covers database + logins + files over three separate ones.
7. **Reuse what they have** when it ties or wins on rules 2-6. Only accounts **they confirmed** are theirs count; something merely logged in on this computer may be a work or shared login. Credits matter only when the app would exceed free tiers (heavy AI, video, big storage) or when the credit platform is also low-friction. Don't push a high-friction platform just because credits exist; say plainly "your credits would save $X but cost you Y extra setup steps."
8. **Avoid paying from day one** unless a need forces it (e.g. SMS, some AI).
9. **Alerts are not caps.** A budget alert is only an email; charges keep coming. For a "free only" budget, choose plans with **no overage billing** (the service stops or throttles at the limit) or a provider **hard spending cap**. For every per-use service (AI, SMS, maps, email beyond the free tier): plan an **in-app monthly quota** set below the budget (the app shows "monthly limit reached" instead of spending), a **per-user limit**, and **input size limits** (file size, pages). Add a provider hard cap where one exists (e.g. prepaid credit with auto-recharge off, offered by several AI providers; check current docs), and an alert as extra monitoring. Payment-processing fees come out of each payment, can't be capped, and aren't part of the monthly budget: list them separately.

**AI cost, worked out:** tokens per use ≈ input (a text page is very roughly 500-700 tokens; check the provider's tokenizer note) + output; monthly cost = uses × (input tokens × input price + output tokens × output price). Recommend the cheapest current model that does the job well, and show the cost with one stronger model if it changes the picture. Check the provider's data-use terms (API data not used for training by default?) and note it for the security specialist. **Long AI jobs** (a 20-page document can take tens of seconds) can exceed a host's time limit per request, and some hosts bill the waiting time: check the limit and plan streaming or a background job.

Recommend the option that wins. Show up to 2 runner-ups only if they're meaningfully different and actually work (e.g. "uses your Azure credits", "cheapest if it grows big"). One option is fine. If none fits the budget or rules, say so and give the smallest change that makes one fit.

## 3. Building blocks, by job

What each is good for and what to check. All of these can host or serve a Next.js app; check the "Next.js support" note for the current state before recommending.

### Hosting
| Service | Good for | Check before recommending |
|---|---|---|
| Vercel | Lowest friction for Next.js (made by the same company); git-push deploys, preview links, one-click rollback | Hobby plan = personal/non-commercial only; Pro price per member |
| Netlify | Similar git-push flow | Commercial use on the free plan (check the current terms, not just the blog); Next.js runtime support; **credits are spent per production deploy, bandwidth, requests and function time** (frequent live updates can use up the month; what stops at the limit, new deploys or the site, is never a bill; check current behaviour); function time limits |
| Cloudflare Workers (full Next.js app) | Very cheap at large scale; global | Needs the OpenNext Cloudflare adapter; free-plan **CPU time per request** (often too small for server-rendered Next.js, making the paid plan the real start); request limits |
| Cloudflare Pages (static sites) | Free static hosting with private repos and generous bandwidth | Custom domain at the root usually means moving the domain's nameservers to Cloudflare (hands-on step); build limits |
| GitHub Pages (static sites) | Zero new accounts if they have GitHub | Free only for **public** repos on the free plan; terms disallow running an online business or shop; bandwidth soft limit |
| Firebase App Hosting | Google ecosystem; pairs with Firestore/Firebase Auth | Requires the pay-as-you-go (Blaze) plan with a card; set a budget alert |
| Azure Static Web Apps / Azure App Service | Organisations on Microsoft; Azure credits; Canadian regions | Next.js support on Static Web Apps (hybrid rendering limits) vs App Service with `output: 'standalone'`; free tier limits; region list |
| AWS Amplify Hosting | AWS credits or AWS-mandated orgs | Next.js SSR support level; free-tier duration; IAM setup friction |
| Render / Railway / Fly.io | Apps needing a long-running server or background worker | Free tiers sleep or are trial-only; cold starts |

### Database + logins + files
| Service | Covers | Check |
|---|---|---|
| Supabase | Postgres + logins + file storage + real-time, one dashboard; Row Level Security | Free-tier project limit, inactivity pausing, storage size; region list (incl. Canada) |
| Firebase (Firestore + Auth + Storage) | NoSQL + logins + files; real-time; Auth can send sign-in emails to real users itself | Security Rules required; Blaze (pay-as-you-go, card, no hard stop) for App Hosting and some features; storage free allowance depends on region |
| Neon (Postgres) + Clerk or Auth.js | Postgres + separate logins | Two services instead of one; Clerk free-tier user cap |
| Azure Database for PostgreSQL (or the free tiers to check first: Azure Cosmos DB free tier, Azure SQL free offer) + Azure Blob Storage (private container) + logins: **Entra ID (workforce)** via App Service built-in authentication when users are employees with work accounts; Entra External ID or Supabase/Clerk for public users | Azure-required or credit-funded | Which subscription (employer's or personal) and who approves; credit eligibility and expiry; free-account limits; restrict sign-in to the organisation's tenant for internal apps |
| AWS (Cognito + DynamoDB or RDS) | AWS-required or credit-funded | High friction for beginners; free-tier duration |
| Cloudflare D1 + R2 | Cheap SQLite database + file storage | Logins need a separate service |

### Extras
| Job | Common choices | Check |
|---|---|---|
| Email | Resend, Postmark, Amazon SES, Azure Communication Services, SendGrid; for workplace apps, the organisation's Microsoft 365 / Google Workspace (a shared mailbox the app may send from) | Free sends per **day and month**; needs a domain for good delivery; data location if residency applies (services the organisation already uses follow its own data-location settings: "IT to confirm"). Microsoft 365: the app's send permission must be **limited to that one mailbox** by IT, or it could send as anyone in the company |
| SMS | Twilio, Vonage | Always paid per message; sender registration rules (e.g. A2P 10DLC in the US) |
| Payments | Stripe; Paddle or Lemon Squeezy (merchant of record: they handle sales tax/VAT) | Per-transaction fees; MoR fee is higher but removes tax work |
| AI | OpenAI, Anthropic, Google Gemini, Azure OpenAI, AWS Bedrock | Price per use; set a monthly spend limit; rate-limit per user |
| Maps | Mapbox, Google Maps Platform | Free monthly quota; key restrictions |
| Scheduled jobs / reminders | Host's cron (Vercel Cron, Netlify Scheduled Functions), Supabase cron, Cloud Scheduler | Frequency limits on free tiers |
| Domain | Cloudflare Registrar, Porkbun, Namecheap, or where they already own it | Yearly price; renewal price |

## 4. Typical packages (starting points, not a menu)

| Package | When it usually wins |
|---|---|
| Vercel + Supabase (+ Resend) | Personal, non-commercial apps: $0, lowest friction |
| Netlify + Supabase (+ Resend) | Same simplicity, when the app is commercial and must stay free to start |
| Firebase (App Hosting + Firestore + Auth) | They already live in Google/Firebase, or want real-time features with one vendor |
| Azure (App Service + Azure PostgreSQL + private Blob Storage; employees sign in with Entra ID work accounts, public users via Entra External ID or Supabase/Clerk) | Azure is required, or Azure credits clearly outweigh the extra setup. For workplace apps, confirm the approved subscription and where code must live (GitHub or Azure DevOps) first |
| AWS (Amplify + Cognito + DynamoDB/RDS) | AWS is required, or AWS credits clearly outweigh the extra setup |
| Cloudflare (Workers + D1 + R2 + a login service) | Cost at large scale matters most and they accept more setup |
| Static site: Cloudflare Pages or Netlify (private repo) | No logins and no saved data. GitHub Pages only for non-commercial sites whose code may be public |

Mixing is fine and often best: e.g. hosting on Azure (required) with Supabase for logins and data, if residency rules allow.

## 5. What to write for the agents

The chosen option goes in context.md `## Infrastructure decision` (one row per need, with service, why, cost now, cost at expected usage), plus the new accounts in sign-up order, hands-on steps outside Claude and who does them (e.g. "IT adds a DNS record"), the currency, the date prices were checked, and one line per option not chosen (runner-ups shown in the proposal included, since the proposal table isn't saved anywhere else). The cloud-architect agent treats it as the decision and only reopens it with an open question if it finds a blocker.
