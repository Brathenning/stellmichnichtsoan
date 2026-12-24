# Stell mich nicht so an! — Design Document

> Status: draft · Last updated: 2026-12-16
> Working name: **Stell mich nicht so an!** · Domain (planned): `stell-mich-nicht-so-an.at`
> A small, self-maintained site where applicants rate companies on how they handle job applications — anonymous for reviewers, verified against real application emails.

---

## 1. Goals

- **Create pressure on HR teams** to adopt decent standards: few rounds, timely and professional responses, transparency, no ghosting.
- **Anonymity**: reviewers must not risk their job search by posting a negative review.
- **Verification**: only people who actually applied can review; prevents revenge reviews and review bombing and makes reviews credible.
- **Simplicity**: maintainable by one person on the side.
- **Open source**: developed in a public GitHub repository.

### Non-goals (for now)
- Employee reviews (only the application process).
- Paid company features of any kind (see §9.3, neutrality).
- Handling exponential scale.

---

## 2. Core concepts

### 2.1 Review content

| Field | Type | Form page | Notes |
|---|---|---|---|
| Company | reference | 1 | Required. Identified by domain(s); admin-approved |
| Country | ISO code | 1 | Required; default from config (`AT`); only enabled countries selectable — see §2.4 |
| Outcome stage | enum | basic | **Required**. See below |
| Overall score | 1–5 | basic | **Required** |
| Applied year | year | basic | **Required**. Year only — see §4.3 |
| Time to first response | enum (range) | basic | `under_1_week` · `1_to_2_weeks` · `2_to_4_weeks` · `over_4_weeks` — see §2.1.1 |
| Rounds | int 0–5 | basic | Highest option means "5 or more" |
| Feedback after rejection | boolean | basic | Only asked for rejection outcomes (`RejectedNoInterview`, `RejectedAfterScreening`, `RejectedAfterInterviews`); ignored otherwise |
| Salary transparency | enum | basic | How openly the company handled salary — one scale for all countries, see §2.1.2. Low identification risk, high pressure value |
| Written review | text | basic | Max. 5000 characters |
| Speed / decorum / transparency | 1–5 each | details | |
| Field | reference (DB) | details | Middle level of a three-level taxonomy **area → field → role** (§2.1.2). Fields are the ranking unit ("best employers in …"), fine enough that people in one field care about its ranking (e.g. Finanzen separate from Büro/Verwaltung) |
| Role | reference (DB) | details | List per field (e.g. Backend, Frontend, Data, DevOps), grows over time; stored with `name_de`/`name_en` — replaces free-text job title |

#### 2.1.2 Job taxonomy: area → field → role

Three levels, each with its own purpose; oriented on **education / profession**, not on hiring procedures (those depend as much on the kind of organisation). Inspired by the AMS levels (Berufsbereiche → Berufsobergruppen → Berufe), which users in AT know.

| Level | Purpose | Changes | Example |
|---|---|---|---|
| **Area** (~15) | Home navigation (fields grouped by area); last fallback level | almost never (migration) | Büro & Wirtschaft |
| **Field** | Ranking unit, field pages | rarely, deliberately (migration) | Finanzen |
| **Role** | SEO landing pages ("LKW-Fahrerin Bewerbung"), finest detail | grows over time | Buchhaltung |

- A review stores **field** and optionally **role** (the role must belong to the field); the area follows from the field.
- Every level has a short display `name_*` and an optional longer `description_*` (subfields, synonyms) used on its page and by search, so navigation stays short while the long AMS-style wording still helps findability.
- Slugs are short umbrella terms and never change (they are URLs). **Role slugs are unique across all fields**, since role pages live at `/{country}/berufe/{role}`.
| Experience level | enum | details | See §2.1.1 |
| Process parts | booleans | details | Take-home (+ hours, paid?), assessment center, trial day, personality test, references before offer |
| Salary band | min/max | details | Stored as the band's bounds (annual, country currency); bands defined per country — see §2.1.1, §2.4 |
| Salary source | enum | details | `Posting` · `Interview` · `Offer` |
| Working hours | enum | details | `FullTime` · `PartTime` · `Flexible` |
| Work mode | enum | details | `Remote` · `Hybrid` · `OnSite` |

**Prefer not to say:** every field not marked required is optional and offers an explicit "Keine Angabe / Prefer not to say" choice. Technically this is *no value* (`None` in Gleam, `NULL` in the DB), not an extra enum variant. Such reviews still count for the company's overall numbers but drop out of the breakdown for that attribute; "prefer not to say" is never displayed.

**Basic page vs. details:** the basic page carries the inputs behind the headline metrics (§2.2) — one click each, non-identifying — so those metrics get enough data. Identifying attributes (field, role, experience, salary band) and the sub-scores are on the optional details page.

No free-text job title is collected. At most an optional **admin-only note** to improve the role lists — never displayed.

#### 2.1.1 Bucketing

Only the bucket is stored, never the exact value (what isn't collected can't leak via DB dump or court order).

- **Salary**: bands defined **per country** in the country config (currency + boundaries; e.g. AT: annual EUR, `<30k` · `30–40k` · … in 10k steps … · `>120k`). Wider buckets at the extremes because rare values identify. "Prefer not to say" = no value. The form may ask in the locally usual way (AT: monthly gross × 14) and convert to the annual band.
  - The **band's bounds** (`salary_min`, `salary_max`) are stored, not a band index → old reviews keep their meaning when band definitions change. The top band is open-ended: `salary_max` is NULL (`SalaryBand(min:, max: None)` in Gleam).
- **Experience**: `StudentIntern` · `Entry` (0–2 y) · `Mid` (3–5 y) · `Senior` (6–9 y) · `LeadPrincipal` (10+ y).
- **Time to first response**: `< 1 week` · `1–2 weeks` · `2–4 weeks` · `> 4 weeks` — one click, and people rarely know the exact number of days anyway. Stats show the typical (median) range and the distribution.
- **Job title** → decomposed: "Senior Backend Engineer (Payments Platform)" becomes *Software Engineering → Backend → Senior*; identifying details are dropped.
- **Date** → year only.

#### 2.1.2 Salary transparency scale

Not *what* the salary was, but *how openly* the company handled it. One shared scale (most → least transparent), valid in every country; the country config decides which options the form shows.

| Value | Meaning |
|---|---|
| `range_in_ad` | Realistic range in the job ad |
| `minimum_only` | Only the legal minimum in the ad (AT-specific: minimum salary in ads is mandatory since 2011) |
| `before_interview` | Not in the ad, but stated before the first interview |
| `when_asked` | Only when the applicant asked |
| `at_offer` | Only with the offer |
| `never` | Never disclosed (in AT: ad violated the legal requirement) |

Headline metric everywhere: **"% realistic salary range up front"** (`range_in_ad` + `before_interview`) — comparable across countries without special cases.

**Outcome stages** (finished applications only):
`Ghosted` · `Withdrew` · `RejectedNoInterview` · `RejectedAfterScreening` · `RejectedAfterInterviews` · `OfferDeclined` · `Hired`

- "Ghosted" = no response after **6–8 weeks** → counts as finished.
- "Withdrew" is kept because people withdraw over slow processes.

### 2.2 Aggregation & display

