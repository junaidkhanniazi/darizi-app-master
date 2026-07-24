# TailorBook — Product Demo Video Kit

> ⚠️ **Scope note:** This is a *production-ready script + storyboard + brand kit*
> derived **only** from what exists in this codebase. It is NOT a rendered MP4 —
> no video-generation tool is available in this environment. Feed this document
> (with the real screenshots in `store_assets/`) into any AI video tool
> (Runway, Pika, CapCut, Canva, Veo, InVideo…) or hand it to an editor to
> produce the final video. Every screen, feature, color and asset below is real
> and verified against the project. Nothing is invented.

---

## 1. Verified brand kit (use these exactly)

**App identity**
- Display name: **TailorBook**  (store title: *Assan Tailor – Shop Manager*)
- Android applicationId: `com.goftech.Assan_Tailor`
- Default tagline: **“Professional Stitching Services”** (per-shop editable)
- Maker footer (invoices): *GOFTECH Solutions · www.goftechsolutions.com*

**Colors** (`lib/core/assets/colors/color_assets.dart`)
| Role | Hex |
|---|---|
| Primary (brand) | `#1A73E8` |
| Primary dark | `#1558B0` |
| Primary light | `#2196F3` |
| Primary surface (tint) | `#E8F1FE` |
| Scaffold background | `#F7F8FC` |
| Surface / card | `#FFFFFF` / `#F8F4F4` |
| Text | `#1F1F1F` |  Subtitle `#6B7280` · Muted `#9CA3AF` |
| Success / paid | `#34D399` (dark `#1D9E75`) |
| Warning / due | `#E65100` |
| Error / past due | `#EF4444` |
| Analytics violet | `#8B5CF6` |
| WhatsApp action | `#25D366` |
| Adaptive icon bg | `#1457C0` |

Order-status palette: Pending `#2196F3` · Ready `#9C27B0` · Completed `#34D399`.

**Typography** (`app_text_styles.dart`, locale-aware)
- English: **Inter** (Google Fonts) — Title 20/bold, Heading 16/w600, Body 14, Caption 12.
- Urdu: **Noto Nastaliq Urdu** (bundled TTF) with full **RTL**.

**Assets already in the project**
- `assets/images/logo.png`, `app_icon.png`, `app_icon_foreground.png`
- `assets/fonts/NotoNastaliqUrdu-Regular.ttf`, `-Bold.ttf`
- Marketing frames (real UI mockups): `store_assets/feature_graphic_1024x500.png`,
  `store_assets/play_store/01_orders … 07_plans.png` — **use these as scene frames.**

