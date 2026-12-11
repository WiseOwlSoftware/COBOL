## PB6244 step 1 landed (2026-12-11): `FrontendResult`; the four extractions remain

Landed with PB6242 (the same tree carries the debugging-mode fact): `FrontendDriver.Parse` returns the immutable
`FrontendResult` (`Tree` or null, `LineMap`, `Directives`, `Areas`, `CopyNames`, `ListedPass`) from every exit, the eleven mutable
last-parsed-source properties are deleted, `ListedPass` is the public record of the listing facts, every caller (`CompilerDriver`,
`ListingFacts.DepositFrontend`, `ParseNodeReader`, 66 test files) reads the result, and DESIGN-architecture-review §8.3 has the
`Frontend.Pipeline.FrontendDriver` row. The failure arm now carries the failing pass's `Areas` and `CopyNames` (they stayed at their previous values
before; no reader asks them of a parse with no tree). A pass's working line map is `areas.LineMap`, not a driver property.

Not done, still this note's (the decision of 2026-12-10, step 2, one extraction per commit with the §4 oracle IDENTICAL after each):
`ImplicitOpFixedPoint`, `TextStages`, `GroupParse`, `DebuggingLineSyntax`, and the options record. Status is `half` until they land.
