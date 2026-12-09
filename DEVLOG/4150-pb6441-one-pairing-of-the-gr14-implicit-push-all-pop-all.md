## Entry 4150 — 2026-11-29 15:39 PST — PB6441: one pairing of the GR14 implicit PUSH ALL / POP ALL

**The mechanism.** §2023:14.9.28.4 GR14's implicit PUSH ALL / POP ALL reach three consumers, and each paired them with its
own stack loop: `ImplicitFormatOps.Place` and `ConditionalCompilationResult.KeyImplicitOps` word for word, with the same
two `InvalidOperationException` texts, and `LogicalLineConverter.ImplicitBoundaries` a third time, silently skipping an
unmatched POP (R2 finding preprocessor-2--duplication--f1#1).

**Re-probe.** At a14a9e3602 the three loops stood as the note says (ImplicitFormatOps.cs 60-80, ConditionalCompilationResult.cs
58-77, LogicalLineConverter.cs 286-296); `grep -rn "DirectiveStackKind.Push" src` showed no fourth pairing (the
`DirectiveStateStack.Apply` stack is the written-directive stack, whose unsuccessful-POP rule is a different mechanism).

**The fix.** `ExceptionPerformDirectiveScope.Pairs(ops)` returns the (push, pop) index pairs in POP order and owns the
two invariant exceptions; it sits beside `ImplicitOps`, the producer whose invariant ("emits them in pairs") it checks. The
three consumers keep only their predicate. The boundaries' silent skip is gone: `Place` gives each file only whole pairs of
its own, so no real input reaches it unbalanced, and an unbalanced list now throws there as it does in the other two.

**Tests.** `Pairs_MatchesEachPopWithTheLatestOpenPush` and `Pairs_AnUnmatchedOp_Throws_InEveryConsumer` in
`ExceptionPerformSourceFormatScopeTests`. Targeted: the unit filter over ExceptionPerform*, LogicalLineConversionBoundaryDrift,
ReferenceFormatLogicalConversion, DirectiveStateStack and DocCommentShapeDrift tests, `Passed! - Failed: 0, Passed: 113`;
the conformance filter over the PB1066 PERFORM cases, `Passed! - Failed: 0, Passed: 9`; the behavior-neutrality oracle
`compare_oracle.py`, `=== ARCH-ORACLE: IDENTICAL — 23858 cases (baseline a14a9e360221, new b1627305f5cd) ===`;
`semgrep/verify.py` PASS with no rule's count raised; `work.py check` all well-formed. No inventory row: behavior-neutral restructuring.

