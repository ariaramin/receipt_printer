# Security policy

## Scope

`receipt_printer` provides Flutter receipt UI, not payment processing or Bluetooth,
USB, network-printer or ESC/POS transport.

| Version | Supported |
| --- | --- |
| 1.x | Yes |
| < 1.0 | No |

## Reporting a vulnerability

Use [GitHub private vulnerability reporting](https://github.com/ariaramin/receipt_printer/security/advisories/new)
for suspected vulnerabilities. Do not include vulnerability details in a public
issue.

Do not disclose vulnerability details, exploit payloads, credentials or customer
data in public issues. Issue templates are not private.

A report should contain the affected version/revision, environment, impact and a
minimal reproduction with synthetic data. Do not test against other people's
systems. Disclosure timing must be agreed with the maintainer.

## Data boundaries

The Gallery in `example/` edits receipts in memory and copies generated Dart to
the clipboard on request. It does not save drafts, import JSON, upload receipts,
create accounts or run analytics. Refreshing discards changes. The GitHub badge
requests the public repository's star count; it sends no receipt content.
External HTTP(S) links open only on request, with their opener detached.

- Treat receipt text, clipboard output, QR/barcode payloads and PNG exports as
  potentially sensitive. Remove personal/payment data before sharing.
- Validate untrusted data before constructing models. The package checks money
  ranges and code payloads; your app owns authorization and business validation.
- Generated Dart escapes user strings, but review code before adding it to an app.
- Rendering a QR code does not validate its destination. Custom builders and
  audio callbacks are application code and remain the caller's responsibility.
- Capture budgets limit image dimensions and pixels, not total application memory.
- Native audio integration is app-owned. Browser audio requires activation and
  may be blocked; failures must not interrupt the visual interaction.

Remote persistence, telemetry or untrusted asset imports require a separate
privacy and security review. Local tests are not a comprehensive security audit.