- **Lead with hard metrics**, stars second: ghosting rate, typical time to first response (median range), median rounds, % receiving feedback after rejection. All their inputs are on the basic form page (§2.1).
- **Scores split by outcome stage** as a prominent feature (rejected applicants systematically rate lower).
- Averages per **company** (all countries, with per-country breakdown) and per **country + field** (rankings are per country; little use in cross-country comparison).
- **Bayesian average** for rankings; always show review count.
- **Minimum group size** (3–5) before any breakdown is shown — enforced in SQL, not only the UI.
- **Recency window**: headline scores only count the last 2–3 years; older reviews shown separately or down-weighted.
- **Trends per year** (e.g. ghosting rate 2025 → 2027): gives companies an incentive to improve, since improvement becomes visible.
- **Adaptive granularity** (see §4.4): detail levels (role, seniority, salary band) shown only where enough reviews share the value, otherwise rolled up.
- Headline metric "% realistic salary range up front" (§2.1.2).
- Filters as GET query parameters (`?stage=…`) → shareable, no JS needed.

### 2.3 Companies

- Identified by **domain** (ties into DKIM verification); `company_domains` holds the company's own domains (one domain → one company).
- **ATS senders** are kept separately (`ats_domains` + `company_ats_senders`): an ATS domain such as `myworkday.com` signs for many companies, so it can never map to a single company by itself (see §3.1).
- New companies require admin approval.
- Profile: name + reviews. Logos avoided initially (trademark risk). Description only if submitted by the company when claiming its profile.
- **Claiming a profile**: a company representative logs in with the normal OTP flow using an address **at one of the company's domains**; the successful login proves control of the domain. Stored as a `company_claims` row (account + verified domain), admin-approved. Details still open (§15).
- **Right of reply**: companies with an approved claim may publicly respond to reviews; each reply references the claim it was posted under.
- **Companies are global**: ACME in Vienna and ACME in Munich are one company (identified by domain); the country lives on the review.

### 2.4 Countries & country config

**Launch: Austria only** (Vienna user testing). Other countries only when there is real demand — no up-front modelling of labour markets.

- `country` is mandatory on every review (default from config); only **enabled** countries are selectable. For now effectively fixed to `AT` (hint: "currently only applications in Austria").
- Unsupported countries get a short message instead of a broken form ("Not available for Germany/Switzerland yet — interested? Let us know") → doubles as a demand signal.
- Country-specific things live in **one module** (`country_config.gleam`), not scattered `if` checks:

```gleam
pub type Country {
  AT
  // DE, CH: added when needed
}

pub type SalaryInput {
  MonthlyTimes14
  Annual
}

pub type CountryConfig {
  CountryConfig(
    currency: String,
    salary_input: SalaryInput,
    salary_band_boundaries: List(Int),          // ascending limits between bands, annual; top band open-ended
    salary_transparency_options: List(SalaryTransparency),
  )
}

pub fn config(country: Country) -> CountryConfig {
  case country {
    AT -> CountryConfig(
      currency: "EUR",
      salary_input: MonthlyTimes14,
      salary_band_boundaries: [30_000, 40_000, /* … */ 120_000],  // <30k · 30–40k · … · >120k
      salary_transparency_options:
        [RangeInAd, MinimumOnly, BeforeInterview, WhenAsked, AtOffer, Never],
    )
  }
}
```

- What varies by country: currency, salary input style, band boundaries, salary transparency options. Everything else (scores, outcomes, process details, fields) is shared.
- **Adding a country** = one `case` branch (compiler points to every place that must handle it) + labels + a short explanation page. Can be contributed by someone from that country (open source).

---

## 3. Verification

### 3.1 Primary: DKIM-verified `.eml` upload

1. User downloads the original application email (Gmail "Show original → Download", Outlook/Thunderbird export).
2. Server verifies the **DKIM signature**, extracts signing domain, date, subject, Message-ID.
3. Signing domain is in `company_domains` for the reviewed company → **auto-pass**; signing domain is a known ATS domain and the DKIM-covered sender (From address / subdomain) matches a curated `company_ats_senders` entry for that company → **auto-pass**; otherwise → manual queue.
4. `HMAC(Message-ID)` stored in `proof_fingerprints` → one email can back only one review, ever (dedup). Fingerprints are kept independently of proofs and reviews, so they survive proof expiry and review deletion (prevents delete-and-resubmit). They contain no link to a review or account.

Caveats:

- ATS platforms (Workday, Greenhouse, Personio, SuccessFactors) sign with their own domain → ATS domains alone never auto-pass; sender patterns per company are hand-curated (admin adds them when resolving manual-queue items).
- Only trust headers covered by the DKIM signature (`h=` tag) for matching.
- Ghosted applicants only have the auto-confirmation — acceptable for outcome `Ghosted`.
- Prefer late-stage emails (rejection, offer, interview invite) as proof.

### 3.2 Fallback: screenshot, manually reviewed

- Accepted but internally flagged as weaker verification.
- Admin decides; verify or reject with a comment to the user.

### 3.3 Proof retention (legal driver — see §9.2)

- Proofs are **not deleted after verification**; kept **encrypted for 12–24 months**, then auto-deleted.
- Encrypted with **`age` using a public key**; the private key never touches the server → server can store but never read proofs.
- Admin UI shows only extracted metadata; decryption happens locally on the admin's machine when needed.

### 3.4 Dispute flow

1. Company disputes a review.
2. Review is put on hold.
3. Reviewer chooses: share a **redacted proof** with the company, **or** have the review removed.
4. Reviewer stays in control of their anonymity; platform has a defensible process.

---

## 4. Anonymity

### 4.1 Account / email handling
- Login via **email + one-time code**; throwaway addresses are allowed (trust comes from proof, not email).
- Email stored only as `HMAC-SHA256(secret_key, normalize(email))`; secret key stored outside the DB.
- Login: user enters email → hash → lookup → code sent to the address just entered. Plain address never persisted.
- Review outcome notification: either keep the email `age`-encrypted until decided and then delete, **or** just tell the user to log in to check (preferred — no stored email at all).

### 4.2 De-anonymization via content
HR knows whom they rejected when. The danger is the **combination** of attributes, not any single one ("rejected after 3rd round, March, Senior Backend, €87.5k" → one person).

**Rule of thumb:** every publicly shown combination of attributes must fit several applicants at that company in that period.

Mitigations:
- **Bucketing** of all quasi-identifiers (§2.1.1); only buckets are stored.
- **Country is a quasi-identifier too** ("ACME, Switzerland, Backend" may be one person if ACME mostly hires in Vienna) → part of adaptive granularity (§4.4).
- **Year-only dates.**
- **Random publication delay** (1–4 weeks), truly random (`crypto.strong_random_bytes`).
- **k-anonymity**: hide breakdowns below minimum group size.
- **Warn on identifying free text** (names, dates, team names).
- **No naming of individual HR staff** (policy + moderation).
- Prefer structured fields over factual accusations in free text (legally safer, too).

### 4.3 Dates and timing

Dates serve readers for **recency** and **trends** only — a year suffices for both. Finer dates mostly help identify reviewers.

- Store and show `applied_year` only (half-years possible later if mid-year process changes need to be visible).
- **Never show a "posted on" date**; the publication timestamp would otherwise leak timing regardless of the year field.
- **Order reviews by year, then randomly within the year** — never by submission/publication time.
- Durations (time to first response, rounds) don't reveal when something happened; time to first response is still asked as a range for convenience (§2.1.1).
- Exact dates exist only inside the encrypted proof (dispute use only).

### 4.4 Adaptive granularity

Same detail is safe at a large corporation and identifying at a 15-person startup. Instead of fixed rules:

- Store the most detailed bucket (e.g. Backend / Senior / €60–70k).
- At render time, show a level only if ≥ *k* reviews for that company share the value; otherwise roll up one level: role → field → area → hidden (e.g. `Buchhaltung` → `Finanzen` → `Büro & Wirtschaft`). More levels mean more fallback steps, so thin data still shows *something*. Same for salary bands (→ wider band → hidden) and country (→ "all countries").
- Implemented as one aggregate query with `group by rollup (area, field, role)`, which computes every level at once; the page picks the most detailed level that meets *k*.

---

## 5. Architecture

```
Browser ──HTTPS──> Caddy ──> Gleam app (BEAM)
                              ├─ mist :8000    public listener (no admin routes)
                              ├─ mist 127.0.0.1:8001  admin listener (SSH tunnel only)
                              ├─ wisp          routing, cookies, uploads, middleware
                              ├─ lustre (SSR)  server-rendered HTML views
                              ├─ pog pool      ──> PostgreSQL (+ materialized stats views)
                              ├─ job actor     publish delays, ghost cutoff, proof expiry, view refresh
                              └─ shellout      ──> dkim_verify.py, age
                            Email provider (HTTPS API) <── gleam_httpc
Admin laptop ──ssh -L 8001:localhost:8001──> admin listener
```

**Key decision: server-side rendering, not a SPA.** Company pages must be indexable by search engines for the site to create pressure. All pages are Lustre views rendered on the server per request. The review form starts as server-rendered HTML forms too (see §6.5); a small Lustre client is an option for later (decision still open).

### 5.1 Repository layout

**One Gleam project (Erlang target).** No `shared/` or `client/` package — without a client app there is nothing to share between targets.

```
/
├─ gleam.toml
├─ manifest.toml
├─ src/
│  ├─ app.gleam                  main: config, supervisor, public + admin listeners
│  └─ app/
│     ├─ domain/                 PURE: review types, outcome stages, buckets,
│     │                          salary transparency scale, validation
│     ├─ country_config.gleam    PURE: per-country currency, salary input/bands, options (§2.4)
│     ├─ i18n.gleam              Lang type, t(lang, key), enum labels (pure parts)
│     ├─ paths.gleam             PURE: Route type, parse (URL → Route) and to_path (Route → URL)
│     ├─ router.gleam            public routes (matches on paths.Route)
│     ├─ admin_router.gleam      admin routes (admin listener only)
│     ├─ web.gleam               Context + middleware
│     ├─ layout.gleam            page shell (head, header, footer)
│     ├─ pages/                  one module per page TYPE (handler + views):
│     │                          home, search, company, field, login, login_code,
│     │                          account, review_form, content, report, sitemap, admin/…
│     ├─ auth.gleam              OTP + sessions (email HMAC, codes, cookie names, tokens)
│     ├─ proof.gleam             upload → DKIM → encrypt
│     ├─ email.gleam             Email type + senders (dev: log; prod: provider), see §8.4
│     ├─ jobs.gleam              periodic job actor
│     └─ sql/                    *.sql → squirrel generates sql.gleam
├─ priv/
│  ├─ migrations/                cigogne
│  ├─ static/                    CSS (+ JS only if a client component is ever added)
│  └─ content/{de,en}/           long-form pages (Impressum, Datenschutz, So funktioniert's…) as Markdown with frontmatter (title, description)
├─ scripts/dkim_verify.py
├─ test/
├─ docker-compose.yml            Postgres for dev
└─ Dockerfile
```

**Rule for `domain/`, `country_config` and pure `i18n` parts:** no server-specific imports (no `wisp`, `pog`, `mist`, `simplifile`, no FFI) — only `gleam_stdlib` and target-independent packages. Benefits:
- Validation is pure functions (input → `Result`), testable with `gleeunit` without DB or HTTP.
- These modules would also compile to JavaScript: if a Lustre client component is ever added (§6.5), `domain/` moves into a `shared/` package without rewriting.

Squirrel's generated row types (`sql.gleam`) describe database rows; `domain/` describes concepts. Handlers convert between them.

### 5.2 Routing (sketch)

German is the default language **without prefix**; English lives under `/en/` with the **same German path segments** (see §6.9). No umlauts in URLs (`fuer`, not `für`).

```
/                                       home (DE)
/suche?q=acme                           search
/unternehmen/{slug}                     company page (all countries, per-country breakdown)
/{country}/branchen/{field}             field ranking per country, e.g. /at/branchen/finanzen
/{country}/berufe/{role}                role page per country (aggregates only), e.g. /at/berufe/lkw-fahrer
/anmelden                               login: email form (?abgelaufen = "code expired" hint)
/anmelden/code                          login: code form (?code=123456 only prefills the field)
/bewertung/…                            review form steps
/konto                                  account view
/melden                                 report content (DSA)
/impressum, /datenschutz, /so-funktionierts, /fuer-unternehmen, /richtlinien
/en/…                                   same paths, English UI
```

All public URLs are modelled as one type in `paths.gleam`, the single place that knows URL strings:

```gleam
pub type Route {
  Home
  Login(expired: Bool)
  LoginCode(code: Option(String))
  CompanySearch(query: Option(String))   // None = no ?q, Some("") = empty ?q
  Company(slug: String)
  Field(country: Country, slug: String)  // country parsed here: unknown country = 404
  Account
  Content(slug: String)
}

pub fn parse(segments: List(String), query: List(#(String, String))) -> Option(Route)
pub fn to_path(route: Route, lang: Lang) -> String   // escapes query values
```

- **Parse at the edge:** the router calls `paths.parse(wisp.path_segments(req), wisp.get_query(req))` once, stores the result in `Context.route` (`None` for 404 pages; the layout then omits alternate links) and dispatches on the variant and `req.method`. `paths` only checks the *shape* of the URL; validation (query length, code format) stays in the page.
- **Building links and redirects** always goes through `paths.to_path`, or `web.to_url(ctx, route, lang)` for absolute URLs (canonical, `hreflang`). `paths` stays pure and takes `public_url` explicitly; `web` fills it in from the `Context`, which avoids an import cycle.
- Later: a `paths.canonical(route)` that drops parameters which do not belong in the canonical URL (e.g. `?beruf=` on company pages, §6.4).

The admin router is mounted only on the admin listener (§6.7); the public router contains no admin routes.

### 5.3 Middleware
- `wisp.log_request` (no bodies / query strings with PII), `wisp.rescue_crashes`, `wisp.serve_static`.
- Security headers: CSP, `Referrer-Policy: no-referrer`, HSTS.
- CSRF: `SameSite=Lax` cookies + Origin check on every POST.
- Language: resolved from the URL (`/en/…` → English, otherwise German). An optional banner suggests the English version based on `Accept-Language`; no automatic redirects (crawlers and shared links stay predictable).

---

## 6. UI, pages & routes

### 6.1 How pages work

- `pages/` contains **Gleam modules, not HTML files** — one module per page *type* (e.g. one `company.gleam` for all companies), holding the handler (load data, validate input) and view functions (data → Lustre `Element`).
- Every page is rendered **per request** from the database: handler → view → `layout.page(...)` → `element.to_document_string` → `wisp.html_response`.
- Shared shell in `layout.page(lang:, title:, description:, canonical:, body:)`:
  - **Header**: name/logo, search box, "Bewertung schreiben", language switch (DE ↔ EN, same path).
  - **Footer**: Impressum/Offenlegung, Datenschutz, So funktioniert's, Melden, GitHub link + deployed commit hash.
  - Meta: `<title>`, `<meta name="description">`, canonical URL, `hreflang` alternates.

