## Entry 4122 — 2026-11-28 19:44 PST — The 4.2.2 conformance-checking suboption: `--conformance-checking on|off`

kb/Work PB6127 (wave 20262186 group H). ISO §2023:4.2.2 requires the warning mechanism to "provide a suboption for selection or suppression of
checking for violations of the set of conformance rules specified in 14.8.2, Parameters and 14.8.3, Returning items, and in 9.3.8.2.3,
Conformance between interfaces", and PB2652's `--suppress` is not it (an error is never muted). **Re-probe:** a PIC 9(4) argument BY REFERENCE
to a PIC X(4) formal of a `CALL ... AS NESTED` is COBOL1688 and no option let it compile.

**Fix.** One option, `--conformance-checking on|off` (default on), carried as `CompilerDriver.Options.ConformanceChecking` to
`EditionContext.ConformanceChecking` and asked at the one place each rule is asked: `ParameterConformance` (`ChecksConformance`,
`CountViolated`, `CheckArgument`, `ContentConformanceReason`, `ReturningConformanceReason`, `GateFigurativeEdition`), the CALL, INVOKE and
function-identifier binders' count and returning-item presence checks, INVOKE's address-identifier and by-reference relations, and
`OoConformance.ValidateOverrideSignatures` / `ValidateImplements` for §2023:9.3.8.2.3. What is no conformance rule stays asked (the statement's
syntax rules, the carrier residue, an argument with no formal, the selection of an inherited prototype). The design is INTERPROGRAM_DESIGN D9
and `kb/Work/PB6127/2026-11-28-conformance-checking-suboption.md`; the option reaches an expansion's own compilation, the listing's options section
and the CLI help, and is no input of a skeleton's meaning (`CompileStateDriftTests`).

**Witnesses.** `ConformanceCheckingSuboptionTests` (CALL by reference, by content, count shortfall, an argument beyond the last formal stays refused,
returning presence both ways, function-identifier, INVOKE through an interface, override; each refused on and compiled off at 2002, 2014, 2023),
`CliParserTests.ConformanceChecking_IsOnByDefault_AndTakesOnOrOff`, and the suite's `pb6127_conformance_checking_off_compiles` (option
`conformance-checking: off`, output `0007` / `DONE`) and `pb6127_conformance_checking_on_refuses` (COBOL1688). No inventory row carries §2023:4.2.2, so no row closes.

Review round 1: an IMPLEMENTS pair stays asked under off (the emitted class realizes the prototype signature; measured a backend failure CS0535 otherwise), and a CALL RETURNING item the callee does not declare stays asked, as INVOKE does; D9 and the note say so, and two tests pin both.

