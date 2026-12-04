# TailorBook: SEO / AEO / GEO / AIO master plan

Plan only. Nothing in this file has been implemented yet. It is written so a later session (or a developer) can execute it phase by phase without re-auditing.

- **Site:** `site/` in this repo (Next.js 16, App Router, `output: 'export'`, static files in `site/out/`).
- **Product:** TailorBook, an Android app for tailor shops, listed on Google Play as **Assan Tailor** (`com.goftech.Assan_Tailor`), made by **GOFTECH Solutions**.
- **Decided 30 Oct 2026:** the site uses the Play Store name **Assan Tailor** everywhere (the in-app title "TailorBook" is only an `alternateName`). Domain: `https://assantailor.goftechsolutions.com/`. T1 and S5 are resolved.
- **Goal:** make TailorBook the page that Google, Bing and AI assistants (ChatGPT, Gemini, Perplexity, Copilot, Google AI Overviews) find, trust and cite when someone in Pakistan asks for a tailor shop app, a darzi app, or a way to keep measurements and orders digitally.

---

## 0. Ground rules

1. **Only claim what the app does.** Every feature, number and price on the site must be traceable to the Flutter code, the Play listing or the owner. Keep a fact sheet (§9) and check copy against it.
2. **No black-hat.** No keyword stuffing, hidden text, doorway pages, fake reviews, fake ratings, fake user counts, fake "as seen in" logos, invented testimonials or invented statistics.
3. **No invented data in structured data.** No `aggregateRating` until real Play Store ratings exist, and then only matching them. No `review` markup from made-up people.
4. **Same facts everywhere.** Name, maker, email, Play link and prices must match across the site, JSON-LD, `llms.txt`, the Play listing and GOFTECH's own site.
5. **Users first.** Every page has to be useful to a real tailor. If a page only exists for a keyword, it does not ship.
6. **No em-dashes in new site copy** (house style already used on the page).
7. Every change ends with: build, check at 1366 / 390 / 360 / 320 widths, check light and dark, then deploy.

---

## 1. What the business is (so the strategy targets the right searches)

| Item | Value | Source |
|---|---|---|
| Product | Tailor shop management app: customers, measurements, stitching orders, advance/balance, PDF invoices, WhatsApp sharing, analytics | Flutter code under `lib/view/screen/` |
| Platform | Android only (Google Play). No iPhone app yet. | Play listing, `site/src/data/site.ts` FAQ |
| Languages | English and Urdu (full RTL, Nastaliq) | `lib/l10n/app_en.arb`, `app_ur.arb` |
| Garments with ready-made measurement fields | Men: Kurta, Shalwar Kameez, Pant, Coat, Waistcoat, Sherwani. Women: Shirt / Kameez, Trouser, Lehenga, Blouse, Maxi, Abaya. Kids: Kurta, Pant, Frock, Shirt | `new_client_screen.dart` |
| Pricing model | All features on every plan; plans differ only by customer limit: Free 25, Basic 50, Standard 100, Premium 200 | `core/constant/plan_limits.dart` |
| Prices | Rs 0 / 500 / 1,000 / 2,000 per month, **placeholders from `scripts/seed.js`, not confirmed** | OWNER must confirm |
| Payment | Pay outside the app, upload a receipt photo, admin approves | `upload_subscription_prove_screen.dart` |
| Data | Firebase (Firestore) cloud account, email + password, email verification | `auth_services.dart` |
| Maker | GOFTECH Solutions, info@goftechsolutions.com, goftechsolutions.com | `core/constant/app_branding.dart` |
| Market | Pakistan, nationwide. Software, not a local shop: **no local/map SEO** for a street address | business model |

**Who searches:**
- Tailor and darzi shop owners (gents and ladies tailors), boutiques, dress designers, stitching units, alteration and embroidery shops.
- Often on a phone, often searching in **Roman Urdu or Urdu**, sometimes in English.
- Typical intents:
  - Find an app: "tailor app", "darzi app", "tailor shop management app".
  - Solve a problem: "measurement diary app", "naap likhne wali app", "tailor bill format".
  - Learn: "shalwar kameez measurement chart", "how to take kurta measurements".

