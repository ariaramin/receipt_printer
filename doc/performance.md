# Rendering and performance

The Gallery uses nine static thumbnail repaint boundaries and one interactive
printer. The package retains deterministic contour caching, capture budgets,
reduced-motion handling and bounded confetti. No runtime font downloads occur.

Full receipts lay out eagerly to permit complete capture. The Gallery limits
editable item count to 200; use application pagination for much larger documents.
Legacy `ReceiptView.scrollable` remains an explicit viewport API, but the Gallery
does not use it. Preview scrolling belongs to the outer canvas.

Historical profile JSON files are measurements of earlier implementations, not
proof of current Gallery performance. No physical-device benchmark or zero-jank
claim has been made for this redesign.
