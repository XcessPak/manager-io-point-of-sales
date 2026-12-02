# 🧾 POS extension for Manager

> A free, independent, community-built Point-of-Sale extension for [Manager](https://www.manager.io) (Manager.io) — barcode scanning, cart, a Manager-backed Day Register, receipts, sales history, sales analysis, sale returns, and credit-balance handling, in a single HTML file with no backend. It is **not** an official Manager product and is not affiliated with or endorsed by Manager.io.
>
> The jsPDF library is bundled inline, so PDF generation works fully offline. The only thing loaded from the network is web fonts (Google Fonts), which degrade gracefully to system fonts when offline — so the extension is *nearly* self-contained rather than 100% air-gapped.

**Current version: v3.7.2** (tap the version badge or **🆕 What's New** in the app for the full version history) · the previous version is kept at [`/v2.5/`](https://xcesspak.github.io/manager-io-point-of-sales/v2.5/) and tagged `v2.5-backup`

> 🍴 This is the **[XcessPak](https://github.com/XcessPak)** fork of the original [POS extension by ksl1816](https://github.com/ksl1816/manager-io-point-of-sales), maintained by Uzair Saeed.

This README is written to match exactly what the current `index.html` does — every API endpoint it calls, every assumption it makes, and every known limitation — so there's a clear, honest record of the extension's behavior before you put it in front of real transactions.

---

## ✨ Features

- **Barcode scanner input** — scan or type a code/name, hit Enter to add to the cart; unrecognized barcodes prompt you to quick-create a new item on the spot
- **Live item search** — type-ahead suggestions by code or name while scanning/searching
- **Sells inventory *and* non-inventory items** — non-inventory items (services, fees, etc.) are loaded, searchable, and sellable alongside stocked items; the Quick Add modal has an Inventory / Non-Inventory toggle so you can create either on the fly
- **Quick Add — split-panel layout** — the Current Sale panel is divided into a left Quick Add catalog (tabbed Inventory / Non-Inventory, tap-to-add, full vertical scroll, not capped at a handful of items) and the actual cart on the right, so both get real usable space instead of one squeezing the other
- **Cart management** — adjust **quantity**, **unit price**, or the **line Total** directly (editing Total works backwards to recalculate Qty from the existing price, rounded to 2 decimal places), remove lines, clear cart
- **Discounts** — a per-line **Disc** column and a **Bill Discount** field, each with a **%** checkbox — ticked means percent, unticked means amount. The cart and receipts show Subtotal, Item Discounts, Bill Discount and "You Saved". When posted, each discount is built into the line's unit price (the bill discount is spread across lines in proportion to their amounts) and noted in the line description, e.g. *Discount 20.29 (list price 100.00)*, so Manager's invoice total, balances, returns and sales analysis all reflect the price actually charged
- **Touch Mode (v3.0)** — the **👆 Touch** button switches to a touchscreen layout: larger buttons, tiles, inputs and text, and an **on-screen number pad** for every number field. On by default on touchscreens and remembered per device
- **Qty − / + buttons** on every cart line
- **Quick Add filter** — a search box above the Quick Add tiles
- **Hold / Recall sales** — park the current cart (customer, discounts, walk-in details) and bring it back later; kept in the browser only until completed
- **Quick Pay** — after Complete Sale, the Sale Complete window opens with the payment method preselected and Amount Tendered pre-filled with the amount due, so an exact payment is one tap on **✓ Pay & Print** (or Enter). Quick-cash buttons (Exact and the next round amounts, e.g. 500 / 1,000) and the number pad handle larger notes, with the change shown in large digits; less than due posts a part payment; card/bank methods never give change. **Split / Advanced** keeps the multi-line payment form
- **Receipt printing without pop-ups** — receipts print through a hidden frame (never blocked) with extra paper feed at the end so the printer's auto-cutter cuts below the text. Whether the printer cuts is set in its Windows driver (see *Known Limitations*)
- **Receive Stock** — the **📦 Receive Stock** button records stock received from a supplier: choose or quick-create the supplier, scan/search items (or create new ones), enter quantity and unit cost (pre-filled from each item's last purchase price), and choose **On Credit** (owed to the supplier) or **Paid Now** (cash/bank). It posts a Manager **Purchase Invoice**, which adds the quantity to stock, and for Paid Now also a **Payment** to the supplier against that invoice. Stock levels update on screen immediately, and the invoice is read back to confirm Manager kept the unit costs
- **Full Screen** button for a dedicated till screen (use *Open in New Tab* first if Manager blocks it)
- **Customer selection** — search and pick a customer, or fall back to an auto-detected default POS/walk-in customer (code `999` or named "POS")
- **Quick Add Customer** — a **+ New Customer** button beside the Customer field (shortcut **F7**), and an *Add new customer* option at the bottom of the customer search, open a popup to create a customer in Manager (name required; code and **Mobile Number** optional) and select it for the current sale. The mobile number is saved to a Manager **text custom field for Customers** whose name contains "Mobile" (e.g. *Mobile Number*), found automatically — or to the billing address if no such field exists — and customers can then be searched by mobile number in the POS. It warns about a duplicate name, code or mobile number and offers to use the existing customer instead
- **Payment method selection** — pulls all Cash & Bank accounts, sorts cash accounts first, and defaults to a cash account
- **Auto-generated invoice reference** — timestamp-based reference number (`POS-YYMMDD-HHMMSS`) applied per sale
- **Day Register (live cash-movement report)** — reports the day's cash movement, not a till reconciliation: there is no opening float, closing count, or counted-cash variance (a manual number with no link to the real ledger wasn't trustworthy data). The register view shows every Sales Invoice for the selected date pulled live from Manager as a card per invoice — Total / Received / Due, an item drill-down, an expandable **Receipts** breakdown (Receipt 1, Receipt 2… when a sale was paid in more than one transaction), an ✎ edit button, a "Receipt" action, a "↩ Return" action, and a "💳 Adjust" action when a credit balance exists — alongside a Returns (Credit Notes) list, itemized **Receipts Posted This Day** and **Payments / Refunds Posted This Day** lists, and a **Net Cash Movement** figure
- **Cash-drawer-accurate Net Cash Movement** — the day's cash figure is selected by each **Receipt's own date** (not the invoice date) and counts **only Cash-account receipts**; Bank-account receipts are excluded and shown separately as "Bank Receipts". Net Cash Movement = cash collected − cash refunds paid out that day. A later instalment against an older invoice therefore lands on the day the Receipt was posted, and the itemized Receipts/Payments lists make every figure traceable. (Invoice **balances** still net *all* receipts linked to the invoice regardless of date — only the Day Register cash calculation is date/account-scoped.) The on-screen register and the printed Day Summary share one calculation function, so they can never diverge.
- **Multi-line payments with a Change calculator** — both at checkout (right on the receipt screen after a sale) and against any invoice from the Day Register, record several payments in one action (e.g. part cash, part card). Tendered drives the math: type what the customer physically handed over, and the applied Amount + Change are worked out automatically (capped so Amount can never exceed what's actually due), with a running Entered / Remaining / Change Due summary across all lines. When cash is tendered at checkout, **TENDERED PAYMENT** and **CHANGE** print on the receipt/bill, and both figures are saved into the Manager Receipt's **Description** field (Manager has no native change-given field), so the cash-handling record persists on the document
- **Editable Receipt Date** — both payment flows (checkout Record Payment and the Day Register receipt form) let you set the date the receipt is posted under, so a payment (including a later instalment against an older invoice) can be dated to the day it was actually taken
- **Sales History** — browse and filter *all* past Sales Invoices (not just the current day) by date range or by reference/customer text (press Enter or click Filter), with the same card layout, item drill-down, Receipts breakdown, edit, return, and adjust actions
- **Sales Analysis** — pick a date range and get total revenue, quantity sold, invoice count, average sale value, top 10 items by revenue and by quantity, and a revenue-by-day breakdown — all computed client-side, no chart library required
- **Returns Search** — a standalone search (by invoice reference or customer name, across the entire invoice history) to jump straight into recording a return or adjusting a credit balance, without needing to locate the invoice in the Register or History lists first
- **Sale Returns** — post a Credit Note against any past Sales Invoice, per line item, with automatic tracking of quantity already returned so you can't over-return a line
- **Credit balance handling** — when Receipts + Returns exceed an invoice's total, the invoice shows a "Credit" balance instead of a false "0.00 due", with two ways to resolve it:
  - **Refund to Customer** — posts a Manager Payment paying the credit out of a chosen bank/cash account
  - **Apply to Another Invoice** — posts a balanced Journal Entry moving the credit from the source invoice to a different invoice the customer owes on
- **Apply Credit to a new sale** — from the receipt screen right after a sale, apply a customer's existing credit balance (from a prior over-return/overpayment) toward the invoice just created; the receipt updates to show Total, Credit Applied, and Balance Due, and Record Payment only ever collects what's left after the credit
- **Real invoice editing, including adding new lines** — edit a Sales Invoice's reference, date, existing line qty/price, *and* add brand-new line items via a search box right in the edit modal — saved back to Manager via `PUT /api4/sales-invoice`
- **Printable Day Register summary** — an 80mm thermal-formatted summary of the day (sales, cash collected, bank receipts, cash refunds, returns, net cash movement, the itemized Receipts and Payments lists, and each invoice's customer and Due/Credit status), computed with the exact same function as the on-screen register, with the business name and address pulled live from Manager's Business Details
- **Receipts** — on-screen receipt preview, thermal-style print layout showing the actual business name/address, and a genuine PDF download generated client-side via jsPDF. Note: non-Latin scripts (Urdu/Arabic) may not render in the PDF — see Known Limitations
- **Setup panel** — configure the default POS/walk-in customer directly from the extension
- **Built-in User Guide** — a **User Guide** button in the header opens a full how-to reference inside the extension (no internet or separate file needed)
- **Light / dark theme toggle**
- **Open in New Tab** — the **↗ Open in New Tab** button runs the POS in its own full browser tab instead of Manager's iframe. Keep the Manager page open in the background: the tab sends its API calls through that page's iframe (Manager still handles login), and shows a *Disconnected* screen if that page is closed. Your browser must allow pop-ups for Manager
- **Responsive layout** — usable on tablets and narrower screens (POS-friendly breakpoints)
- **Fully paginated data fetch** — loads all inventory items, non-inventory items, customers, and payment accounts across every API page

---

## 🚀 Installation

### Option 1 — Install directly from GitHub Pages

1. Copy the extension URL — it is published automatically from the `main` branch by the GitHub Pages workflow in `.github/workflows/static.yml`:
   ```
   https://xcesspak.github.io/manager-io-point-of-sales/
   ```
2. In Manager.io go to **Settings → Extensions → Add Custom Extension**
3. Paste the URL above and save

> Using your own copy of this repo? Set **Settings → Pages → Source** to **GitHub Actions**, and your URL will be `https://<your-username>.github.io/manager-io-point-of-sales/`.

### Option 2 — Download and host yourself

1. Download `index.html` from this repository
2. Host it on any static hosting service:
   - **GitHub Pages** — upload to any public repo and enable Pages
   - **Netlify** — drag and drop the file at [netlify.com](https://netlify.com)
   - **Vercel** — drag and drop at [vercel.com](https://vercel.com)
3. Copy the public URL and add it as a custom extension in Manager.io

---

## 🧭 How to Use

Once installed inside Manager.io:

1. Click **⬇ Load Items & Customers** — the extension fetches all inventory items, non-inventory items, customers, and bank/cash accounts across all pages
2. Use the **⚙ Setup** panel to confirm/create a default POS/walk-in customer (do this once)
3. Scan a barcode, type an item code/name and press **Enter**, or tap a tile in the **Quick Add** panel on the left (Inventory / Non-Inventory tabs) to add it to the cart on the right
   - If a scanned code isn't recognized, you'll be prompted to quick-create a new item (choose Inventory or Non-Inventory) with that code
4. Adjust **Qty**, **Price**, or the line **Total** directly in the cart (editing Total recalculates Qty from the existing price), pick or confirm the **customer**, and choose a **payment method**
5. Complete the sale — a reference number is generated automatically
6. From the receipt screen: **print**, **save as PDF** (a real PDF file, generated in-browser), **💳 Apply Credit** (if the customer has an existing credit balance elsewhere), or **💰 Record Payment** — which opens a multi-line payment form where Tendered drives Amount and Change automatically, with an editable **Receipt Date**
7. Click **🗄 Register** to open the Day Register for any date — review that date's Sales Invoices (with an expandable Receipts breakdown per invoice), the itemized **Receipts** and **Payments / Refunds** posted that day, and Returns; record receipts (with an editable Receipt Date); and **🖨 Print Day Summary** when done
8. Click **🕘 History** to search and browse past invoices beyond the current day (press Enter or click Filter to search), **📈 Analysis** for revenue/quantity breakdowns and top-selling items, and **↩ Returns** to search any invoice directly for a return or credit adjustment
9. Use **↩ Return** to post a Credit Note against a past invoice when a customer returns goods, and **💳 Adjust** wherever a Credit balance appears to refund or reassign it
10. Click **✎** on any invoice to edit its reference, date, existing lines, or add a brand-new line via the search box in the edit modal
11. Toggle 🌙/☀️ to switch between dark and light themes at any time

---

## 🖨 Direct Printing (no print window)

Browsers always show a print window, except Chrome/Edge started with `--kiosk-printing`. **⚙ Setup → 🖨 Direct printing → ⬇ Download POS Till launcher** saves `POS Till.bat`, which starts Chrome (or Edge) with its own profile (`%LOCALAPPDATA%\POS-Till-Browser`), `--kiosk-printing` and your Manager address. Receipts then print straight to the **Windows default printer** (set it to the XP-80C; the driver's cut setting still applies). Everything printed from that window goes to the default printer, so print A4 labels/reports from normal Chrome.

## ⚡ Fast on Slow Internet / Offline (v3.7)

- **Local copy:** items, customers, payment accounts, stock and last costs are kept in the till's browser (IndexedDB), per Manager business. The POS opens from it instantly and refreshes from Manager in the background (on open, every 20 minutes while idle, or **↻ Refresh**).
- **Manager edits appear automatically:** a light check of items, prices, customers and accounts runs every 90 s while the POS is visible and whenever you return to it; stock is recounted every 10 minutes while idle.
- **Upload queue:** **Complete Sale** and **Pay** save the sales invoice and receipt(s) on the till (localStorage) and return at once; a background worker posts them to Manager in order (invoice first, then its receipts), retrying with back-off.
- **No duplicates:** if a reply from Manager is lost (timeout), the item is looked up by its reference before it is sent again. References are unique per till.
- **☁ status** in the top bar opens the queue (status, errors, Retry, Delete for unsent sales).
- Only one tab uploads at a time (a short lease), including in ↗ New Tab mode. A queued sale only uploads to the business it was made in.
- Register, History and Returns read Manager directly, so they show a sale once it has uploaded.

## 🚬 Packs, Loose Items & Stock Tools (v3.6)

- **Sale units:** Manager keeps stock in one unit per item (e.g. **Pack**). In **⚙ Setup → Item Settings** add a smaller unit (**Single, 20 per Pack**, own price) or a bigger one (**Carton = 10 Packs**, optional barcode). Selling 3 Singles posts **0.15 Packs** at the price that matches the Singles' total. **🚬 Loose sale setup** adds Singles to many brands at once — scan each pack (it's added instantly) or use *Add all matching*. Receive Stock also takes Packs / Cartons.
- **Weighed / ask-price items** and **weighing-scale barcodes** (prefix, item-code digits, weight or price).
- **★ Favourites** tab, **🏷 Price Check** (`?`), **📉 Low Stock** (minimum per item or a default; adds to Receive Stock), **🔖 Labels** (EAN-13 / Code 128) on a label printer (38×25 to 72×40 mm) or on **A4 sheets** — 21/24/40/65 per sheet, plain A4 with cut lines, or custom; *Start at label #* for part-used sheets.
- **Customer balance** (from all their invoices, receipts, returns and adjustments) with a **credit-limit** warning.
- **Day Register export:** CSV and an A4 report (Save as PDF).
- These settings live in the browser of each till; **Setup → Export / Import settings** copies them.

## 🖨 Till Helper (paper cut, cash drawer, card machine)

The companion Windows program **POS Till Helper** runs on the till PC (`http://127.0.0.1:17777`). In **⚙ Setup → 🖨 Till Helper** enter the 6-digit code from its tray icon → **Pair**. Then:
- receipts are sent as an image and printed with a **guaranteed cut** (no print window); the browser print is the fallback;
- the **cash drawer** opens after cash payments;
- choose the **card machine account**: Quick Pay charges the card machine first and records the payment in Manager only when **approved** (card last 4 + approval code saved on the Receipt and printed).

Chrome only lets the POS reach the helper in **↗ Open in New Tab** mode (it blocks it inside Manager's frame).

## ⌨️ Keyboard Shortcuts

The cursor always returns to the scan field. Press **F1** (or **⌨ Shortcuts** in the top bar) to see this list in the POS.

| Key | Action |
|---|---|
| F1 | Shortcut list |
| F2 | Scan / search field |
| F3 | Change customer |
| F4 | Complete Sale |
| F6 / F10 | Hold Sale / Recall |
| F7 / F9 | New Customer / New Item |
| F8 | Print last receipt |
| Esc | Close window, or back to the scan field |
| `+` / `−` (empty scan field) | Last item quantity +1 / −1 |
| `3*` | Set last item quantity to 3 |
| Delete / Shift+Delete | Remove last item / clear sale |
| `10%` | 10% bill discount |
| `/` | Next payment method |
| Enter (Sale Complete) | Pay & Print |

## ⏪ Going Back to an Older Version

Every released version is kept as a working copy, so an update that causes trouble can be undone in seconds:

- **In the app:** tap the version badge or **🆕 What's New**, then **⏪ Use this version** on any older version. The till switches to it (this device only), and an orange **Back to latest** button in the bottom-left corner returns to the newest version.
- **By link:** add `?version=3.3` to the POS address to switch, or `?version=latest` to return.
- **Fixed in Manager:** set the extension's Endpoint to a saved copy, e.g. `https://xcesspak.github.io/manager-io-point-of-sales/versions/v3.3/`, to keep every device on that version. The original v2.5 is at `/v2.5/`.

**For maintainers, on each release:** bump `APP_VERSION` and add the entry to `VERSION_HISTORY`; then save the previous version with `tools/make-snapshot.sh <old-version> <its tag>` and add it to `POS_SNAPSHOTS` at the top of `index.html`. Every version is also tagged in git (`v3.3`, `v3.4`, …).

## ⚙️ Technical Details

| Property | Detail |
|---|---|
| File type | Single `index.html` file (jsPDF bundled inline) |
| External libraries | jsPDF **bundled inline** (no CDN) so PDF export works offline. The only network load is Google Fonts (a stylesheet; degrades to system fonts offline). No analytics, tracking, or other third-party scripts, and no external executable JavaScript is loaded at runtime. |
| Framework | Vanilla HTML / CSS / JavaScript — no build step required |
| Manager.io communication | `postMessage` API (standard extension protocol), with a direct-fetch fallback when running inside Manager's iframe context (`managerAppContext.apiEndpoint`) |
| Pagination | Full — loops all `-batch` endpoints via `next_page_token` / `Skip` |
| Day Register storage | **Not local, and nothing is manually entered.** No Opening/Closing Cash figure is typed in or stored anywhere — the register is computed live every time it's opened: Sales Invoices, Receipts, Returns, and refund Payments for the selected date are fetched fresh from Manager, never cached in the browser between sessions |
| Day Register cash calc | Net Cash Movement is derived from a single shared function used by both the screen and the printout. It selects Receipts and Payments by the **transaction's own date**, and counts only **Cash accounts** toward cash movement (Bank receipts are shown separately, excluded from the drawer figure). Invoice balances are unaffected — they still net all receipts linked to the invoice regardless of date |
| Cash vs bank detection | The physical cash-drawer account(s) are chosen **explicitly by the user** in ⚙ Setup → Cash Drawer Accounts and saved in the browser (localStorage). Only receipts/payments into those accounts count as cash. There is **no guessing fallback**: if none are selected, the Day Register does not compute a cash figure — it shows “Please configure your Cash Drawer Accounts first.” |

### API endpoints used (reads)

`/api4/inventory-item-batch`, `/api4/non-inventory-item-batch`, `/api4/customer-batch`, `/api4/bank-or-cash-account-batch`, `/api4/sales-invoice-batch`, `/api4/purchase-invoice-batch`, `/api4/receipt-batch`, `/api4/credit-note-batch`, `/api4/journal-entry-batch`, `/api4/payment-batch`, `/api4/business-details`, `/api4/balance-sheet-account-batch`, `/api4/control-account-batch`, `/api4/text-custom-field-batch`, plus starting balances, debit notes, and inventory write-offs (used only for computing on-hand stock quantities).

### API endpoints used (writes)

| Endpoint | Used for |
|---|---|
| `POST /api4/sales-invoice` | Completing a sale |
| `PUT /api4/sales-invoice` | Editing an existing Sales Invoice's reference/date/lines |
| `POST /api4/receipt` | Recording a payment against a Sales Invoice (checkout "Record Payment" and the Day Register's multi-line receipt form) |
| `POST /api4/credit-note` | Posting a Sale Return |
| `POST /api4/payment` | Refunding a customer's credit balance out of a bank/cash account |
| `POST /api4/journal-entry` | Moving a credit balance from one invoice to another (Adjust / Apply Credit) |
| `POST /api4/inventory-item` | Quick-creating a new inventory item |
| `POST /api4/non-inventory-item-batch` | Quick-creating a new non-inventory item |
| `POST /api4/purchase-invoice` | Receive Stock (stock received from a supplier) |
| `POST /api4/payment` (supplier) | Receive Stock paid now — pays the purchase invoice from a cash/bank account |
| `POST /api4/supplier` | Quick-creating a supplier in Receive Stock |
| `POST /api4/customer` | Creating the default "POS" walk-in customer from Setup |

---

## ⚠️ Important Assumptions & Things to Verify Before Going Live

These are the specific places where the extension makes a judgment call or a fallback assumption, rather than something guaranteed to be correct for every Manager.io business. Please review each one against your own Chart of Accounts before relying on this in production:

- **Accounts Receivable account resolution.** Every Receipt, Payment, and Journal Entry that touches a customer's balance needs the correct AR control account. The extension resolves this, in order: (1) the customer's own configured control account, (2) an AR account already used on an existing Receipt for that customer, (3) an AR account used on *any* existing Receipt, (4) the Chart of Accounts' flagged `isAccountsReceivable` account via `balance-sheet-account-batch` / `control-account-batch`. **There is no hardcoded fallback account.** If all four lookups come back empty, the transaction is **stopped and an error is shown** rather than posting to a fixed UUID that might be wrong for your business — a clear failure you can act on beats silently bad ledger data. (A transient network error during the lookup is not cached, so it can be retried.) To resolve it, post one transaction manually in Manager.io first: open a Sales Invoice and use its **Copy to → New Receipt** button, which records the correct Accounts Receivable account — the extension then reuses that account for subsequent transactions.
- **Cash vs bank is an explicit choice, with no guessing.** The Day Register's cash figures only count your physical cash drawer, so you designate which account(s) are the drawer in ⚙ Setup → **Cash Drawer Accounts** (saved in the browser). Manager's account form has no cash/bank field, and the API's `isBankAccount` flag is not dependable (it returns true even for a plain "Cash in Hand" account), so nothing is inferred: if no drawer accounts are selected, the Day Register refuses to show a cash figure and instead asks you to configure them first. This guarantees a genuine bank account can never be counted as cash by accident.
- **The Day Register is a cash-movement report, not a till reconciliation.** It reports cash received and paid out for the selected date, computed live from Manager. It deliberately has no opening float, no closing count, and no counted-cash variance — there is nothing to open or close. To reconcile the physical drawer, count the cash and compare it against the day's Net Cash Movement yourself.
- **Credit-note return quantities** are tracked by comparing an invoice's original line quantities against the sum of quantities on *all* existing Credit Notes referencing that invoice — this assumes Credit Notes made outside this extension also set the `salesInvoice` field on the note; if they don't, "already returned" may under-count for those specific notes.
- **Credit/Due calculations** (shown in Register, History, Returns Search, and Apply Credit) net four sources: Receipts, Credit Notes, Journal Entries, and Payments (refunds) — anything carrying `accountsReceivableSalesInvoice`, all read via their respective `-batch` endpoints. If money moved some other way in Manager (e.g. a manual entry without that field set), it won't be reflected in these figures.

---

## ⚠️ Known Limitations

- **Paper cut:** a web page can't send the printer's cut command directly; browsers print through the printer driver. Turn on the cutter in the driver (Windows: Printers & scanners → your receipt printer → Printing preferences → *Paper cut / Cut at end of document*). For one-click printing with no print dialog, start Chrome with `--kiosk-printing`
- Tax rates (e.g. VAT, WHT) are not yet applied to POS sales
- Displayed available stock quantity may not always match Manager's own item balance for complex scenarios
- No dedicated barcode field/setup guidance yet for physical barcode scanners (the barcode input works but some scanners may need configuration)
- Inventory kits are not yet sellable through the POS (non-inventory items now are)
- No configurable default drawer account per payment method (currently defaults to the first cash account found)
- No dedicated mobile view (desktop/tablet layout only for now, though the Day Register/History/Analysis/Returns modals are responsive)
- **PDF receipts do not reliably render Urdu/Arabic (or other non-Latin) names.** jsPDF has no Arabic text-shaping engine, and in practice such names may come out blank/empty or as isolated, unjoined characters in the generated PDF. Use the printed/thermal receipt for those names, and verify before relying on a PDF receipt that contains non-Latin text.
- Quick Add shows up to 500 items per tab (Inventory / Non-Inventory) sorted by price — a safety cap for very large catalogs, not a hard product limit for typical businesses

---

## ⚠️ Disclaimer

This extension is an independent, community-built tool and is **not officially affiliated with or endorsed by Manager.io**. It is provided free of charge, as-is. Always verify sales, receipts, returns, credit adjustments, and register totals against your official Manager.io reports before relying on them for accounting or reconciliation.

The POS creates and edits real Sales Invoices, Receipts, Payments, Credit Notes, Journal Entries, and Business Details fields via the postMessage bridge — exercise care when testing and use a safe business instance for development before pointing it at live data.

---

## 🛠️ Built With

This extension was built using the **[Manager.io Developer Toolkit](https://github.com/ksl1816/manager-developer-toolkit-extenstion)** — a companion extension that lets you explore Manager.io API endpoints and generate AI prompts for building extensions like this one.

---

## 📄 License

Free to use, modify, and share. Attribution appreciated but not required.

---

## 👤 Authors

- **Original author:** **ksl1816** — [github.com/ksl1816](https://github.com/ksl1816) ([original repository](https://github.com/ksl1816/manager-io-point-of-sales))
- **Fork maintainer:** **Uzair Saeed** — [github.com/XcessPak](https://github.com/XcessPak)

Contributions, bug reports, and feature suggestions for this fork are welcome — open a [pull request](https://github.com/XcessPak/manager-io-point-of-sales/pulls).