---

## 2. Where we are now (baseline, 2026-10-30)

What already exists on the landing page (`site/src/app/page.tsx`, `layout.tsx`):

- **Rendering:** one static page; all content is in the HTML at build time, so crawlers and AI bots see everything without JavaScript.
- **Head tags:** `<title>` (64 chars), meta description (~150 chars), `lang="en"`, `theme-color`, and a canonical via `metadataBase` + `alternates.canonical`.
- **Social tags:** Open Graph and Twitter tags exist, **but there is no `og:image`**, so shares on WhatsApp, Facebook and X show no picture.
- **Structured data:**
  - `Organization` (GOFTECH) in the layout.
  - `MobileApplication` with `offers` price 0 PKR and `FAQPage` (7 Q&As) in the page.
- **Headings:** one H1, H2 per section, H3 inside sections.
- **Performance:**
  - Self-hosted fonts via `next/font`: Outfit variable 32 KB, Urdu subset 87 KB, icon subset 2 KB.
  - Screenshots are 640 px WebP (29-50 KB each), illustrations are 800 px WebP (~37 KB each).
  - Width and height are set on every image, so there is no layout shift.
- **Accessibility:** alt text on screenshots, visible focus styles, reduced-motion handling, AA contrast on buttons.
- **Copy:** honest; every claim was checked against the app code.

---

## 3. Gaps found

### 3.1 Technical

| # | Gap | Impact |
|---|---|---|
| T1 | `BASE` in `site/src/data/site.ts` is a **placeholder** (`tailorbook.goftechsolutions.com`). Canonical, OG URL and JSON-LD all use it. Deploying on another domain would point search engines at the wrong host. | Critical |
| T2 | No `robots.txt` | High |
| T3 | No `sitemap.xml` | High |
| T4 | No `og:image` (1200x630) and no `twitter:image` | High (social CTR, WhatsApp previews matter a lot in Pakistan) |
| T5 | No **privacy policy** page and no **delete-account** page. Google Play requires both URLs for the listing; they are also trust signals. | High |
| T6 | No custom `404` page with links back. Next's default is used. | Low |
| T7 | No `llms.txt` / `llms-full.txt` for AI crawlers | Medium (AIO) |
| T8 | No IndexNow key or ping (Bing, Yandex, and through Bing, ChatGPT search and Copilot) | Medium |
| T9 | `favicon.ico` was generated but is not wired into metadata (only `icon.png`). There are no 512 px or maskable icons and no `manifest.webmanifest`. | Low |
| T10 | Hosting headers are not defined yet (cache-control for `/_next/static` and fonts, gzip/brotli, HTTPS redirect, `www` → apex). Needs an `.htaccess` for Hostinger. | Medium |
| T11 | Urdu font subset is 87 KB and is not preloaded. It is used above the fold in the hero. | Low |
| T12 | No Search Console or Bing Webmaster verification yet | High (no measurement without it) |

### 3.2 Structured data / entity

| # | Gap |
|---|---|
| S1 | The `Organization` node has no `logo`, `sameAs` (GOFTECH socials, Play developer page), `contactPoint` or `address`. |
| S2 | `MobileApplication` is missing `image`, `screenshot` (the 8 WebP), `description`, `featureList`, `softwareRequirements` (Android version), `publisher` link to the Organization `@id`, `downloadUrl`, `countriesSupported: PK` and `availableLanguage`. |
| S3 | No `WebSite` node and no `WebPage` node with `about` → app, `primaryImageOfPage` and `dateModified`. |
| S4 | `offers` lists only the free tier. Add an `AggregateOffer` (lowPrice 0, highPrice from the confirmed price list, PKR) **only after prices are confirmed**. |
| S5 | The entity name is split between "TailorBook" and "Assan Tailor". Add `alternateName: ["Assan Tailor", "TailorBook app", "Assan Tailor app"]` everywhere and state the relationship plainly in copy (already done in the FAQ). |
| S6 | No `HowTo`-style content (good for AEO on measurement questions). Use visible step lists; `HowTo` rich results are deprecated, so the markup is optional. |

