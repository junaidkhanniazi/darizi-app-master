# Keyword research (Phase 0)

Collected 30 Oct 2026. Source: Google autocomplete with `gl=pk` (Pakistan), `hl=en` and `hl=ur`.

Autocomplete tells us that people search a phrase. It does **not** tell us how many people do. Semrush was tried, but the account has no API units left, so there are no volumes yet. Add volumes from Semrush or Google Keyword Planner when available.

## 1. What people actually type

### Finding an app
| Query (as suggested) | Notes |
|---|---|
| tailor app, tailor app download, tailor app free, tailor app free download | "free" and "download" are common modifiers. |
| tailor shop app, tailor management app, tailor management software, tailor management software free download | |
| tailor-shop-management-app | |
| tailoring app, tailoring app free download for android | |
| tailor software, tailor software free download | |
| **tailor measurement app**, tailor measurement app free download, tailor measurement book app, tailor body measurement app, tailor size app | The strongest app intent. |
| **tailor book app**, tailor book app free download, tailor book app for pc, tailor bill book app | Mostly means a different app. See §3. |
| darzi app, darzi app download, e darzi app, tech darzi app, smart darji app | |
| ladies tailor app | Only one suggestion. |
| tailor app pakistan | Shows up, but with nothing after it. |
| tailor order management system | |

### Paper habits the app replaces
These show that shops think in terms of "book", "register" and "card".

| Query | Notes |
|---|---|
| tailor measurement book, ... pdf free download, ... format, ... for ladies, ... for men, ... for boutique | Many people look for a printable measurement book. |
| tailor measurement book in urdu, tailor size chart in urdu, tailor size book in urdu | |
| tailor register, tailor register book, tailor register pdf, tailor register in urdu, tailor naap register | |
| tailor order book, tailor order book design, tailor order form, tailor order card, tailor order sheet | |
| tailor bill, tailor bill book design, tailor bill book format, tailor bill sample, tailor bill format in word | |

### How-to and guides
| Query | Notes |
|---|---|
| shalwar kameez measurement chart, shalwar kameez measurements men, shalwar kameez size chart pakistan, salwar kameez measurement in urdu, salwar kameez measurement chart in urdu | |
| kurta measurements, kurta measurement chart, kurta measurements for men, kurta measurement guide | |
| sherwani measurements guide, sherwani measurement chart, sherwani measurement form pdf | |
| lehenga measurements chart, lehenga measurement form pdf, how to measure lehenga length | |
| silai ka naap, silai ka naap kaise lete hain, silai ka naap kaise likhte hain | Roman Urdu with how-to intent. |
| naap lene ka tarika, naap nikalne ka tarika | Could also mean measuring in general. |
| tailor rate list in pakistan 2026, tailor rate list, tailor rate list design in urdu | Strong and seasonal, but it needs real prices. See §2. |
| how to start tailor shop, how to open small tailoring shop | |

### Checked with no suggestion returned
These are low or unknown. That does not prove they have no searches.

- tailor invoice app, urdu tailor app, tailor app urdu, darzi ki app, darzi app pakistan, tailor diary app, tailor customer.
- Every query in Urdu script: درزی، ٹیلر، ناپ، سلائی، شلوار قمیض.
- "assan tailor": no brand demand yet.

## 2. What this changes in the plan

1. **Use the words shops already use.**
   - Pages and copy should say "measurement book", "naap register", "order book" and "bill book" next to the app terms.
   - Example: "TailorBook is a measurement book and order register on your phone."
2. **Feature page targets, revised:**
   - `/features/measurements/` targets "tailor measurement app" and "tailor measurement book app". This is the top priority.
   - `/features/orders/` targets "tailor order book app" and "tailor order management".
   - `/features/invoices/` targets "tailor bill book app" and "tailor bill format".
     - Nobody suggests "invoice" phrases.
     - Lead with "bill" in the title.
     - Use "invoice" in the body.
   - `/pricing/` targets "tailor app free". Say plainly that a Free plan exists.
3. **Drop `/for/boutiques/` for now.** "boutique management app" returns nothing tailor-related. Keep `/for/ladies-tailors/` as a maybe for later.
4. **Urdu.**
   - Urdu-script queries returned no suggestions, but Roman Urdu ("silai ka naap kaise lete hain") and "... in urdu" queries did.
   - Put Roman Urdu terms (naap, silai, darzi) in the English pages and guides first.
   - Keep `/ur/` after the guides unless Search Console later shows Urdu-script demand.
5. **Guides, in order:**
   1. Shalwar kameez measurements for men (the app's fields, with Urdu names)
   2. Silai ka naap kaise lete hain (Roman Urdu how-to)
   3. Kurta measurements
   4. Sherwani measurements
   5. Ladies kameez and trouser measurements
   6. Lehenga measurements
   7. Printable measurement book / naap register PDF
      - Answers the "pdf free download" searches.
      - Every copy also points to the app.
   8. How to start a tailor shop
6. **"Tailor rate list in Pakistan 2026"** gets real searches, but we have no real price data. Publish it only if the OWNER gives real rates from shops, with the source and date stated. Never make up numbers.

## 3. Brand collision: "Tailor Book"

The query "tailor book app" already belongs to other apps:
- **Tailor Book - Easy & Secure** (India). Since Feb 2022, 38K+ installs.
- **Tailor Book** on the App Store.
- **Tailor Book a tailor app** on Google Play.

Our app is listed on Google Play as **Assan Tailor**, and nobody searches that name yet.

**Decided (30 Oct 2026): option (b), the Play name "Assan Tailor" everywhere on the site, at assantailor.goftechsolutions.com.** The options were:
- Option (a): keep "TailorBook" on the site but always write it as "TailorBook (Assan Tailor on Google Play)", with the GOFTECH name nearby. This is what the site does today.
- Option (b): use one name everywhere, on the Play listing, the app title and the site.

Mixed names split the little brand signal we have. Either way, the domain should not be a generic "tailorbook" domain we cannot rank against the 38K-install app.
