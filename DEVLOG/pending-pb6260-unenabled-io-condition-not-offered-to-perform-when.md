## A condition whose checking is not enabled no longer reaches an exception-checking PERFORM's WHEN phrases

PB6260. The generated `__IoCheckEc` hook asked ExceptionState.RunTopFrame for a Format-3 PERFORM WHEN frame on its
unsuccessful arm with no enablement test, while its success arm (`if (!__en) return`), its SetIo and its USE tiers all
gated on `__en`. A READ past end of file under `>>TURN EC-I-O-INVALID-KEY CHECKING ON` ends with status 10, whose
condition EC-I-O-AT-END is not enabled; the frame still selected `WHEN OTHER`, and because the selection was no longer
NoHandler the USE declarative never ran. Re-probe at this tree before the fix: `OTHER-A` displayed and no `DECL-F 10`.

Fix: `__sel = __en ? ExceptionState.RunTopFrame(__ec!, __f) : DispatchResult.NoHandler;` (§2023:14.6.13.1.1: a condition
whose checking is not enabled is not raised; §2023:14.9.28.4 GR14, GR17). Sibling sweep of every other
`EcDispatchExpr`/`EmitSelection` raise site (size, search, call, messaging, conditions): each is already inside an
enabled-name test, so the I-O hook was the only arm without one.

Goldens: `pb6260_f3_when_other_skips_unenabled_io` (2023: not-enabled AT-END reaches only the USE declarative; enabled
AT-END selected by WHEN OTHER and by a specific WHEN) and its refusal below 2023,
`pb6260-f3-when-other-unenabled-io-below-2023`. No inventory row closes.