### 3.3 Content and keyword coverage

The site is one page and covers only "tailor shop app" broadly. Missing:

- **Feature pages:** measurements, orders, invoices/bills, Urdu app, analytics. Each one is its own search intent.
- **Audience pages:** ladies tailor / boutique, gents tailor, dress designers.
- **Urdu and Roman Urdu content.** Many tailors search in Urdu script or Roman Urdu, and competition there is low.
- **Educational content** that earns links and AI citations:
  - Measurement guides per garment.
  - Bill and receipt formats.
  - Rate-list templates.
  - "How to digitise a tailor shop".
- **Comparison content:** TailorBook vs paper register, vs Excel, vs WhatsApp notes.
- **Pricing page** with a full plan table and FAQs. It is a strong commercial intent query ("tailor app price Pakistan").

### 3.4 E-E-A-T / trust

| # | Gap |
|---|---|
| E1 | No About page: who GOFTECH is, why TailorBook was built, contact details. |
| E2 | No real customer proof. **Do not invent it.** Collect real quotes with permission from shops using the app (name, shop, city), plus the Play rating once there are enough real reviews. |
| E3 | No Security & data page: Firebase, email verification, who can see the data, how to delete it. |
| E4 | No "last updated" dates on content pages. |
| E5 | No author or reviewer on guides. Guides should name the person who wrote them and, ideally, a practising tailor who reviewed the measurements. |
| E6 | No contact page and no phone/WhatsApp contact (OWNER decides whether to publish a support number). |

### 3.5 AEO / GEO / AIO (answer engines and AI search)

| # | Gap |
|---|---|
| A1 | No short, quotable definition paragraph near the top ("TailorBook is a ... app for ... that ..."). The FAQ has one, but it is lower on the page. |
| A2 | No "at a glance" fact block (platform, languages, price, limits, maker, data storage), which LLMs extract readily. |
| A3 | No `llms.txt` (see T7). |
| A4 | Few entity-rich, self-contained answers to the questions people actually type into ChatGPT ("best app for tailors in Pakistan", "how to keep customer measurements on phone", "tailor billing app with WhatsApp"). |
| A5 | No consistent, crawlable mentions on third-party sites (GOFTECH site, directories, YouTube demo). AI engines lean heavily on third-party corroboration. |
| A6 | No baseline of what AI assistants currently say about "tailor app Pakistan". Measure that before and after (§7). |

### 3.6 Off-site / app store

- The Play listing title is "Assan Tailor" while the site says TailorBook. Keep both names, link both ways, and use the same short description.
- The Play listing should link to the website (Developer contact → Website).
- `store_assets/tailorbook_demo.mp4` exists. Upload it to YouTube, embed it on the site with a `VideoObject`, and use it as the Play promo video.
- goftechsolutions.com should have a product page linking to the TailorBook site. This is the strongest early backlink and entity signal.

---

## 4. Keyword and topic map (to validate in Phase 0)

Volumes are **not** known yet. Validate with Google Keyword Planner or Semrush and with Play Store autocomplete before writing pages. The groups below show intent only.

| Cluster | Example queries (EN / Roman Urdu / Urdu) | Target page |
|---|---|---|
| Core app | tailor app, tailor shop management app, tailoring software Pakistan, darzi app, darzi ki app, ٹیلر ایپ, درزی ایپ | `/` |
| Measurements | measurement app for tailors, naap wali app, customer measurement book app, ناپ لکھنے والی ایپ | `/features/measurements/` |
| Orders | stitching order management, tailor order book app, order register app | `/features/orders/` |
| Bills | tailor bill app, tailor invoice maker, tailor receipt WhatsApp, darzi bill format | `/features/invoices/` |
| Urdu | Urdu tailor app, Urdu mein tailor app | `/ur/` (Urdu landing) |
| Audience | boutique management app, ladies tailor app, dress designer app | `/for/boutiques/`, `/for/ladies-tailors/` |
| Price | tailor app price, free tailor app | `/pricing/` |
| Guides | shalwar kameez measurement chart, kurta measurement guide, sherwani measurements, how to take lehenga measurements, tailor rate list, how to start a tailor shop | `/guides/...` |
| Comparison | tailor register vs app, excel for tailor shop | `/guides/...` |

