## Entry 4187 — 2026-11-30 10:57 PST — R2 batches 4d and 4e filed: 16 notes (PB6542-PB6557) on the paged store, the sharing locks and the value layer

**Batch 4d** reviewed runtime-io-5 at pin 9e65164eb (Workflow wf_221f5e05-959, 58 agents, `--mix new`). `r2_collect.py`
printed `COMPLETE — pairs 5 · upheld 11 in 11 mechanism(s) · refuted 1 · leads 22 · invalid 3 · already tracked 10`. It
filed PB6542-PB6552. Two of them are defects:
- PB6548: `SidecarRegionLocks.Hold` leaks a published, locked holder file when the look after publication throws.
- PB6549: the record-lock presence byte is published with its result discarded, so a refused publication hides
  every record lock of the endpoint from other run units.

The rest are Extract, Unify, Data-ize and Modernize findings: the native OS bindings, the paged store's page size and
upward reach, BTree as a god class, the file-lock protocol written three times, the record-lock ceiling exemption,
DllImport, B-tree page re-decoding and WeightedKeyOrder's string conversions.

**Batch 4e** reviewed runtime-values-3 and runtime-io-1 (wf_b2abe376-8d2, 110 agents). `r2_collect.py` printed
`COMPLETE — pairs 10 · upheld 5 in 5 mechanism(s) · refuted 5 · leads 67 · invalid 0 · already tracked 11`. It filed
PB6553-PB6557:
- PB6553: mcs.json is read twice, with different JSON options.
- PB6554: CobolFloat has a second binary64 decomposition.
- PB6555: there are three 256-bit divisions.
- PB6556: the zoned sign layout is decided in five places.
- PB6557: about thirty raises spell their exception name inline.

Each batch's measured cost record joins `model_rules.json` `cost.r2.batches`. The filer keyed findings by (pin, id)
(PB6517's notes branch), and `audit_code_citations.py --check` printed `⛔ 0 finding(s)`. Under PB6526's order, the
remaining low-churn production shards are runtime-io-6, runtime-control-1 and -2, runtime-values-1 and
editions-diagnostics-2.