**Performance**
- Aggregates live in **materialized views** (`company_stats`, `company_field_stats`, `field_rankings`), refreshed by the job actor after publishing. Pages only read precomputed numbers; squirrel queries views like tables.
- `Cache-Control: public, max-age=300` on public pages.
- Content pages (Impressum etc.) are rendered once at startup and kept in memory.

### 6.2 Discoverability (SEO)

Server-rendered pages are fully indexable — crawlers receive complete HTML, regardless of it being generated on the fly. Requirements:
- **Internal links**: home → fields → companies.
- **`/sitemap.xml`** generated from the DB (all companies and country/field pages, both languages); submit to Google Search Console. `robots.txt` excludes `/anmelden`, `/bewertung/`, `/konto`, `/suche` (and their `/en/` variants).
- **Readable, stable URLs** with German slugs: `/unternehmen/acme-gmbh`, `/at/branchen/softwareentwicklung`. URL language has little SEO weight; titles, content and `hreflang` matter more.
- **Descriptive titles/descriptions**, e.g. "ACME GmbH – Bewerbungsprozess, Ghosting-Quote, Antwortzeiten".
- **Canonical URLs**: filter/sort variants (`?stage=…`, `?sort=…`) point to the unfiltered page.
- **`hreflang`** links between DE and EN versions of each page.

### 6.3 Home page & search

Home (`/`, `/en/`):
- Search box (GET form → `/suche?q=…`).
- Fields **grouped by area** for the default country → `/at/branchen/{field}`; each area is a `<details>`/`<summary>` (no JS), showing short names only (country switcher once more countries are enabled).
- A few global numbers (verified reviews, companies, overall ghosting rate).
- Link to "How it works".
- **No "recently reviewed" list** (would leak publication timing, undermining the random delay) — use "most reviewed" or a random selection.

Search (`/suche?q=…`):
- Postgres **`pg_trgm`** (fuzzy / typo-tolerant) + **`unaccent`** ("Muller" finds "Müller"); searches company names and aliases.
- Plain results page; works without JS, shareable URL.
- Later, optional: live suggestions via `<datalist>` or a few lines of JS against `/api/companies?q=`.

### 6.4 Company & field pages

**Company page** (`/unternehmen/{slug}`):
- Name, website link, company-provided description (if claimed).
- Country filter: default = site's main country, option "all countries"; per-country numbers subject to adaptive granularity.
- Headline metrics (recency window): ghosting rate, typical time to first response, median rounds, % feedback after rejection, % realistic salary range up front, overall score.
- Scores **split by outcome stage**.
- Breakdown **by field / role / seniority** with adaptive granularity (§4.4).
- Trend per year.
- Review list: year, outcome, scores, text; ordered by year then `sort_key`; company replies shown under reviews.
- Below the minimum group size: "not enough reviews yet", no numbers.

**Field page** (`/{country}/branchen/{field}?sortierung=…&stufe=…&seite=…`):
- Ranked list of companies **within one country**; sort and filter via a GET form with `<select>` (no JS).
- Sort options: **Bayesian overall score (default)**, ghosting rate, median reply time, median rounds, % realistic salary range up front.
- Sorting done **in Gleam** (`list.sort`) on rows from the materialized view — squirrel can't parameterize `ORDER BY` columns, and the lists are small.
- Minimum reviews to be ranked (e.g. 5); others listed separately as "not enough reviews yet".
- Clear direction indicators (low ghosting = good).
- Pagination above ~50 companies.

**Role page** (`/{country}/berufe/{role}`):
- Landing page for searches like "LKW-Fahrerin Bewerbung": role name and description, its field and area, and a list of companies with **aggregated** numbers only, never individual reviews.
- Every number follows adaptive granularity (§4.4): with too few reviews for the role, show the field's (or area's) numbers and say so. The page is useful for search even with thin data.
- Company links carry the context: `/unternehmen/{slug}?beruf={role}` opens the company page with the breakdown for that role (or its rollup). Its canonical URL is the company page **without** the parameter, so filtered variants are not indexed as duplicates.

### 6.5 Review form (server-rendered, decision still open)

Goal: **as short as possible by default**; details are optional.

**Basic flow (3 steps):**

1. **Company** — search/select; "suggest a new company" (name + domain) → admin queue. Country preset to the default (only enabled countries selectable; others → "not available yet, let us know").
2. **Review** — *one page* (validated by `review.validate_basic`):
   - Required: outcome stage, overall score, applied year
   - One-click, with "prefer not to say": time to first response (range), rounds, feedback after rejection (only shown for rejection outcomes, via CSS `:has()`), salary transparency (options from country config)
   - Optional free text
   - Buttons: **"Continue to proof"** (primary) · **"Add details (optional)"** (secondary)
3. **Proof** — `.eml` upload (screenshot fallback), confirm & submit.

**Advanced (optional) — "Add details" page** between 2 and 3:
- Speed / decorum / transparency scores
- Field (+ role), experience level
- Process parts (take-home + hours/paid, assessment center, trial day, …)
- Salary band (input style from country config, e.g. AT monthly × 14) + source
- Working hours, work mode
- Reachable again later (e.g. a "complete your review" link on the confirmation page / in the account view) — more data without blocking submission.

**Mechanics:**
- Draft stored in DB (`status = 'draft'`, tied to account); each POST validates, saves, redirects (POST-redirect-GET). On error: same page re-rendered with messages and entered values.
- Proof upload as `multipart/form-data`.
- Conditional fields (e.g. take-home hours) via `<details>` or CSS `:has()` — no JS required.
- Drafts survive closing the tab; abandoned drafts expire (job actor).

**Why server forms first:**
- Validation must happen on the server anyway → one place instead of two.
- No JSON API, codecs, or client build.
- Native browser behavior for uploads, errors, back button; works without JS; good accessibility.

**When a Lustre client would pay off:** live validation, autocomplete, dynamic fields, preview. Can be added later as a component for a single step, reusing validation from `domain/` (which then moves into a `shared/` package, see §5.1).

### 6.6 Accounts

