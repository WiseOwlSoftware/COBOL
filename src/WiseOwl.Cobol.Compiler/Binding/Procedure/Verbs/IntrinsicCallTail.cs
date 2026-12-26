// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Editions.Intrinsics;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>What every intrinsic call ends in, whatever read its argument list: the catalog row's arity, the §2023:15.3 argument-class screen, the
/// §15.x.1 result type and the bound node. A binder of one function's format reads the phrases and operands and calls
/// <see cref="PhraseCall"/>.</summary>
internal sealed class IntrinsicCallTail(BinderContext ctx)
{
    /// <summary>Why the parenthesis after the name of a function that permits no arguments has no place, for the refusal of what
    /// <see cref="IntrinsicBinder.ReadListsByDefinition"/> found no list for.</summary>
    internal string ParenthesisNotOfTheFunction => "the function's definition permits no arguments, so the left parenthesis after its name does not "
        + "begin an argument list (" + ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.3.2", "§2023:8.4.3.2.3 SR6", "§2002:8.4.2.2.2 SR4", "§2014:8.4.2.2.2 SR6")
        + "), and no expression in parentheses can begin here";

    /// <summary>⛔ A CALL HAS A TYPE ONLY WHEN ITS ARGUMENTS GIVE IT ONE. When an argument of <paramref name="call"/> was refused (by a rule of the function
    /// itself, <paramref name="screened"/>, or because the operand is itself a refusal), the call keeps the type its function has whatever the arguments are,
    /// and is a refused operand where there is none (<see cref="IntrinsicResultType.KnownWithRefusedArguments"/>), so no statement judges a
    /// category no argument list gave.</summary>
    internal BoundExpr TypedCall(BoundIntrinsicCall call, bool screened)
    {
        if (!screened && !call.Args.Any(IsRefusedOperand)) return call;
        return IntrinsicResultType.KnownWithRefusedArguments(call.Sig, call.Args, call.Arithmetic) is not { } known
            ? BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {call.Sig.Name} arguments")
            : known == call.ResultType ? call
            : call with { ResultType = known };
    }

    internal static bool IsRefusedOperand(BoundOperand argument) => argument is BoundOperandError or BoundComputedOperand { Expr: BoundExprError };

    /// <summary>⛔ THE ONE ROW-ARITY SCREEN: <paramref name="given"/> arguments against the catalog row's
    /// <see cref="IntrinsicSig.MinArgs"/>..<see cref="IntrinsicSig.MaxArgs"/>, reported as COBOL1504 citing
    /// <paramref name="citation"/> (§2023:15.3 on the generic path, the function's own general format on an arm whose
    /// arguments are a positional walk). True when the count is refused. A function whose format interleaves phrase keywords with its operands
    /// (TRIM, FIND-STRING, SUBSTITUTE, CONVERT, MODULE-NAME, NUMVAL-C) states its form rule in its own words, since the
    /// count of written arguments is not its operand count.</summary>
    internal bool RowArityRefused(IntrinsicSig sig, long given, string citation)
    {
        if (given >= sig.MinArgs && given <= sig.MaxArgs) return false;
        if (!sig.PermitsArgumentsAt(ctx.Edition.Edition))
        {
            ctx.Edition.Error(DiagnosticArms.IntrinsicFunctionFormInvalid.Function, sig.Name, ParenthesisNotOfTheFunction);
            return true;
        }
        ctx.Edition.Error(DiagnosticArms.IntrinsicFunctionFormInvalid.FunctionTakesArgumentGiven, sig.Name,
            sig.MinArgs == sig.MaxArgs ? $"{sig.MinArgs}" : sig.MaxArgs == int.MaxValue ? $"at least {sig.MinArgs}" : $"{sig.MinArgs}..{sig.MaxArgs}",
            given, citation);
        return true;
    }