Rules:
- One primary intent per URL.
- No two pages target the same query.
- Write a title, H1 and first paragraph that plainly answer that intent.

---

## 5. Prioritised implementation plan

### Phase 0: Research (half a day)
Status (30 Oct 2026):
- Items 2 and 3 are done. See `KEYWORDS.md` and `COMPETITORS.md`; `KEYWORDS.md` §2 revises §4 and Phase 3.
- Item 4 is a template in `AI_BASELINE.md`, waiting for the OWNER to run it.
- Item 1 and the brand-name decision (`KEYWORDS.md` §3) are open with the OWNER.

1. Confirm the domain (T1) and prices (§1) with the OWNER.
2. Keyword validation for §4. Pull Play Store autocomplete for "tailor", "darzi" and "boutique".
3. Competitor scan: list the apps and sites that rank today for the core queries and that AI assistants name. Record their positioning, price and gaps in `docs/seo/COMPETITORS.md`. **Do not guess; record what is actually observed.**
4. AI baseline (§7): run the prompt set and save the answers.

### Phase 1: Technical and entity foundation (highest impact, low effort)
1. Set the real `BASE` domain (T1).
2. `robots.txt` that allows all crawlers, including GPTBot, ClaudeBot, PerplexityBot, Google-Extended and CCBot (OWNER may choose to block AI training bots; default is allow for visibility), and points to the sitemap. Use the Next.js `app/robots.ts` file convention, which works with static export.
3. `app/sitemap.ts` covering every page, with `lastModified`.
4. OG image 1200x630: brand blue, app icon, headline, two phone screenshots. Generate it with the existing headless-Chrome method (`store_assets/web_screens` style) and add it to metadata as `openGraph.images` and `twitter.images`.
5. Expand JSON-LD (S1-S3, S5): a single `@graph` containing:
   - `Organization` (logo, sameAs, contactPoint)
   - `WebSite`
   - `WebPage`
   - `MobileApplication` (screenshots, featureList, availableLanguage, operatingSystem, publisher, downloadUrl, offers)
   - `FAQPage`

   Validate with the Rich Results Test and the Schema.org validator.
6. Hostinger `.htaccess` (T10):
   - HTTPS redirect and canonical host.
   - Long cache on `/_next/static/*`, `/fonts/*` and `/screenshots/*`.
   - Short cache on HTML.
   - Compression.
   - Custom 404.
7. Custom 404 page (T6). Manifest, favicon and maskable icon (T9).
8. Search Console and Bing Webmaster verification. Submit the sitemap. Set up an IndexNow key and ping on deploy (T8, T12).

### Phase 2: Trust pages (E-E-A-T)
1. `/privacy/`: written from what the app actually stores (Firebase Auth email, shop profile, customers, measurements, orders, receipt images in Firebase Storage, shop logo as a local file). **OWNER legal review.**
2. `/delete-account/`: how to delete from inside the app (Profile → Delete Account exists) and by email.
3. `/about/`: GOFTECH, why TailorBook, who it is for, contact.
4. `/security/`: where data lives, email verification, who can see what, backups. Keep it to true statements only.
5. Footer links to all four; link the Play listing to privacy and delete-account.

### Phase 3: Feature and audience pages (cover missing intents)
Status (30 Oct 2026): done.
- Built `/features/measurements/`, `/features/orders/`, `/features/invoices/`, `/features/urdu/` and `/pricing/`. Content is in `site/src/data/features.ts`; the shared shell is `site/src/components/FeaturePage.tsx`.
- Each page has BreadcrumbList and FAQPage markup.
- Added a new Urdu screenshot, `mobile-dashboard-ur`.
- No `/for/*` pages, per `KEYWORDS.md` §2.
- Facts were re-checked against `lib/`. The site does not claim offline use, reminders/notifications, direct printing or custom fields.

