## PB6244 decision (2026-12-10): `FrontendResult` first, then the four extracts; scheduled, owner DESIGN-architecture-review §8.3

Not done in this branch: the note's four extracts and the immutable result are one change over a type with about 80 test call sites
(`FrontendDriver`, see the 2026-11-30 addendum), proven only by the §4 oracle over the whole population. The decision for the wave:
step 1 is `FrontendResult` (Tree or null, LineMap, Directives, Areas, CopyNames, ListedPass) returned from every exit, which also
carries PB6242's debugging-mode fact; step 2 extracts `ImplicitOpFixedPoint`, `TextStages`, `GroupParse` and `DebuggingLineSyntax`
(the four reporters of the 1985 debugging-line rules) one per commit with the oracle `IDENTICAL` after each; the DESIGN-architecture-review §8.3 row is added in step 1. Tag: 1985
stays, since `DebuggingLineSyntax` is the COBOL-85 both-ways debugging-line rule set.
