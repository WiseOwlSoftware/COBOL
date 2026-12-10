## An inline method invocation resolves its receiver once (PB6378)

Defect: `OoBinder.OoBindInlineInvocation` screened the first receiver for SR2's universal half (§2023:8.4.3.4.3 SR2) with a committing `ResolveSending`, then `OoBindByReceiver` resolved the same identifier again. A function-bearing subscript registers a pre-op per resolution (`StatementBinder.BindPositionTemporary`), so `OBJ OF T (FUNCTION PB6378IX) :: "GETNAME"` activated the function twice (§2023:14.6.4 evaluates an identifier once).

Re-probe on the base tree: two `IX` lines per invocation. Fix: the screen reads the diagnostic-free `Probe(dr0).Item`; `RefuseUniversalInlineReceiver` takes a `DataItem` (the chained-segment call passes `recv.Item`). Sweep: the INVOKE statement arm already probes then resolves once; the other `ResolveSending` sites in `OoBinder` each commit one resolution.

Golden: `conformance-suite/cases/8.4.3.4-Inline-method-invocation/pb6378_receiver_subscript_function_once` (accept 2002; before the fix its output had four `IX` lines, after two). The rule is not introduced by an edition of its own, so no new refusal program: the below-2002 refusal of inline invocation is the existing PB1430 family's. Row closed: none (`closes_rows: []`).

Tests: unit filter over the OO drift classes, 41 passed; `generate.py --check` GREEN.