Each page gets:
- Its own screenshot (re-use or render new ones with `store_assets/web_screens`).
- An answer-first intro of 40-60 words.
- "How it works" steps.
- 3-5 FAQs with `FAQPage` markup.
- Internal links to `/`, `/pricing/` and related guides.
- One CTA (Google Play).

Pages:
- `/features/measurements/`, with the full garment list and the actual field names per garment from the app.
- `/features/orders/`: Pending → Ready → Completed, urgent flag, delivery date, search and filters.
- `/features/invoices/`: PDF invoice, WhatsApp share, advance and balance, shop logo.
- `/features/urdu/`: full Urdu UI, RTL. Show an Urdu screenshot (render the screens with the Urdu locale).
- `/pricing/`: full plan table, how payment works, FAQs.
- `/for/boutiques/` and `/for/ladies-tailors/`, only if keyword research shows demand.

### Phase 4: Urdu site section (low competition, high fit)
1. `/ur/`: an Urdu landing page, properly translated (not machine-only), with `lang="ur"`, `dir="rtl"` and the Nastaliq font.
2. `hreflang` pairs: `en-PK` ↔ `ur-PK`, plus `x-default`.
3. Urdu versions of the top 2-3 feature pages and guides once the English ones exist.
4. **OWNER or a native speaker reviews every Urdu page before publishing.**