- `/anmelden` (email → code → session); account view at `/konto`.
- Email step: on success (and also when the rate limit is hit, §8.1) a signed `login-email` cookie (base64 `email_hmac`, 10 min) is set and the browser is redirected (303) to `/anmelden/code`. Invalid input re-renders the form with status 422; missing field → 400.
- Code step: without a valid `login-email` cookie, GET redirects to `/anmelden` and POST to `/anmelden?abgelaufen` (expired / other browser). The cookie also binds the code to the browser that requested it.
- The email may link to `/anmelden/code?code=…`: **GET only prefills the field**, never logs in — mail link scanners open links automatically and must not consume attempts.
- Forms use `novalidate`: validation messages come from the server in the page language (browser messages follow the browser's UI language); `type="email"`, `autocomplete="email"` / `autocomplete="one-time-code"` + `inputmode="numeric"` stay for keyboards and autofill.
- Minimal account view: own reviews with status (pending / verified / published / rejected + admin comment / disputed), edit, delete, "add details". This replaces email notifications about review status.

### 6.7 Admin area

**Not reachable from the internet:**
- Separate mist listener bound to **`127.0.0.1:8001`**, serving only the admin router. The public listener has no admin routes (`/admin` → 404).
- Access via **SSH tunnel**: `ssh -L 8001:localhost:8001 server` → `http://localhost:8001`. SSH key = primary authentication. (Alternative: WireGuard/Tailscale.)

**Defense in depth inside:**
- Login with the normal OTP flow, restricted to accounts whose `email_hmac` is listed in `ADMIN_EMAIL_HMACS` (the env var says *who* is admin; it is not a password).
- Short admin session lifetime.
- **Audit log** table for every admin action (verify, reject, remove, approve company, resolve report/dispute), recording which admin account acted.
- Proofs cannot be decrypted on the server anyway (private key stays on admin's machine).

**Admin pages:** verification queue, company/domain/alias approvals, reports (DSA), disputes, company claims & replies, audit log.

### 6.8 Content pages

Lustre views via the same layout; long text loaded from `priv/content/{de,en}/<slug>.md` (Markdown with a frontmatter block for `title` and `description`) and rendered once at startup with **`mork`** + **`mork_to_lustre`** into Lustre elements (chosen over `jot`/Djot: Markdown is familiar to contributors). Raw HTML blocks inside Markdown still pass through unescaped — acceptable only because these files come from the repo, never from users. Same slugs in both languages; a test checks every page exists in both. Loading lives in `app/content` (pure data, no web imports), the handler in `app/pages/content`; the loaded `Dict(#(Lang, slug), Page)` sits in `Context`, and the router's `[slug]` branch looks it up (unknown slug → 404). Any malformed file stops the app at startup.

Pages are organised by the reader's question, not by system part:

| Page | Route (DE; EN under `/en/…`) | Notes |
|---|---|---|
| Impressum / Offenlegung | `/impressum` | Legally required (AT: ECG + §25 MedienG); linked in every footer. Includes a **contact** section: which channel for what (report → `/melden`, GDPR requests → email, companies → `/fuer-unternehmen`, bugs → GitHub). No contact form at launch. |
| Privacy policy | `/datenschutz` | Legal GDPR text (Art. 13): controller, processors, legal bases, retention, rights. German version authoritative |
| How it works (hub) | `/so-funktionierts` | Key trust page with sections: **verification** (DKIM in plain words, what is stored, how long, disputes), **anonymity** (bucketing, delay, min group sizes, link to source), **how the numbers are calculated** |
| Report content (DSA) | `/melden` | Form → `reports` table + admin notification (not a content page) |
| For companies | `/fuer-unternehmen` | Dispute, reply, claim profile — links to forms |
| Review guidelines | `/richtlinien` | No names; opinions vs. factual claims |

### 6.9 Languages (German & English)

Most users are German speakers, but there are international positions and companies with offices in Austria/Germany.

- **German is the default, without prefix**; English under **`/en/`**. Path segments and slugs are **German in both languages** (`/unternehmen/acme-gmbh` ↔ `/en/unternehmen/acme-gmbh`) → one set of routes, trivial language switch, simple `hreflang`.
- No umlauts in URLs (`fuer`, `so-funktionierts`) — encoded umlauts look broken when shared.
- No automatic language redirects; optional banner "This page is available in English" based on `Accept-Language`. The language switch keeps the current path.
- `Context` carries `lang`; UI strings via `i18n.t(lang, key)`; a Gleam module per language with a `case` over keys (compiler catches missing translations if keys are a custom type).
- **Enum labels** (outcome stages, buckets) translated in `i18n`; stored values stay language-neutral. **Fields and roles** are data, not code: their names are stored in the DB (`name_de`, `name_en`).
- **Content pages** in both languages; for Impressum/privacy the **German version is authoritative**, English marked as translation.
- **Review text** is not translated; store `body_lang` (default: UI language, changeable) and label reviews with their language. Optional filter "only reviews in my language".
- **Emails** (login codes) sent in the language of the page the request came from — no stored preference needed.
- Numbers/currency formatted per locale (`60.000 €` vs `€60,000`); currency comes from the review's country config.

---

## 7. Data model

```sql
create table companies (
  id bigint generated always as identity primary key,
  slug text unique not null,
  name text not null,
  approved boolean not null default false
);

create table company_domains (           -- the company's own domains only
  domain text primary key,
  company_id bigint not null references companies(id)
);

create table ats_domains (               -- DKIM signing domains of ATS platforms
  domain text primary key,               -- e.g. 'myworkday.com'
  name text not null                     -- e.g. 'Workday'
);

create table company_ats_senders (       -- hand-curated: which ATS sender belongs to which company
  ats_domain text not null references ats_domains(domain),
  sender_pattern text not null,          -- e.g. From address or subdomain 'acme.myworkday.com'
  company_id bigint not null references companies(id),
  primary key (ats_domain, sender_pattern)
);

-- Job taxonomy area → field → role (§2.1.2). Areas and fields are added by
-- migration only; slugs are URL segments and never change.
create table areas (
  slug text primary key,
  name_de text not null,             -- short, for navigation
  name_en text not null,
  description_de text,               -- longer: subfields, synonyms (page + search)
  description_en text
);

create table fields (
  slug text primary key,             -- /at/branchen/{slug}
  area text not null references areas(slug),
  name_de text not null,
  name_en text not null,
  description_de text,
  description_en text
);

-- Roles grow over time.
create table roles (
  id int generated always as identity primary key,
  field text not null references fields(slug),
  slug text not null unique,         -- /at/berufe/{slug}, unique across fields
  name_de text not null,
  name_en text not null,
  description_de text,
  description_en text
);

create table accounts (
  id bigint generated always as identity primary key,
  email_hmac bytea unique not null check (octet_length(email_hmac) = 32),
  created_at timestamptz not null default now()
);

create table sessions (               -- cookie holds a random 32-byte token; DB only its SHA-256
  token_hash bytea primary key check (octet_length(token_hash) = 32),
  account_id bigint not null references accounts(id) on delete cascade,
  expires_at timestamptz not null default now() + interval '30 days'
);
create index sessions_account_id on sessions (account_id);

create type outcome_stage as enum (
  'ghosted','withdrew','rejected_no_interview','rejected_after_screening',
  'rejected_after_interviews','offer_declined','hired'
);
create type review_status as enum
  ('draft','pending','verified','scheduled','published','rejected','disputed','removed');
create type lang as enum ('de','en');
create type experience_level as enum
  ('student_intern','entry','mid','senior','lead_principal');
create type salary_source as enum ('posting','interview','offer');
create type salary_transparency as enum (     -- most → least transparent, see §2.1.2
  'range_in_ad','minimum_only','before_interview','when_asked','at_offer','never');
create type working_hours as enum ('full_time','part_time','flexible');
create type work_mode as enum ('remote','hybrid','on_site');
create type response_time as enum ('under_1_week','1_to_2_weeks','2_to_4_weeks','over_4_weeks');

create table reviews (
  id bigint generated always as identity primary key,
  account_id bigint not null references accounts(id),
  company_id bigint not null references companies(id),
  country char(2) not null default 'AT',       -- ISO 3166-1; only enabled countries accepted (app validation)
  -- Required (basic page). Nullable only because a draft exists after step 1;
  -- enforced by the check constraint below once the review leaves 'draft'.
  outcome_stage outcome_stage,
  score_overall smallint check (score_overall between 1 and 5),
  applied_year smallint,                       -- year only, never finer
  -- Optional, basic page (NULL = prefer not to say)
  response_time response_time,
  rounds smallint check (rounds between 0 and 5),  -- 5 = "5 or more"
  feedback_after_rejection boolean,            -- only for rejection outcomes
  -- Optional, details page (NULL = prefer not to say)
  score_speed smallint, score_decorum smallint, score_transparency smallint,
  field text references fields(slug),
  role_id int references roles(id),
  experience experience_level,
  had_take_home boolean, take_home_hours smallint, take_home_paid boolean,
  had_assessment_center boolean, had_trial_day boolean,
  salary_transparency salary_transparency,
  salary_min int,                               -- band lower bound, annual, country currency
  salary_max int,                               -- band upper bound, NULL for the open top band (bounds, not band index → survives config changes)
  salary_source salary_source,
  working_hours working_hours,
  work_mode work_mode,
  body text,
  body_lang lang,                               -- language of the free text
  admin_note text,                              -- optional, never displayed
  status review_status not null default 'draft',
  publish_after timestamptz,                    -- random delay
  sort_key double precision not null default random(), -- random order within a year
  created_at timestamptz not null default now() -- internal only, never displayed
);
-- Note: role must belong to the review's field (enforce via app validation or composite FK).
-- Required fields once submitted:
--   check (status = 'draft' or (outcome_stage is not null
--          and score_overall is not null and applied_year is not null))

create table proofs (
  review_id bigint primary key references reviews(id) on delete cascade,
  dkim_domain text,
  method text not null,              -- 'dkim' | 'manual'
  ciphertext bytea not null,          -- age-encrypted; unreadable by server
  expires_at timestamptz not null
);

create table proof_fingerprints (     -- dedup; outlives proofs and reviews, no link to either
  message_id_hmac bytea primary key
);

create table login_codes (
  email_hmac bytea primary key check (octet_length(email_hmac) = 32),  -- one active code per address; a new request replaces it
  code_hash bytea not null,
  expires_at timestamptz not null,
  attempts smallint not null default 0 check (attempts >= 0)
);

create table login_requests (         -- rate limiting of code requests (§8.1)
  email_hmac bytea not null check (octet_length(email_hmac) = 32),
  requested_at timestamptz not null default now()
);
create index login_requests_email on login_requests (email_hmac, requested_at);

create table company_claims (
  id bigint generated always as identity primary key,
  company_id bigint not null references companies(id),
  account_id bigint not null references accounts(id),
  verified_domain text not null,      -- domain of the address used for the OTP login
  status text not null default 'pending', -- 'pending' | 'approved' | 'revoked'
  created_at timestamptz not null default now()
);

create table company_replies (
  review_id bigint primary key references reviews(id) on delete cascade,
  claim_id bigint not null references company_claims(id),
  body text not null,
  created_at timestamptz not null default now()
);

create table reports (                      -- DSA notices & disputes
  id bigint generated always as identity primary key,
  review_id bigint references reviews(id),
  kind text not null,                       -- 'dsa_notice' | 'company_dispute' | 'other'
  reason text not null,
  contact text,                             -- reporter contact, deleted after resolution
  status text not null default 'open',
  created_at timestamptz not null default now()
);

create table admin_audit (
  id bigint generated always as identity primary key,
  admin_account_id bigint not null references accounts(id),
  action text not null,                     -- verify, reject, remove, approve_company, …
  target text not null,
  comment text,
  created_at timestamptz not null default now()
);

-- Materialized views refreshed by the job actor after publishing:
-- company_stats (per company and per company+country),
-- company_field_stats, field_rankings (per country + field)
```

Search setup:

```sql
create extension if not exists pg_trgm;
create extension if not exists unaccent;
create index companies_name_trgm on companies using gin (name gin_trgm_ops);
```

Example aggregate query (squirrel file):

```sql
-- Average scores per outcome stage, only for groups with >= MIN_GROUP_SIZE reviews.
-- $2 = MIN_GROUP_SIZE from config; never hardcode the threshold in SQL.
select
  outcome_stage,
  count(*)::int as n,
  avg(score_overall)::float as overall,
  avg(score_speed)::float as speed,
  -- enums are ordered by declaration, so percentile_disc gives the median range
  percentile_disc(0.5) within group (order by response_time) as typical_response_time
from reviews
where company_id = $1 and status = 'published'
group by outcome_stage
having count(*) >= $2
```

Review listing order:

```sql
select ... from reviews
where company_id = $1 and status = 'published'
order by applied_year desc, sort_key   -- never by created_at / publish time
```

---

## 8. Key flows

### 8.1 Login (OTP)
1. User enters email → `email_hmac` computed.
2. **Rate limit** code requests per `email_hmac` (e.g. max 3 per 15 min, 10 per day, via `login_requests`); otherwise re-requesting codes would bypass the attempt limit. Same neutral response whether or not the limit was hit or the account exists. Old `login_requests` rows are deleted by the job actor.
3. 6-digit code from `crypto.strong_random_bytes`; store hash, 10 min expiry; replaces any previous code for that address.
4. Send code via email provider (email exists only in memory for this request).
5. Verify: attempt counted atomically (`update … attempts < 5 … returning code_hash`), constant-time compare; on success delete the code, upsert the account and delete the `login-email` cookie.
6. **Session:** random 32-byte token in a signed `session-id` cookie (15 days); the `sessions` table stores only `sha256(token)` (a DB leak does not leak usable sessions; no HMAC key needed, the token has full entropy). Every session lookup checks `expires_at > now()` — cookie `max_age` is only a hint to the browser. Logout deletes the row by token hash; "log out everywhere" deletes by `account_id`.

### 8.2 Review submission & proof
Form flow: see §6.5. Proof handling:
```
multipart upload (size limit, message/rfc822 only) → temp file on tmpfs (RAM only)
  → shellout: python3 scripts/dkim_verify.py <tmp>   → {valid, d_domain, from, date, message_id}
  → company_domains / company_ats_senders lookup → auto-pass or manual queue
  → proof_fingerprints insert (fails on duplicate → reject)
  → shellout: age -r <pubkey> < tmp → proofs.ciphertext
  → delete temp file
  → status: verified → scheduled (publish_after = now() + random 1–4 weeks)
```

Plaintext proofs must never reach persistent disk: the upload temp directory is a **tmpfs** mount in the container (wisp's temp directory points there), and it is cleaned on crash/restart.

### 8.3 Background jobs (`gleam_otp` actor, every ~5 min, idempotent)
- Publish: `scheduled` → `published` when `publish_after < now()`.
- Ghost cutoff (if early-start reviews are supported).
- Refresh materialized stats views after publishing.
- Delete expired proofs, login codes, sessions, old `login_requests` rows and abandoned drafts (never `proof_fingerprints`).
- Upgrade to `grind` only if durable queued jobs with retries become necessary.

### 8.4 Email
- Single module: `Email(to, subject, body)`; the sender is a function in the `Context` (`send_email: fn(Email) -> Result(Nil, Nil)`), so handlers don't know which one runs. Callers map the error into their own error type (e.g. login's `EmailError`).
  - Dev: `email.log_email` logs the email. Tests: a closure that sends it to a `process.Subject`, so tests can receive and inspect it.
- **Production**: `zeptomail` package (request builder) + `gleam_httpc` over HTTPS (certificate-verified; nothing to strip).
  - Status (2026-12): `zeptomail` 2.x doesn't compile against current `gleam_stdlib` (uses removed `result.then`) → removed from dependencies for now. Revisit at roadmap step 4: updated package, an upstream PR, or a small own request builder (it's a single JSON POST).
- **Development**: `gcourier.dev_server()` to capture and view emails locally.
- **Not using gcourier SMTP in production for now**: its STARTTLS is opportunistic (strippable) and uses `mug.DangerouslyDisableVerification` (no certificate check). Possible upstream PR: require STARTTLS, verify certificate + hostname, support implicit TLS (465), return errors instead of `let assert`.
- Rejected options: `gleam_sendgrid` (retired → `sendgriddle`; US provider), `plunk` (marketing platform, contact lists; self-host still needs AWS SES).
- Provider settings: **disable open/click tracking**, sign DPA, shortest log retention, minimal content (no company names in emails — "log in to see your review status").
- Sending domain: configure **SPF, DKIM, DMARC** (start `p=none`, then `p=quarantine`).

---

## 9. Legal considerations — *not legal advice; consult a lawyer familiar with Austrian media law before launch*

### 9.1 Austria first

Operated from Vienna under (probably) a `.at` domain → **Austrian law applies primarily**.

- **Impressum / Offenlegung**: Austrian requirements (E-Commerce-Gesetz §5, Mediengesetz §25) instead of the German Impressum. Exposes operator name/address — consider a legal entity later.
- Review-platform liability and disclosure of reviewer identity have their **own Austrian case law**; the German rulings below don't bind Austrian courts, though similar reasoning is plausible.
- **Salary in job ads**: in Austria, ads must state the minimum salary (Gleichbehandlungsgesetz, since 1 March 2011) and any willingness to pay more → reflected in the salary transparency scale (§2.1.2).
- **GDPR** and **DSA** apply equally in AT and DE (Austrian supervisory authority: Datenschutzbehörde).

### 9.2 German case law (relevant once German companies/reviews are included)

- **Employer review portals** (OLG Hamburg 7 W 11/24 (2024), LG Hamburg 2025, OLG Hamburg 7 U 33/25 (Dec 2025), OLG Zweibrücken (2026)): if a company disputes that a business contact existed, the platform may have to let the company verify the proof or remove the review. Courts differ on whether the reviewer's identity must be disclosed; some accept anonymized proof. → Drives proof retention (§3.3) and the dispute flow (§3.4) regardless of country.

### 9.3 General

- Factual claims are riskier than opinions → favor structured fields.
- **Neutrality**: never sell anything affecting review display/ranking.
- **Privacy policy** (GDPR), naming processors (email provider, hosting).
- **DSA** notice-and-action mechanism for reporting content.
- No naming of individual HR employees.
- Logos: avoid initially; company names for identification are fine.

---

## 10. Open source & privacy

### 10.1 Secrets
- Never committed: `SECRET_KEY_BASE`, `EMAIL_HMAC_KEY`, `DATABASE_URL`, mail API key. `age` private key never on server or in repo.
- `.env` gitignored, `.env.example` with placeholders.
- GitHub secret scanning **with push protection**; optional `gitleaks` pre-commit hook.
- Leaked secret → **rotate**, history rewrite is not enough.

### 10.2 Design assumptions
- Attackers know the code → anonymity must not rely on secret algorithms (Kerckhoffs).
- Keyed HMAC (not plain hashes) for emails and Message-IDs → a DB dump alone reveals nothing.
- Spam/moderation thresholds in config, not code.

### 10.3 Data hygiene
- Only synthetic test data: self-signed DKIM test key, fake domains (`example.test`), fake companies.
- No DB dumps/backups inside the project directory.
- No PII in logs (emails, IPs, bodies, filenames); short log retention.

### 10.4 Channels
- Issue template warning against posting personal data.
- `SECURITY.md` + GitHub private vulnerability reporting.
- Disputes, takedowns, legal notices, GDPR requests → private channel on the site, never GitHub issues.

### 10.5 Supply chain & CI
- Careful review of PRs touching auth, upload, hashing, logging.
- No production secrets in CI; no `pull_request_target` with secrets; no printing env in logs.
- Deploy only from own machine or a protected GitHub environment.
- Commit `manifest.toml`; Dependabot alerts on.

### 10.6 Other
- Commit with GitHub `noreply` email.
- License: **AGPL-3.0** (forks running as a service must publish changes).
- Show deployed commit hash in the footer; publish a plain-language explanation of anonymity (section of `/so-funktionierts`).

---

## 11. Stack summary

| Layer | Choice |
|---|---|
| Language/runtime | Gleam on BEAM (server); Gleam → JS only if a client component is added |
| HTTP | `mist`, `wisp` (v2, includes `wisp/wisp_mist`) |
| Views | `lustre` server-rendered; optional `lustre` client component(s) for the review form later |
| Build | plain CSS served from `priv/static` (classless base stylesheet + own `style.css`), **all assets self-hosted**: no CDNs or third-party fonts, since every external request leaks the visitor's IP (cf. LG München, Google Fonts, 2022); `lustre_dev_tools` only if a client component is added |
| Database | PostgreSQL (+ `pg_trgm`, `unaccent`, materialized views), `pog`, `squirrel`, `cigogne` |
| Content pages | Markdown via `mork` + `mork_to_lustre`, rendered at startup |
| i18n | own `i18n` module (DE/EN), no package needed |
| Countries | own `country_config` module (AT at launch) |
| Crypto | `gleam_crypto` (HMAC, random); `age` CLI (proofs, backups) |
| DKIM | `dkimpy` via `shellout` |
| Email | `zeptomail` + `gleam_httpc` (prod), `gcourier` dev server (dev) |
| Jobs | `gleam_otp` actor (later maybe `grind`) |
| Config | `envoy` |
| Utils | `gleam_json`, `gleam_time`, `simplifile` |
| Tests | `gleeunit`, `birdie` (view snapshots), `wisp/simulate`, `lustre/dev/query`; DB tests against a separate `app_test` database (`just test-db`), each test inside a transaction that is always rolled back (`test_db.with_db`) |
| Ops | Docker, Caddy, Hetzner (EU), restic/rclone backups |

### 11.1 Configuration (env vars)
`DATABASE_URL`, `TEST_DATABASE_URL` (tests only, defaults to the local `app_test`), `SECRET_KEY_BASE`, `EMAIL_HMAC_KEY`, `PROOF_AGE_RECIPIENT`, `MAIL_API_KEY`, `MAIL_FROM`, `PUBLIC_URL`, `MIN_GROUP_SIZE`, `PUBLISH_DELAY_DAYS_MIN`, `PUBLISH_DELAY_DAYS_MAX`, `MAIL_MODE` (dev/prod), `ADMIN_EMAIL_HMACS`, `ADMIN_PORT` (default 8001, bound to 127.0.0.1), `DEFAULT_COUNTRY` (AT), `ENABLED_COUNTRIES` (AT)

---

## 12. Testing

- `gleeunit` unit tests (pure `domain/` validation, country config, HMAC/OTP logic).
- `wisp/testing` for route tests without a running server.
- Views: **snapshot tests with `birdie`** on `element.to_readable_string` (layout, each page, both languages); snapshots committed in `test/birdie_snapshots/`, reviewed with `just snap`.
- Critical view rules as **explicit assertions** with `lustre/dev/query` (e.g. "no numbers below min group size", "no posted-on date"), since snapshots get accepted too easily.
- Views get no volatile data directly (current time, random values, commit hash): passed in via `Context`/parameters, fixed in tests.
- DB tests against docker-compose Postgres inside rolled-back transactions.
- DKIM fixtures signed with a test key.

---

## 13. Deployment & operations

- **Dockerfile** (multi-stage): build with `gleam export erlang-shipment`; runtime image with Erlang, `python3` + `dkimpy`, `age`. Upload temp directory mounted as `tmpfs` (§8.2).
- **Host**: single small Hetzner VPS, Docker Compose (`app`, `postgres`, `caddy`); Caddy handles TLS automatically and proxies only the public port. The admin port is bound to localhost and reached via SSH tunnel.
- **Migrations**: cigogne on startup or as a deploy step.
- **Backups**: nightly `pg_dump` → `age` (separate key from proofs) → off-site (Storage Box / object storage) via restic/rclone. Test restores.
- **Deploy**: build image → GHCR → `docker compose pull && docker compose up -d`.

### Dev workflow
```sh
docker compose up -d postgres
gleam run -m cigogne up && gleam run -m squirrel
gleam run
```
Wrap in a `justfile`/`Makefile`: `dev`, `sql`, `migrate`, `test`, `build`.

---

## 14. Roadmap

Ordered as thin end-to-end slices (walking skeleton) rather than layers: something runs in the browser from the start, and each library is learned when it is first needed. Tables from §7 are added as migrations when a step needs them, not all up front.

0. **Setup**: justfile, Postgres via docker-compose, "Hello" page served by wisp + mist.
1. **Pure domain**: review types, buckets, outcome stages, salary transparency, `country_config`, validation — tested with gleeunit, no web or DB code.
2. **Layout & static pages**: server-rendered Lustre views, `layout.page`, i18n module (DE/EN), routing with `/en/`, content pages.
   - **2.7 Base styling** (scheduled after 3.4, before search): a self-hosted *classless* stylesheet (Pico CSS classless or Simple.css) in `priv/static/` so semantic HTML looks decent, with the own `style.css` as a thin layer on top. A real design pass (colours, typography, logo, CSS variables) follows before the user tests in step 9.
3. **First DB slice**: cigogne migrations for `companies`, `company_domains`, `fields`, `roles`; squirrel; company page and home/field lists with real data; search (`pg_trgm`, `unaccent`).
4. **Login**: OTP with hashed emails, rate limiting, signed sessions, `email` module with gcourier dev server; minimal account view.
5. **Review form**: `reviews` table; server-rendered POST-redirect-GET forms (basic 3 steps, then "add details"), validation reusing step 1.
6. **Proof upload**: multipart upload, `dkim_verify.py`, ATS sender matching, fingerprints, `age` encryption, manual fallback.
7. **Aggregation**: materialized views, stage breakdown, rankings, min group size, adaptive granularity, job actor (publish delay, cleanup); sitemap.
8. **Admin**: admin listener + SSH tunnel; verification queue, approvals, reports, dispute flow, audit log; proof auto-expiry.
9. **Legal & launch**: Impressum/Offenlegung, Datenschutz, DSA reporting; consultation with an Austrian media-law lawyer; user testing in Vienna (Austria only), then launch in one niche to reach meaningful review density.

Development currently happens on Windows: external commands (`python3`/`py`, `age`) must be configurable; moving to WSL is an option before step 6.

---

## 15. Open questions

- Exact proof retention period (12 vs 24 months) — confirm with lawyer.
- Exact area/field/role lists (based on AMS levels, §2.1.2); gender-inclusive role names in German ("LKW-Fahrer:in").
- Organisation type (university, NGO, start-up, corporation, gastronomy, …) as a company attribute: hiring processes may differ more by organisation type than by field. Would be a filter/breakdown dimension, not a per-field rule.
- Final salary band boundaries for AT (10k steps proposed); input as monthly × 14 or annual.
- Whether to switch to half-years if mid-year process changes should be visible.
- Length of the recency window for headline scores (2 vs 3 years).
- Whether to support "start review now, confirm ghosting later".
- Exact minimum group size (3 vs 5).
- Company profile claiming: details beyond domain-email OTP (§2.3), e.g. multiple representatives, revocation when staff leave.
- Eventual migration of email to SMTP if gcourier TLS is fixed upstream.
- Review form: stay with server-rendered forms or add a Lustre client component (leaning SSR).
- When to enable further countries (DE likely next; CH only with someone who knows the market).
- Domain: `.at` (planned: `stell-mich-nicht-so-an.at`) vs. additionally `.de`; availability and trademark check for the name pending.
- Funding (see §16).
- German tagline (§16.0): current "Verifizierte Bewertungen von Bewerbungsprozessen" sounds clunky; find a better one.

---

## 16. Name, domain, costs & funding

### 16.0 Name & branding

**Name: "Stell mich nicht so an!"** — a play on *"Stell dich nicht so an"* ("don't make such a fuss") and *"stell mich an"* ("hire me"): the applicant talking back. Understood in both Austria and Germany.

- **Tagline** directly under the logo to signal seriousness (the name gets attention, the tagline builds credibility with HR):
  - DE: *"Verifizierte Bewertungen von Bewerbungsprozessen"*
  - EN: *"Honest, verified reviews of how companies treat applicants"*
- **No English name** — the pun doesn't translate. One brand for both languages; `/en/` pages keep the German name and logo with the English tagline (like "willhaben" or "Kununu"). Possible English marketing name only if the site grows internationally (ideas: *Don't Ghost Me* / `dontghost.me`, *Hire Me Properly*).
- Short "About the name" explanation on the about/how-it-works page (some may first read it as a typo of "Stell *dich*…").

