// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Passes;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;
/// <summary>
/// The values a condition-name's VALUE clause lists, weighed against each other (ISO §2023:13.18.63.3 SR26 and SR27): every THROUGH pair ascends,
/// and literal-4 is none of the values that make the condition true. The order is the conditional variable's (<see cref="ConditionValueOrder"/>):
/// algebraic, or the collating sequence of §2023:14.7.8 GR2. The rules are asked after the data division is bound (<c>CheckValueLiteralClassesPass</c>),
/// because a figurative constant is as long as the conditional variable (§2023:8.3.3.6.4 GR2) and a group has its size only when its subordinate items are known.
/// </summary>
internal sealed class ConditionValueRules(DataBinder host) : DataDescriptionPart(host)
{
    /// <summary>Weigh the values of <paramref name="cond"/>, a written level-88 entry, by both rules.</summary>
    internal void Check(Condition88 cond)
    {
        var parent = cond.Parent;
        CheckRangesAscending(cond, parent, cond.Subject, contentEntry: parent.ContentEntryValues.Contains(cond));
        CheckFalseValueDistinct(cond, parent, cond.Subject + Condition88.FalsePhraseSubject);
    }

    /// <summary>§2023:13.18.63.3 SR26: every THROUGH pair of a condition-name's VALUE clause ascends: "<i>When the
    /// THROUGH phrase is specified: a) when literal-2 is of a class other than alphanumeric or national, the value
    /// of literal-2 shall be less than the value of literal-3. b) when literal-2 is of class alphanumeric or
    /// national, and the runtime collating sequence is known, the value of literal-2 shall be less than the value
    /// of literal-3.</i>". The rule says "less than", so an equal pair is refused as well as a reversed one, and
    /// every pair of a list is asked (<c>VALUE 1 THRU 3, 9 THRU 7</c>).
    /// <para>a) is §2023:14.7.8 GR1's algebraic order and always applies: a numeric conditional variable's pair, or
    /// a pair of numeric literals on a subject that is neither numeric nor numeric-edited (their class is numeric
    /// whatever the subject's). A numeric-edited subject takes no numeric literal in format 3 (§2023:13.18.63.3 SR6;
    /// refused by ValueLiteralScreen), so its pairs are character values and take b). b) is
    /// §2023:14.7.8 GR2's collating sequence, the <c>IN alphabet-name-1</c> alphabet, else the PROGRAM COLLATING SEQUENCE,
    /// else the native order, read through the same <see cref="ConditionValueOrder"/> SR27 b) reads, and
    /// "known" is the one determination both rules share (docs/conformance/3, D-RANGE-KNOWN): every sequence
    /// this processor fixes at compile time is known, and only a LOCALE sequence (SR26 NOTE, "<i>The runtime
    /// collating sequence is unknown when the collating sequence is defined by a locale</i>") is not, so a range
    /// ordered by a locale is left to §2023:14.7.8's run-time EC-RANGE-INVALID arm. A figurative constant or an
    /// <c>ALL</c> literal is a literal wherever a format prints "literal" (§2023:8.3.3.6.1; §1985:IV.4.2.2.2.3), and
    /// <see cref="ConditionValueOf"/> gives it its character value, the sequence's fill character (HIGH-VALUE and
    /// LOW-VALUE the sequence's extremes), repeated to the common width of the pair (§2023:8.3.3.6.4 GR2), so
    /// <c>HIGH-VALUE THRU LOW-VALUE</c> and <c>ALL "Z" THRU ALL "A"</c> are refused like <c>"Z" THRU "A"</c>.</para></summary>
    private void CheckRangesAscending(Condition88 cond, DataItem parent, string subject, bool contentEntry)
    {
        ConditionValueOrder? ord = null;
        foreach (var (lo, hi) in cond.Values)
        {
            if (hi is null) continue;
            int? order;
            // A numeric literal over a numeric-edited conditional variable is refused (§2023:13.18.63.3 SR6 admits none in
            // format 3; ValueLiteralScreen) and names no value here, so it takes b)'s reader, which weighs nothing.
            if (parent.OperandPic is { Category: PicCategory.Numeric }
                || (parent.OperandPic is not { Category: PicCategory.NumericEdited } && IsNumericLiteralOperand(lo) && IsNumericLiteralOperand(hi)))
                order = NumericLiteralValue(lo) is { } a && NumericLiteralValue(hi) is { } b ? CobolDec.Compare(a, b) : null;   // a)
            else
            {
                ord ??= new ConditionValueOrder(_d, cond, parent);
                if (!ord.Known) continue;                                                                             // b)
                int width = ValueWidth(parent, lo, hi);
                order = CompareConditionValues(ord, ConditionValueOf(parent, lo, width), ConditionValueOf(parent, hi, width));
            }
            if (order >= 0)
                Edition.Error(contentEntry
                    ? DiagnosticArms.ValueThroughNotAscending.ValueRangeThruDoesNotAscend
                    : DiagnosticArms.ValueThroughNotAscending.ValueRangeThruDoesNotAscendValue, subject, lo, hi,
                    order == 0 ? "equal to" : "greater than", cond.Collation is { } al ? $" in alphabet '{al.Name}'" : "",
                    contentEntry ? "literal-5" : "literal-2", contentEntry ? "literal-6" : "literal-3");
        }
    }

