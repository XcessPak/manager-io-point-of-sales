Build "POS Till Helper": a small Windows 10 program that runs on a shop's till PC. A browser-based POS (a web page hosted at https://xcesspak.github.io/manager-io-point-of-sales/) will call it over HTTP on localhost to (1) print receipts on a USB thermal printer with a guaranteed paper cut, (2) open a cash drawer, and (3) send card payments to a Bank Alfalah card machine. The POS side will be added later by someone else, so the HTTP API below is a contract: implement it exactly and document any change.

## Environment
- Windows 10 (64-bit). The till PC is not a developer machine: the result must be one installer or one self-contained .exe, with no runtime to install separately.
- Printer: Xprinter XP-80C, 80 mm, USB, installed in Windows with its normal driver (printer name e.g. "XP-80C"). Do NOT replace the USB driver (no WinUSB/Zadig): ordinary Windows printing must keep working.
- Card machine: Bank Alfalah Android terminal, Verifone X990. Its ECR (Electronic Cash Register) integration spec is NOT available yet; it will most likely be over Wi-Fi/LAN (TCP), possibly USB or cloud.

## Technology (recommended)
C# / .NET 8, published as a single-file self-contained win-x64 .exe. ASP.NET Core minimal API (Kestrel) listening on http://127.0.0.1:17777 only (never 0.0.0.0). A system-tray icon with: status (printer found, card machine configured), "Print test page", "Open drawer", "Show pairing code", "Settings", "View log", "Exit". Option to start with Windows (per-user Run key or Startup folder shortcut). Settings in %APPDATA%\PosTillHelper\settings.json; rolling log file in the same folder.

## Printing (raw ESC/POS through the Windows spooler)
- Send RAW bytes to the installed printer via winspool (OpenPrinter / StartDocPrinter with datatype "RAW" / WritePrinter / EndDocPrinter). This works with the normal Xprinter driver.
- Commands from the XP-80C programmer's manual:
  - Initialise: ESC @ (1B 40)
  - Feed and partial cut: GS V 66 n (1D 56 42 n), e.g. n = 0. Only partial cut is supported.
  - Cash drawer pulse: ESC p m t1 t2 (1B 70 00 19 FA) for drawer pin 2; make pin (0/1) and timings configurable.
  - Raster image: GS v 0 (1D 76 30 00 xL xH yL yH + data), 1 bit per pixel, MSB first, 1 = black.
- Print width: 576 dots (72 mm printable at 203 dpi); configurable (some 80 mm printers use 512).
- Receipts contain Urdu text (Noto Nastaliq Urdu) and a layout made in the browser, so the main print mode is an IMAGE: the POS sends a PNG of the receipt. The helper scales it to the print width (keep aspect ratio), converts to 1-bit with a threshold (optionally Floyd-Steinberg dithering, setting), sends it as raster in bands (e.g. 24 or 255 rows per GS v 0 command) to avoid printer buffer overflow, feeds a few lines, then cuts.
- Also support plain text mode and raw bytes mode (for testing).

## HTTP API (JSON, UTF-8)
All endpoints except GET /status require the header `X-Pos-Token: <token>` (see Security).

- GET /status
  -> { "app": "pos-till-helper", "version": "1.0.0", "paired": bool, "printer": { "name": "XP-80C", "found": bool, "online": bool }, "drawer": bool, "card": { "adapter": "mock"|"alfalah"|"none", "ready": bool } }
- POST /pair  { "code": "123456" } -> { "token": "<random 32+ bytes, base64url>" }
  The 6-digit code is shown in the tray ("Show pairing code"); it changes after each successful pairing and expires after 5 minutes.
- POST /print
  { "image": "<base64 PNG>", "cut": true, "openDrawer": false, "copies": 1, "feedLines": 4 }
  or { "text": "lines\n...", "cut": true }
  or { "rawBase64": "<bytes>", "cut": false }
  -> { "ok": true, "jobId": "..." } or { "ok": false, "error": "printer not found" | "..." }
