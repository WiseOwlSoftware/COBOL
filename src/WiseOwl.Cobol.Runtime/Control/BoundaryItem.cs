// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// The description of a boundary item that both sides of a run-time-located CALL can state: the
/// facts <see cref="CobolArg"/> carries for the activating element's storage (<see cref="CobolArg.Num"/>, a numeric item's
/// whole PICTURE, SIGN and USAGE, <see cref="CobolArg.Length"/>, its storage length, and
/// <see cref="CobolArg.Description"/>, its whole §2023:14.8.2 description) and the same facts an activated unit registers for
/// its own RETURNING item and for each of its formals (<see cref="ProgramTable.Register"/>), so §2023:14.9.4.4 GR3d has
/// something to compare at call initiation when the callee is located by name at run time. One description, and two
/// rules over it that live beside it and nowhere else: <see cref="ReturningViolation"/> for a RETURNING pair and
/// <see cref="ArgumentViolation"/> for an argument and its formal. Each asks <see cref="ArgumentConformance"/> / <see cref="ReturningConformance"/> (the
/// relations a universal INVOKE asks too) whenever both sides state a <see cref="Description"/>, and keeps for itself
/// only what a description does not hold: §2023:14.8.2.3.2 / §2023:14.8.2.3.3 rule 1's storage LENGTH.
/// </summary>
/// <param name="Num">The numeric item's profile; null for an item that is not numeric (character, group, pointer).</param>
/// <param name="Length">The item's fixed storage length (see <see cref="CobolArg.Length"/>); <see cref="CobolArg.Unstated"/> otherwise.</param>
/// <param name="Description">The item's §2023:14.8.2 / §2023:14.8.3 description (<see cref="ActivationDescription"/>), stated where
/// the run-time check needs it; null when unstated.</param>
/// <param name="Landing">the formal's landing: what fills a record of the formal's description
/// when the activating element could not at compile time (<see cref="Land"/>), a NUMERIC formal's typed carrier
/// (<see cref="CarrierLanding{T}"/>, ISO §2023:14.2.3 GR9 and GR10's "COMPUTE statement without the ROUNDED phrase" into
/// <see cref="Num"/>'s description) or a non-numeric elementary formal's record builder (<see cref="MoveLanding"/>, GR9's
/// "otherwise, a MOVE statement"), or a function-pointer formal's (<see cref="FunctionLanding"/>, GR9's "a SET statement"). Stated by every unit for each such formal, whatever its checking state, because the
/// crossing's conversion is not a check; null for every other item (a group formal, whose GR4 move is its text adapter's
/// character copy, and a formal of class index or object, or of another category of class pointer).</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public readonly record struct BoundaryItem(NumProfile? Num, int Length = CobolArg.Unstated, ActivationDescription? Description = null,
    CarrierLanding? Landing = null)
{
    /// <summary>True when the item states anything to compare: a native cell of a category with no profile, a pointer, a
    /// DYNAMIC LENGTH item and an ANY LENGTH item may state nothing, and nothing is comparable against them. A formal
    /// registered by a unit that does not check EC-PROGRAM-ARG-MISMATCH states its <see cref="Num"/> for its
    /// <see cref="Landing"/> only, and is never compared (the check runs only when both sides enable it).</summary>
    public bool IsStated => Num is not null || Length != CobolArg.Unstated || Description is not null;

    /// <summary>ISO §2023:14.2.3 GR9's second regime and GR10 at a run-time-located CALL, and a computed by content value in the first: the argument
    /// <paramref name="arg"/> landed into "a data item with the same description and the same number of bytes as the formal
    /// parameter" (by "a COMPUTE statement without the ROUNDED phrase" when this formal is numeric, by "otherwise, a MOVE
    /// statement" when it is a non-numeric elementary item) so the activated element reads the allocated record "as if it
    /// were the argument and it were passed by reference". The SAME fill the activating element performs when it knows the
    /// formal at compile time (<see cref="CarrierLanding{T}"/> runs <see cref="CobolArgAdapt.LandForFormal{T}"/>, and
    /// <see cref="MoveLanding"/> the record builder the compiler renders from the receiving half of that MOVE), so the two
    /// lanes cannot answer differently; <paramref name="checking"/> is the activating CALL statement's EC-SIZE-TRUNCATION
    /// state, as there. The argument unchanged when this formal states no landing: a formal of class index or object, or of
    /// another category of class pointer than function-pointer, whose SET is the activated element's adapter's.</summary>
    /// <param name="arg">The argument as the activating element passes it.</param>
    /// <param name="checking">Whether checking for EC-SIZE-TRUNCATION is on at the CALL.</param>
    public CobolArg Land(in CobolArg arg, bool checking) => Landing is { } landing ? landing.Land(arg, Num, checking) : arg;

    /// <summary>The item in the words of an EC-PROGRAM-ARG-MISMATCH message.</summary>
    public string Describe() =>
        Description is { } d ? (Length != CobolArg.Unstated ? $"{d}, {Length} character(s)" : d.ToString())
        : (Num, Length) switch
        {
            ({ } n, var len) when len != CobolArg.Unstated =>
                $"numeric, {n.Digits} digit(s), scale {n.FractionScale}, {len} character(s)",
            ({ } n, _) => $"numeric, {n.Digits} digit(s), scale {n.FractionScale}",
            (_, var len) when len != CobolArg.Unstated => $"{len} character(s)",
            _ => "no stated description",
        };

    /// <summary>Why a sending item <paramref name="sent"/> (the activated program's RETURNING item) and this receiving item
    /// do not conform, or null when they do. Both described: ISO §2023:14.8.3 whole
    /// (<see cref="ReturningConformance.CallReturningViolation"/>). Otherwise what both state is compared: an item with a
    /// numeric profile never conforms to one without (category), two profiles conform when they state one PICTURE, SIGN and
    /// USAGE (<see cref="NumProfile.ConformsTo"/>), and two lengths conform when equal. An item that states nothing is not
    /// compared: its conformance is a compile-time fact.</summary>
    /// <param name="sent">The activated program's RETURNING item.</param>
    public string? ReturningViolation(in BoundaryItem sent)
    {
        if (Description is { } receiving && sent.Description is { } sending)
            return ReturningConformance.CallReturningViolation(receiving, sending);
        return !IsStated || !sent.IsStated
               || ((Num is null) == (sent.Num is null)
                   && (Num is not { } mine || mine.ConformsTo(sent.Num!.Value))
                   && LengthsAgree(sent))
            ? null
            : "they are not described with the same PICTURE, SIGN and USAGE clauses (ISO §2023:14.8.3.3)";
    }

    /// <summary>Why this argument and the formal it meets do not conform at a CALL whose activated program is located by
    /// name at run time, or null when they do. <paramref name="specifiedProgram"/> is true when the activating element has
    /// a program-specifier for the program (§2023:14.8.2.3.2 / §2023:14.8.2.3.3 rule 2, the clause identity, or the COMPUTE, SET
    /// or MOVE validity), false for the dynamic lane (rule 1, "the formal parameter shall be of the same length as the
    /// corresponding argument"). Both described: <see cref="ArgumentConformance.CallArgumentViolation"/> answers every
    /// rule but rule 1's length, which this item's <see cref="Length"/> answers for a pair of elementary items. A side that
    /// states no description is compared by length alone.</summary>
    /// <param name="mode">How the argument is passed: by reference, by content or by value.</param>
    /// <param name="formal">The formal parameter as the activated unit registered it.</param>
    /// <param name="specifiedProgram">Whether the activating element has a program-specifier for the program.</param>
    public string? ArgumentViolation(CobolPassMode mode, in BoundaryItem formal, bool specifiedProgram)
    {
        if (Description is { } argument && formal.Description is { } formalDescription)
        {
            if (ArgumentConformance.CallArgumentViolation(mode, argument, formalDescription, specifiedProgram) is { } why)
                return why;
            if (!ArgumentConformance.IsLengthRulePair(argument, formalDescription)) return null;
        }
        // Rule 2 asks the descriptions, so a pair that does not state both is not comparable there.
        return specifiedProgram || LengthsAgree(formal) ? null
            : "the formal parameter is not of the same length as the argument (ISO §2023:14.8.2.3.2 / §2023:14.8.2.3.3 GR1)";
    }

    private bool LengthsAgree(in BoundaryItem other) =>
        Length == CobolArg.Unstated || other.Length == CobolArg.Unstated || Length == other.Length;
}