    /// <summary>§2023:13.18.63.3 SR27, literal-4 shall name a value the condition-name is FALSE for: "<i>The value of
    /// literal-4 shall not be equal to the value of any occurrence of literal-2. When the THROUGH phrase is
    /// specified: a) when literal-2 is of a class other than alphanumeric or national, the value of literal-4
    /// shall not be equal to any value in the range of any occurrence of literal-2 through literal-3, inclusive.
    /// b) when literal-2 is of class alphanumeric or national, and the runtime collating sequence is known, the
    /// value of literal-4 shall not be equal to the value of any literal-2 or any value in the range of any
    /// occurrence of literal-2 through literal-3, inclusive.</i>"
    /// <para>The first sentence is unconditional, it carries no class qualifier and no THROUGH precondition, so
    /// it is tested against every occurrence of literal-2, singleton or range bound, before the sub-rules are
    /// reached. a) and b) then add range membership, and differ only in which ordering decides it: a) is
    /// §2023:14.7.8 GR1's algebraic order, b) is GR2's collating sequence. b)'s "<i>any literal-2</i>" clause is
    /// the first sentence restated and needs no second test.</para>
    /// <para>why b) can be enforced at all. The rule is conditioned on the runtime collating sequence being
    /// known, and SR26's NOTE says when it is not: "<i>The runtime collating sequence is unknown when the
    /// collating sequence is defined by a locale or the collating sequence is otherwise determined at runtime</i>".
    /// This processor fixes every other sequence at compile time, the <c>IN alphabet-name-1</c> phrase's alphabet
    /// (§2023:14.7.8 GR2) or, absent it, the PROGRAM COLLATING SEQUENCE, so a LOCALE alphabet is the only arm that
    /// drops the screen, and it drops it rather than guessing. The ordering itself is the runtime's own
    /// <c>CobolCollation.Compare</c>, reached through <c>CollatingTable.Collation</c>: one §2023:8.8.4.2.7 comparison,
    /// not a compile-time paraphrase of it.</para>
    /// <para>A figurative constant, an <c>ALL</c> literal or a symbolic-character has a value this screen can weigh:
    /// <see cref="ConditionValueOf"/> gives it the fill character of its kind under the program
    /// collating sequence, repeated to the comparison's width (§2023:8.3.3.6.4 GR2), the figurative ZERO family over a
    /// numeric subject keeping its algebraic zero (GR3). Only an operand of no value (a figurative on a numeric
    /// subject other than ZERO, which SR2 refuses) stays unweighed rather than guessed at.</para></summary>
    private void CheckFalseValueDistinct(Condition88 cond, DataItem parent, string where)
    {
        if (cond.FalseValue is not { } raw || cond.Values.Count == 0) return;
        var ord = new ConditionValueOrder(_d, cond, parent);

        foreach (var (lo, hi) in cond.Values)
        {
            // One width per comparison (§2023:8.3.3.6.4 GR2): literal-4 and the range's ends are sized together.
            int width = ValueWidth(parent, raw, lo, hi);
            var v4 = ConditionValueOf(parent, raw, width);
            var vlo = ConditionValueOf(parent, lo, width);
            // The sub-rules key on LITERAL-2's VALUE, which is what "the value of" means on this subject.
            // SR27 a) opens "when literal-2 is of a class other than alphanumeric or national" and b) "when
            // literal-2 is of class alphanumeric or national", per occurrence, so the arm is chosen from the
            // operand in hand, never from the subject's category. On a numeric-edited subject every legal operand
            // is a character value (SR7's edited image, or a figurative constant's image; SR6 admits no numeric
            // literal in format 3, so ConditionValueOf weighs none and the literal's own refusal is the one report).
            switch (CompareConditionValues(ord, v4, vlo))
            {
                case 0: Report(lo, null); continue;                       // sentence 1
                case null: continue;                                      // no value the compiler can weigh
            }
            if (hi is null) continue;
            // a) / b), range membership. b) fires only where the runtime collating sequence is known (SR26's
            // NOTE: a LOCALE sequence is not); a) is §2023:14.7.8 GR1's algebraic order and is always known. An
            // inverted range is empty (§2023:14.7.8 GR2's last paragraph, it raises EC-RANGE-INVALID and
            // "execution proceeds as if the range of values were empty"), so nothing can be inside it and the
            // test is skipped rather than inverted. SR26 refuses the inversion itself (CheckRangesAscending,
            // COBOL2961, under the same Known), so an inverted pair reaches here only behind its error.
            if (vlo.Str is not null && !ord.Known) continue;
            var vhi = ConditionValueOf(parent, hi, width);
            if (CompareConditionValues(ord, vlo, vhi) <= 0
                && CompareConditionValues(ord, v4, vlo) >= 0
                && CompareConditionValues(ord, v4, vhi) <= 0) Report(lo, hi);
        }

        void Report(string lo, string? hi) => Edition.Error(DiagnosticArms.FalseValueNotDistinct.FalsePhraseLiteralValueConditionName,
            where, raw, hi is null ? $"equal to the VALUE literal {lo}"
                : $"within the VALUE range {lo} THRU {hi}");
    }