- POST /cut -> { "ok": true }
- POST /drawer -> { "ok": true }
- POST /card/sale  { "amount": 1250.00, "currency": "PKR", "reference": "INV-1042", "idempotencyKey": "<uuid>" }
  -> { "txnId": "..." } immediately; the payment continues in the background.
  A repeated idempotencyKey returns the existing txnId and must never start a second charge.
- GET /card/status/{txnId}
  -> { "state": "pending"|"approved"|"declined"|"cancelled"|"error"|"timeout", "amount": 1250.00, "approvalCode": "...", "rrn": "...", "cardLast4": "1234", "cardScheme": "VISA", "terminalId": "...", "message": "...", "receiptLines": [optional text lines from the terminal] }
- POST /card/cancel/{txnId} -> { "ok": true } (asks the terminal to abort if the protocol allows; otherwise report that it cannot be cancelled)
- POST /card/test -> runs the adapter's connection test.

## Card machine design
- An adapter interface: ICardTerminal { Task<CardResult> SaleAsync(decimal amount, string reference, CancellationToken ct); Task<bool> CancelAsync(); Task<string> TestAsync(); }
- MockTerminal (default until the real spec arrives): waits 3-5 s, approves amounts not ending in .13, declines those ending in .13, returns fake approval code / RRN / last4. A tray menu switch selects it.
- AlfalahX990Terminal: a placeholder with configurable transport (TCP host + port, serial COM port + baud, or cloud URL + merchant id) and a clearly marked place to implement the message format once Bank Alfalah supplies the ECR spec (framing, STX/ETX/LRC or JSON, field names, ACK/NAK, timeouts, response codes). Do not invent a protocol and call it real: leave TODOs and a README section listing exactly what we need from the bank.
- Rules: amounts in decimal with 2 places; never receive, store or log card numbers, track data or PINs (the terminal handles the card); log only amount, reference, state, approval code, last 4 digits. Timeout (default 120 s) -> state "timeout". Only one card transaction at a time; a second /card/sale while one is pending returns HTTP 409.
- Keep a local JSON journal of card transactions (txnId, time, amount, reference, final state, approval code) so a crash or reload of the POS can recover the result with /card/status.

## Security (important: any website can try to call localhost)
- Bind to 127.0.0.1 only.
- CORS: allow only these origins (configurable list): https://xcesspak.github.io and http://localhost:* for testing. Reject others with 403 and no CORS headers.
- Chrome "Private/Local Network Access": answer the preflight (OPTIONS) with Access-Control-Allow-Origin: <origin>, Access-Control-Allow-Methods, Access-Control-Allow-Headers: Content-Type, X-Pos-Token, and Access-Control-Allow-Private-Network: true. Chrome may also show the user a one-time "allow access to devices on your local network" prompt; document it.
- Pairing: endpoints other than /status and /pair need a valid X-Pos-Token from /pair. Tokens are stored (hashed) in settings; tray option "Forget paired browsers".
- Limit request size (e.g. 10 MB for images); rate-limit /pair attempts.

## Deliverables
1. Source code with a README: build, publish (single exe), install, start with Windows, settings, pairing, troubleshooting (printer not found, nothing prints, Chrome blocks the request).
2. The published .exe (or an installer).
3. A test page (test.html, opened from http://localhost) that calls every endpoint: pair, status, print a sample PNG with Urdu text and cut, text print, drawer, mock card sale with polling, cancel.
4. Unit tests for: PNG -> 1-bit raster bytes (width padding, band splitting), ESC/POS command bytes (cut, drawer), the API's token and origin checks, idempotent /card/sale, and the mock terminal.
5. A short API summary at the end of the README that the POS developer can follow.

Known risk to test and report: the POS normally runs inside an iframe of Manager.io (another site). Chrome's local-network rules may block localhost calls from inside such an iframe; it also has an "Open in New Tab" mode (top-level page). Test both if possible and report which works.
