## Entry 4251 — 2026-12-01 14:59 PST — PB6475: an intrinsic argument position has one declaration, an ArgClass in the function's schema; PB6626 retired: CobolErrorStrategy.Report leaves no stale fault verdict; PB6618: a replaced repository file that no longer carries the unit is reported replaced, not malformed

### PB6475: an intrinsic argument position has one declaration, an ArgClass in the function's schema

kb/Work PB6475 (an R2 finding of the PB1754 architecture review, data-binding-5) found two declarations of each intrinsic argument
position's class, keyed by the same one-character codes: the catalog row's unaudited `IntrinsicSig.ArgKinds` string and the audited
`IntrinsicArgumentRules.Verified` schema. The class screen read only the schema, but four other readers still read the string: the
binder's locale-name dispatch (`EndsWith('l')`), its MAX/MIN polymorphism test (`== "p"`), the locale binder's operand count
(`Length - 1`) and the FLAG-85 e / FLAG-NATIVE-ARITHMETIC pass (`ArgKind(i)`).

**The mechanism.** `ArgClass` (None, Numeric, Integer, AlphabeticAlphanumericOrNational, AlphanumericOrNational, Concat, Boolean,
Polymorphic, Unscreened, NumericDataItem, OrderingName, LocaleName) replaces the char codes in `ArgRule`, `ArgSchema`, `Admissible` (now
exhaustive, throwing on an undispositioned member) and `NonOperandArgumentKinds`. `ArgKinds` and `ArgKind(i)` are gone from
`IntrinsicSig` and its 94 rows. A schema lists positions in WRITTEN order with a name position included: STANDARD-COMPARE is
`[s, s, OrderingName, Integer]`, as Table 21 numbers it ("Ord3, Int4"), and each LOCALE function ends in `LocaleName`. `ArgSchema.At`
counts OPERANDS past a name position, so every operand-indexed reader (the screen, `MatchedPositions`, `IsIntegerPosition`,
`ArgumentRunIsAllNumeric`, `ConstantArgumentClause`) is unchanged; `WrittenAt` answers the parse-tree walk. The readers now ask
`HasLocaleName`, `IsPolymorphic`, `OperandCount` and `IntrinsicArgumentRules.FlagsAsArithmetic(sig, written)`.

**The one judgement.** The flagging pass treated the ALGEBRAIC trio's argument as arithmetic (the old "n" hint), and a probe shows it
is observable: `MOVE FUNCTION HIGHEST-ALGEBRAIC(B) TO R` over a BINARY-LONG B under ARITHMETIC IS STANDARD draws COBOL7391 at --std
2002. To keep the wave behaviour-neutral the trio left `DeliberatelyUnscreened` for a Verified row of class `NumericDataItem`
(§2023:15.43.3 AR1 / §2023:15.58.3 AR1 / §2023:15.83.3 AR1), which has no Admissible set (BindAlgebraicFold still owns the rule in full)
and which the flagging pass asks as arithmetic. The probe still draws COBOL7391 after the change.

**Neutrality.** `python scripts/arch/compare_oracle.py`: `=== ARCH-ORACLE: IDENTICAL — 24062 cases (baseline a99ded3b950f, new
a99ded3b950f-dirty) ===` (a first run caught the STANDARD-COMPARE schema's clause text changing in two refusal messages; the clause was
restored). The flagging pass's written-position answers were compared function by function against the deleted strings: the only
differences are positions past a function's maximum argument count (an arity error already) and FIND-STRING, a 2023 function outside the
directive's [2002, 2023) window.

**Tests.** `IntrinsicArgumentClassDriftTests` gains `TheCatalog_DeclaresNoArgumentClassColumn`, `EveryArgClassMember_HasADisposition`
and `EveryUnscreenedPosition_IsOwnedByANamedBinderArm`; `IntrinsicRealArgDriftTests` scopes on the schema instead of the deleted column;
four catalog-row regexes lose the column. Targeted runs: Unit `Passed! - Failed: 0, Passed: 4568`; RepoDrift `Passed! - Failed: 0,
Passed: 270`; Conformance (stdcmp, locale, flag-native, pb1-, algebraic) `Passed! - Failed: 0, Passed: 522`. Design docs
(DESIGN-locale-facility §4.8 and T-C; DESIGN-architecture-review §8.3's R0-0020 row) describe the one column.

### PB6626 retired: CobolErrorStrategy.Report leaves no stale fault verdict

Probed the suspicion that an early return of `Report` leaves the previous fault's `OrphansItsTail` or `NamedAReservedWordUse` for the next recovery. Four differential programs (a reserved-word entry name, then a stray END-IF or a doubled ELSE) gave the same later diagnostics with and without the first fault. Both flags are read only inside `Covered`, which every proceeding report rewrites, and `BeginUnitTailDiscard` retires `OrphansItsTail` on use. A reset at the top of `Report` would drop the verdict a re-met fault keeps on purpose, so the code is unchanged and the note is retired with the probe as evidence. Audits: see the commit.

### PB6618: a replaced repository file that no longer carries the unit is reported replaced, not malformed

Re-probe: `MetadataRepositoryProvider.Load`'s re-locate (PB6296) passed `RepositoryReadFailure.None` to `ReportFileFault`, whose
default arm is REPO-4 (COBOL5965, "malformed record"), so a file replaced by a different build was called damaged. `NoRepositoryRecord`
and `TooLarge` fell to the same default. Fix: `ReportFileFault` reports `None` as REPO-3 (COBOL5964) "the file was replaced while this
compilation read it; compile again", and `NoRepositoryRecord`/`TooLarge` as REPO-3; the dead `again.Reason ??` fallback is deleted
(`FindInFile` always carries a reason on a miss). The REPO-3 catalog text names the replaced-file case. New
`RepositoryRelocateTests` (two tests) replace the file between locate and `Load` and assert COBOL5964 with the right sentence.
Targeted tests: RepositoryRelocateTests, RepositorySchemaDriftTests, RepositoryLocatorTests green.

