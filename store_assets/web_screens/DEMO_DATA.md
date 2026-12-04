# Assan Tailor demo dataset (the app title bar itself still reads TailorBook) (shared by every screenshot)

Invented data only. Never use real customers from Firestore. Every screen must agree with this file.

## Formatting (follow the Dart code of each screen)
- Money: most screens print `'Rs ${x.toStringAsFixed(0)}'`, so **no thousands separator** (`Rs 18000`). If a screen's code uses `NumberFormat`/grouping, follow that screen's code instead.
- Due dates are stored as `d-M-yyyy`, unpadded (`2-11-2026`, `29-10-2026`), and shown as stored unless the screen reformats them.
- Order number: `"$shopName#${n.padLeft(6,'0')}"`, counter is per customer → `Noor Tailors#000003`.
- Invoice number: `#INV` + 3-digit pad → `#INV014`.

## "Today"
Thursday 29 October 2026, **9:41** on the status bar. Android phone (the app ships on Google Play).

## Shop (signed-in owner, role client)
- Shop name: **Noor Tailors**, tagline **Professional Stitching Services**
- Address: Shop 7, Main Market, Samanabad, Lahore. Phone 0300 8421567. Email noortailors@gmail.com
- Plan: **Basic** (up to 50 customers), active, expires 28 Nov 2026
- Customers total: **38**

## Order counts (dashboard summary strip)
Pending **7** · Ready **4** · Completed **23** · Today's deliveries **2** (the two Pending orders due 29-10-2026)

## Pending orders (due date, garment, total, advance)
| Customer | Phone | Garment | Due | Total | Advance | Urgent |
|---|---|---|---|---|---|---|
| **Ahmed Raza** | 0300 4512786 | Shalwar Kameez | 29-10-2026 | 2500 | 1000 | yes |
| Usman Tariq | 0321 7784102 | Kurta | 29-10-2026 | 1800 | 800 | |
| Ayesha Siddiqui | 0333 5129804 | Shirt / Kameez | 31-10-2026 | 3200 | 1500 | yes |
| Bilal Hussain | 0345 2290716 | Sherwani | 2-11-2026 | 18000 | 10000 | |
| Hamza Sheikh | 0302 6618834 | Waistcoat | 4-11-2026 | 4500 | 2000 | |
| Imran Butt | 0301 9902345 | Pant | 5-11-2026 | 1500 | 500 | |
| Fatima Zahra | 0322 4407619 | Lehenga | 12-11-2026 | 22000 | 12000 | |

## Ready orders
| Customer | Phone | Garment | Due | Total | Advance |
|---|---|---|---|---|---|
| Kashif Mehmood | 0300 5561290 | Coat | 28-10-2026 | 9500 | 9500 |
| Sana Javed | 0331 8823410 | Maxi | 30-10-2026 | 6500 | 3000 |
| Zubair Anwar | 0346 1127789 | Shalwar Kameez | 30-10-2026 | 2500 | 2500 |
| Nadia Pervez | 0313 6640921 | Abaya | 1-11-2026 | 4000 | 2000 |

## Completed (most recent first, for history/analytics)
Ahmed Raza Kurta 14-10-2026 Rs 1800 (paid) · Rizwan Akhtar Shalwar Kameez 22-10-2026 Rs 2500 · Sana Javed Shirt / Kameez 18-10-2026 Rs 3200 · Kashif Mehmood Pant 20-10-2026 Rs 1500 · Hamza Sheikh Kurta 25-10-2026 Rs 1800 (plus older ones to reach 23).

## Other customers (for the customer list)
Rizwan Akhtar 0300 7712054 · Kashif Mehmood · Nadia Pervez · Sana Javed · Zubair Anwar · Imran Butt · Hamza Sheikh · Fatima Zahra · Bilal Hussain · Ayesha Siddiqui · Usman Tariq · Ahmed Raza.

## Hero customer: Ahmed Raza
- Phone 0300 4512786, address House 12, Street 4, Samanabad, Lahore
- Orders: 3 total (2 completed, 1 pending). Order numbers `Noor Tailors#000001` (Kurta, 14-10-2026, completed), `#000002` (Shalwar Kameez, 2-9-2026, completed, Rs 2500), `#000003` (Shalwar Kameez, due 29-10-2026, pending, urgent).
- Measurements, Men / Shalwar Kameez (inches): Kameez Length 41, Shoulder 18.5, Chest 42, Waist 38, Hip 42, Sleeve Length 24.5, Bicep 14, Cuff 9.5, Neck 15.5, Armhole 20, Shalwar Length 40, Thigh 26, Knee 18, Bottom 15, Shalwar Waist 36.
- Measurements, Men / Kurta (saved 14-10-2026): Length 40, Shoulder 18.5, Chest 42, Waist 38, Hip 42, Sleeve Length 24.5, Bicep 14, Cuff 9.5, Neck 15.5, Armhole 20, Front Neck Depth 7, Back Neck Depth 2, Side Slit 9, Pocket Length 6.

## Invoice
- `#INV014` for **Hamza Sheikh** (address House 3, Street 9, Samanabad, Lahore), date 29 Oct 2026: his one open order, Waistcoat Rs 4500, advance Rs 2000 → balance due Rs 2500, due 4-11-2026. (Large amounts like 18000.0 wrap in the app's invoice table, so the invoice uses a small order.)

## Analytics (October 2026)
Total revenue Rs 156,800 · Collected Rs 125,600 · Outstanding Rs 31,200 · This month Rs 96,400 (all orders, no date filter; see mobile-analytics.html for the 17 older completed orders) · Top garment Shalwar Kameez · Top customer Bilal Hussain. Keep every derived number consistent with the order tables above if the screen shows per-order values.