### 16.1 Domain

- **Main domain (planned): `stell-mich-nicht-so-an.at`**; also register **`stellmichnichtsoan.at`** (without hyphens) and redirect it to the main domain — people will type both, and hyphens are awkward to say aloud.
- Before committing: check availability at nic.at and search trademark registers (Austrian Patent Office, EUIPO) for similar names in job-related services.
- **`.at`** signals "aimed at Austria" to search engines — ideal for the Vienna pilot; can still rank in Germany, somewhat weaker.
- Moving domains later works with permanent (301) redirects but costs ranking temporarily. If DACH-wide is the long-term goal, registering the `.de` too (redirecting to the main domain) is cheap protection for the name.

### 16.2 Running costs (rough)
- Domain: a few euros per year each.
- Small Hetzner VPS: a few euros per month (+ Storage Box for backups).
- Transactional email: negligible at expected volume.
- **LLM subscription**: likely needed, roughly in the range of a monthly chat/coding subscription (check current pricing). **Development only**: coding assistance, reviews of code, docs and translations (DE/EN content pages, UI strings). No user data is processed by an LLM.
- Main costs: own time and a lawyer consultation.

### 16.3 Funding options
- **netidee** (Internet Stiftung, the foundation behind the `.at` registry): funds open-source projects that contribute to the internet in Austria; results must be published openly. Call 21 (2026) had €300k total, submissions until 7 July 2026 → next call likely spring 2027. Funded projects publish quarterly progress blogs and document costs.
- **AK Wien Digifonds** (Arbeiterkammer Vienna): funds digitalisation projects from the employees' perspective — strong thematic fit; also a potential partner (legal expertise, publicity, credibility). Structure was recently reorganised → check current calls (digifonds@akwien.at).
- **Prototype Fund** (Germany): open-source funding, but aimed at people based in Germany.
- A working prototype from the Vienna user testing strengthens any application.

---

## References

- Lustre announcements: https://lustre.hexdocs.pm/announcements.html
- Wisp: https://wisp.hexdocs.pm/
- pog: https://pog.hexdocs.pm/
- squirrel: https://hexdocs.pm/squirrel/
- cigogne: https://cigogne.hexdocs.pm/
- zeptomail (Gleam): https://hexdocs.pm/zeptomail
- gcourier: https://gcourier.hexdocs.pm/
- OLG Hamburg 7 W 11/24 overview: https://dejure.org/dienste/vernetzung/rechtsprechung?Text=7+W+11%2F24
- OLG Hamburg 7 U 33/25: https://dejure.org/dienste/vernetzung/rechtsprechung?Text=7+U+33%2F25
- WKO — minimum salary in Austrian job ads: https://www.wko.at/oe/einstellen/angabe-mindestentgelts-stelleninserat
- netidee: https://www.netidee.at/
- AK Wien Digifonds: https://wien.arbeiterkammer.at/digifonds