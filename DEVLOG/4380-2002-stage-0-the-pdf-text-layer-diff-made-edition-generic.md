## Entry 4380 — 2026-12-04 19:04 PST — 2002 Stage 0: the PDF text-layer diff made edition-generic and run on 2002 (PB6764, PB6765)

`scripts/spec/text_layer_diff.py` (PB6135) was 1985-only. It now takes a required `--edition {1985,2002}`; one `Run` row
per edition (`RUNS`) names the PDF and Markdown (from `spec_pdf.EDITIONS`), the ledger, the committed result
`TEXT-LAYER-DIFF-<edition>.json`, the OCR cache, the removed pages, and whether the Markdown was converted from that text
layer. 2002's was (text_layer.py, PB4813), so a 2002 page is read as the converter read it: its words, its rows top to
bottom, a two-column page by column, the running header and footer dropped by the converter's own rule, now the functions
`is_header`, `footer_of`, `read_spans` and `split_columns` that `convert` itself calls. The gate gains TEXT LAYER DIFF 2002.

Measured before building: all 882 pages of the 2002 PDF carry a text layer; the Markdown's `## Page N` headings run
1..882. 1985 after the generalization (fresh tesseract cache, 606 pages): verdict identical to main, the JSON changed in
`inputs.script_sha256` only. Five Markdown-reader defects the first 2002 run exposed were then fixed (HTML references,
hard-break backslash, backslash escapes, `&lt;...&gt;` read as a tag, a non-ASCII word dropped); on 1985 they moved only
the `&#42;` and `\*` rows (LIKELY-ERROR 198 to 195, UNEXPLAINED 554 to 552).

2002 result: `39 likely error(s) · 119 unexplained on 26 page(s) · 4 uncovered · 809 punctuation/case`. 157 of the 162
rows left for a reader sit in tables whose multi-line cells the layer and tesseract read row by row; the sampled
LIKELY-ERROR rows are that class, not Markdown errors (PB6764). PB6765 records that 2002 Stage 0 runs on this diff, not a
reading pass. No Markdown was repaired here.