    /// <summary>The one "<i>value of</i>" a format-3 VALUE clause operand, over its conditional variable:
    /// an algebraic value (<c>Num</c>) or a character value (<c>Str</c>), never both, and
    /// neither when the operand names no value this compiler can weigh. §2023:13.18.63.3 SR27 is written in terms
    /// of it, and so is SR26's b) arm (<see cref="CheckRangesAscending"/>), which is why it is one
    /// reader and not a decoder per screen.
    /// <para>On a numeric-edited subject every value is a character value. §2023:13.18.63.3 SR6 admits a numeric
    /// literal only in formats 1, 2 and 4, so a format-3 numeric literal there is refused (ValueLiteralScreen, COBOL1657)
    /// and names no value here: weighing it would report the same mistake a second time. SR7 takes an
    /// alphanumeric or national literal as the edited form the programmer wrote, and the figurative ZERO's value is
    /// its edited image, composed by the one composer the VALUE initializer and the membership test share
    /// (<c>ValueClauseImage.EditedImageOfNumericValue</c>); §2023:8.8.4.2.1's NOTE makes every comparison of a
    /// numeric-edited item an alphanumeric or national one. A null from the composer, a PICTURE format-2 (LOCALE)
    /// subject, whose image exists only at run time, or a figurative ZERO below 2023, falls back to the literal's own
    /// value rather than guessing.</para>
    /// </summary>
    private (CobolDec? Num, string? Str) ConditionValueOf(DataItem parent, string raw, int width)
    {
        if (parent.OperandPic is { Category: PicCategory.NumericEdited } && IsNumericLiteralOperand(raw))
            return (null, null);
        if (parent.OperandPic is { Category: PicCategory.NumericEdited } npic
            && ValueClauseImage.EditedImageOfNumericValue(
                   Edition.DialectLevel, parent, npic, raw) is { } edited)
            return (null, edited);
        // A figurative constant or all literal on a non-numeric subject is a CHARACTER VALUE: the fill
        // character the one figurative service names for the kind under this program's collating sequence, repeated to
        // the comparison's width (§2023:8.3.3.6.4 GR2, "equal either to 1 or to the number of character positions in
        // the associated data item, literal, or intermediate result, whichever is greater"). On a numeric subject the figurative ZERO keeps its algebraic zero and every other
        // figurative names no value (SR2 refuses it there).
        if (parent.OperandPic is not { Category: PicCategory.Numeric })
        {
            var fig = FigurativeConstants.Classify(raw);
            if (fig.Kind is { } kind)
            {
                var cat = parent.OperandPic?.Category;
                char fill = FigurativeConstants.FillChar(kind, _d.Forests.State.Configuration.CollatingSequence,
                    cat is PicCategory.National or PicCategory.Boolean ? cat : null, _d.Forests.State.Configuration.NationalCollating);
                return (null, WiseOwl.Cobol.Runtime.Values.Text.CobolString.FigToWidth(fill.ToString(), width));
            }
            if (fig.AllLiteral is { } all)
                return (null, WiseOwl.Cobol.Runtime.Values.Text.CobolString.FigToWidth(CobolLiteral.Decode(all), width));
        }
        return (NumericLiteralValue(raw), StringValue(raw));
    }

