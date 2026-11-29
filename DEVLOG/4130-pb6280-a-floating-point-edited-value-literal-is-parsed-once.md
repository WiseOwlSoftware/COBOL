## Entry 4130 — 2026-11-28 22:10 PST — PB6280: a floating-point edited VALUE literal is parsed once

`ValueInitializer.EditedImageOfNumericValue` composed a floating-point numeric-edited item's VALUE image by asking
`TryParseFloatLiteral(raw, out _, out _)` only for its bool, then re-parsing the same text twice in the local
functions `ParsedSig` and `ParsedExp`, each discarding the bool (CA1806, R2 finding `codegen-1--modern-csharp--f1#2`).
The re-probe on this tree found the shape unchanged at ValueInitializer.cs:326-339.

Fix: the floating-point arm keeps the one parse's significand and power of ten (the figurative ZERO keeps 0E0) and
passes them to the same `RuntimeApi.EditComposeFloat` call; `ParsedSig` and `ParsedExp` are deleted. A literal that
fails to parse still yields null, so the caller's fallback is unchanged.

Sibling sweep: `grep -rnE "out _, out _"` over src finds only `FunctionValueLane.Literal`, a pure predicate that keeps
the bool (not CA1806). Discarded `int.TryParse` of a level number remains in `DataBinder.cs:738` and
`ReportSectionBinder.cs` (782, 1615, 2002, 2169, 2386); it is another mechanism (level-number parsing written
several times in the binder) and is reported as a lead.

No golden: behavior-neutral (no inventory row; `closes_rows: []` with its reason). Targeted tests: Unit drift tests
naming ValueInitializer plus `~Edit` 5254/5254 passed; conformance `pb66_float_*` / `pb99_floating_*` 6/6 passed
(they seed `VALUE 1.5E+3`, `VALUE ZERO` and comma-mode `VALUE 1,5E+3` float-edited items). Neutrality: the
DESIGN-architecture-review §4 oracle, `=== ARCH-ORACLE: IDENTICAL — 23833 cases (baseline 9ee2c7f38153, new ec984ba1686f-dirty) ===`.