### Phase 5: Guides hub (AEO/GEO core: what AI engines cite)
`/guides/` hub plus 8-10 evergreen guides. Each guide has:
- Answer-first summary.
- Numbered steps.
- A measurement table (the app's field names in inches).
- Clear "last updated" date and author.
- Reviewer: a practising tailor if possible.
- Original diagrams or rendered app screenshots.

Candidate topics (finalise after Phase 0):
1. Shalwar kameez measurement guide (men), using the app's 15 fields.
2. Kurta measurement guide.
3. Ladies shirt / kameez and trouser measurement guide.
4. Sherwani and waistcoat measurements.
5. Lehenga and blouse measurements.
6. Tailor bill / receipt format (with a free printable template) and how to send it on WhatsApp.
7. Tailor shop rate list template (blank; **no invented market prices**).
8. How to move from a paper measurement register to an app.
9. How to start a tailor shop in Pakistan: a checklist. Write it carefully; make no legal or financial claims without sources.
10. Register vs Excel vs app for a tailor shop: an honest comparison.

### Phase 6: AI-specific optimisation (AIO)
1. "TailorBook at a glance" fact block on `/`: platform, languages, price, limits, maker, data storage, Play name (A2).
2. A 1-2 sentence definition directly under the H1 area or straight after the hero (A1).
3. `public/llms.txt` (summary, key facts, links to every page) and `llms-full.txt` (all page text as Markdown), generated at build time (A3).
4. Make every FAQ answer self-contained: repeat the product name and do not depend on surrounding text.
5. Keep facts identical across the site, Play listing, GOFTECH site and `llms.txt` (§0.4).

### Phase 7: Off-site authority (OWNER does it; I prepare the copy)
1. goftechsolutions.com product page for TailorBook, linking to the site and Play.
2. YouTube: upload `tailorbook_demo.mp4` with a keyword-aware title and description (English plus Urdu), embed it on `/` with `VideoObject`, and use it in the Play listing.
3. Play listing:
   - Add the website URL.
   - Align the short description.
   - Add Urdu localized listing text.
   - Use the rendered screenshots.
4. Facebook page and groups for tailors and boutiques in Pakistan. Share genuinely useful guides; do not spam.
5. Ask happy shops for honest Play reviews. **No incentivised or fake reviews.**
6. Pakistani business/app directories and "best apps for small business" roundups. Pitch only with true facts.

### Phase 8: Ongoing
- Monthly: Search Console queries → new FAQ entries and guide updates.
- Monthly: re-run the AI prompt set (§7) and log changes.
- After each app release: update screenshots (`node render.js`), the feature pages, `dateModified` and `llms.txt`.

---

## 6. What I need from the OWNER

1. **Final domain** for the site (T1).
2. **Real plan prices** (or confirm 0 / 500 / 1,000 / 2,000 PKR per month).
3. Approval of the **privacy policy** and **delete-account** wording.
4. Search Console and Bing Webmaster access (or add me as a user), and hosting access for `.htaccess` and deploy.
5. GOFTECH social profile URLs for `sameAs` (only real ones).
6. Whether to publish a support phone or WhatsApp number.
7. Real customer quotes with written permission (optional, valuable).
8. A tailor who can review the measurement guides (name may be credited).
9. Urdu reviewer for `/ur/` pages.
10. Decision on allowing or blocking AI training crawlers in `robots.txt` (default: allow).

---

## 7. Measurement

- **Google Search Console:** impressions, clicks and average position for each cluster in §4, plus indexing coverage.
- **Bing Webmaster:** same; Bing also feeds ChatGPT search and Copilot.
- **Play Console:** store listing visitors from the web (UTM on site links: `utm_source=website`) and installs.
- **AI visibility baseline and monthly check.** Run the same prompts in ChatGPT, Gemini, Perplexity, Copilot and Google AI Overviews and record whether TailorBook or Assan Tailor is mentioned, what is said, and which source is cited:
  1. "best app for tailor shop in Pakistan"
  2. "darzi ke liye koi app batao"
  3. "app to save customer measurements for tailors"
  4. "tailor billing app with WhatsApp invoice"
  5. "Urdu tailor shop app"
  6. "shalwar kameez measurement chart"
  7. "what is Assan Tailor app"
  8. "TailorBook app"
- **Core Web Vitals:** PageSpeed Insights on mobile for `/` and every new template. Targets: LCP < 2.5 s, CLS < 0.1, INP < 200 ms.

---

## 8. Quality checklist (run on every page before deploy)

- [ ] One H1. Title ≤ 60 characters, description 140-160 characters, both unique and matching the page intent.
- [ ] Answer-first intro; the product name appears in the first paragraph.
- [ ] Every claim is checked against the fact sheet (§9) or the app code.
- [ ] Canonical, OG image and JSON-LD validate with no errors.
- [ ] Internal links: at least 2 in and 2 out, with descriptive anchors.
- [ ] Images are WebP with width/height set and real alt text; only the LCP image is eager.
- [ ] No em-dashes, no stuffing, no invented numbers.
- [ ] Checked at 1366x600 (hero fits), 390, 360 and 320 (no horizontal scroll), in light and dark.
- [ ] Urdu pages use `lang="ur" dir="rtl"`, the Nastaliq font and a native-speaker review.
- [ ] `sitemap.xml` and `llms.txt` regenerated, IndexNow pinged after deploy.

---

## 9. Fact sheet to create (`docs/seo/FACT_SHEET.md`, Phase 1)

A single source of truth for copy and schema. Each fact links to the code or document that proves it:
- Features
- Garment and field lists
- Plan limits and prices
- Payment flow
- Languages
- Platform
- Data storage
- Maker
- Contact
- Play name and ID

Anything not in the fact sheet does not go on the site.

---

## 10. Execution order summary

1. Phase 0: domain and prices confirmed, keywords validated, competitors listed, AI baseline recorded.
2. Phase 1: robots, sitemap, OG image, full JSON-LD, `.htaccess`, 404, Search Console/Bing, IndexNow.
3. Phase 2: privacy, delete-account, about, security.
4. Phase 6 items 1-3: at-a-glance block, definition and `llms.txt`, done alongside Phase 1 because they are cheap.
5. Phase 3: feature pages and pricing.
6. Phase 5: guides hub, first 3 guides (shalwar kameez, kurta, bill format).
7. Phase 4: Urdu section.
8. Phase 7 off-site, in parallel from week 2 (OWNER).
9. Phase 8 ongoing.