    /// <summary>The width a comparison of VALUE-clause operands sizes its figurative constants to, the associated
    /// operand's size, at least one (§2023:8.3.3.6.4 GR2): the character positions of the conditional variable, an elementary item or a group
    /// (<see cref="CheckGroupValueDeclarationsPass.GroupSubjectPic"/>), and the longest literal among <paramref name="operands"/>. Where the size is known only at run time, an ALL literal
    /// counts as a literal of its own length: at a smaller size its characters are not those the clause writes.</summary>
    private static int ValueWidth(DataItem parent, params string?[] operands)
    {
        int width = Math.Max((parent.OperandPic ?? CheckGroupValueDeclarationsPass.GroupSubjectPic(parent)).Length, 1);
        bool ownLength = parent.IsDynamicLength || parent.IsAnyLength || LengthBinder.HasRuntimeLength(parent);
        foreach (string? raw in operands)
            if (raw is not null && StringValue(ownLength && FigurativeConstants.Classify(raw).AllLiteral is { } all ? all : raw) is { } str) width = Math.Max(width, str.Length);
        return width;
    }

    /// <summary>True when a VALUE-clause operand is a numeric literal, not a nonnumeric literal, a figurative constant
    /// or an <c>ALL</c> literal (the character operands <see cref="ConditionValueOf"/> weighs by sequence).</summary>
    private static bool IsNumericLiteralOperand(string raw)
    {
        if (StringValue(raw) is not null) return false;
        var fig = FigurativeConstants.Classify(raw.Trim());
        return fig.Kind is null && fig.AllLiteral is null;
    }

