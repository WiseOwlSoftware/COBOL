## Entry 4191 — 2026-11-30 11:39 PST — R2 batch 4f filed: a COMBINED-DATETIME wrong answer (PB6560) and a reachability gap (PB6559)

**Batch 4f** reviewed runtime-values-1 at pin 9e65164eb (Workflow wf_b48ddbec-213, 50 agents, `--mix new`).
`r2_collect.py` printed `COMPLETE — pairs 5 · upheld 2 in 2 mechanism(s) · refuted 0 · leads 20 · invalid 0 · already
tracked 17`. Two notes were filed:
- **PB6560 (defect):** the exact lane of COMBINED-DATETIME multiplies the integer date by 10^(scale+5) without a
  check, so a seconds argument with a fine scale wraps modulo 2^128.
- **PB6559 (Data-ize):** the emitter composes runtime member names by string concatenation, so reachability cannot see
  16 CobolIntrinsics members that the census calls test-only or unreachable.

The batch's measured cost record joins `model_rules.json` `cost.r2.batches`.