    /// <summary>⛔ THE ONE TAIL OF A PHRASE-BEARING FUNCTION. STANDARD-COMPARE, the LOCALE functions, the case
    /// functions' LOCALE phrase, TRIM, FIND-STRING, SUBSTITUTE, CONVERT, MODULE-NAME, NUMVAL-C / TEST-NUMVAL-C and the
    /// EXCEPTION-FILE file-connector argument each READ their phrases and operands from the general format (the positional
    /// walk is the format's own rule), and then end HERE: the §2023:15.3 argument-class screen over the operands read
    /// (<see cref="CheckArgumentClasses"/>), the phrase's own rules that read screened operands
    /// (<paramref name="screenedRules"/>: SUBSTITUTE's zero-length argument-2, CONVERT's §2023:15.19.3 format rules,
    /// NUMVAL-C's currency content and injection), and the §15.x.1 result type (<see cref="IntrinsicResultType.Resolve"/>),
    /// unless the phrase itself selects the type (<paramref name="category"/>: CONVERT's destination-format, the
    /// §2023:15.19.1 table the arguments cannot answer). The caller adds its phrase facts with a <c>with</c>.
    /// <para>Every arm returns through this one node, so the class screen is applied in one place and no arm hard-codes a category
    /// (a national argument-1 would otherwise move into PIC X unrefused).</para></summary>
    internal BoundIntrinsicCall PhraseCall(IntrinsicSig sig, List<BoundOperand> operands, Action? screenedRules = null,
        PicCategory? category = null)
    {
        CheckArgumentClasses(sig, operands);
        screenedRules?.Invoke();
        return new BoundIntrinsicCall(sig, operands,
            category ?? IntrinsicSig.CategoryOf(IntrinsicResultType.Resolve(sig, operands, ctx.Options.Arithmetic)))
            { Arithmetic = ctx.Options.Arithmetic };
    }

    /// <summary>
    /// Screen every argument's CLASS against the function's ONE argument schema (<see cref="IntrinsicSig.Schema"/>;
    /// ISO §2023:15.3 argument types).
    /// </summary>
    /// <remarks>
    /// <para>
    /// Rejects under strict conformance and warns under <c>--permissive</c>, matching DA6/<c>COBOL0844</c>,
    /// which settled the same question for §2023:8.8.1.1 arithmetic operands — the leniency is
    /// dialect-gated, never silent.
    /// </para>
    /// <para>
    /// ⚠ Binding CONTINUES after a violation rather than returning a <c>BoundExprError</c>. The argument is
    /// well-formed, its class is merely wrong, so the rest of the call still binds and later rules still report —
    /// which is what lets one compile name every bad argument in a statement instead of the first. Under
    /// <c>--permissive</c> the existing coercion runs unchanged, so the leniency is the existing
    /// behaviour and not a second code path.
    /// </para>
    /// </remarks>
    /// <returns>The positions whose argument is not what the position takes: of a class it excludes, or no data item where it asks for one.</returns>
    internal IReadOnlySet<int> CheckArgumentClasses(IntrinsicSig sig, IReadOnlyList<BoundOperand> args)
    {
        // The argument rules are the function's, so an edition that lacks the function has none to ask (kb/Work PB9223).
        if (IntrinsicAvailability.Refuses(sig, ctx.Edition)) return System.Collections.Frozen.FrozenSet<int>.Empty;
        List<(DiagnosticCursor At, DiagnosticMessage Where, bool Coercible)>? violations = null;
        var refused = ArgumentViolations(sig, args, (where, coercible) => (violations ??= []).Add((ctx.Edition.Cursor, where, coercible)));
        if (violations is null) return refused;
        // --permissive accepts the CALL where it accepts every violation of it; beside one it does not relax, the sentence would promise a
        // compilation that fails (kb/Work PB9224).
        bool accepted = violations.TrueForAll(v => v.Coercible);
        foreach (var (at, where, coercible) in violations)
        {
            using var _ = ctx.Edition.At(at);
            if (!coercible)
                ctx.Edition.Error(where);
            else if (ctx.Edition.Permissive)
                ctx.Edition.Warning(DiagnosticArms.IntrinsicArgumentClass.AcceptedUnderPermissiveExistingCoercion, where.In(ctx.Edition.Edition));
            else if (accepted)
                ctx.Edition.Error(DiagnosticArms.IntrinsicArgumentClass.PermissiveAcceptsCoercionExtension, where.In(ctx.Edition.Edition));
            else
                ctx.Edition.Error(where);
        }
        return refused;
    }