    /// <summary>Order two operand values: negative / zero / positive as the first is less than, equal to or
    /// greater than the second, and null when either names no value the compiler can weigh or the two are not
    /// comparable at all. A character pair is ordered by §2023:14.7.8 GR2's sequence
    /// (<see cref="ConditionValueOrder"/>), an algebraic pair by §2023:14.7.8 GR1's algebraic order.
    /// <para>A mixed pair reaching here means the entry already violates the category funnel (§2023:13.18.63.3
    /// SR2/SR4/SR5/SR10, reported by <c>ValidateValueCategory</c>) on a subject whose two spellings have no common
    /// domain, so it answers "unknown" rather than inventing a conversion. The numeric-edited subject, where
    /// they do have a common domain, is normalized in <see cref="ConditionValueOf"/> and never arrives mixed.
    /// </para></summary>
    private static int? CompareConditionValues(ConditionValueOrder ord,
        (CobolDec? Num, string? Str) a, (CobolDec? Num, string? Str) b)
    {
        if (a.Str is { } sa && b.Str is { } sb) return ord.Compare(sa, sb);
        if (a.Num is { } na && b.Num is { } nb) return CobolDec.Compare(na, nb);
        return null;
    }

    /// <summary>§2023:14.7.8 GR2's collating sequence for one condition-name's VALUE set (the <c>IN
    /// alphabet-name-1</c> phrase's alphabet, or the PROGRAM COLLATING SEQUENCE) resolved at most once and
    /// only when a character comparison actually asks for it, because building the carrier materializes a weight
    /// block and most VALUE sets never reach one. <see cref="Known"/> is SR26's NOTE ("<i>The runtime collating
    /// sequence is unknown when the collating sequence is defined by a locale or the collating sequence is
    /// otherwise determined at runtime</i>"), the precondition SR26 b) and SR27 b) share.</summary>
    private sealed class ConditionValueOrder(DataBinder owner, Condition88 cond, DataItem parent)
    {
        private WiseOwl.Cobol.Runtime.Values.Text.CobolCollation? _order;
        private bool _resolved, _known = true;

        /// <summary>§2023:8.8.4.2.7 (alphanumeric) and §2023:8.8.4.2.9 (national) both extend the shorter operand on
        /// the RIGHT with spaces; §2023:8.8.4.2.8 extends a BOOLEAN one with zeros. THROUGH cannot reach a boolean
        /// subject (SR29), but SR27's sentence-1 equality test can, so the boolean pad is named rather than
        /// assumed away.</summary>
        private char Pad { get; } = parent.OperandPic?.Category is PicCategory.Boolean ? '0' : ' ';

        public bool Known { get { Resolve(); return _known; } }

        /// <summary>The comparison is asked THROUGH the sequence for equality too, and deliberately:
        /// §2023:8.8.4.5.3 GR2 tests the conditional variable against its values by the ordinary relation rules,
        /// which §2023:8.8.4.2.7 evaluates in the collating sequence in effect, so a literal-4 that collates
        /// equal to a literal-2 is a value for which the condition-name is TRUE, which is exactly what SR27
        /// forbids. A null carrier is the native sequence, for which the padded ordinal compare is the ordering.
        /// </summary>
        public int Compare(string a, string b)
        {
            Resolve();
            return _order is { } c
                ? WiseOwl.Cobol.Runtime.Values.Text.CobolString.Compare(a, b, c)
                : WiseOwl.Cobol.Runtime.Values.Text.CobolString.Compare(a, b, Pad);
        }

        private void Resolve()
        {
            if (_resolved) return;
            _resolved = true;
            (_order, _known) = owner.ConditionValues.RangeOrdering(cond,
                parent.OperandPic?.Category is PicCategory.National);
        }
    }

    /// <summary>The compile-time CHARACTER value of a VALUE-clause operand, or null when the operand is not a
    /// literal whose characters are known here: a figurative constant, an <c>ALL</c> literal or a
    /// symbolic-character names a value that depends on width or on SPECIAL-NAMES, and §2023:13.18.63.3 SR27 speaks of
    /// "<i>the value of</i>" its operands, so a screen that invented one would reject conforming source.</summary>
    private static string? StringValue(string raw) =>
        CobolLiteral.IsStringLiteral(raw) ? CobolLiteral.Decode(raw) : null;