**Motion vocabulary that matches the app** (don't over-animate):
- Shimmer skeletons on load (`shimmer` package), subtle button press scale
  (`AnimatedContainer`), `fl_chart` bar/line charts, tab switches. No 3D, no Lottie.

---

## 2. Verified feature inventory (only these — nothing else)

- **Two roles:** shop owner (**client**) and **admin**.
- **First run:** Splash → Onboarding → Language select (EN/UR) → Login/Signup.
- **Auth:** email + password, email verification; **Free plan auto-activated** on signup.
- **Customers:** digital customer book, search by name/phone, customer profile with KPIs + order history.
- **Orders:** create order (garment for **Men / Women / Kids**), **inch measurements**, advance + auto-computed balance, delivery/due date, **Urgent** flag; workflow **Pending → Ready → Completed**; dashboard tabs + search; **multiple orders per customer** (“Add New Order”, no duplicate customer).
- **Invoices:** branded **PDF** with shop **logo + name + tagline**; bills **only unpaid orders**; **Print / Share / Share on WhatsApp**; invoice list.
- **Payments & Analytics:** collected vs outstanding, revenue by month, order/customer/delivery insights (`fl_chart`).
- **Subscriptions:** Free **25** → Basic **50** → Standard **100** → Premium **200** → Enterprise/Custom **unlimited**; paid plans start pending; **admin reviews & approves** uploaded receipts.
- **Localization:** English + Urdu, automatic RTL + Nastaliq fonts, toggle in Profile.
- **Branding:** shop logo upload, editable tagline, profile photo.

---

## 3. Storyboard / shot list  (~85s, 16:9 or 9:16 both work)

Pacing: 1 scene ≈ 8–10s. Font for captions = Inter Bold. Caption color `#0E2A52`
on light bg, white on brand bg. Accent underline/keyword color `#1A73E8`.

| # | Time | Visual (real source) | On-screen text | Voiceover (EN) |
|---|------|----------------------|----------------|----------------|
| 1 | 0–6s | Logo/app icon on brand-blue `#1A73E8`, subtle zoom-in | **TailorBook** / *Tailoring shop management, made simple* | “Meet TailorBook — run your entire tailoring shop from your phone.” |
| 2 | 6–14s | Onboarding slide → language screen showing **English / اردو** (show RTL flip) | *Your language, your way* | “Set up in seconds. Work in English or Urdu — the whole app flips to right-to-left instantly.” |
| 3 | 14–24s | `play_store/01_orders.png` (dashboard: Pending / Ready / Completed tabs) | *One board for every order* | “Your workshop, one board. See every order — Pending, Ready or Completed — at a glance, and search any order in a tap.” |
| 4 | 24–33s | `play_store/02_customers.png` → `04_customer.png` | *Your customer book, digital* | “Keep a digital customer book. Open any profile to see their orders, dues and full history.” |
| 5 | 33–46s | `play_store/03_measurements.png` (garment + inch fields, Save Measurements) | *Take an order in seconds* | “Adding an order is quick — pick the garment for Men, Women or Kids, record measurements, set the advance and delivery date. Same customer returns? Just add another order — no duplicates.” |
| 6 | 46–55s | `04_customer.png` order rows / status chips (Pending→Ready→Completed) | *Move it. Track it.* | “Move each job from Pending to Ready to Completed, and flag urgent orders so nothing slips through.” |
| 7 | 55–66s | `play_store/05_invoice.png` + a WhatsApp-green share button pop | *Branded PDF invoices* | “Generate a clean PDF invoice with your own shop logo and name — and share it on WhatsApp or print it in one tap. Only what’s still owed gets billed.” |
| 8 | 66–75s | `play_store/06_analytics.png` (Revenue KPIs + monthly bars) | *Know your numbers* | “Stay on top of the money — revenue, collected and outstanding, with clear charts by month.” |
| 9 | 75–83s | `play_store/07_plans.png` (Free→Premium) + a subtle ‘admin approves’ note | *Start free. Grow.* | “Start free with 25 customers and grow to two hundred and beyond. Upgrades are reviewed and approved right inside the app.” |
| 10 | 83–88s | Logo outro on `#1A73E8`, tagline | **TailorBook** / *Orders · Customers · Measurements · Invoices* | “TailorBook — your whole tailoring business, organized. Download today.” |

**Urdu variant:** swap captions/VO to Urdu (RTL). Suggested key lines:
- S1: «ٹیلر بک — اپنی پوری سلائی کی دکان موبائل سے چلائیں۔»
- S3: «ہر آرڈر ایک ہی بورڈ پر — Pending، Ready، Completed۔»
- S7: «اپنے لوگو اور نام کے ساتھ PDF انوائس — واٹس ایپ پر ایک ٹیپ میں شیئر کریں۔»

---

## 4. How to actually render it (pick one)

**Option A — Real screen recording (most authentic).**
Record the app on device/emulator in this exact route order, then cut to the script:
`splash → onboarding → language-selection → login → dashboard → customerscreen →
customerdetailscreen → addclient → clientmeasurement → invoicescreen →
owner-analytics → subscription-plans`. Overlay captions + VO from §3.

**Option B — Assemble from the provided frames (fastest).**
Import `store_assets/play_store/01…07_*.png` in the scene order above, add a gentle
Ken-Burns zoom (scale 1.0→1.06), 0.4s cross-dissolves, captions in Inter Bold,
and a soft corporate track. Bookend with a logo in/out on `#1A73E8`.

**Option C — AI video tool prompt (paste this):**
> “Create an 85-second product demo for **TailorBook**, a tailoring-shop management
> mobile app. Brand color #1A73E8, white/`#F7F8FC` backgrounds, Inter typography,
> clean modern fintech-style motion (subtle zoom, soft dissolves — no 3D).
> Use the 7 supplied phone screenshots in this order: orders dashboard, customers,
> measurements, customer profile, invoice, analytics, plans. Voiceover per the
> provided script. End on the TailorBook logo. Keep it calm, professional, and
> trustworthy.” *(Upload the PNGs from `store_assets/play_store/`.)*

**Specs:** 1080×1920 (Play/Reels) or 1920×1080 (YouTube); 24–30fps; ≤90s; MP4/H.264.
Music: soft, upbeat corporate, low volume under VO.

---

## 5. Accuracy guardrails (do NOT add)
- No 4-stage “Received→Stitching→Delivered” tracking (app has 3: Pending/Ready/Completed).
- No “auto-reuse measurements forever” claim.
- No web/desktop, no chat, no inventory, no barcode — none exist.
- Keep amounts in **Rs**; keep the real plan limits (25/50/100/200/unlimited).
