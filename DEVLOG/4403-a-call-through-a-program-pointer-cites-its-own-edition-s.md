## Entry 4403 — 2026-12-05 03:31 PST — A CALL through a program-pointer cites its own edition's CALL rules (PB6782)

Re-probe on this tree: a program-pointer CALL at `--std 2002` still cited §2023:14.9.4.4 in every failure message, because `ProgramRegistry.CallPointer` took no `CallSiteRules`, so the NULL-pointer, recursive-call, not-found and resources failures all named the 2023 clause.

Fix, one mechanism: `ProgramTable.CallPointer` and `ProgramRegistry.CallPointer` take the site's `notFoundRule`, `resourcesRule`, `recursiveCallRule` and a new `pointerNullRule` (`CallSiteRules.PointerNull`; the NULL raise was the same defect, EC-PROGRAM-PTR-NULL sits in the first sentence of CALL GR3 b at 2002/2014). `CallEmitter.SiteRulesText(pointer: true)` emits them from `EditionInfo.CiteRule`; no forwarder, the shipped signatures are `*REMOVED*` in `PublicAPI.Unshipped.txt` with the new ones. Sibling arm swept: `CallFunctionPointer` raises EC-FUNCTION-* names, which `ExceptionNameRule` already handles, and the by-name arm is PB6760's.

Golden: `RunTimeMessageEditionCitationTests.ACallThroughAProgramPointer_CitesTheCallStatementRuleOfItsEdition`, six cases (NULL pointer and recursive call, 2002/2014/2023), 21 of 21 in the class pass. Ratchet `runtime-message-2023-ratchet.json`: ProgramTable.cs 8 to 7, CallSiteRules.cs 3 to 4.