    /// <summary>The compile-time VALUE of a numeric VALUE-clause operand (ISO §2023:13.18.63.3 SR27's "<i>the value of
    /// literal-4</i>" / "<i>the value of … literal-2</i>"), or null when the operand names no value the compiler
    /// can weigh. The binder has already normalized a numeric operand to dot-decimal form (§2023:12.3.7.4 GR14a), so the
    /// parse is invariant-culture; the figurative ZERO family is admitted because §2023:8.3.3.6.4 GR3 gives it the
    /// value zero exactly, and every other figurative (SPACE, HIGH-VALUE, …) is a CHARACTER value that a numeric
    /// subject could not have taken in the first place (§2023:13.18.63.3 SR2).
    /// <para>The value is the compile-time carrier's (<see cref="CtNumeric.TryParseLiteral"/>), exact for every literal the editions admit: all
    /// 31 digits of a fixed-point one, and the floating-point form (§2023:8.3.3.3.3 GR5), so the two rules are asked of every literal pair.</para></summary>
    private static CobolDec? NumericLiteralValue(string raw)
    {
        string w = raw.Trim();
        // The one §2023:8.3.3.6.2 operand classifier. It recognizes the glued spelling the parse tree produces
        // (`VALUE ALL ZEROS` arrives as "ALLZEROS"), so that constant has the value §2023:8.3.3.6.4 GR4 states.
        if (FigurativeConstants.Classify(w).Kind is { } k) return k == 'Z' ? new CobolDec(0, 0) : null;
        return CtNumeric.TryParseLiteral(w, out CobolDec v) ? v : null;
    }

    /// <summary>The ordering a level-88 THROUGH range is evaluated in (ISO §2023:14.7.8 GR2) as the compiler knows
    /// it: the <c>IN alphabet-name-1</c> alphabet when the clause writes one, else the PROGRAM COLLATING SEQUENCE
    /// (§2023:12.3.6), else the native order. <c>Known</c> is false exactly for §2023:13.18.63.3 SR26 NOTE's unknowable arm,
    /// a LOCALE sequence, whose ordering is the locale current at each use (§2023:12.3.7.4 GR7e), and for a phrase or a clause
    /// that was refused (<see cref="Condition88.CollationRefused"/>, <see cref="ConfigurationSlice.CollatingRefused"/>), and its consumers
    /// then decline to enforce a rule the standard conditions on knowing it.
    /// <para>A null <c>Order</c> with <c>Known</c> true is the NATIVE (identity) sequence: no carrier exists for
    /// it, and the caller's two-argument <c>CobolString.Compare</c> is exactly its ordering.</para></summary>
    private (WiseOwl.Cobol.Runtime.Values.Text.CobolCollation? Order, bool Known) RangeOrdering(Condition88 cond, bool national)
    {
        // The clause names a sequence and the name was refused: which order it writes its ranges in is not known, and the refusal is the one report.
        if (cond.CollationRefused) return (null, false);
        // TryResolveRangeAlphabet resolved (and recorded) the reference and made the carrier, which holds the definition's
        // ordering; its class is the range's, which TryResolveRangeAlphabet took from the conditional variable's category.
        if (cond.Collation is { } named && _d.SpecialNames.RangeCollation(named) is var collation)
            return collation.Locale is not null ? (null, false) : (collation.Table?.Collation(collation.National), true);
        var configuration = _d.Forests.State.Configuration;
        if (national ? configuration.NationalCollatingRefused : configuration.CollatingRefused) return (null, false);
        if (national)
            return _d.Forests.State.Configuration.NationalCollating is { } pn
                ? pn.Locale is not null ? (null, false) : (pn.Table?.Collation(true), true)
                : (null, true);
        return _d.Forests.State.Configuration.Collating is { } pa
            ? pa.Locale is not null ? (null, false) : (pa.Table?.Collation(false), true)
            : (null, true);
    }
}