    /// <summary>Tells <paramref name="report"/> each argument rule the call <paramref name="sig"/>(<paramref name="args"/>) breaks, and
    /// whether the <c>--permissive</c> coercion covers it, with the edition context at the argument that breaks it.</summary>
    /// <returns>As <see cref="CheckArgumentClasses"/>.</returns>
    private IReadOnlySet<int> ArgumentViolations(IntrinsicSig sig, IReadOnlyList<BoundOperand> args, Action<DiagnosticMessage, bool> report)
    {
        // §2023:15.3's trailing block: "A variable-length group shall be referenced as an
        // argument to a function only when explicitly permitted in the function definition." Exactly TWO
        // definitions permit one — §2023:15.50.4 RV7/r8 (LENGTH) and §2023:15.14.4 RV6/r7 (BYTE-LENGTH) define the
        // variable-length-group value — so every other function rejects one, tested by the
        // §2023:8.5.1.12.1 definition (IsVariableLengthGroup — an ODO group is FIXED-length and stays legal).
        // Placed BEFORE the no-schema early-return: a
        // deliberately-unscreened function is unscreened for CLASS, not for this shape rule.
        // An operand is named by the number the general format gives it (ArgSchema.NumberOf), which its place in the list is not
        // where an optional name stands before it.
        var schema = sig.Schema;
        // Every rule below is of a POSITION in the list as a table(ALL) writes it out (ArgSchema.WrittenOut).
        var written = ArgSchema.WrittenOut(schema, args).ToList();
        if (sig.Id is not (IntrinsicFunction.Length or IntrinsicFunction.ByteLength))
            foreach (var (operand, i) in written)
            {
                using var _ = ctx.Edition.On(operand);
                if (operand is BoundFieldOperand { Place.DescribedItem: { IsGroup: true } g }
                    && LengthBinder.IsVariableLengthGroup(g))
                    Report(DiagnosticArms.IntrinsicArgumentClass.FunctionArgumentVariableLengthGroupAdmits.With(sig.Name,
                        schema?.NumberOf(i) ?? (i + 1).ToString(System.Globalization.CultureInfo.InvariantCulture), g.DisplayName, IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.3"),
                        IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.50.4 RV7"),
                        IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.14.4 RV6")));
            }

        // ⛔ Driven by the SPEC-VERIFIED table, the function's one argument schema (an unaudited per-function hint would declare
        // BYTE-LENGTH "s" where §2023:15.14.3 admits any class, and default an empty row to numeric, rejecting legal programs). A function with no schema is not
        // screened, so this can only ever ADD rejections that a cited §15 rule demands. `schema.At(i)` counts OPERANDS: a
        // name position its binder consumed (an ordering-name, a locale-name) is no operand.
        var refusedPositions = new HashSet<int>();
        if (schema is null) return refusedPositions;

        // PER-POSITION. `schema.At(i)` is null for a position the clause does not describe —
        // UNSCREENED, never screened by whatever the previous position declared, which is exactly the mistake a
        // one-kind-per-function table forced on FIND-STRING and the FORMATTED-* family.
        foreach (var (operand, i) in written)
        {
            if (schema.At(i) is not { } rule) continue;
            using var _ = ctx.Edition.On(operand);
            // "Argument-N shall not be a zero-length literal" — a LENGTH rule, not a class one,
            // so it is tested beside the class rule rather than through it. SIX §15 clauses state it (NATIONAL-OF's, MAX, MIN, ORD-MAX,
            // ORD-MIN and STANDARD-COMPARE) from COBOL-2014 on. The earlier editions have no zero-length literal, which COBOL0900 says of the literal itself.
            // ⚠ THE TEST IS ON THE LITERAL, NOT ON THE LENGTH. A zero-length ITEM is legal in every one of these
            // positions — the clauses each say "zero-length LITERAL" — so screening on width would reject legal
            // source, which would turn conforming programs away.
            if (ConstructRegistry.IsAvailable(ctx.Edition.Edition, Constructs.ZeroLengthLiteral2014) && rule.NoZeroLengthClause is { } zlClause && operand is BoundStringLiteral { IsZeroLength: true })
                Report(DiagnosticArms.IntrinsicArgumentClass.FunctionArgumentZeroLengthLiteralDoes.With(sig.Name, schema.NumberOf(i),
                    EditionInfo.Designated(IntrinsicCitations.ClauseSince2002(ctx.Edition.Edition, sig.Id, zlClause))));
            // The position's OTHER predicates — width, operand shape, the strong-type exclusion —
            // each its own rule with its own clause; the class kind below is the last of them, not the only one.
            // A "shall be a data item" violation is about the operand's SHAPE (a literal or an expression written where
            // an item is required), which no --permissive coercion relaxes: it stays an error
            // (§2023:15.48.3 AR3); IntrinsicArgumentRules.IsCoercible says which predicates are.
            // A predicate is asked only at an edition whose rule states it (ArgPredicate.Since).
            // An operand that is not the DATA ITEM its position requires (a literal, a figurative, an expression) is one
            // mistake, whatever its class: the shape diagnostic is its one report, and the class is not asked of it
            // (`FUNCTION TRIM(5)` is refused once, by §2023:15.96.3 AR1's "data item", not again for class numeric).
            // A length rule measures characters, and an operand of a class the position refuses holds none the rule could count
            // ("shall be of class alphabetic, alphanumeric, or national and shall be at least one character position in length",
            // §2023:15.57.3 AR1): the class diagnostic is that operand's one report (kb/Work PB7989).
            string? classViolation = IntrinsicArgumentRules.Violation(rule, operand, ctx.Edition.Edition, ctx.Options.Arithmetic, sig.Id);
            bool notADataItem = false;
            foreach (var p in rule.Predicates)
                if (p.AppliesAt(ctx.Edition.Edition.Year)
                    && (classViolation is null || p.Kind is not (ArgPredicateKind.MinWidth or ArgPredicateKind.ExactWidth))
                    && IntrinsicArgumentRules.PredicateViolation(p, operand, OperandWidth.KnownWidth(operand), ctx.Edition.Edition, sig.Id) is { } pWhy)
                {
                    bool coercible = IntrinsicArgumentRules.IsCoercible(p, rule, operand);
                    Emit(DiagnosticArms.IntrinsicArgumentClass.FunctionArgument.With(sig.Name, schema.NumberOf(i), pWhy), coercible);
                    notADataItem |= p.Kind is ArgPredicateKind.DataItemOnly
                        || (!coercible && p.Kind is (ArgPredicateKind.DataItemOrLiteralOnly or ArgPredicateKind.IntegerDataItemOrLiteralOnly));
                }
            if (notADataItem) { refusedPositions.Add(i); continue; }
            if (classViolation is not { } why) continue;
            refusedPositions.Add(i);
            // A date and time format is read when the program is compiled, so no coercion gives it another class.
            bool isRead = i == 0 && DateTimeFormatArgument.Of(sig.Id) is not null;
            Emit(DiagnosticArms.IntrinsicArgumentClass.FunctionArgument2.With(sig.Name, schema.NumberOf(i), why,
                    IntrinsicCitations.Clause(ctx.Edition.Edition, sig.Id, rule.Clause)),
                coercible: !isRead && IntrinsicArgumentRules.IsClassCoercible(rule, operand));
        }

        // CROSS-ARGUMENT — §2023:15.59.3 AR2 and its siblings, which no per-position check can see.
        if (IntrinsicArgumentRules.CrossViolation(schema, written, refusedPositions, ctx.Edition.Edition, sig.Id) is ({ } disagreeing, { } cross))
            using (ctx.Edition.On(disagreeing))
                Emit(DiagnosticArms.IntrinsicArgumentClass.Function.With(sig.Name, cross), coercible: !IsNumberBesideUnreadableText());

        // CONCAT's USAGE halves: §2023:15.18.3 AR2 "If any argument is usage national, all arguments
        // shall be usage national, otherwise all arguments shall be usage display", and r3 "If argument-1 or
        // argument-2 is numeric, it shall be usage display or national and shall be an unsigned integer" — the
        // StaticUsageOf axis (the same shared reader the BASECONVERT/CONVERT screens ride), which a class kind
        // structurally cannot carry. Static shapes only; a runtime-shaped operand (a group, a figurative) fails open.
        if (sig.Id == IntrinsicFunction.Concat) CheckConcatArgs(schema, written, (where, operand) =>
        {
            if (!written.Exists(w => refusedPositions.Contains(w.Position) && ReferenceEquals(w.Operand, operand)))
                Emit(where, OperandClass.HasCharacters(operand));
        });

        // MAX and MIN return the content of an argument and take their type from the argument types (§2023:15.59.1, §2023:15.63.1), and no
        // type is given for a number beside text: there is no result to coerce to. ORD-MAX and ORD-MIN return an ordinal number, so the text is
        // read as a number there where it has digits.
        bool IsNumberBesideUnreadableText() => sig.Schema is { IsPolymorphic: true } && written.Exists(w => OperandClass.IsNumberOnly(w.Operand))
            && written.Exists(w => OperandClass.IsTextOnly(w.Operand)
                && (sig.Id is IntrinsicFunction.Max or IntrinsicFunction.Min || !OperandClass.IsDigitDecodable(w.Operand)));

        void Report(DiagnosticMessage where) => Emit(where, coercible: true);

        void Emit(DiagnosticMessage where, bool coercible) => report(where, coercible);

        return refusedPositions;
    }

    /// <summary>§2023:15.18.3 AR2/r3 for CONCAT — see the call site in <see cref="CheckArgumentClasses"/>.
    /// r2: one usage family for the whole list (national, else display) — a COMP/PACKED/BINARY argument is neither,
    /// and a display+national mixture is the disagreement. r3: a NUMERIC argument (class numeric — a numeric item
    /// or numeric literal) shall be usage display or national AND an unsigned integer: a signed or scaled numeric
    /// item, and a signed or fractional numeric literal, are rejected. Each violation is reported with its operand, so
    /// the --permissive coercion is offered only for an operand that has characters (<see cref="OperandClass.HasCharacters"/>: a pointer, object or
    /// index argument stays an error whose text does not advertise --permissive).</summary>
    private void CheckConcatArgs(ArgSchema schema, IReadOnlyList<(BoundOperand Operand, int Position)> args, Action<DiagnosticMessage, BoundOperand> report)
    {
        bool anyNational = args.Any(a => OperandUsage.StaticUsageOf(a.Operand) is Usage.National);
        foreach (var (a, i) in args)
        {
            using var _ = ctx.Edition.On(a);
            // r3 for a NUMERIC FUNCTION argument: the function's returned value is the numeric
            // argument, and §2023:8.4.3.2.3 SR11/SR12 bar every numeric function and every integer function but the
            // integer form of ABS from a position that requires an unsigned integer. The ABS form is legal and
            // renders as its digits (IntrinsicRenderer.StrArgVisitor's numeric-function arm).
            if (IntegerArgumentRules.NumericFunctionResult(a) is not null)
            {
                if (IntegerArgumentRules.UnsignedIntegerViolation(a, ctx.Edition.Edition) is { } fnWhy)
                    report(DiagnosticArms.IntrinsicArgumentClass.FunctionConcatArgumentRequiresNumericArgument.With(schema.NumberOf(i), fnWhy,
                        IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.18.3 AR3")), a);
                continue;
            }
            // r3 first: a numeric argument's own usage/sign/scale conditions.
            // A COUNTER REGISTER is a numeric item too, unsigned and integral, of the usage its description gives
            // (AlgebraicRanges.CounterRegisterUsage): LINAGE-COUNTER display, LINE-/PAGE-COUNTER binary.
            (Usage Usage, bool Signed, int Scale)? numeric = a switch
            {
                BoundFieldOperand { Place.DescribedItem: { IsGroup: false, Pic: { Category: PicCategory.Numeric } np } }
                    => (np.Usage, np.Signed, np.Scale),
                BoundComputedOperand { Expr: var register } when AlgebraicRanges.CounterRegisterUsage(register) is { } registerUsage
                    => (registerUsage, false, 0),
                _ => null,
            };
            if (numeric is { Usage: var nUsage, Signed: var nSigned, Scale: var nScale })
            {
                if (nUsage is not (Usage.Display or Usage.National))
                {
                    report(DiagnosticArms.IntrinsicArgumentClass.FunctionConcatArgumentNumericItemUsage.With(schema.NumberOf(i), UsageFamilies.UsageWord(nUsage),
                        IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.18.3 AR3")), a);
                    continue;
                }
                // An integer BY VALUE, not by spelling: a P-scaled item (PIC 99P, scale below 0) holds an
                // integer, so this is the one question NumericLanes.IsIntegerByValue asks of a fixed-point description's scale.
                if (nSigned || !NumericLanes.IsIntegerByValue(NumericLane.Scaled, nScale))
                {
                    report(DiagnosticArms.IntrinsicArgumentClass.FunctionConcatArgumentNumericItemRequires.With(schema.NumberOf(i),
                        nSigned ? "signed" : "non-integer", IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.18.3 AR3")), a);
                    continue;
                }
                // A numeric DISPLAY or NATIONAL item satisfies r3 and goes on to r2's usage family below, like any other argument.
            }
            if (a is BoundNumericLiteral nl)
            {
                if (!NumericLiteral.IsUnsignedForm(nl.Text) || !NumericLiteral.IsIntegerLiteralForm(nl.Text))
                {
                    report(DiagnosticArms.IntrinsicArgumentClass.FunctionConcatArgumentNumericLiteralRequires.With(schema.NumberOf(i), nl.Text,
                        IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.18.3 AR3")), a);
                    continue;
                }
                // An unsigned integer literal satisfies r3 and goes on to r2's usage family below: a numeric literal's implied
                // usage is DISPLAY (ISO §2023:9.3.6 GRL4.3, "the implied usage is DISPLAY"), so it is refused
                // beside a national argument like a numeric display item.
            }
            // r2: the usage family.
            if ((a is BoundNumericLiteral ? Usage.Display : OperandUsage.StaticUsageOf(a)) is not { } u) continue;   // fail open
            if (u is not (Usage.Display or Usage.National))
                report(DiagnosticArms.IntrinsicArgumentClass.FunctionConcatArgumentUsageRequiresEvery.With(schema.NumberOf(i), UsageFamilies.UsageWord(u),
                    IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.18.3 AR2")), a);
            else if (anyNational && u is Usage.Display)
                report(DiagnosticArms.IntrinsicArgumentClass.FunctionConcatArgumentUsageDisplayWhile.With(schema.NumberOf(i),
                    IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.18.3 AR2")), a);
        }
    }

    /// <summary>The clause that states <paramref name="sig"/>'s argument rule in the edition in force: <paramref name="clause2023"/>, or at
    /// COBOL-85 the "Arguments" subclause of the function's paragraph of the 1989 module (<see cref="IntrinsicCitations.Clause"/>).</summary>
    internal string ArgumentClause(IntrinsicSig sig, string clause2023) => IntrinsicCitations.Clause(ctx.Edition.Edition, sig.Id, clause2023);

    /// <summary>An argument the §15 rules make INADMISSIBLE, reported where it is decidable — at BIND. Returns a <see cref="BoundExprError"/> so the caller's expression shape is unchanged.</summary>
    /// <remarks>
    /// ⛔ THE DISTINCTION THIS DRAWS IS THE POINT, because the LENGTH/BYTE-LENGTH folds return
    /// <c>BoundExprError</c> for TWO different reasons and only one of them is a defect. A ref-modified, ODO,
    /// ANY LENGTH or DYNAMIC LENGTH argument has a RUNTIME length these compile-time folds genuinely cannot
    /// produce — a staged gap, correctly loud where it is discovered. **An inadmissible LITERAL is not that**:
    /// §2023:15.14.3 AR1 and §2023:15.50.3 AR1 decide it from the source text alone, so reporting it at run time is the
    /// wrong-STAGE family, not a missing capability.
    /// <para>
    /// ⚠ IT IS A HARD ERROR AND DOES NOT TAKE THE <c>--permissive</c> DOWNGRADE the class screen's
    /// <c>Report</c> helper applies. That helper's warning says "accepted … with the existing coercion", and
    /// here there is no coercion to accept: the fold has no value it could produce for a numeric literal, so a
    /// warning would be followed by the identical run-time abort. Permissive is the migration mode for
    /// constructs an EDITION removed, and this is illegal in every edition.
    /// </para>
    /// </remarks>
    internal BoundExpr InadmissibleArgument(IntrinsicSig sig, string why, string clause)
    {
        ctx.Edition.Error(DiagnosticArms.IntrinsicArgumentClass.FunctionArgument1, sig.Name, why, EditionInfo.Designated(clause));
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument ({why}, {EditionInfo.Designated(clause)})");
    }

    /// <summary>A compile-time fold keeps its function's §2023:15.2 type (§15.x.1 through the ONE resolver), because the
    /// folded literal's text cannot say whether an integer or a numeric function produced it and the ONE integer
    /// classifier (<see cref="OperandClass.IsIntegerOperand(BoundOperand)"/>) answers from the type
    /// (otherwise `GO TO … DEPENDING ON FUNCTION HIGHEST-ALGEBRAIC(E)`, E PIC ZZ9, would compile).</summary>
    internal BoundExpr Folded(IntrinsicSig sig, List<BoundOperand> args, BoundExpr fold) =>
        fold is BoundNumLiteral l ? l with { Text = ArithmeticModes.ReturnedValueText(l.Text, ctx.Options), FunctionType = IntrinsicResultType.Resolve(sig, args, ctx.Options.Arithmetic), FoldedFunction = sig.Id } : fold;
}
