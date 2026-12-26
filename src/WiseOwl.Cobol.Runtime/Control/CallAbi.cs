// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

/// <summary>How a CALL argument is passed (ISO §2023:14.9.4 / §2023:14.2.3 GR8–10).</summary>
[GeneratedCodeCallable]
public enum CobolPassMode
{
    /// <summary>BY REFERENCE — the callee operates as if the formal occupies the caller's storage (§2023:14.2.3 GR8).</summary>
    Reference,
    /// <summary>BY CONTENT — a copy allocated at CALL initiation, then treated as if by reference (§2023:14.2.3 GR9).</summary>
    Content,
    /// <summary>BY VALUE — a converted value copy (§2023:14.2.3 GR10; COBOL-2002+).</summary>
    Value,
}

/// <summary>
/// One CALL argument crossing the opaque ABI (design D2): the pass mode, the carrier, and the DESCRIPTION of
/// the storage that carrier holds — the one fact the callee-side adapters need to reinterpret a native numeric
/// cell through a differently-scaled or character-shaped formal (the D5-sanctioned category boundary).
/// <para>⛔ THE DESCRIPTION IS A WHOLE <see cref="NumProfile"/>, NOT A (digits, scale) PAIR. A
/// native cell holds a VALUE; the storage it stands for has a REPRESENTATION — the operational sign and where it
/// sits (§2023:13.18.52), the usage's byte form (§2023:13.18.60.4) — and a formal that sees the argument as characters
/// sees that representation: §2023:14.2.3 GR8 "operates as if the formal parameter occupies the same storage area as
/// the argument", and GR9's first branch moves the argument into its record "without conversion". The pair this
/// replaced could spell only the digit run, so an image built from it was always UNSIGNED ZONED: <c>-12.34</c>
/// in a <c>PIC S9(4)V99</c> argument reached an image-carried formal as <c>00123D</c> (+12.34) where the storage
/// holds <c>00123M</c>, and a <c>COMP-5</c> argument reached a <c>PIC X(2)</c> formal as a zoned digit run
/// instead of its two binary bytes. Carrying the profile makes every attribute the image needs travel with it —
/// the next one (a national form, a new usage) is automatic.</para>
/// <para>When the activating element has performed GR9/GR10's COMPUTE into a record of the FORMAL's
/// description (<see cref="CobolArgAdapt.LandForFormal{T}"/>), the description it carries from then on IS the
/// formal's — GR11 resolves every reference to data-name-1 "in accordance with their description in the linkage
/// section" — so the one field answers both of GR9's branches.</para>
/// </summary>
/// <param name="Mode">The pass mode (ISO §2023:14.9.4.4 GR5 transitivity resolved at bind time).</param>
/// <param name="Carrier">The storage carrier (<see cref="ManagedPointer.Null"/> for OMITTED, GR11).</param>
/// <param name="Num">The numeric description of the carried storage; null for character, group, pointer,
/// object-reference and index storage, whose carrier needs no numeric reinterpretation.</param>
/// <param name="Atoms">⛔ The GROUP description of the carried storage: its §2023:8.5.1.12 ATOMS
/// (<see cref="GroupAtom"/>, the model the ONE compatibility walk <see cref="GroupCompatibility.Walk"/> reads), stated
/// for a group that has a table or a variable-length member — the one fact a boundary needs to put a FIXED-length group
/// opposite a VARIABLE-length one, or two VARIABLE-length groups of different shapes opposite each other
/// (<see cref="VarGroupConversion.Reshape"/> / <see cref="VarGroupConversion.Overlay"/>). §2023:8.5.1.12.2's correspondence is a
/// relation between the two groups' layouts and the two sides of a CALL are compiled apart, so the atoms travel with
/// the storage exactly as <see cref="Num"/> does; null for every other carrier, and for a group with neither (whose
/// one §2023:8.5.1.12 fact is its length, <see cref="GroupCompatibility.FixedRun"/>). It replaced an <c>int[]</c> character
/// layout, which is derived from the atoms (<see cref="GroupCompatibility.Layout"/>) but cannot drive a reshape.</param>
/// <param name="Length">⛔ The CHARACTER LENGTH of the carried storage: the width of the string
/// image a text-carried item always holds, stated for an item whose length is FIXED at compile time. §2023:14.8.2.3.2
/// rule 1 and §2023:14.8.3.3 give a conforming pair "the same … PICTURE" and so the same length, and a string carrier
/// whose image is not exactly its item's width is a corrupt item — so the length travels with the carrier exactly as
/// <see cref="Num"/> and <see cref="Atoms"/> do, for the activating element to CHECK a result against (§2023:14.9.4.4
/// GR3 d)) and for the delivery to FIT one to (the unchecked store). <see cref="Unstated"/> for every item with no
/// fixed character length: a native cell, a pointer, a DYNAMIC LENGTH or ANY LENGTH item (§2023:8.5.1.10; §2023:14.8.3.3 rule
/// 5 — an ANY LENGTH sender "matches" whatever length the receiver has), and a variable-length group, whose
/// description is its <see cref="Atoms"/>. A native numeric cell states its storage width too (the BYTE-LENGTH of the
/// item, <c>DataItem.ImageWidth</c>), so §2023:14.8.2.3.2 rule 1's "same length" is one comparison across every fixed-length
/// item. A RETURNING item always states it; an ARGUMENT states it only at a CALL site that checks EC-PROGRAM-ARG-MISMATCH:
/// that is the one place the activated unit's registered formal descriptions are compared with it.</param>
/// <param name="Description">⛔ The item's §2023:14.8.2 / §2023:14.8.3 DESCRIPTION (<see cref="ActivationDescription"/>)
/// — the same description a universal INVOKE carries, built by the compiler's one builder — stated only at a CALL
/// site that checks EC-PROGRAM-ARG-MISMATCH and whose activated program it cannot know at compile time, so that
/// §2023:14.9.4.4 GR3d can compare it with the activated program's registered formal or RETURNING item
/// (<see cref="BoundaryItem.ArgumentViolation"/>, <see cref="BoundaryItem.ReturningViolation"/>). Null otherwise.</param>
/// <remarks>⛔ A RETURNING ITEM CROSSES AS A <see cref="CobolArg"/> TOO. Its storage is
/// the activating element's (§2023:14.2.3 GR6 NOTE 1), so the delivery performed at the activated element's return
/// needs the RECEIVER's description as much as an argument's adapter needs the argument's — a group receiver's
/// layout to meet a compatible group of a different shape (§2023:14.8.3.2), a numeric receiver's profile. A bare
/// carrier could state neither.</remarks>
/// <param name="Area">⛔ THE ARGUMENT'S STORAGE AREA, when the activating element's storage for it lives in a
/// <see cref="StorageCell"/>: the cell and the character offset at which the argument begins — and, for
/// a variable-length group, the component ordinal it begins at and its §2023:8.5.1.12 atoms (<see cref="CellPointer.DynBase"/>,
/// <see cref="CellPointer.Shape"/>). ISO
/// §2023:14.2.3 GR8: "If the argument is passed by reference, the activated runtime element operates as if the formal
/// parameter occupies the same storage area as the argument." An elementary formal already aliases through
/// <see cref="Carrier"/>'s per-access accessors; a formal whose storage is an AREA (a group, a REDEFINED or an
/// addressed formal — <see cref="CobolArgAdapt.Area"/>) is laid over this cell at this offset, so every store either
/// side makes — through the formal, through a second formal passed the same argument, or through the activating
/// element's own description while the activated one is active — is the same store. Null for an argument whose
/// storage is not a cell (it then crosses through <see cref="Carrier"/> alone and an area formal holds a copy).</param>
/// <param name="Sending">⛔ The argument as the SENDING OPERAND OF §2023:14.2.3 GR9's MOVE (<see cref="MoveSending"/>),
/// stated for a BY CONTENT argument at a CALL whose activating element holds no signature of the activated program,
/// so the activation boundary can fill a non-numeric formal's record when the program reached is one the element has a
/// program-specifier for (<see cref="MoveLanding"/>). Null everywhere else: the activating element that knows the formal
/// performs the MOVE itself, and BY REFERENCE and BY VALUE have no MOVE leg.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public readonly record struct CobolArg(CobolPassMode Mode, ManagedPointer Carrier, NumProfile? Num, GroupAtom[]? Atoms = null,
    [property: GeneratedCodeCallable] int Length = CobolArg.Unstated, [property: GeneratedCodeCallable] ActivationDescription? Description = null, CellPointer? Area = null,
    [property: GeneratedCodeCallable] MoveSending? Sending = null)
{
    /// <summary><see cref="Length"/> of an item with no fixed character length, and <see cref="Occurrences"/> of one that states none.</summary>
    public const int Unstated = -1;

    /// <summary>⛔ THE OCCURRENCES IN USE OF AN OCCURS DEPENDING GROUP PASSED BY CONTENT: the value of the DEPENDING operand, by which "the length of
    /// the argument is determined" (§2023:14.8.2.2) and which is the capacity of its table opposite a dynamic-capacity one (§2023:8.5.1.12.3). Stated when
    /// the occurrences share bytes (<see cref="GroupAtom.Packed"/>), because the length of the image on <see cref="Carrier"/> then does not tell it;
    /// <see cref="Unstated"/> for every other argument.</summary>
    [GeneratedCodeCallable]
    public int Occurrences { get; init; } = Unstated;

    /// <summary>The activating element's question how much of the result is in use (<see cref="ResultLength"/>), stated for a RETURNING item whose
    /// data-name-1 lies outside it; null for every other item.</summary>
    [GeneratedCodeCallable]
    public ResultLength? Asked { get; init; }

    /// <summary>The description facts of this item that a dynamic CALL can compare with the activated unit's own
    /// (<see cref="BoundaryItem"/>).</summary>
    public BoundaryItem Item => new(Num, Length, Description);

    /// <summary>The carried storage's net scale (§2023:13.18.40 — may be negative); 0 when <see cref="Num"/> is null.</summary>
    public int Scale => Num?.FractionScale ?? 0;
}

/// <summary>
/// ⛔ THE DESCRIPTION OF A BOUNDARY ITEM THAT BOTH SIDES OF A RUN-TIME-LOCATED CALL CAN STATE: the
/// facts <see cref="CobolArg"/> carries for the activating element's storage (<see cref="CobolArg.Num"/> — a numeric item's
/// whole PICTURE, SIGN and USAGE —, <see cref="CobolArg.Length"/> — its storage length — and
/// <see cref="CobolArg.Description"/> — its whole §2023:14.8.2 description) and the same facts an activated unit REGISTERS for
/// its own RETURNING item and for each of its FORMALS (<see cref="ProgramTable.Register"/>), so §2023:14.9.4.4 GR3d has
/// something to compare at call initiation when the callee is located by name at run time. ONE description, and TWO
/// rules over it that live beside it and nowhere else: <see cref="ReturningViolation"/> for a RETURNING pair and
/// <see cref="ArgumentViolation"/> for an argument and its formal. Each asks <see cref="ArgumentConformance"/> / <see cref="ReturningConformance"/> — the
/// relations a universal INVOKE asks too — whenever both sides state a <see cref="Description"/>, and keeps for itself
/// only what a description does not hold: §2023:14.8.2.3.2 / §2023:14.8.2.3.3 rule 1's storage LENGTH.
/// </summary>
/// <param name="Num">The numeric item's profile; null for an item that is not numeric (character, group, pointer).</param>
/// <param name="Length">The item's fixed storage length (see <see cref="CobolArg.Length"/>); <see cref="CobolArg.Unstated"/> otherwise.</param>
/// <param name="Description">The item's §2023:14.8.2 / §2023:14.8.3 description (<see cref="ActivationDescription"/>), stated where
/// the run-time check needs it; null when unstated.</param>
/// <param name="Landing">⛔ THE FORMAL'S LANDING: what fills a record of the formal's description
/// when the activating element could not at compile time (<see cref="Land"/>) — a NUMERIC formal's typed carrier
/// (<see cref="CarrierLanding{T}"/>, ISO §2023:14.2.3 GR9 and GR10's "COMPUTE statement without the ROUNDED phrase" into
/// <see cref="Num"/>'s description) or a non-numeric elementary formal's record builder (<see cref="MoveLanding"/>, GR9's
/// "otherwise, a MOVE statement"). Stated by EVERY unit for each such formal, whatever its checking state, because the
/// crossing's conversion is not a check; null for every other item (a group formal, whose GR4 move is its text adapter's
/// character copy, and a formal of class index, object or pointer).</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public readonly record struct BoundaryItem(NumProfile? Num, int Length = CobolArg.Unstated, ActivationDescription? Description = null,
    CarrierLanding? Landing = null)
{
    /// <summary>True when the item states anything to COMPARE — a native cell of a category with no profile, a pointer, a
    /// DYNAMIC LENGTH item and an ANY LENGTH item may state nothing, and nothing is comparable against them. A formal
    /// registered by a unit that does not check EC-PROGRAM-ARG-MISMATCH states its <see cref="Num"/> for its
    /// <see cref="Landing"/> only, and is never compared (the check runs only when both sides enable it).</summary>
    public bool IsStated => Num is not null || Length != CobolArg.Unstated || Description is not null;

    /// <summary>⛔ ISO §2023:14.2.3 GR9's SECOND REGIME AND GR10 AT A RUN-TIME-LOCATED CALL, AND A COMPUTED BY CONTENT VALUE IN THE FIRST: the argument
    /// <paramref name="arg"/> landed into "a data item with the same description and the same number of bytes as the formal
    /// parameter" — by "a COMPUTE statement without the ROUNDED phrase" when this formal is numeric, by "otherwise, a MOVE
    /// statement" when it is a non-numeric elementary item — so the activated element reads the allocated record "as if it
    /// were the argument and it were passed by reference". The SAME fill the activating element performs when it knows the
    /// formal at compile time (<see cref="CarrierLanding{T}"/> runs <see cref="CobolArgAdapt.LandForFormal{T}"/>, and
    /// <see cref="MoveLanding"/> the record builder the compiler renders from the receiving half of that MOVE), so the two
    /// lanes cannot answer differently; <paramref name="checking"/> is the activating CALL statement's EC-SIZE-TRUNCATION
    /// state, as there. The argument unchanged when this formal states no landing — a formal of class index, object or
    /// pointer, whose SET is the activated element's adapter's.</summary>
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

    /// <summary>Why a SENDING item <paramref name="sent"/> (the activated program's RETURNING item) and this RECEIVING item
    /// do not conform, or null when they do. Both described: ISO §2023:14.8.3 whole
    /// (<see cref="ReturningConformance.CallReturningViolation"/>). Otherwise what both state is compared: an item with a
    /// numeric profile never conforms to one without (category), two profiles conform when they state one PICTURE, SIGN and
    /// USAGE (<see cref="NumProfile.ConformsTo"/>), and two lengths conform when equal. An item that states nothing is not
    /// compared — its conformance is a compile-time fact.</summary>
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

    /// <summary>Why this ARGUMENT and the FORMAL it meets do not conform at a CALL whose activated program is located by
    /// name at run time, or null when they do. <paramref name="specifiedProgram"/> is true when the activating element has
    /// a program-specifier for the program (§2023:14.8.2.3.2 / §2023:14.8.2.3.3 rule 2 — the clause identity, or the COMPUTE, SET
    /// or MOVE validity), false for the dynamic lane (rule 1 — "the formal parameter shall be of the same length as the
    /// corresponding argument"). Both described: <see cref="ArgumentConformance.CallArgumentViolation"/> answers every
    /// rule but rule 1's length, which this item's <see cref="Length"/> answers for a pair of elementary items. A side that
    /// states no description is compared by length alone.</summary>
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

/// <summary>
/// ⛔ THE FORMAL, AS THE RUN TIME NEEDS IT TO FILL THE RECORD AN ARGUMENT CROSSES INTO. ISO §2023:14.2.3
/// GR9 allocates, for "a program for which there is a program-specifier in the REPOSITORY paragraph of the activating
/// runtime element", "a data item with the same description and the same number of bytes as the formal parameter" and
/// fills it by "a COMPUTE statement without the ROUNDED phrase" if the formal is numeric and by "otherwise, a MOVE
/// statement"; GR10 does the COMPUTE for BY VALUE on every lane. When the activating element holds no signature of the
/// activated program (a CALL by data-name, a CALL through a program-pointer, a program-prototype whose details §2023:12.3.8.4
/// GR10 c) takes from the external repository — which includes a program defined LATER in the same compilation group) only
/// the activated unit knows the formal, so it registers one of these for each formal the crossing converts into, and the
/// activation boundary fills the record through it — the fill the activating element performs at compile time when it
/// knows the formal: <see cref="CarrierLanding{T}"/> for a numeric formal and <see cref="MoveLanding"/> for a non-numeric
/// elementary one. Each is stateless or holds only compiled code, so registering it allocates nothing per activation.
/// </summary>
[GeneratedCodeCallable]
public abstract class CarrierLanding
{
    private protected CarrierLanding() { }

    /// <summary>Fill a record of the formal's description from <paramref name="arg"/>; <paramref name="formal"/> is the
    /// formal's numeric profile (<see cref="BoundaryItem.Num"/>), null for a non-numeric formal.</summary>
    public abstract CobolArg Land(in CobolArg arg, NumProfile? formal, bool checking);
}

/// <summary>The <see cref="CarrierLanding"/> of a numeric formal whose CLR carrier is <typeparamref name="T"/> (the
/// compiler's <c>PicInfo.Carrier</c>, the same type argument the compile-time landing is emitted with). Its stateless
/// instances per carrier type are <see cref="Instance"/> and <see cref="UnderflowChecked"/>.</summary>
[GeneratedCodeCallable]
public sealed class CarrierLanding<T> : CarrierLanding where T : struct, System.Numerics.INumberBase<T>
{
    /// <summary>The one instance per carrier type.</summary>
    [GeneratedCodeCallable]
    public static readonly CarrierLanding<T> Instance = new(underflowIsSizeError: false);

    /// <summary>The instance of a floating-point formal for which a nonzero argument it would hold as zero is the size error
    /// condition of the crossing's COMPUTE (§2014:14.7.4 no-phrase rules 5 and 6; the compiler's <c>FloatUnderflow</c>).</summary>
    [GeneratedCodeCallable]
    public static readonly CarrierLanding<T> UnderflowChecked = new(underflowIsSizeError: true);

    private readonly bool underflowIsSizeError;

    private CarrierLanding(bool underflowIsSizeError) => this.underflowIsSizeError = underflowIsSizeError;

    /// <inheritdoc/>
    /// <remarks>The formal's scale is its profile's <see cref="NumProfile.FractionScale"/>: the compiler emits the profile
    /// from the formal's <c>PicInfo</c>, whose <c>FractionDigits</c> IS its <c>Scale</c> (the remark on the compile-time
    /// lane's <c>CobolArgAdapt.Land</c>), so the rescale target and the capacity discipline cannot disagree. A formal that
    /// states no profile has no COMPUTE to perform.</remarks>
    public override CobolArg Land(in CobolArg arg, NumProfile? formal, bool checking) =>
        formal is { } f ? CobolArgAdapt.LandForFormal<T>(arg, f, f.FractionScale, checking, underflowIsSizeError) : arg;
}

/// <summary>
/// ⛔ THE RECORD OF A NON-NUMERIC ELEMENTARY FORMAL, FILLED BY §2023:14.2.3 GR9's MOVE AT THE ACTIVATION BOUNDARY.
/// The activated unit's compiler renders the RECEIVING half of "a MOVE statement" into a record of the formal's
/// description — the alignment, space or boolean-zero fill and JUSTIFIED of §2023:14.6.8, the editing of an edited formal and
/// GR4's unedited group move (§2023:14.9.25.4 GR4, GR6) — as <see cref="Record"/>, over the SENDING half the activating element
/// states for the argument (<see cref="CobolArg.Sending"/>, which it renders from the argument's own description). The
/// record crosses as a character cell BY CONTENT with no numeric description, which the formal's text adapter reads as its
/// own (GR11). An argument that states no sending operand — a non-COBOL activator's — crosses unchanged.
/// </summary>
/// <param name="Record">The record's characters for one sending operand — the compiler's receiving half of the MOVE.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public sealed class MoveLanding(Func<MoveSending, string> Record) : CarrierLanding
{
    /// <inheritdoc/>
    public override CobolArg Land(in CobolArg arg, NumProfile? formal, bool checking) =>
        arg.Carrier.IsNull || arg.Sending is not { } sent ? arg
            : arg with { Carrier = ManagedPointer<string>.Cell(Record(sent)), Num = null, Sending = null };
}

/// <summary>
/// ⛔ THE SENDING OPERAND OF §2023:14.2.3 GR9's MOVE, AS THE ACTIVATING ELEMENT STATES IT FOR A FORMAL IT DOES NOT KNOW.
/// ISO §2023:14.9.25.4 splits a MOVE into what the SENDER decides — GR4's group move (no conversion, no editing), GR6
/// a)'s "the operational sign is not moved" and its 'P' positions "considered to have the value zero", GR5's de-editing of
/// a numeric-edited sender, a figurative constant's repetition (§2023:8.3.3.6.4 GR2) — and what the RECEIVER decides; the two
/// sides of a run-time-located CALL are compiled apart, so the activating element renders its half here from the
/// argument's description, and <see cref="MoveLanding"/> applies the receiver's.
/// </summary>
/// <param name="Characters">The sender's characters as a MOVE into an alphanumeric receiver sends them: a numeric sender's
/// digits without its operational sign, a group's storage image, one occurrence of a figurative constant.</param>
/// <param name="Group">The sender is a group item — §2023:14.9.25.4 GR4's move: no conversion and no editing.</param>
/// <param name="Fill">The sender is a figurative constant or ALL literal, repeated to the receiver's size (§2023:8.3.3.6.4 GR2).</param>
/// <param name="Numeric">The sender has an algebraic value — a numeric or numeric-edited (de-edited, GR5) item, a numeric
/// literal, an arithmetic expression or ZERO — which a numeric-edited receiver edits (<see cref="Unscaled"/> at
/// <see cref="Scale"/>, or <see cref="Real"/>).</param>
/// <param name="Unscaled">The fixed-point value, unscaled.</param>
/// <param name="Scale">The fixed-point value's fraction scale.</param>
/// <param name="Real">The value of a floating-point sender, null for a fixed-point one.</param>
/// <param name="Approximate">⛔ <see cref="Real"/> is an ENGINE'S APPROXIMATION (a function's returned value, a non-integer power;
/// <c>NumX.Approximate</c>), not a floating-point DATA ITEM's content: its value is its shortest round-trip
/// decimal (<see cref="CobolDec.FromApproximation"/>) - 0.3, not the binary expansion 0.29999999999999998 - exactly as a local
/// MOVE of the same function value edits it.</param>
/// <param name="StorageImage">⛔ THE SECOND ALPHABET: the sender's REPRESENTATION - the UTF-16BE pairs of a USAGE
/// NATIONAL item or value, the packed bits of a USAGE BIT one - when that is not its <paramref name="Characters"/> (one
/// character a position) - or, for a NUMERIC function's value, which states none (§2023:15.2 4)-5), its DIGITS
/// (<see cref="NumericText.GroupDigits"/>). An elementary formal reads the characters; a PLAIN-GROUP formal's record is filled by §2023:14.9.25.4
/// GR4's move, "no conversion of data from one form of internal representation to another", so it reads this image
/// (<see cref="CobolArgAdapt.Text"/>). The activating element cannot choose between them - it does not see the formal - and
/// the activated unit can. Null when the characters ARE the representation.</param>
/// <param name="Computed">⛔ THE SENDER IS A COMPUTED NUMERIC VALUE, WHICH HAS NO REPRESENTATION OF ITS OWN: a numeric
/// or integer function's returned value, whose "characteristics and representation" §2023:15.4.1 leaves to the implementor and whose
/// operational sign §2023:15.2 4)-5) gives no usage. Its cell is a number at a scale, not the storage image of a data item, so
/// there is nothing for §2023:14.2.3 GR9's first regime to move "without conversion", and a formal that read the cell's image would
/// read a 38-digit container's leading zeros. The activation boundary lands it through the formal's own description
/// (<see cref="BoundaryItem.Land"/>) in BOTH of GR9's regimes, as it lands every BY VALUE argument.</param>
/// <param name="NationalGroup">The sender is a national group item: an elementary national sender (§2023:14.9.25.4 GR4) that no
/// receiver edits, "no editing or de-editing takes place" (GR6).</param>
/// <param name="DeEdit">A numeric-edited sender's exact value, established from its <paramref name="Characters"/> by the record that
/// reads it. "De-editing takes place only when the sending operand is a numeric-edited data item and the receiving item is a
/// numeric or a numeric-edited data item" (§2023:14.9.25.4 GR5), and content that is not an editing result is
/// EC-DATA-INCOMPATIBLE only there (§2023:14.6.13.2 GR4), so the activating element, which does not see the formal, states the
/// conversion and does not perform it. Null for every other sender, whose value <paramref name="Unscaled"/> or
/// <paramref name="Real"/> states.</param>
[method: GeneratedCodeCallable]
[GeneratedCodeCallable]
public readonly record struct MoveSending([property: GeneratedCodeCallable] string Characters, [property: GeneratedCodeCallable] bool Group = false, [property: GeneratedCodeCallable] bool Fill = false, [property: GeneratedCodeCallable] bool Numeric = false,
    [property: GeneratedCodeCallable] Int128 Unscaled = default, [property: GeneratedCodeCallable] int Scale = 0, [property: GeneratedCodeCallable] double? Real = null, [property: GeneratedCodeCallable] string? StorageImage = null, bool Approximate = false,
    [property: GeneratedCodeCallable] bool Computed = false, [property: GeneratedCodeCallable] bool NationalGroup = false,
    [property: GeneratedCodeCallable] Func<string, CobolDec>? DeEdit = null)
{
    /// <summary>The value aligned at <paramref name="scale"/> — §2023:14.6.8.2's alignment, which truncates (a MOVE has no
    /// ROUNDED phrase).</summary>
    [GeneratedCodeCallable]
    public Int128 AtScale(int scale) => DeEdit is { } deEdit ? deEdit(Characters).ToUnscaled(scale, CobolRounding.Truncation)
        : Real is { } r
        ? (Approximate ? CobolFloat.ToScaledApproximationUnchecked(r, scale, CobolRounding.Truncation)
                       : CobolFloat.ToScaledUnchecked(r, scale, CobolRounding.Truncation))
        : CobolNum.Rescale(Unscaled, Scale, scale, CobolRounding.Truncation);

    /// <summary>⛔ The sender's EXACT value, for a floating-point edited receiver: a floating-point sender's
    /// binary value as the round-to-odd significand <see cref="CobolDec.FromBinary64ToOdd"/> reads it by (the manner of
    /// <c>CobolEdit.FormatFloatStore(double, ...)</c>), and a FIXED-POINT sender's own decimal digits at its own scale
    /// (§2023:14.6.8.4 GR1: "the algebraic value of the sending operand"). It is never routed through binary64: the fixed
    /// value 0.3 as a double is 0.299999999999999988897769753748..., and the receiver's mask would show that noise.</summary>
    [GeneratedCodeCallable]
    public CobolDec ExactValue => DeEdit is { } deEdit ? deEdit(Characters)
        : Real is not { } r ? CobolDec.From(Unscaled, Scale)
        : Approximate ? CobolDec.FromNativeApproximation(r) : CobolDec.FromBinary64ToOdd(r);
}

/// <summary>
/// ⛔ THE PREDEFINED NULL WRITTEN AS AN ARGUMENT — the carrier of <c>USING [BY CONTENT | BY VALUE]
/// NULL</c> on a CALL or a user-defined function activation. NULL is an IDENTIFIER, not a literal (§2023:8.4.3.1.2
/// Format 8, predefined-address; Format 6's NULL object reference), and §2023:8.4.3.10.3 SR1a admits it "as an argument
/// in a program-prototype format CALL statement, a function-prototype format function activation, or a method
/// invocation". Its category is decided by "the associated data item's class" — the FORMAL's — which the activating
/// element does not know when §2023:12.3.8.4 GR10c takes the details from an external repository. So the carrier holds
/// no storage of any type: the formal's slot adapter (<see cref="CobolArgAdapt.Slot{T}"/> /
/// <see cref="CobolArgAdapt.SlotValue{T}"/>) supplies a fresh cell holding the null of its own carrier, and every
/// other adapter's type switch refuses it as EC-PROGRAM-ARG-MISMATCH (§2023:14.8.2.3.3: only a formal of class pointer or
/// object reference takes its argument by a SET, and §2023:14.9.25.3 SR1 bars class pointer and object from a MOVE).
/// <para>It is a PRESENT argument (<see cref="ManagedPointer.IsNull"/> false): <see cref="ManagedPointer.Null"/> as a
/// carrier is the OMITTED argument (§2023:14.9.4.4 GR11), which is a different fact — a NULL argument makes the
/// omitted-argument condition false and the formal's value the null address.</para>
/// </summary>
[GeneratedCodeCallable]
public sealed class PredefinedNullArgument : ManagedPointer
{
    /// <summary>The one instance; the carrier is stateless and never written through.</summary>
    [GeneratedCodeCallable]
    public static readonly PredefinedNullArgument Instance = new();

    private PredefinedNullArgument() { }
}

/// <summary>
/// The uniform program ABI every compiled program class implements (design D2 — the typed analog of the
/// rejected byte <c>Entry(ManagedPointer[])</c>). <see cref="Call"/> activates the program as a CALLed program
/// (positional formal mapping, §2023:14.2.3 GR2); <see cref="Activate"/> runs it as the run-unit main program;
/// <see cref="CloseFiles"/> closes this program's file connectors (CANCEL §2023:14.9.5.4 GR9 implicit CLOSE).
/// </summary>
[GeneratedCodeCallable]
public interface ICobolProgram : INonfatalSelector
{
    /// <summary>Activate as a CALLed program: map <paramref name="args"/> positionally onto the LINKAGE formals
    /// (ISO §2023:14.2.3 GR2 — correspondence is positional, never by name), run, and deliver the RETURNING value (if
    /// any) through <paramref name="returning"/> (§2023:14.2.3 GR7).</summary>
    [GeneratedCodeCallable]
    void Call(CobolArg[] args, CobolArg? returning);

    /// <summary>Activate as the run-unit's main program (no arguments; LINKAGE unbound, ISO §2023:13.7.4 GR3).</summary>
    [GeneratedCodeCallable]
    void Activate();

    /// <summary>Register this element's external descriptions and run the §2023:14.8.4 conformance check
    /// (ISO §2023:14.9.4.4 GR3e). It is an ACTIVATION-ATTEMPT step, not part of the activated element's execution:
    /// GR3e precedes GR3g's "control is transferred to the called program", and a violation makes "the program
    /// call ... not successful" — so the activation boundary calls it BEFORE <see cref="Call"/>, which is what
    /// lets the boundary mark everything escaping <see cref="Call"/> as post-transfer (GR3i). A unit with no
    /// external record or file connector emits no override and takes this no-op. One whose compilation group enables no
    /// checking registers all the same: the element that checks can be another group's.</summary>
    void DescribeExternals() { }

    /// <summary>End the life of every data-pointer cell this INSTANCE owns, for <paramref name="reason"/> (ISO §2023:8.6.4 /
    /// §2023:8.6.5): the activation boundary calls it when an instance is DISCARDED — at the return of an
    /// INITIAL or RECURSIVE activation, whose fresh instance dies with it, and at a CANCEL of the program — so every
    /// pointer taken into that storage is thereafter "not a valid address of storage" (§2023:13.18.5.4 GR4). A unit with no
    /// instance-owned ADDRESS-OF cell emits no override and takes this no-op (zero scaffolding); a STATIC cell is
    /// ended by the unit's <c>__ResetStatics</c> (<see cref="StorageCell.Reinitialize"/>), and a LOCAL-STORAGE cell by
    /// the end of each activation inside <see cref="Call"/> itself.</summary>
    void EndStorage(StorageEnd reason) { }

    /// <summary>Close every file connector this program owns (CANCEL GR9 / run-unit termination §2023:14.6.11).</summary>
    [GeneratedCodeCallable]
    void CloseFiles();

    /// <summary>The edition this element was compiled for (85, 2002, 2014 or 2023). The activation boundary pushes it with the
    /// activation (<see cref="Exceptions.ExceptionEngine.Edition"/>) and the return restores the activator's: the run-time answers that
    /// differ by edition (a COBOL-85 intrinsic argument that breaks its function's rules terminates the run unit, §1989:A.2.2 p3,
    /// §1993:p.B-46) and the rules a run-time message cites are the running element's. An element of COBOL-2023 emits no
    /// override.</summary>
    [GeneratedCodeCallable]
    int Edition => 2023;

    /// <summary>Select and execute this element's USE declarative for a NONFATAL exception condition raised at a
    /// RUNTIME site (ISO §2023:14.6.13.1.4 #3 — "If there is an applicable USE statement in the source unit that
    /// specifies the exception-name associated with the exception condition … the associated declarative is
    /// executed"), returning the <see cref="Exceptions.DispatchResult"/> protocol: <c>Normal</c> completed normally, <c>ResumeNext</c> RESUME AT NEXT
    /// STATEMENT, <c>NoHandler</c> no qualifying declarative, a value <c>≥ 0</c> RESUME AT that pc.
    /// <para>This is the §2023:14.9.49.4 GR3 selection seen from OUTSIDE the generated code. A raise the emitter can
    /// place a dispatch AT (RAISE, an I-O status, an ON OVERFLOW-less STRING) never needs it; a condition detected
    /// INSIDE the runtime — an untranslatable code unit deep in an expression, a dynamic table growing under a
    /// receiving subscript, an inverted THRU range, a dynamic-length resize — has no statement-level node to hang
    /// a dispatch on, and before this channel existed it set the last exception status and returned, so its
    /// declarative never ran (kb/Work PB367b).</para>
    /// <para>The DEFAULT is "no qualifying declarative": an element with no Format-3 selection machinery answers
    /// it without emitting anything, which is what keeps the zero-scaffolding invariant true for every program
    /// that declares no USE AFTER EXCEPTION CONDITION declarative and every non-COBOL implementation of this
    /// interface.</para></summary>
    int INonfatalSelector.NonfatalDispatch(string ec) => Exceptions.DispatchResult.NoHandler;
}

/// <summary>
/// Callee-side positional argument adapters (design D2/D5): each maps <c>args[i]</c> onto a formal parameter's
/// carrier shape. Same-shape carriers pass through untouched (fully typed aliasing); a category mismatch (e.g. a
/// caller <c>PIC X(4)</c> viewed by the callee as <c>PIC 9(4)</c>) builds a CONVERTING view over the caller's
/// storage — the one sanctioned transient-character boundary (design D5; legal COBOL exercised by NIST), never a
/// persisted byte image.
/// <para>TWO DIFFERENT FAILURES, TWO DIFFERENT ANSWERS. A missing / OMITTED argument yields the
/// omitted carrier (<see cref="Omitted{T}"/>): §2023:14.9.4.4 GR11 makes the omitted-argument condition true, and a
/// reference reads the type's benign empty value — the GR12 raise is the REFERENCE's, through
/// <see cref="OmittedFormal"/>, never the carrier's. A SUPPLIED argument whose carrier the formal's adapter cannot read is NOT omitted — it is a
/// violation of the §2023:14.8.2 conformance rules, and §2023:14.9.4.4 GR3d answers it with "the program call is not successful"
/// (EC-PROGRAM-ARG-MISMATCH): <see cref="Unreadable{T}"/> fails the activation LOUD, never a silent zero
/// indistinguishable from an omitted argument.</para>
/// </summary>
[GeneratedCodeCallable]
public static class CobolArgAdapt
{
    /// <summary>True when argument <paramref name="i"/> was supplied and is not OMITTED (ISO §2023:14.9.4.4 GR11 —
    /// the omitted-argument condition is the negation of this).</summary>
    [GeneratedCodeCallable]
    public static bool Present(CobolArg[] args, int i) => i < args.Length && !args[i].Carrier.IsNull;

    /// <summary>⛔ THE STORAGE OF A FORMAL WHOSE DESCRIPTION IS AN AREA — a group formal, a formal
    /// another LINKAGE entry REDEFINES, a formal whose ADDRESS OF is taken: the data pointer its description is laid
    /// over, exactly as a BASED item's is (the emitter declares the formal's carrier as that item's implicit
    /// data-address pointer, so every reference windows the cell this returns at its offset).
    /// <para>ISO §2023:14.2.3 GR8 — "If the argument is passed by reference, the activated runtime element operates as if
    /// the formal parameter occupies the same storage area as the argument". When the argument is supplied BY
    /// REFERENCE with an <see cref="CobolArg.Area"/> that can hold the formal's <paramref name="areaWidth"/>
    /// positions, the answer IS that area: no copy is made, so a second formal passed the same argument, the
    /// activating element's own references while this one is active, and an EXTERNAL record also passed all see
    /// every store at once. §2023:14.8.2.3.2 rule 1 gives a conforming pair "the same length", and a differently
    /// structured group of that length describes the same positions (its own description laid over them).</para>
    /// <para>Every other argument — BY CONTENT (§2023:14.2.3 GR9's record "allocated by the activating runtime element"),
    /// a BY VALUE formal (GR10's record allocated in the activated one), or a BY REFERENCE argument whose storage is
    /// not a cell — gets a FRESH cell of <paramref name="areaWidth"/> positions, which the activated element fills
    /// from the argument's carrier (and, BY REFERENCE, stores back at return); <see cref="Aliased"/> tells the two
    /// apart. An omitted argument (GR11) gets a fresh cell whose pointer answers <see cref="ManagedPointer.IsNull"/>
    /// true, so the omitted-argument condition (§2023:8.8.4.8.4 GR1) reads the same carrier every other formal's does
    /// while an unchecked reference still has storage to read (the documented GR12 leniency).</para>
    /// <para>A VARIABLE-LENGTH group formal states its §2023:8.5.1.12 atoms as <paramref name="formalShape"/>
    /// and the seeded fresh cell its description starts from as <paramref name="fresh"/> (its dynamic-capacity tables
    /// already present, §2023:8.5.1.9.1); every other formal passes null for both.</para></summary>
    [GeneratedCodeCallable]
    public static CellPointer Area(CobolArg[] args, int i, int areaWidth, bool byValueFormal, GroupAtom[]? formalShape,
                                   Func<StorageCell>? fresh) =>
        Present(args, i)
            // A BY CONTENT argument states an area only when the activating element allocated its record as one
            // (ContentRecord: a group whose values ride managed slots), and that record IS GR9's.
            ? Area(args[i].Mode is CobolPassMode.Reference or CobolPassMode.Content && !byValueFormal ? args[i].Area : null,
                present: true, areaWidth, formalShape, fresh)
            : Area(null, present: false, areaWidth, formalShape, fresh);

    /// <summary>The carrier of a BY REFERENCE argument that stands at <paramref name="position"/>: <paramref name="view"/>, its
    /// storage, or a cell of its own when the position is below zero, that is, when a subscript selected no occurrence
    /// (docs/conformance D-FATAL-UNCHECKED). Such an argument has no storage to share, so the formal parameter is an area no item of the
    /// activating element names, and it holds the empty value; that is so whether the formal is held in this carrier or as an area
    /// (<see cref="Area(CellPointer, bool, int, GroupAtom[], Func{StorageCell})"/>). With checking on the view stands as it is: the
    /// activated element's first use of it sets the condition.</summary>
    [GeneratedCodeCallable]
    public static ManagedPointer<T> Selected<T>(long position, ManagedPointer<T> view) =>
        OwnArea(position) ? ManagedPointer<T>.Cell(view.Value) : view;

    /// <summary><see cref="Selected{T}"/> for an argument that crosses as <paramref name="width"/> characters: the empty value is spaces.</summary>
    [GeneratedCodeCallable]
    public static ManagedPointer<string> Selected(long position, ManagedPointer<string> view, int width) =>
        OwnArea(position) ? ManagedPointer<string>.Cell(CobolString.Store(view.Value, width)) : view;

    private static bool OwnArea(long position) => position < 0 && !ExceptionState.IsChecked(CheckedCondition.BoundSubscript);

    /// <summary>⛔ THE BY CONTENT RECORD OF A GROUP WHOSE VALUES RIDE MANAGED SLOTS (ISO §2023:14.2.3 GR9 — "as if
    /// the record in the linkage section were allocated by the activating runtime element … and as if this record does
    /// not occupy the same storage area as the argument"): a detached copy of the <paramref name="width"/> positions of
    /// <paramref name="area"/>, its references included (<see cref="StorageCell.CopyArea"/>), and — for a variable-length
    /// group — its <paramref name="components"/> components from the area's
    /// <see cref="CellPointer.DynBase"/>, which the record holds from ordinal zero and states the area's
    /// <see cref="CellPointer.Shape"/> for, so the formal of the same type is laid over it. Null when there is no live
    /// area to copy (an omitted formal forwarded on), so the formal takes a fresh one.</summary>
    [GeneratedCodeCallable]
    public static CellPointer? ContentRecord(CellPointer? area, int width, int components) =>
        area is { } a && a.Generation == a.Cell.Generation && a.Offset >= 0 && a.Offset <= (long)a.Cell.Length - width
            ? new CellPointer(a.Cell.CopyArea(a.Offset, width, a.DynBase, components), 0) { Shape = a.Shape }
            : null;

    /// <summary>⛔ THE RETURNING DELIVERY OF A GROUP WHOSE VALUES RIDE MANAGED SLOTS: ISO §2023:14.6.5 — the
    /// result "is the content of the data item referenced by that RETURNING phrase" — placed into the receiver's AREA
    /// (<see cref="CobolArg.Area"/>, the activating element's storage: §2023:14.2.3 GR6 NOTE 1) as the characters and the
    /// references of the <paramref name="width"/> positions of the returning item's own area <paramref name="source"/>. The
    /// two are of the same type (§2023:14.8.3.2), so the positions correspond one to one. No receiver, no delivery; a
    /// receiver that states no area cannot hold the references, and §2023:14.9.4.4 GR3d answers the non-conforming pair
    /// with EC-PROGRAM-ARG-MISMATCH — never a silent character image without them. A variable-length group's
    /// <paramref name="components"/> components travel with its positions, from the returning item's
    /// <see cref="CellPointer.DynBase"/> to the receiver area's. A receiver that is an occurrence out of range is an area below the
    /// cell's first position, no storage, and the delivery is lost as any store into it is.</summary>
    [GeneratedCodeCallable]
    public static void StoreReturnArea(CobolArg? ret, CellPointer source, int width, int components)
    {
        if (ret is not { } r || r.Carrier.IsNull) return;
        if (r.Area is { Offset: < 0 }) return;
        if (r.Area is not { } a || a.Generation != a.Cell.Generation || a.Offset > (long)a.Cell.Length - width)
            throw new CobolCallException(
                "RETURNING delivery: the receiver of a strongly-typed group with an object-reference or pointer leaf states "
                + "no storage area to hold its references — ISO §2023:14.6.5; §2023:14.9.4.4 GR3d — EC-PROGRAM-ARG-MISMATCH",
                "EC-PROGRAM-ARG-MISMATCH");
        a.Cell.StoreArea(a.Offset, source.Cell.CopyArea(source.Offset, width, source.DynBase, components), a.DynBase, components);
    }

    /// <summary>The ONE area decision behind <see cref="Area(CobolArg[], int, int, bool, GroupAtom[], Func{StorageCell})"/>,
    /// for the program ABI and the METHOD ABI alike (a method formal crosses as its carrier, its
    /// <paramref name="sharedArea"/> and its omitted flag): <paramref name="sharedArea"/> — the argument's own area,
    /// supplied only BY REFERENCE to a BY REFERENCE formal — when it can hold <paramref name="areaWidth"/> positions in a
    /// live cell, within its <see cref="CellPointer.Extent"/> when it states one (a run-time-length slice),
    /// and the formal's description can be laid over it, else a FRESH cell, which answers
    /// <see cref="ManagedPointer.IsNull"/> when the argument is not <paramref name="present"/> (§2023:14.9.4.4 GR11 /
    /// §2023:14.9.23.4 GR9).
    /// <para>⛔ A VARIABLE-LENGTH GROUP IS LAID OVER ONLY ITS OWN STORAGE. Its components are slots of the
    /// cell, not character positions, so a description lies over an area holding components exactly when both have the
    /// same storage, or the formal describes a prefix of it (<see cref="GroupCompatibility.LaysOver"/>): then each of the formal's components IS the argument's,
    /// displaced by the area's <see cref="CellPointer.DynBase"/>. A compatible pair of another shape (§2023:8.5.1.12 — a
    /// fixed-capacity table opposite a dynamic-capacity one, a fixed-length group opposite a variable-length one) takes a
    /// fresh cell filled through the reshaping carrier and, BY REFERENCE, stored back at return.</para></summary>
    [GeneratedCodeCallable]
    public static CellPointer Area(CellPointer? sharedArea, bool present, int areaWidth, GroupAtom[]? formalShape,
                                   Func<StorageCell>? fresh)
    {
        if (!present)
            return new CellPointer(FreshArea(areaWidth, fresh), 0) { OmittedArgument = true, Shape = formalShape };
        if (sharedArea is { } a && a.Generation == a.Cell.Generation && a.Offset >= 0 && a.Offset <= (long)a.Cell.Length - areaWidth
            && (a.Extent is not { } extent || areaWidth <= extent)
            && (a.Shape is { } shape ? formalShape is not null && GroupCompatibility.LaysOver(formalShape, shape) : formalShape is null))
            return a;
        return new CellPointer(FreshArea(areaWidth, fresh), 0) { Shape = formalShape };
    }

    /// <summary>⛔ AN AREA FORMAL THE MAIN-PROGRAM ENTRY FINDS UNBOUND (docs/CONFORMANCE.md DOC-A.1-116).
    /// ISO §2023:13.7.4 GR3 and GR5 leave to the implementor whether a non-COBOL activator's access to the formals is
    /// guaranteed and what a linkage item's initial value is. <see cref="ICobolProgram.Activate"/> supplies no argument,
    /// so a formal whose data-address pointer is still the never-set <see cref="ManagedPointer.Null"/> takes a fresh
    /// area from <paramref name="fresh"/> — its description's category-default image, the initial state an elementary
    /// formal's cell is declared with — and keeps it for the instance. A pointer an earlier
    /// <see cref="ICobolProgram.Call"/> set is returned unchanged, whether it lies over that call's argument or is an
    /// omitted argument's fresh area: the formal still refers to what that activation bound.</summary>
    [GeneratedCodeCallable]
    public static ManagedPointer Unbound(ManagedPointer carrier, int areaWidth, GroupAtom[]? formalShape,
                                        Func<StorageCell> fresh) =>
        ReferenceEquals(carrier, ManagedPointer.Null) ? Area(null, present: true, areaWidth, formalShape, fresh) : carrier;

    /// <summary>A fresh area of <paramref name="areaWidth"/> positions: the formal's own seeded cell when it states one,
    /// else a space-filled cell.</summary>
    private static StorageCell FreshArea(int areaWidth, Func<StorageCell>? fresh) =>
        fresh?.Invoke() ?? new StorageCell(new string(' ', areaWidth));

    /// <summary>The storage area a CARRIER-RESIDENT formal occupies when argument <paramref name="i"/> is supplied BY
    /// REFERENCE from a cell — its <see cref="CobolArg.Area"/>, else null. ISO §2023:14.2.3 GR8 makes the
    /// formal occupy "the same storage area as the argument", so when the activated element passes the formal on BY
    /// REFERENCE this is the area the next argument states, and an area formal of the next activation is laid over
    /// the same positions instead of holding a copy.</summary>
    [GeneratedCodeCallable]
    public static CellPointer? ArgumentArea(CobolArg[] args, int i) =>
        Present(args, i) && args[i] is { Mode: CobolPassMode.Reference, Area: { } a } ? a : null;

    /// <summary>True when <paramref name="area"/> — the formal's storage <see cref="Area"/> answered — IS argument
    /// <paramref name="i"/>'s own storage (§2023:14.2.3 GR8 realized by identity), so there is nothing to fill at entry and
    /// nothing to store back at return.</summary>
    [GeneratedCodeCallable]
    public static bool Aliased(CobolArg[] args, int i, ManagedPointer area) =>
        i < args.Length && ReferenceEquals(args[i].Area, area);

    /// <summary>Read any NATIVE NUMERIC carrier cell as its Int128-lane unscaled value, or null when the cell is
    /// not a native numeric (kb/Work R12 — the carrier set is the four <c>PicInfo.Carrier</c> integer carriers;
    /// a <c>UInt128</c> value beyond <see cref="Int128.MaxValue"/> passes as its container BITS, the same
    /// contract the R10 store path uses, so the typed write below reinterprets it exactly).</summary>
    private static Int128? ReadNumericCell(ManagedPointer p) => p switch
    {
        ManagedPointer<long> x => x.Value,
        ManagedPointer<ulong> x => (Int128)x.Value,
        ManagedPointer<Int128> x => x.Value,
        ManagedPointer<UInt128> x => unchecked((Int128)x.Value),
        _ => null,
    };

    /// <summary>Read any NATIVE FLOATING-POINT carrier cell as its binary64 value, or null when the cell is not
    /// one (the float lane is in this ABI's carrier vocabulary because a BY VALUE argument
    /// is not narrowed to the exact <c>Int128</c> lane at the CALLER; §2023:14.2.3 GR10 makes the crossing
    /// "a COMPUTE statement without the ROUNDED phrase", and a caller-side integer cast would perform a truncation
    /// the callee's own COMPUTE is supposed to perform at the FORMAL's scale — <c>1.5</c> would reach a
    /// <c>PIC S9(3)V99</c> formal as <c>1.00</c>). It is a SECOND lane rather than a widening of
    /// <see cref="ReadNumericCell"/>: no <c>Int128</c> holds a fractional binary64 value, so the conversion has
    /// to happen where the destination scale is known.</summary>
    private static double? ReadRealCell(ManagedPointer p) => p switch
    {
        ManagedPointer<double> x => x.Value,
        ManagedPointer<float> x => x.Value,
        _ => null,
    };

    /// <summary>The write half of <see cref="ReadRealCell"/>; false when the cell is not a native float.</summary>
    private static bool WriteRealCell(ManagedPointer p, double v)
    {
        switch (p)
        {
            case ManagedPointer<double> x: x.Value = v; return true;
            case ManagedPointer<float> x: x.Value = (float)v; return true;
            default: return false;
        }
    }

    /// <summary>⛔ THE ONE NUMERIC LANDING OF THIS ABI (ISO §2023:14.2.3 GR9/GR10). Every numeric arm
    /// below reaches its receiving side through this: the crossing IS "a COMPUTE statement without the ROUNDED
    /// phrase" whose receiving operand is a data item of the FORMAL's description (GR9's prototyped/NESTED
    /// branch, GR10's allocated record), and GR11 resolves every reference to the formal through that same
    /// linkage description — so the GR8 aliasing view owes the identical landing, one value at a time, rather
    /// than a raw reinterpretation of the caller's bits.
    /// <para>The landing has TWO halves and both are load-bearing. (1) The scale alignment widens with STORE
    /// semantics (<see cref="CobolNum.RescaleStoreCap"/>): §2023:14.7.5 case 3's overflow "after radix point
    /// alignment" is a receiver overflow, and with no SIZE ERROR phrase and checking off its documented
    /// disposition is the result's LOW-ORDER digits (CONFORMANCE.md DOC-A.1-70) — never the binary two's
    /// complement of an intermediate, which is not any rule. <c>BY CONTENT 1000000000000000000000000000000</c>
    /// into a <c>PIC S9(9)V9(9)</c> formal would arrive as 873995514.006732800 were the unchecked
    /// <c>Rescale</c> to form 10^39 and wrap. (2) The digit-capacity conformance
    /// (<see cref="FixedPointStore.Store"/>) then reduces to the formal's picture — WITHOUT it the
    /// <c>T.CreateTruncating</c> below is itself a BINARY truncation to the carrier, so an 18-digit argument
    /// viewed through a <c>PIC S9(4)V99</c> formal would arrive as −9838.16 where the low-order digits are 5678.00.
    /// The float lane's <see cref="FixedPointStore.Store"/> composition was already right in <see cref="NumValue"/>
    /// and missing in <see cref="Num"/> — the two-arm shape this helper exists to make unrepeatable.</para></summary>
    /// <remarks><paramref name="toScale"/> is the emitted formal's <c>PicInfo.Scale</c> and
    /// <paramref name="receiver"/> is the profile emitted from the SAME <c>PicInfo</c>, whose
    /// <c>FractionDigits</c> is that same <c>Scale</c> (<c>PicInfo.ProfileValues</c>) — so
    /// <see cref="FixedPointStore.Store"/>'s own internal rescale is the identity here and cannot re-introduce an
    /// unchecked widening behind this one. Keep them emitted from one <c>PicInfo</c>.</remarks>
    private static Int128 Land(Int128 unscaled, int fromScale, int toScale, in NumProfile receiver) =>
        FixedPointStore.Store(CobolNum.RescaleStoreCap(unscaled, fromScale, toScale, CobolRounding.Truncation),
                       toScale, receiver, CobolRounding.Truncation);

    /// <summary>The binary64 lane of <see cref="Land(Int128, int, int, in NumProfile)"/>: the quantization to
    /// the receiving description's scale happens HERE, and past the <c>Int128</c> carrier
    /// <see cref="CobolFloat.ToScaledUnchecked"/> keeps supplying the exact expansion's low-order digits
    /// for the same <see cref="FixedPointStore.Store"/> to reduce to the picture.</summary>
    private static Int128 Land(double value, int toScale, in NumProfile receiver) =>
        FixedPointStore.Store(CobolFloat.ToScaledUnchecked(value, toScale, CobolRounding.Truncation),
                       toScale, receiver, CobolRounding.Truncation);

    /// <summary>The EC-SIZE-CHECKED twin of <see cref="Land(Int128, int, int, in NumProfile)"/> — the SAME
    /// §2023:14.2.3 GR9/GR10 COMPUTE, with §2023:14.7.5's no-phrase rule 4 in force instead of DOC-A.1-70's low-order
    /// digits. It exists only on the ACTIVATING side (<see cref="LandForFormal"/>): the
    /// crossing's COMPUTE is performed by the activating runtime element — GR9/GR10 say the allocated record is
    /// "allocated by the activating runtime element during the process of initiating the activation" — so the
    /// checking state that decides between the two dispositions is the ACTIVATING element's, and so are the
    /// declaratives that see the raise. <c>toScale</c> is not a parameter here because it can only ever be
    /// <c>receiver.FractionScale</c> (the remark on the unchecked overload), and
    /// <see cref="FixedPointStore.StoreOrRaise(Int128, int, in NumProfile, CobolRounding)"/> reads it from the
    /// profile — so the checked landing cannot be handed a scale the capacity check disagrees with.</summary>
    private static Int128 LandChecked(Int128 unscaled, int fromScale, in NumProfile receiver) =>
        FixedPointStore.StoreOrRaise(unscaled, fromScale, receiver, CobolRounding.Truncation);

    /// <summary>The binary64 lane of <see cref="LandChecked(Int128, int, in NumProfile)"/>. The quantizer is
    /// <see cref="CobolFloat.ToScaled"/>, NOT the unchecked twin: past the <c>Int128</c> carrier
    /// <c>ToScaledUnchecked</c> hands back the exact expansion's LOW-ORDER digits, which is the
    /// checking-off disposition and would pass the capacity test as a small value — the §2023:14.7.5 case-3 fact is
    /// about the ALGEBRAIC result, so the checked lane takes the landing that RAISES past the carrier
    /// (never a saturated sentinel, which a 16-byte COMP-5 formal would accept).</summary>
    private static Int128 LandChecked(double value, int toScale, in NumProfile receiver) =>
        FixedPointStore.StoreOrRaise(CobolFloat.ToScaled(value, toScale, CobolRounding.Truncation),
                              toScale, receiver, CobolRounding.Truncation);

    /// <summary>The value of one argument landed into a record of the FORMAL's description (ISO §2023:14.2.3
    /// GR9/GR10's "COMPUTE statement without the ROUNDED phrase"), or null when the carrier is outside this
    /// ABI's numeric vocabulary — the drift boundary <c>CallAbiNumericCarrierDriftTests</c> pins, which the
    /// callers turn into the §2023:14.9.4.4 GR12 omitted carrier rather than a reinterpretation of storage.
    /// <para>⛔ ONE SCALAR LANDING FOR BOTH SIDES OF THE BOUNDARY. The activating side
    /// (<see cref="LandForFormal"/>, which is where GR9/GR10 put the COMPUTE whenever the formal's description
    /// is knowable there) and the activated side (<see cref="NumValue"/>, the residual landing for a crossing
    /// whose formal the caller could not know) are the same three carrier arms and the same
    /// <see cref="Land(Int128, int, int, in NumProfile)"/>; only <paramref name="checking"/> differs.</para></summary>
    private static Int128? LandScalar(in CobolArg a, in NumProfile formal, int formalScale, bool checking) =>
        a.Carrier switch
        {
            // §2023:14.2.3 GR10's COMPUTE from the FLOAT lane: the quantization to the formal's
            // scale happens at the RECEIVER and truncates — exactly what an un-ROUNDED COMPUTE does.
            { } rp when ReadRealCell(rp) is { } rv =>
                checking ? LandChecked(rv, formalScale, formal) : Land(rv, formalScale, formal),
            { } np when ReadNumericCell(np) is { } nv =>
                checking ? LandChecked(nv, a.Scale, formal) : Land(nv, a.Scale, formalScale, formal),
            // An IMAGE-carried NUMERIC argument (a redefined item, a Tier-B window) is the COMPUTE's sending
            // operand, so its VALUE is its carrier read through ITS OWN description — decoding it
            // through the formal's profile read the argument's sign and scale as if they were the formal's. The
            // carrier is the item's STORAGE image (`CallArgumentNodes.BoundaryImage`), so the decode is
            // THE record-image codec's, of every byte form — a float one on its own lane.
            ManagedPointer<string> sp when a.Num is { ByteForm: NumericByteForm.Ieee32 or NumericByteForm.Ieee64 } fd =>
                checking ? LandChecked(NumericImage.ParseImageFloat(sp.Value, fd), formalScale, formal)
                         : Land(NumericImage.ParseImageFloat(sp.Value, fd), formalScale, formal),
            ManagedPointer<string> sp when a.Num is { ByteForm: not NumericByteForm.None } d =>
                checking ? LandChecked(NumericImage.ParseImage(sp.Value, d), d.FractionScale, formal)
                         : Land(NumericImage.ParseImage(sp.Value, d), d.FractionScale, formalScale, formal),
            // A CHARACTER argument has no numeric description of its own: its storage decodes through the
            // formal's (the record-image codec — for a zoned formal the DISPLAY decode, the same
            // reading Num's GR8 view takes); the rescale is then the identity and only the capacity conformance
            // remains.
            ManagedPointer<string> sp =>
                checking ? LandChecked(NumericImage.ParseImage(sp.Value, formal), formalScale, formal)
                         : Land(NumericImage.ParseImage(sp.Value, formal), formalScale, formalScale, formal),
            _ => null,
        };

    /// <summary>The CHARACTER IMAGE of a native numeric cell under the description <paramref name="d"/> it
    /// carries — the bytes the storage holds (§2023:14.2.3 GR8: the formal "occupies the same storage area as the
    /// argument"), through THE record-image codec, so the operational sign, its position and the usage's byte
    /// form all appear exactly as they do in storage. Null when the cell is not of the lane
    /// <paramref name="d"/> describes.</summary>
    private static string? CellImage(ManagedPointer cell, in NumProfile d) => d.ByteForm switch
    {
        NumericByteForm.Ieee32 or NumericByteForm.Ieee64 =>
            ReadRealCell(cell) is { } r ? NumericImage.FormatImageFloat(r, d) : null,
        NumericByteForm.None => null,
        _ => ReadNumericCell(cell) is { } n ? NumericImage.FormatImage(n, d) : null,
    };

    /// <summary>The write half of <see cref="CellImage"/>: decode <paramref name="image"/> through the SAME
    /// description and store the value into the cell.</summary>
    private static void WriteCellImage(ManagedPointer cell, string image, in NumProfile d)
    {
        if (d.ByteForm is NumericByteForm.Ieee32 or NumericByteForm.Ieee64)
            WriteRealCell(cell, NumericImage.ParseImageFloat(image, d));
        else
            WriteNumericCell(cell, NumericImage.ParseImage(image, d));
    }

    /// <summary>True when <paramref name="formal"/> describes a FLOATING-POINT item — the test that sends a crossing
    /// to the float lane (<see cref="LandFloat"/>) instead of the fixed-point one (<see cref="LandScalar"/>).
    /// ONE spelling for every arm of this ABI that has a fixed-point and a float landing.</summary>
    private static bool IsFloatFormal(in NumProfile formal) =>
        formal.ByteForm is NumericByteForm.Ieee32 or NumericByteForm.Ieee64;

    /// <summary>⛔ THE ONE FLOAT LANDING OF THIS ABI — §2023:14.2.3 GR9/GR10's "COMPUTE statement without the ROUNDED
    /// phrase" when the receiving record is FLOATING-POINT, the float twin of
    /// <see cref="LandScalar"/>. The sending operand is landed by <see cref="FloatResultant"/>, THE one transfer of
    /// an arithmetic value into a float resultant identifier: implied TRUNCATION (§2023:14.7.4.3 GR10 — the value
    /// nearer to zero), a fixed-point sender converted EXACTLY in one rounding (never through a binary64 first, so a
    /// binary32 formal takes no double rounding), and a value past the format's range the §2023:14.7.5
    /// case-3 size error. <paramref name="checking"/> selects the disposition as <see cref="LandScalar"/>'s does:
    /// EC-SIZE-TRUNCATION raises (<see cref="CobolSizeError.FloatTruncation"/>) on the activating side when
    /// enabled (with <paramref name="underflowIsSizeError"/>, for a nonzero value the formal would hold as zero too), and the no-phrase unchecked landing stands otherwise (CONFORMANCE.md DOC-A.1-70). Null when the
    /// carrier is outside the numeric vocabulary. The landed binary64 is exact in a binary32 formal's carrier.</summary>
    private static double? LandFloat(in CobolArg a, in NumProfile formal, bool checking, bool underflowIsSizeError = false)
    {
        bool single = formal.ByteForm is NumericByteForm.Ieee32;
        const CobolRounding Mode = CobolRounding.Truncation;   // "without the ROUNDED phrase"
        double Real(double v) => checking ? FloatResultant.FromRealOrRaise(v, Mode, single, underflowIsSizeError) : FloatResultant.FromReal(v, Mode, single);
        double Scaled(Int128 u, int scale) =>
            checking ? FloatResultant.FromScaledOrRaise(u, scale, Mode, single, underflowIsSizeError) : FloatResultant.FromScaled(u, scale, Mode, single);
        return a.Carrier switch
        {
            { } rp when ReadRealCell(rp) is { } rv => Real(rv),
            // The 16-byte unsigned container reaches 2^128 − 1, past every signed carrier (kb/Work R10): its own lane.
            ManagedPointer<UInt128> up => checking
                ? FloatResultant.FromUnsignedScaledOrRaise(up.Value, a.Scale, Mode, single, underflowIsSizeError)
                : FloatResultant.FromUnsignedScaled(up.Value, a.Scale, Mode, single),
            { } np when ReadNumericCell(np) is { } nv => Scaled(nv, a.Scale),
            // An image-carried argument's carrier is its STORAGE image — the float lane's IEEE bytes
            // or a fixed-point record image, each through THE record-image codec under its own description.
            ManagedPointer<string> sp when a.Num is { ByteForm: NumericByteForm.Ieee32 or NumericByteForm.Ieee64 } fd =>
                Real(NumericImage.ParseImageFloat(sp.Value, fd)),
            ManagedPointer<string> sp when a.Num is { ByteForm: not NumericByteForm.None } d =>
                Scaled(NumericImage.ParseImage(sp.Value, d), d.FractionScale),
            // A CHARACTER argument has no numeric description of its own: its storage reads as the formal's.
            ManagedPointer<string> sp => Real(NumericImage.ParseImageFloat(sp.Value, formal)),
            _ => null,
        };
    }

    /// <summary>⛔ THE ACTIVATING ELEMENT'S §2023:14.2.3 GR9/GR10 CROSSING — the caller-side half of
    /// this ABI's numeric landing, emitted by <c>CallEmitter.ArgText</c> around the argument carrier it just
    /// built, for every BY CONTENT / BY VALUE argument whose corresponding formal parameter is a fixed-point
    /// numeric item KNOWN AT THE CALL SITE.
    /// <para>WHY THE CALLER AND NOT THE CALLEE. GR9 and GR10 both say the allocated record is "allocated by the
    /// activating runtime element during the process of initiating the activation", and it is the ACTIVATING
    /// element that supplies the COMPUTE's sending operand — so every consequence of that COMPUTE is the
    /// activating element's: its <c>&gt;&gt;TURN EC-SIZE CHECKING</c> state decides whether a §2023:14.7.5 case-3
    /// overflow raises (enablement is a property of a compilation group, §2023:14.6.13.1.1), its USE declaratives
    /// are the ones §2023:14.6.13.1.3 selects over, and §2023:14.9.4.4 GR3g transfers control to the called program only
    /// "if a fatal exception condition has not been raised" — which a landing performed after the transfer cannot
    /// honour. A landing run callee-side would let an argument that overflowed the
    /// formal's description under checking arrive as DOC-A.1-70's low-order digits with no raise at all.</para>
    /// <para>WHEN THE CALLER CANNOT. GR9's FIRST branch — a program with no program-specifier in
    /// the activating element's REPOSITORY paragraph and no NESTED phrase — allocates a record "of the same length
    /// as the argument" and moves it "without conversion", so there is no COMPUTE. A COMPUTE crossing whose formal
    /// the call site cannot know — a program-prototype whose details §2023:12.3.8.4 GR10c takes from the external
    /// repository, a CALL by data-name or through a program-pointer that reaches a program the element has a
    /// program-specifier for — is landed by this same method at the activation boundary, through the formal's
    /// registered carrier (<see cref="BoundaryItem.Land"/>, <see cref="CarrierLanding{T}"/>). <see cref="NumValue"/>
    /// and <see cref="Num"/> keep their own landing for a non-COBOL activator, and for an already-landed argument
    /// it is the identity: the carrier IS the formal's, at the formal's scale, within the formal's capacity.</para>
    /// <para><paramref name="checking"/> is the CALL statement's own TURN state — decided at COMPILE time on the
    /// compile-time lane, the same kernel selection the arithmetic store makes, and stated by the site on the
    /// activation-boundary lane — so a unit with checking off lands as it always did.</para></summary>
    /// <typeparam name="T">The formal's carrier (<c>PicInfo.Carrier</c>), so the callee's own adapter sees a
    /// same-carrier same-scale argument and aliases it (§2023:14.2.3 GR9's "treated … as if it were passed by
    /// reference") rather than converting it a second time.</typeparam>
    [GeneratedCodeCallable]
    public static CobolArg LandForFormal<T>(CobolArg arg, NumProfile formal, int formalScale, bool checking, bool underflowIsSizeError)
        where T : struct, System.Numerics.INumberBase<T>
    {
        // OMITTED (§2023:14.9.4.4 GR11): there is no argument to be the COMPUTE's sending operand.
        if (arg.Carrier.IsNull) return arg;
        // A FLOATING-POINT formal is the same COMPUTE on the float lane: the landed value is a
        // binary64 that is exact in the formal's own carrier, never an Int128 through a zero-digit profile.
        if (IsFloatFormal(formal))
        {
            if (LandFloat(arg, formal, checking, underflowIsSizeError) is not { } fv) return arg;
            T floatLanded = T.CreateTruncating(fv);
            return arg.Carrier is ManagedPointer<T> sameFloat && sameFloat.Value == floatLanded
                ? arg with { Num = formal }
                : arg with { Carrier = ManagedPointer<T>.Cell(floatLanded), Num = formal };
        }
        // A carrier outside the numeric vocabulary (a variable-length group, an object/pointer handle) is not a
        // numeric crossing to land — it reaches the callee unchanged and takes that side's own arm.
        if (LandScalar(arg, formal, formalScale, checking) is not { } v) return arg;
        T landed = T.CreateTruncating(v);
        // The allocated record IS the argument from here on (GR9's last sentence), so the meta the ABI carries
        // becomes the record's own description — which is what makes the callee-side landing the identity.
        // ⚡ The CONFORMING case — same carrier, same scale, inside the formal's capacity — keeps the cell the
        // activating element has ALREADY allocated (the BY CONTENT / BY VALUE snapshot this CALL site built),
        // because the COMPUTE is the identity over it and a second cell would be pure garbage on the call path.
        // CobolArg is a readonly record struct, so the meta update itself allocates nothing either way.
        // The formal's WHOLE description, sign and byte form included: an image-carried formal
        // reads the landed record through it, and the pair this replaced carried only (Digits, Scale).
        if (arg.Carrier is ManagedPointer<T> same && arg.Scale == formalScale && same.Value == landed)
            return arg with { Num = formal };
        return arg with { Carrier = ManagedPointer<T>.Cell(landed), Num = formal };
    }

    /// <summary>⛔ AN EVALUATED ARGUMENT AS GR9's MOVE SENDS IT: <paramref name="arg"/> — the cell an
    /// arithmetic expression or a function-identifier was evaluated into ONCE, at call initiation (§2023:14.9.4.4 GR3a) — with
    /// its <see cref="CobolArg.Sending"/> read back from that cell, so the expression is never evaluated a second time. A
    /// fixed-point value sends the characters a MOVE of an intrinsic function's value sends (<see cref="NumericText.FormatFunctionText"/>
    /// without its sign, §2023:14.9.25.4 GR6a) and its algebraic value; a binary64 one its display form
    /// (<see cref="CobolFloat.Display"/>) and its value; a character value its characters, and - when the value is of usage
    /// national or bit - its representation too, by <paramref name="storageImage"/> (<see cref="MoveSending.StorageImage"/>).
    /// <paramref name="approximate"/> states that a binary64 cell is an engine's approximation (a function's returned value),
    /// which only the activating element knows (<see cref="MoveSending.Approximate"/>).</summary>
    [GeneratedCodeCallable]
    public static CobolArg WithValueSending(CobolArg arg, Func<string, string>? storageImage = null, bool approximate = false) => arg with
    {
        // A cell that stated its own sending operand (SdidiValue) keeps it: its characters are the value's, not the cell's.
        Sending = arg.Sending ?? arg.Carrier switch
        {
            // storageImage is stated when the value's usage is NATIONAL or BIT (a national or boolean function): its characters
            // are then not its representation, and the compiler names the codec from the value's usage.
            ManagedPointer<string> s => new MoveSending(s.Value ?? "", StorageImage: storageImage?.Invoke(s.Value ?? "")),
            // ⛔ A NUMERIC VALUE STATES ITS DIGITS AS ITS GROUP-MOVE IMAGE: a numeric or integer function's value has
            // no representation for §2023:14.9.25.4 GR4 to preserve (§2023:15.2 4)-5), §2023:15.4.1), so a plain-group formal reads the digits of
            // the value, as a numeric literal and a MOVE of the function to a group send them (NumericText.GroupDigits; D-B4).
            ManagedPointer<double> d => new MoveSending(CobolFloat.Display(d.Value), Numeric: true, Real: d.Value, Approximate: approximate,
                StorageImage: NumericText.GroupDigits(CobolFloat.Display(d.Value)), Computed: true),
            var c when ReadNumericCell(c) is { } v => NumericSending(v, arg.Scale),
            _ => null,
        },
    };

    /// <summary>The sending operand of an evaluated fixed-point value (<see cref="WithValueSending"/>): its characters and
    /// algebraic value, and its digits as the group-move image (<see cref="NumericText.GroupDigits"/>).</summary>
    private static MoveSending NumericSending(Int128 unscaled, int scale, string? characters = null)
    {
        characters ??= NumericText.FormatFunctionText(unscaled, scale, deSign: true);
        return new MoveSending(characters, Numeric: true, Unscaled: unscaled, Scale: scale, StorageImage: NumericText.GroupDigits(characters),
            Computed: true);
    }

    /// <summary>⛔ A METHOD'S RESULT AS THE SENDER OF THE MOVE TO A RETURNING ITEM OF ANOTHER DESCRIPTION (§2023:9.3.6 match rule 7;
    /// <see cref="CobolInvokeArg.Deliver"/>): <paramref name="result"/>, in the form in which an item crosses a method boundary, described by
    /// <paramref name="sending"/> and, when it is numeric, <paramref name="profile"/>. It is what the activating element of a CALL states for an argument that is
    /// a data item: a group sends its image (§2023:14.9.25.4 GR4), a numeric item its digits without the sign (GR6 a) and its value, a numeric-edited one its characters and
    /// <paramref name="deEdit"/> (GR5), and any other item its characters, beside its representation when that is another.</summary>
    internal static CobolArg ResultSending(object? result, ActivationDescription sending, NumProfile? profile, Func<string, CobolDec>? deEdit)
    {
        if (result is CobolVarGroup group)
            result = VarGroupConversion.ToImage(group, ActivationClauses.AtomsOf(sending), ActivationClauses.AtomsOf(sending), sending.Positions);
        ManagedPointer carrier = result switch
        {
            string s => ManagedPointer<string>.Cell(s),
            long v => ManagedPointer<long>.Cell(v),
            ulong v => ManagedPointer<ulong>.Cell(v),
            Int128 v => ManagedPointer<Int128>.Cell(v),
            UInt128 v => ManagedPointer<UInt128>.Cell(v),
            double v => ManagedPointer<double>.Cell(v),
            float v => ManagedPointer<float>.Cell(v),
            _ => throw new InvalidOperationException($"a result described as {sending} is no sending operand of a MOVE"),
        };
        var item = new CobolArg(CobolPassMode.Content, carrier, profile);
        if (profile is { } p)
        {
            if (IsFloatFormal(p))
            {
                double real = LandFloat(item, p, checking: false) ?? 0;
                return item with { Sending = new MoveSending(CobolFloat.Display(real), Numeric: true, Real: real) };
            }
            Int128 value = LandScalar(item, p, p.FractionScale, checking: false) ?? 0;
            string digits = Int128.Abs(value).ToString(CultureInfo.InvariantCulture).PadLeft(p.Digits, '0');
            return item with { Sending = new MoveSending(digits, Numeric: true, Unscaled: value, Scale: p.FractionScale) };
        }
        string characters = result as string ?? throw new InvalidOperationException($"a result described as {sending} has no characters");
        bool national = sending.Category == ActivationCategory.National;
        return item with
        {
            Sending = new MoveSending(characters, Group: sending.Shape is ActivationShape.AlphanumericGroup or ActivationShape.StrongGroup or ActivationShape.VariableLengthGroup,
                Numeric: deEdit is not null, NationalGroup: national && sending.Shape is ActivationShape.AsIfElementaryGroup, DeEdit: deEdit,
                StorageImage: national ? NationalImage.Bytes(characters) : sending.Usage == "Bit" ? CobolBits.Pack(characters) : null),
        };
    }

    /// <summary>⛔ AN SDIDI VALUE CROSSES AT ITS OWN EXPONENT, NOT AT A SCALE THE ACTIVATING ELEMENT CHOSE: the
    /// <see cref="CobolArg"/> of a BY CONTENT / BY VALUE argument whose value is a <see cref="CobolDec"/> (a STANDARD-DECIMAL
    /// expression, or a numeric function that returned an SDIDI) and whose formal the activating element cannot see (a Format-1
    /// CALL, or a program located at run time). §2023:14.2.3 GR9 moves the argument "without conversion" into a record "of the same
    /// length as the argument" and GR10 / GR9's second regime COMPUTE it into the formal's description "without the ROUNDED
    /// phrase", so what the callee reads is the value, cut only by ITS formal. The activating element does not land the value at
    /// 6 fraction digits (<c>ReceiverContext.SdidiLandingScaleFloor</c>), which would cut the value BEFORE any formal: the group formal
    /// of <c>CALL "W" USING BY CONTENT FUNCTION MIN(F 3)</c> with <c>F</c> COMP-2 0.0001 would read <c>0000100</c> where the same
    /// argument to a nested program and <c>MOVE FUNCTION MIN(F 3) TO G</c> store the 24 digits of the value, and the value 2 would read
    /// <c>2000000</c> where they store <c>2</c>.
    /// <para>The cell is the exact <see cref="Int128"/> carrier at the value's fraction digits (<c>-Exp</c>), capped at the
    /// carrier's 38 digits <see cref="CobolNum.Rescale"/> can still scale from; a value beyond that cap keeps its
    /// characters exactly in <see cref="CobolArg.Sending"/>, which is stated here from the value itself
    /// (<see cref="CobolDec.ToFunctionText"/>, the text a MOVE of the function's value sends) so the cell's cap never shows in
    /// a character formal. A magnitude the carrier cannot hold at that scale is the §2023:14.7.5 case-5 size error of every
    /// intermediate landing (<see cref="CobolDec.ToUnscaledIntermediate"/>).</para></summary>
    [GeneratedCodeCallable]
    public static CobolArg SdidiValue(CobolPassMode mode, CobolDec value, SignEncoding signEncoding)
    {
        if (value.IsNonFinite) return new CobolArg(mode, ManagedPointer<double>.Cell(value.ToDouble()), null);   // no digits to scale: a floating-point value
        int scale = Math.Clamp(-value.Exp, 0, SdidiCellScaleCap);
        Int128 unscaled = value.ToUnscaledIntermediate(scale, CobolRounding.Truncation);
        var profile = new NumProfile
        {
            Digits = SdidiCellScaleCap,
            FractionDigits = scale,
            Signed = true,
            SignKind = NumericSign.TrailingOverpunch,
            Truncation = NumericTruncation.DigitCount,
            ByteForm = NumericByteForm.Zoned,
            SignEncoding = signEncoding,
        };
        return new CobolArg(mode, ManagedPointer<Int128>.Cell(unscaled), profile, Sending: NumericSending(unscaled, scale, value.ToFunctionText(deSign: true)));
    }

    /// <summary>The fraction digits the Int128 cell of <see cref="SdidiValue"/> can carry: the carrier's own 38 digits, the
    /// widest scale difference <see cref="CobolNum.Rescale"/> divides or multiplies by.</summary>
    private const int SdidiCellScaleCap = 38;

    /// <summary>The write half of <see cref="ReadNumericCell"/>; false when the cell is not a native numeric.</summary>
    private static bool WriteNumericCell(ManagedPointer p, Int128 v)
    {
        switch (p)
        {
            case ManagedPointer<long> x: x.Value = unchecked((long)v); return true;
            case ManagedPointer<ulong> x: x.Value = unchecked((ulong)v); return true;
            case ManagedPointer<Int128> x: x.Value = v; return true;
            case ManagedPointer<UInt128> x: x.Value = unchecked((UInt128)v); return true;
            default: return false;
        }
    }

    /// <summary>The cheap pre-test for <see cref="WithPointerContent"/>: a BY CONTENT argument on a class-pointer
    /// slot. Asked first so the common (non-pointer) crossing never computes the formal's image width.</summary>
    private static bool IsPointerContent(in CobolArg a) =>
        a.Mode is CobolPassMode.Content
        && a.Carrier is ManagedPointer<ManagedPointer> or ManagedPointer<ProgramPointer> or ManagedPointer<FunctionPointer>;

    /// <summary>⛔ A CLASS-POINTER ARGUMENT PASSED BY CONTENT TO A NON-POINTER FORMAL arrives as its STORAGE IMAGE.
    /// ISO §2023:14.8.2.3.3 1) — for a program activated with no program-specifier and no NESTED
    /// phrase, "the formal parameter shall be of the same length as the corresponding argument" is the whole
    /// conformance rule when the formal "is not of class object or pointer", so a <c>USAGE POINTER</c> argument
    /// BY CONTENT into a <c>PIC X(8)</c> (or an 8-byte binary) formal is CONFORMING; and §2023:14.2.3 GR9 says what the
    /// formal then holds: "That argument is moved to this allocated record without conversion" — the pointer's
    /// 8 storage positions, which <see cref="PointerImage"/> defines (DOC-A.1-216). The record is detached (GR9 —
    /// it "does not occupy the same storage area as the argument"), so the image rides a fresh string cell and the
    /// ordinary character / numeric arms adopt it exactly as they adopt any other storage image.
    /// <para>Only BY CONTENT: BY REFERENCE §2023:14.8.2.3.2 requires a pointer formal for a pointer argument, and BY
    /// VALUE GR10 allocates the formal's own description filled by COMPUTE or SET, neither of which a pointer can
    /// send to a non-pointer — both stay the loud <see cref="Unreadable{T}"/> they are. A GROUP formal is not
    /// routed here either: §2023:14.8.2.2 SR2 makes that pairing a MOVE, which a pointer cannot send. Nor is a formal of
    /// any length but the pointer's 8 (<paramref name="formalWidth"/>; negative = ANY LENGTH, whose length rule
    /// 2c "considered to match"): rule 1's same-length requirement is the pairing's whole conformance, and its
    /// violation is §2023:14.9.4.4 GR3d's EC-PROGRAM-ARG-MISMATCH (conformance:cases/_unassigned/pb615_unreadable_argument_carrier).
    /// Returns <paramref name="args"/> itself (no allocation) whenever the argument is anything else.</para></summary>
    private static CobolArg[] WithPointerContent(CobolArg[] args, int i, int formalWidth)
    {
        if (args[i].Mode is not CobolPassMode.Content || PointerImage.OfCarrier(args[i].Carrier) is not { } image
            || formalWidth >= 0 && formalWidth != image.Length)
            return args;
        return WithCarrier(args, i, ManagedPointer<string>.Cell(image));
    }

    /// <summary>A copy of <paramref name="args"/> whose argument <paramref name="i"/> crosses as the character cell
    /// <paramref name="carrier"/>, with no numeric description: the caller's own array is never written (an argument array
    /// can outlive the activation, and the activating element may read it again).</summary>
    private static CobolArg[] WithCarrier(CobolArg[] args, int i, ManagedPointer<string> carrier)
    {
        var copy = (CobolArg[])args.Clone();
        copy[i] = args[i] with { Carrier = carrier, Num = null };
        return copy;
    }

    /// <summary>Adapt argument <paramref name="i"/> to a NUMERIC formal described by <paramref name="formal"/>
    /// (the callee's profile) at <paramref name="formalScale"/>. GENERIC over the formal's CARRIER
    /// (<c>long</c> / <c>ulong</c> / <c>Int128</c> / <c>UInt128</c> — <c>PicInfo.Carrier</c>'s integer set). A same-carrier
    /// same-scale argument aliases directly; a different scale or different carrier gets a converting view over
    /// the SAME storage (§2023:14.2.3 GR8); a character carrier gets the zoned decode/encode view through the
    /// callee's profile — the D5 boundary. Conversions ride the Int128 lane with the R10 bits contract at the
    /// UInt128 ends, so a full-container value crosses losslessly between same-carrier cells.</summary>
    [GeneratedCodeCallable]
    public static ManagedPointer<T> Num<T>(CobolArg[] args, int i, NumProfile formal, int formalScale)
        where T : struct, System.Numerics.INumberBase<T>
    {
        if (!Present(args, i)) return Omitted<T>();
        if (IsPointerContent(args[i]))
            args = WithPointerContent(args, i, formal.StorageLength > 0 ? formal.StorageLength : NumericImage.FormatImage(Int128.Zero, formal).Length);
        switch (args[i].Carrier)
        {
            case ManagedPointer<T> tp when args[i].Scale == formalScale:
                return tp;   // same carrier, same scale — pure typed aliasing (the common conforming case)
            case ManagedPointer<string> sp when formal.ByteForm is NumericByteForm.Ieee32 or NumericByteForm.Ieee64:
                // A FLOATING-POINT formal over the caller's storage image: the same GR8 view on
                // the float lane of THE record-image codec — the IEEE bytes the formal occupies, read and
                // written as the formal's own usage. The fixed-point decode below throws on this profile (and
                // would read the bytes as DISPLAY digits).
                return ManagedPointer<T>.OverField(
                    () => T.CreateTruncating(NumericImage.ParseImageFloat(sp.Value, formal)),
                    v => sp.Value = NumericImage.FormatImageFloat(double.CreateTruncating(v), formal));
            case ManagedPointer<string> sp:
                // The D5 boundary: the caller's CHARACTER storage viewed as the callee's numeric — decode and
                // re-encode through the callee's profile on each access (same storage area, §2023:14.2.3 GR8). The
                // carrier is STORAGE (an image-carried numeric argument crosses as its record image,
                // a character one as its characters), so the codec is THE record-image codec under the FORMAL's
                // description — the bytes the formal "occupies" read as the formal reads them. For a zoned formal
                // it is the DISPLAY decode it always was (ParseImage's zoned arm IS ParseDisplay).
                return ManagedPointer<T>.OverField(
                    // Through the shared Land, like every other arm: the decode is already at the formal's
                    // scale so the rescale is the identity, but the capacity conformance must not be the one
                    // arm that skips it (§2023:14.2.3 GR11 — every reference resolves through the SAME description).
                    // ⛔ …except a formal with NO digit positions — a USAGE INDEX item, whose profile states none
                    // (Digits = 0; the Text arm's index case below): a digit-count landing would truncate every index
                    // value to zero. Reached once an index data item passed BY REFERENCE lives in a cell
                    // (NIST IC207A/IC106A's SET IN1 TO INDEX-1 would read 0).
                    () => T.CreateTruncating(formal.Digits == 0
                        ? NumericImage.ParseImage(sp.Value, formal)
                        : Land(NumericImage.ParseImage(sp.Value, formal), formalScale, formalScale, formal)),
                    v => sp.Value = NumericImage.FormatImage(Int128.CreateTruncating(v), formal));
            case { } fc when IsFloatFormal(formal) && (ReadRealCell(fc) is not null || ReadNumericCell(fc) is not null
                                                        || fc is ManagedPointer<UInt128>):
            {
                // A native numeric cell of ANOTHER description viewed through a FLOATING-POINT formal:
                // the converting view on the float lane — the read is the shared float landing (§2023:14.2.3
                // GR9/GR10 + GR11), the write un-scales back into the caller's cell in ITS representation. The
                // fixed-point arms below land through a float description's ZERO digits, which is the value 0.
                int callerScale = args[i].Scale;
                return ManagedPointer<T>.OverField(
                    () => T.CreateTruncating(LandFloat(args[i], formal, checking: false)!.Value),
                    v =>
                    {
                        double dv = double.CreateTruncating(v);
                        if (!WriteRealCell(fc, dv))
                            WriteNumericCell(fc, CobolFloat.ToScaledUnchecked(dv, callerScale, CobolRounding.Truncation));
                    });
            }
            case { } rp when ReadRealCell(rp) is not null:
                // A native FLOAT cell viewed through a fixed-point formal: the same §2023:14.2.3 GR8
                // converting view, on the float lane, because no Int128 holds the fractional value. The scale
                // conversion is the receiver's, in BOTH directions — read lands through the formal's own
                // description (§2023:14.2.3 GR9/GR10 + GR11, the shared Land), write un-scales back into the caller's
                // float.
                return ManagedPointer<T>.OverField(
                    () => T.CreateTruncating(Land(ReadRealCell(rp)!.Value, formalScale, formal)),
                    v => WriteRealCell(rp, CobolFloat.ScaledToDouble(Int128.CreateTruncating(v), formalScale)));
            case { } np when ReadNumericCell(np) is not null:
            {
                // A native numeric cell of a DIFFERENT carrier or scale: a converting view over the caller's
                // storage, landed through the formal's description on every read (§2023:14.2.3 GR11 — the shared
                // Land; never an UNCHECKED Rescale straight into T.CreateTruncating,
                // so both the scale alignment and the carrier narrowing would be binary wraps).
                // Same-scale cross-carrier reads/writes are bit-faithful through the Int128 lane.
                int callerScale = args[i].Scale;
                return ManagedPointer<T>.OverField(
                    () => T.CreateTruncating(Land(ReadNumericCell(np)!.Value, callerScale, formalScale, formal)),
                    // The write-back's receiving side is the CALLER's item, whose capacity discipline is its own
                    // carrier's (WriteNumericCell); only the scale alignment is this ABI's, and it takes the same
                    // store-semantics widening rather than the wrapping one.
                    v => WriteNumericCell(np, CobolNum.RescaleStoreCap(Int128.CreateTruncating(v), formalScale, callerScale, CobolRounding.Truncation)));
            }
            default:
                return Unreadable<T>(args, i, "a numeric formal");
        }
    }

    /// <summary>Adapt argument <paramref name="i"/> to a CHARACTER formal of <paramref name="width"/> characters.
    /// A character carrier gets a width-window view: reads are the first <paramref name="width"/> positions
    /// (space-padded when the caller's storage is shorter); writes SPLICE into the caller's storage, preserving
    /// the caller's own width invariant (§2023:14.2.3 GR8 — the callee touches only its formal's character positions).
    /// A native numeric cell gets a view of its STORAGE image under the description it carries.
    /// <para><paramref name="width"/> = <c>-1</c> is the ANY LENGTH mode (ISO §2023:13.18.2.4 GR1): the formal's length
    /// IS the caller's argument length, so the callee sees the caller's FULL string (a zero-length argument
    /// yields the zero-length item, GR1a) and every write re-fits to the argument's CURRENT length (GR1b — the
    /// item behaves as n repetitions of its picture symbol, n fixed by the activation).</para>
    /// <para>⛔ <paramref name="groupAtoms"/> is stated for a GROUP formal only — its §2023:8.5.1.12 atoms, or the
    /// empty array for a group with no table (whose one §2023:8.5.1.12 fact is its length, <see cref="GroupCompatibility.FixedRun"/>).
    /// It admits a VARIABLE-LENGTH GROUP argument: §2023:14.8.2.2 "If either the formal parameter or
    /// the argument is a variable length group, the formal parameter and the argument shall be compatible, as
    /// described in 8.5.1.12", and §2023:8.5.1.12.1 admits the pair "only one of the operands may be a variable-length
    /// group". The argument arrives on the §2023:8.5.1.12 carrier with its atoms (<see cref="CobolArg.Atoms"/>); the
    /// ONE correspondence walk (<see cref="GroupCompatibility.Walk"/>, the walk that decided the pair compatible, over the
    /// two shapes) pairs the formal's tables with the argument's dynamic-capacity tables, the view reads the argument's
    /// carrier in the formal's shape (<see cref="VarGroupConversion.ToImage"/> — each table fitted to the formal's occurrence
    /// count, §2023:8.5.1.12.3 sentence 3), and a store overlays the argument's storage (<see cref="VarGroupConversion.OverlayImage"/>,
    /// §2023:14.2.3 GR8) — element by element where a table holds variable-length elements. A BY REFERENCE
    /// argument's carrier is its STORAGE (<see cref="VarComponent.Created"/>), so the formal sees and creates the
    /// occurrences past a dynamic-capacity table's capacity as that table creates them (§2023:8.5.1.9.5); a BY CONTENT copy is a
    /// value and shows the MOVE's space fill.</para></summary>
    /// <remarks><paramref name="unbound"/> is the factory of the formal's UNBOUND value
    /// (docs/CONFORMANCE.md DOC-A.1-116 and DOC-A.1-141) — the category default its declared carrier starts with, which
    /// an unchecked reference to an OMITTED formal reads (the documented §2023:14.9.4.4 GR12 leniency): spaces for a
    /// character item, zeros for a boolean, the zero image for a numeric item. Read only by the omitted arm.</remarks>
    [GeneratedCodeCallable]
    public static ManagedPointer<string> Text(CobolArg[] args, int i, int width, GroupAtom[]? groupAtoms,
                                              Func<string> unbound)
    {
        if (!Present(args, i)) return OmittedText(unbound);
        if (groupAtoms is null && IsPointerContent(args[i])) args = WithPointerContent(args, i, width);
        // ⛔ A PLAIN-GROUP FORMAL READS THE SENDER'S REPRESENTATION: its record is filled by §2023:14.9.25.4 GR4's
        // move "as if it were an alphanumeric to alphanumeric elementary move, except that there is no conversion of data from
        // one form of internal representation to another", so a BY CONTENT USAGE BIT or USAGE NATIONAL argument crosses as the
        // packed bits or UTF-16BE pairs its Sending states, never as the '0'/'1' or one-character-a-position text an
        // elementary formal reads off the carrier.
        if (groupAtoms is not null && args[i] is { Mode: CobolPassMode.Content, Sending.StorageImage: { } groupImage })
            args = WithCarrier(args, i, ManagedPointer<string>.Cell(groupImage));
        switch (args[i].Carrier)
        {
            case ManagedPointer<CobolVarGroup> vp when VariableToFixedPair(args[i], groupAtoms, width) is { } pair:
                return ManagedPointer<string>.OverStorage(
                    () => VarGroupConversion.ToImage(vp.Value ?? CobolVarGroup.Empty, pair.Argument, pair.Formal, width),
                    (v, received) => vp.Value = VarGroupConversion.OverlayImage(vp.Value ?? CobolVarGroup.Empty, pair.Argument,
                        CobolString.Store(v, width), pair.Formal, received));
            case ManagedPointer<string> sp when width < 0:   // ANY LENGTH (§2023:13.18.2.4 GR1) — the full-string view
                return TextViews.AnyLength(sp);
            // The record of an OCCURS DEPENDING group passed by content has the group's maximum length (§2023:14.2.3 GR9), and its carrier holds the occurrences
            // in use (§2023:14.8.2.2): the positions past them are the record's too, so the formal is that record and not a window that ends with them.
            case ManagedPointer<string> sp when args[i].Mode is not CobolPassMode.Reference && sp.Value is { } content && content.Length < width:
                return ManagedPointer<string>.Cell(CobolString.Store(content, width));
            case ManagedPointer<string> sp:
                return TextViews.Window(sp, width);
            case { } np when args[i].Num is { } d && CellImage(np, d) is { } image:
            {
                // ⛔ THE STORAGE'S OWN IMAGE (§2023:14.2.3 GR8 — "operates as if the formal parameter
                // occupies the same storage area as the argument"; GR9's first branch moves it "without
                // conversion"). The image is the carried description's record image — sign, sign position and
                // byte form included — so a signed argument keeps its operational sign, a SIGN SEPARATE one its
                // extra position, and a binary/packed one its bytes. After GR9/GR10's COMPUTE the carried
                // description IS the formal's (LandForFormal), so the same arm serves both branches.
                // ANY LENGTH (width -1): the view width is the argument's own image width — n follows the
                // ARGUMENT's description (§2023:13.18.2.4 GR1), never the formal's one-symbol picture.
                int viewWidth = width < 0 ? image.Length : width;
                // The cell's image is the UNDERLYING character storage; the formal is the same width window over it as the
                // character arm above builds, so a formal passed on composes over this base. A store touches only
                // the formal's character positions (GR8) — spliced into the CURRENT image.
                return TextViews.Window(
                    ManagedPointer<string>.OverField(() => CellImage(np, d)!, v => WriteCellImage(np, v, d)), viewWidth);
            }
            case { } np when args[i].Num is null && ReadNumericCell(np) is not null:
            {
                // A native cell that carries NO numeric description — a USAGE INDEX item, whose storage
                // description has no digit positions for a profile to state: its image stays the unsigned digit
                // run of the view width, the representation this ABI has always given it.
                int w = Math.Max(1, width);
                var prof = new NumProfile
                {
                    Digits = w, FractionDigits = 0, Signed = false,
                    Truncation = NumericTruncation.DigitCount, ByteForm = NumericByteForm.Zoned,
                };
                return ManagedPointer<string>.OverField(
                    () => ZonedImage.FormatDisplay(ReadNumericCell(np)!.Value, prof),
                    v => WriteNumericCell(np, ZonedImage.ParseDisplay(v, prof)));
            }
            default:
                return Unreadable<string>(args, i, $"a character formal of {width} position(s)");
        }
    }

    /// <summary>Adapt argument <paramref name="i"/> to a BY VALUE NUMERIC formal (ISO §2023:14.2.3 GR10): the activated
    /// element operates on "the record in the linkage section … allocated by the activating runtime element" — a
    /// data item OF THE FORMAL'S OWN DESCRIPTION that does NOT alias the argument, filled as if by "a COMPUTE
    /// statement without the ROUNDED phrase" with the argument as the sending operand. Realized as a DETACHED
    /// cell: the argument's value is rescaled to the formal's scale (truncation — the un-ROUNDED COMPUTE) and
    /// conformed to the formal's digit capacity via <see cref="FixedPointStore.Store"/>; the callee's stores reach only
    /// the cell, never the caller's storage (contrast <see cref="Num"/>, the §2023:14.2.3 GR8 aliasing view).</summary>
    /// <remarks>⛔ THE RESIDUAL LANDING, NOT THE ONLY ONE. When the activating element could
    /// know the formal's description it has ALREADY performed this COMPUTE — <see cref="LandForFormal"/>, which
    /// is where GR9/GR10 put it — and the argument arrives on the formal's own carrier at the formal's own
    /// scale, within its capacity, so the three arms below are the identity — and when it could not, the activation
    /// boundary has (<see cref="BoundaryItem.Land"/>). This side stays because a non-COBOL activator
    /// supplies whatever it supplies; it shares <see cref="LandScalar"/> with both so no lane can answer
    /// differently.</remarks>
    [GeneratedCodeCallable]
    public static ManagedPointer<T> NumValue<T>(CobolArg[] args, int i, NumProfile formal, int formalScale)
        where T : struct, System.Numerics.INumberBase<T> =>
        // Land's 16-byte-unsigned result is container BITS (R10); CreateTruncating reinterprets them exactly.
        !Present(args, i) ? Omitted<T>()
        // A FLOATING-POINT formal lands on the float lane: the fixed-point landing's Int128 store
        // through a float description's zero digits was the value 0.
        : IsFloatFormal(formal) ? LandFloat(args[i], formal, checking: false) is { } fv
            ? ManagedPointer<T>.Cell(T.CreateTruncating(fv))
            : Unreadable<T>(args, i, "a BY VALUE numeric formal")
        : LandScalar(args[i], formal, formalScale, checking: false) is { } v
            ? ManagedPointer<T>.Cell(T.CreateTruncating(v))
            : Unreadable<T>(args, i, "a BY VALUE numeric formal");

    /// <summary>Adapt argument <paramref name="i"/> to a BY VALUE formal whose callee-side storage is a CHARACTER
    /// image of <paramref name="width"/> positions (a REDEFINED numeric formal — still class numeric, §2023:14.2.2
    /// SR2-legal, but image-carried): the same §2023:14.2.3 GR10 detached copy as <see cref="NumValue"/>, in image
    /// form. Writes reach only the cell (contrast <see cref="Text"/>, the GR8 splice-through view).
    /// <para>⛔ THE RECORD IS OF THE FORMAL'S DESCRIPTION. GR10's record is "allocated by the
    /// activating runtime element" and filled by "a COMPUTE statement without the ROUNDED phrase" whose receiving
    /// operand is that record — so its image is the LANDED value in the formal's own representation
    /// (<paramref name="formal"/>), never the argument's digit run under a hard-coded unsigned profile, which
    /// is what dropped the sign of <c>-12.34</c>. <paramref name="formal"/> is null only for a formal with no
    /// numeric description, which takes the argument's own image.</para></summary>
    [GeneratedCodeCallable]
    public static ManagedPointer<string> TextValue(CobolArg[] args, int i, int width, NumProfile? formal, int formalScale,
        GroupAtom[]? groupAtoms, Func<string> unbound)
    {
        if (!Present(args, i)) return OmittedText(unbound);
        // A variable-length group argument into a fixed-length GROUP formal BY CONTENT: §2023:14.8.2.2
        // rule 2's MOVE, which §2023:14.9.25.4 GR9 performs through the same correspondence (§2023:8.5.1.12.3 sentence 3).
        if (args[i].Carrier is ManagedPointer<CobolVarGroup> vp && VariableToFixedPair(args[i], groupAtoms, width) is { } pair)
            return ManagedPointer<string>.Cell(VarGroupConversion.ToImage(vp.Value ?? CobolVarGroup.Empty, pair.Argument, pair.Formal, width));
        if (formal is { } f)
        {
            string? image = IsFloatFormal(f)
                ? LandFloat(args[i], f, checking: false) is { } dv ? NumericImage.FormatImageFloat(dv, f) : null
                : LandScalar(args[i], f, formalScale, checking: false) is { } v ? NumericImage.FormatImage(v, f) : null;
            return image is null
                ? Unreadable<string>(args, i, "a BY VALUE numeric formal")
                : ManagedPointer<string>.Cell(CobolString.Store(image, width));
        }
        return args[i].Carrier switch
        {
            ManagedPointer<string> sp => ManagedPointer<string>.Cell(CobolString.Store(sp.Value, width)),
            { } np when args[i].Num is { } d && CellImage(np, d) is { } img =>
                ManagedPointer<string>.Cell(CobolString.Store(img, width)),
            _ => Unreadable<string>(args, i, $"a BY VALUE character formal of {width} position(s)"),
        };
    }

    /// <summary>Adapt argument <paramref name="i"/> to a VARIABLE-LENGTH GROUP formal (ISO §2023:14.8.2.2's
    /// compatibility sentence via §2023:14.9.4.3 SR25). A variable-length argument OF THE FORMAL'S SHAPE
    /// is the <see cref="CobolVarGroup"/> the caller built, aliased whole.
    /// <para>⛔ ONE OF ANOTHER SHAPE IS SEEN IN THE FORMAL'S. §2023:14.8.2.2 SR2 requires the pair to be
    /// "compatible, as described in 8.5.1.12", and §2023:8.5.1.12.1 constrains only where their variable-length items lie,
    /// so the argument's fixed material, its tables and its tail may differ from the formal's. The formal sees the
    /// argument's carrier rebuilt in its own shape (<see cref="VarGroupConversion.Reshape"/>, a fixed table opposite a
    /// dynamic-capacity one as §2023:8.5.1.12.3 sentence 3 says) and, BY REFERENCE, each store overlays the argument's storage
    /// (<see cref="VarGroupConversion.Overlay"/>; §2023:14.2.3 GR8), so the argument material the formal does not describe
    /// survives. Aliasing the carrier whole, as this arm did, cut the argument's tail at the formal's length on the
    /// write-back and read a dynamic-capacity table from the wrong positions. The two shapes are the argument's
    /// <see cref="CobolArg.Atoms"/> and <paramref name="formalAtoms"/>, and the INVOKE lanes convert by the same pair
    /// (<see cref="UniversalGroupCarrier.VariableCarrier"/>).</para>
    /// <para>⛔ A FIXED-LENGTH GROUP ARGUMENT IS A LEGAL SENDER TOO. §2023:14.8.2.2 requires only that
    /// "the formal parameter and the argument shall be compatible, as described in 8.5.1.12", and §2023:8.5.1.12.1
    /// admits the pair ("only one of the operands may be a variable-length group"). Such an argument arrives on
    /// the fixed group's own character carrier, carrying its atoms (<see cref="CobolArg.Atoms"/>, or none for a group
    /// with no table: one fixed run); the formal's are <paramref name="formalAtoms"/>, and the walk over the two shapes
    /// pairs their tables. The view is the argument's image reshaped into the §2023:8.5.1.12 carrier
    /// (<see cref="VarGroupConversion.FromImage"/>) — its corresponding table crossing at its fixed occurrence count
    /// (§2023:8.5.1.12.3 sentence 3), element by element where the formal's table holds variable-length elements (§2023:14.6.9.2)
    /// — and, BY REFERENCE, the formal's changes are overlaid back into the SAME storage (§2023:14.2.3 GR8)
    /// through the inverse (<see cref="VarGroupConversion.OverlaidImage"/>).</para>
    /// <para>⚠ The callee cannot grow a fixed-length argument's table past its fixed extent — that storage has
    /// no more occurrences — so the write-back fits each component to its table exactly as §2023:14.6.9.2 fits a
    /// dynamic sending table into a non-dynamic receiving one: superfluous occurrences are not moved, missing
    /// ones are space filled, and the argument's material the formal does not describe survives.</para>
    /// <para>Any other carrier, or a layout pair that does not correspond, means the two sides do not conform
    /// (§2023:14.8.2.2 via §2023:14.9.4.4 GR3d) — loud, never a silent reinterpretation.</para></summary>
    [GeneratedCodeCallable]
    public static ManagedPointer<CobolVarGroup> VarGroup(CobolArg[] args, int i, GroupAtom[] formalAtoms)
    {
        if (!Present(args, i)) return Omitted<CobolVarGroup>();
        return args[i].Carrier switch
        {
            ManagedPointer<CobolVarGroup> vp when OtherShape(args[i], formalAtoms) is { } argAtoms =>
                GroupCompatibility.Walk(argAtoms, formalAtoms) is null
                    ? ManagedPointer<CobolVarGroup>.OverStorage(
                        () => VarGroupConversion.Reshape(vp.Value ?? CobolVarGroup.Empty, argAtoms, formalAtoms),
                        (v, received) => vp.Value = VarGroupConversion.Overlay(vp.Value ?? CobolVarGroup.Empty, v, argAtoms,
                            formalAtoms, received))
                    : Unreadable<CobolVarGroup>(args, i, "a variable-length group formal of an incompatible shape"),
            ManagedPointer<CobolVarGroup> vp => vp,
            ManagedPointer<string> sp when FixedToVariableShape(args[i], sp, formalAtoms) is { } fixedShape =>
                ManagedPointer<CobolVarGroup>.OverField(
                    () => VarGroupConversion.Reshape(FixedCarrier(args[i], sp), fixedShape, formalAtoms),
                    v => sp.Value = VarGroupConversion.OverlaidImage(sp.Value ?? "", fixedShape, v, formalAtoms)),
            _ => Unreadable<CobolVarGroup>(args, i, "a variable-length group formal"),
        };
    }

    /// <summary>Adapt argument <paramref name="i"/> to a DYNAMIC LENGTH formal (ISO §2023:13.18.19).
    /// The THIRD length regime beside the fixed window and ANY LENGTH's activation-fixed one, and it had no arm
    /// at all: a dynamic-length formal took <see cref="Text"/> at its PICTURE length, which §2023:13.18.19.3 SR1
    /// pins at exactly ONE symbol — so every such crossing delivered one character (measured: a 7-character
    /// argument arrived as <c>LEN=1</c>, and the callee's store spliced one character back into the caller's
    /// seven).
    /// <para>The view is the caller's FULL string, and a store carries §2023:8.5.1.10.4's dynamic-length semantics
    /// through the ONE store helper: the new content replaces the old, the new length IS the sending length —
    /// never padded, minimum zero (§2023:13.18.19.4 GR1) — truncated on the right at <paramref name="limit"/>
    /// (the item's §2023:8.5.1.10.1 maximum size — GR2's LIMIT phrase bounded by the implementor maximum).</para>
    /// <para>BY REFERENCE this is §2023:14.2.3 GR8's shared storage area, so the varying length is the CALLER's item
    /// varying. BY CONTENT / BY VALUE the caller already snapshotted the argument into a detached cell, and
    /// §2023:14.2.3 GR9's second regime describes exactly this record — "a dynamic-length elementary item of the
    /// same category and described with the same dynamic-length-structure-name as the formal parameter" — with
    /// the argument moved into it, which is what the full-string view plus the dynamic store performs.</para>
    /// </summary>
    [GeneratedCodeCallable]
    public static ManagedPointer<string> DynText(CobolArg[] args, int i, int limit)
    {
        if (!Present(args, i)) return Omitted<string>();
        return args[i].Carrier switch
        {
            ManagedPointer<string> sp => TextViews.Dynamic(sp, limit),
            // A numeric carrier reaching a dynamic-length formal is not a crossing to invent: §2023:14.8.2.3.2
            // rule 2 requires the same DYNAMIC LENGTH and PICTURE clauses BY REFERENCE, and §2023:14.8.2.3.3's MOVE
            // rules give a numeric sender an alphanumeric receiver only through its digit image — which is a
            // FIXED width and so contradicts the receiver's varying one. It takes the loud omitted carrier.
            _ => Unreadable<string>(args, i, "a dynamic-length formal"),
        };
    }

    /// <summary>The BY VALUE / BY CONTENT twin of <see cref="VarGroup"/> (ISO §2023:14.2.3 GR9/GR10 — a copy
    /// allocated by the activating element): a DETACHED cell holding the argument's carrier value, so the
    /// callee's stores never reach the caller's storage. A fixed-length group argument decomposes through the
    /// same pair conversion <see cref="VarGroup"/> uses, and a variable-length one of another shape is
    /// rebuilt in the formal's (<see cref="VarGroupConversion.Reshape"/>).</summary>
    [GeneratedCodeCallable]
    public static ManagedPointer<CobolVarGroup> VarGroupValue(CobolArg[] args, int i, GroupAtom[] formalAtoms)
    {
        if (!Present(args, i)) return Omitted<CobolVarGroup>();
        return args[i].Carrier switch
        {
            ManagedPointer<CobolVarGroup> vp when OtherShape(args[i], formalAtoms) is { } argAtoms =>
                GroupCompatibility.Walk(argAtoms, formalAtoms) is null
                    ? ManagedPointer<CobolVarGroup>.Cell(VarGroupConversion.Reshape(vp.Value ?? CobolVarGroup.Empty, argAtoms, formalAtoms))
                    : Unreadable<CobolVarGroup>(args, i, "a BY VALUE variable-length group formal of an incompatible shape"),
            ManagedPointer<CobolVarGroup> vp => ManagedPointer<CobolVarGroup>.Cell(vp.Value ?? CobolVarGroup.Empty),
            ManagedPointer<string> sp when FixedToVariableShape(args[i], sp, formalAtoms) is { } fixedShape =>
                ManagedPointer<CobolVarGroup>.Cell(VarGroupConversion.Reshape(FixedCarrier(args[i], sp), fixedShape, formalAtoms)),
            _ => Unreadable<CobolVarGroup>(args, i, "a BY VALUE variable-length group formal"),
        };
    }

    /// <summary>Adapt argument <paramref name="i"/> to a MANAGED-SLOT formal — a formal of class pointer or
    /// class object-reference, whose value is a managed reference and has no byte image at all
    /// (the <c>SlotWindow.CarriedBySlot</c> population, which is where the compiler decides the same thing about
    /// storage). It is the FOURTH crossing form beside the native cell, the character image and the
    /// variable-length carrier, and the one that had no arm: a pointer formal took <see cref="Text"/> and
    /// arrived as a <c>ManagedPointer&lt;string&gt;</c> space image, which is not merely the wrong value — the
    /// generated C# does not compile (CS1503 on the first reference).
    /// <para>The adaptation is pure ALIASING and admits exactly the same carrier type, because §2023:14.8.2.3.2
    /// leaves no crossing to invent here: <i>"If either the argument or the formal parameter is of class
    /// pointer, the corresponding formal parameter or argument shall be of class pointer and the corresponding
    /// items shall be of the same category"</i>, and its object-reference rules 1–3 likewise force the same
    /// universal/interface-name/object-class-name on both sides. Same category plus same class means the same
    /// <c>PicInfo.Carrier</c>, so a conforming pairing IS a same-<c>T</c> carrier (§2023:14.2.3 GR8's "same storage
    /// area", realized with zero indirection). A carrier of any other shape means the two sides disagreed about
    /// the crossing — it fails the activation (<see cref="Unreadable{T}"/>) rather than reinterpreting storage, the same way
    /// <see cref="VarGroup"/> does.</para>
    /// <para>⛔ THAT IS THE BY REFERENCE RULE. A BY CONTENT argument's record is of the FORMAL's description, filled by "a SET
    /// statement" (§2023:14.2.3 GR9), so an object reference of another description that the SET admits is read into a cell of the
    /// formal's type (<see cref="SetReference{T}"/>).</para>
    /// <para>⛔ The ONE other carrier a slot admits is <see cref="PredefinedNullArgument"/> — the predefined NULL
    /// written as the argument. It carries no storage of any type, because its category is the
    /// FORMAL's (§2023:8.4.3.10.3 SR1 names "the associated data item's class"), so the formal's adapter supplies the
    /// value: a fresh cell holding the null of the formal's own carrier (<see cref="PredefinedNull{T}"/>).</para></summary>
    [GeneratedCodeCallable]
    public static ManagedPointer<T> Slot<T>(CobolArg[] args, int i)
    {
        if (!Present(args, i)) return Omitted<T>();
        return args[i].Carrier switch
        {
            ManagedPointer<T> mp => mp,
            PredefinedNullArgument => ManagedPointer<T>.Cell(PredefinedNull<T>()),
            { } sender when args[i].Mode is not CobolPassMode.Reference && SetReference<T>(sender) is { } record => record,
            _ => Unreadable<T>(args, i, "a pointer or object-reference formal"),
        };
    }

    /// <summary>The BY VALUE / BY CONTENT twin of <see cref="Slot{T}"/> (ISO §2023:14.2.3 GR10 — a record "allocated
    /// by the activating runtime element", the argument its sending operand in <i>"a SET statement"</i> when the
    /// formal is of class object or pointer): a DETACHED cell holding the argument's reference value, so the
    /// callee's stores never reach the caller's storage. That SET of one pointer (or object reference) from
    /// another of the same description IS the reference copy this cell performs, and one of an object reference of another
    /// description is <see cref="SetReference{T}"/>'s. A NULL argument
    /// (§2023:14.9.4.3 SR22 admits identifier-4 of class pointer or object BY VALUE, and NULL is one — §2023:8.4.3.1.2
    /// Format 8) takes the same arm <see cref="Slot{T}"/> does.</summary>
    [GeneratedCodeCallable]
    public static ManagedPointer<T> SlotValue<T>(CobolArg[] args, int i)
    {
        if (!Present(args, i)) return Omitted<T>();
        return args[i].Carrier switch
        {
            ManagedPointer<T> mp => ManagedPointer<T>.Cell(mp.Value),
            PredefinedNullArgument => ManagedPointer<T>.Cell(PredefinedNull<T>()),
            { } sender when SetReference<T>(sender) is { } record => record,
            _ => Unreadable<T>(args, i, "a BY VALUE pointer or object-reference formal"),
        };
    }

    /// <summary>⛔ THE "SET statement" OF §2023:14.2.3 GR9 AND GR10 BETWEEN TWO OBJECT REFERENCES OF DIFFERENT DESCRIPTIONS: a record of the
    /// formal's type <typeparamref name="T"/> holding the reference <paramref name="sender"/> holds, or null when no SET is valid.
    /// §2023:14.8.2.3.3 p2 makes the pair conform "as if a SET statement were performed in the activating runtime element with the
    /// argument as the sending operand", so a reference to a subclass, or to a class or interface that implements the formal's
    /// interface, is the sender of the formal's (§2023:14.9.39.3 SR12), and any object reference is that of a universal formal
    /// (<see cref="CobolObject"/>, which C# does not derive an interface from). The answer is the DESCRIPTIONS', never the object's: a
    /// superclass reference is no sender for a subclass formal whatever it refers to, and a null one crosses as the null reference. The
    /// twin of the returning item's <see cref="StoreReturn{T}(CobolArg?, T)"/>.</summary>
    private static ManagedPointer<T>? SetReference<T>(ManagedPointer sender) =>
        sender.ObjectReferenceType is { } described && (typeof(T) == typeof(CobolObject) || typeof(T).IsAssignableFrom(described))
            ? ManagedPointer<T>.Cell((T)sender.ObjectReferenceValue!)
            : null;

    /// <summary>⛔ THE NULL VALUE OF A MANAGED-SLOT CARRIER — the ONE runtime statement of it. §2023:8.4.3.10.4
    /// GR1–GR3: associated with a data-pointer, program-pointer or function-pointer, the predefined address NULL
    /// "references a data item of category data-pointer that contains the null address" (and its program / function
    /// twins); §2023:8.4.3.7.4 GR1: the NULL object reference "contains the null object reference value". A data pointer's
    /// is the <see cref="ManagedPointer.Null"/> carrier, never a CLR null a later dereference would trip on;
    /// <see cref="ProgramPointer"/> and <see cref="FunctionPointer"/> are readonly structs whose <c>default</c> IS their
    /// null address; an object reference's CLR null IS its null reference. The compiler's twin is each managed
    /// item's <c>PicInfo.InitialState</c>, which the INVOKE lane and INITIALIZE's implicit SET TO NULL render.</summary>
    internal static T PredefinedNull<T>() =>
        typeof(T) == typeof(ManagedPointer) ? (T)(object)ManagedPointer.Null : default!;

    /// <summary>⛔ THE INITIAL IMAGE OF AN ANY LENGTH RETURNING ITEM — ISO §2023:13.18.2.4 GR1b: the item is
    /// "treated as though there were n repetitions of the picture symbol in the character-string in its PICTURE clause,
    /// where n is the length of the corresponding argument or returning item of the activating runtime element", and
    /// §2023:14.8.3.3 rule 5 makes the sending returning item's length "considered to match" the receiver's. n is therefore
    /// known to the activator and to nobody else, so it crosses with the receiver (<see cref="CobolArg"/>) and the
    /// activated unit seeds the item at activation entry, before its first statement can examine or store into it:
    /// <list type="number">
    /// <item>the receiver states a fixed character length (<see cref="CobolArg.Length"/>) — that length;</item>
    /// <item>the receiver is itself ANY LENGTH or DYNAMIC LENGTH (an unstated length over a string carrier) — its
    ///   carrier's current length, which may be zero (§2023:13.18.2.4 GR1a);</item>
    /// <item>the activation has no receiver (a CALL without a RETURNING phrase) — GR1 is silent, so the declared
    ///   PICTURE's length (<paramref name="declared"/>; docs/CONFORMANCE.md records the determination).</item>
    /// </list>
    /// <paramref name="fill"/> is the item's initial character — a space, or '0' (a clear bit) for a boolean item.</summary>
    [GeneratedCodeCallable]
    public static string ReturningSeed(CobolArg? ret, char fill, int declared) =>
        new(fill, ret switch
        {
            { Length: not CobolArg.Unstated } r => r.Length,
            { Carrier: ManagedPointer<string> { Value: { } text } } => text.Length,
            _ => declared,
        });

    /// <summary>The question the activating element put with its RETURNING item <paramref name="ret"/> (<see cref="CobolArg.Asked"/>), or null.</summary>
    [GeneratedCodeCallable]
    public static ResultLength? AskedLength(CobolArg? ret) => ret?.Asked;

    /// <summary>Deliver a RETURNING value to the caller's RETURNING item (ISO §2023:14.6.5 — "the result is placed in
    /// the data item referenced by that RETURNING phrase of that activating statement"). Null-tolerant: a CALL
    /// without RETURNING discards the value (§2023:14.9.4.4 GR4 has no receiver). <paramref name="ret"/> is the
    /// receiver's carrier AND description (<see cref="CobolArg"/>), built by the activating
    /// element exactly as it builds a BY REFERENCE argument.
    /// <para>These description-free numeric legs serve a returning item with no numeric profile (USAGE INDEX);
    /// every other numeric returning item but a native floating-point one delivers through <see cref="StoreReturn(CobolArg?, Int128, NumProfile)"/>
    /// or <see cref="StoreReturn(CobolArg?, string, NumProfile)"/>, which carry the sending description.</para></summary>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, long value) => StoreReturnNum(ret, value, null);

    /// <inheritdoc cref="StoreReturn(CobolArg?, long)"/>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, ulong value) => StoreReturnNum(ret, (Int128)value, null);

    /// <inheritdoc cref="StoreReturn(CobolArg?, long)"/>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, Int128 value) => StoreReturnNum(ret, value, null);

    /// <inheritdoc cref="StoreReturn(CobolArg?, long)"/>
    /// <remarks>The string leg renders the UNSIGNED value's own text BEFORE the bits reinterpretation — the
    /// Int128 lane carries a top-half UInt128 as negative bits, which is exactly right for a typed cell and
    /// exactly wrong for a character image.</remarks>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, UInt128 value)
    {
        if (ret is { Carrier: ManagedPointer<string> sp } r) { sp.Value = FitToReceiver(value.ToString(CultureInfo.InvariantCulture), r); return; }
        StoreReturnNum(ret, unchecked((Int128)value), null);
    }

    /// <summary>⛔ A FIXED-POINT RETURNING ITEM HELD AS A NATIVE CELL. <paramref name="sent"/> is
    /// the returning item's own description. §2023:14.6.5 places "the content of the data item referenced by that
    /// RETURNING phrase" into the receiver, and §2023:14.8.3.3 makes a conforming receiver's PICTURE and USAGE the
    /// same as the sender's — so the delivery is a CONTENT transfer under that one description: the value into a
    /// native cell, and into an image-carried receiver the value's character representation under the
    /// description, never the value's C# text (<c>Int128.ToString</c> dropped the sign's representation and the
    /// digit count — a <c>-12.5</c> in <c>PIC S9(3)V9</c> arrived in an image-carried receiver as <c>+12.5</c>).
    /// An image-carried receiver's string carrier speaks the item's STORAGE image (its write half stores it as
    /// it stands), which is <see cref="NumericImage.FormatImage(Int128, in NumProfile)"/>.</summary>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, Int128 value, NumProfile sent)
    {
        // a function's result temporary takes the value as it stands, and its image is made if a reader asks for it (kb/Work PB9207)
        if (ret is { Carrier: ManagedPointer<string> { Result: { } result } } && result.TryPlace(value, sent)) return;
        StoreReturnNum(ret, value, sent);
    }

    /// <inheritdoc cref="StoreReturn(CobolArg?, Int128, NumProfile)"/>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, UInt128 value, NumProfile sent)
    {
        // A 16-byte unsigned container beyond Int128's range only arises from a COMP-5 capacity value; its
        // character representation is its own digits (the bits lane would read negative).
        if (ret is { Carrier: ManagedPointer<string> sp } r && value > (UInt128)Int128.MaxValue)
        {
            sp.Value = FitToReceiver(NumericImage.FormatImage(value, sent), r);
            return;
        }
        StoreReturnNum(ret, unchecked((Int128)value), sent);
    }

    /// <summary>⛔ A FLOATING-POINT RETURNING ITEM (the delivery set is "total
    /// over the carriers": a <c>USAGE FLOAT-LONG</c> returning item's <c>double</c> would otherwise match no
    /// overload and the generated C# would not compile, CS0315). §2023:14.8.3.3 gives a conforming receiver the same
    /// USAGE, so the value lands in the receiver as it stands: in its float cell, or, for a receiver whose storage is a character
    /// image (a redefined, based, external or addressed item, or one that another activation is passed), as the bytes of its own
    /// description. Any other receiver is a pair §2023:14.8.3.3 does not admit (§2023:14.9.4.4 GR3d), loud rather than a guessed
    /// conversion.</summary>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, double value)
    {
        if (ret is not { Carrier: var c } r) return;
        if (WriteRealCell(c, value)) return;
        if (c is ManagedPointer<string> sp && r.Num is { } described && IsFloatFormal(described))
        {
            sp.Value = NumericImage.FormatImageFloat(value, described);
            return;
        }
        Undeliverable(c, $"the floating-point result {value}");
    }

    private static void StoreReturnNum(CobolArg? ret, Int128 value, NumProfile? sent)
    {
        if (ret is not { Carrier: var c } r) return;
        if (WriteNumericCell(c, value)) return;
        if (WriteRealCell(c, sent is { } rs ? CobolFloat.ScaledToDouble(value, rs.FractionScale) : (double)value)) return;
        if (c is ManagedPointer<string> sp)
        {
            // An image-carried receiver's carrier is its STORAGE image, so the content arrives
            // in a record representation — §2023:14.8.3.3's conforming receiver has the SAME description as the sender,
            // so the two are one. A non-conforming pair under unchecked GR3 d) is stored under the RECEIVER's own
            // description (the value a native-cell receiver would take), never the sender's, so the item's image
            // keeps its own width.
            sp.Value = (r.Num ?? sent) is { } s ? NumericImage.FormatImage(value, s) : FitToReceiver(value.ToString(CultureInfo.InvariantCulture), r);
            return;
        }
        Undeliverable(c, $"the numeric result {value}");
    }

    /// <summary>⛔ A NUMERIC RETURNING ITEM HELD AS A CHARACTER IMAGE (a redefined or otherwise image-carried
    /// item). <paramref name="text"/> is the item's STORAGE image and <paramref name="sent"/> its
    /// description. This is a CONTENT transfer, not a value conversion: §2023:14.6.5 places "the content of the data
    /// item" into the receiver, and §2023:14.8.3.3 gives a conforming receiver the same PICTURE and USAGE. So an
    /// image-carried receiver takes the text as it stands, and a native cell takes it decoded under the ONE
    /// description both items share — THE record-image codec (<see cref="NumericImage.ParseImage"/>, whose zoned arm
    /// is <see cref="ZonedImage.ParseDisplay"/> and answers for ANY content). This pair does not ride the
    /// description-free leg below, which would re-parse the text as a C# number and ABORT the run unit with
    /// EC-PROGRAM-ARG-MISMATCH whenever the content is not a digit run (spaces after a zero-length MOVE) —
    /// citing §2023:14.8.3.3 against a pair §2023:14.8.3.3 admits.
    /// <para>A usage-DISPLAY receiver never reaches the native arm below: a CALL RETURNING receiver is a character
    /// channel, so the compiler stores it as its image (<c>StorageFormPass</c>). For the other
    /// usages a NATIVE cell holds a VALUE, not characters, so content that is not a valid numeric
    /// representation arrives as the value <c>ParseImage</c> reads from it — the same residue every character
    /// view of a native numeric cell has (a BY REFERENCE character formal's store, a group MOVE into it).</para></summary>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, string text, NumProfile sent)
    {
        if (ret is not { Carrier: var c } r) return;
        if (c is ManagedPointer<string> sp) { sp.Value = ImageForReceiver(text, sent, r); return; }
        // The text is the returning item's STORAGE image, decoded by THE record-image codec
        // under its own description — the float lane on its own decode.
        if (sent.ByteForm is NumericByteForm.Ieee32 or NumericByteForm.Ieee64)
        {
            StoreReturn(ret, NumericImage.ParseImageFloat(text, sent));
            return;
        }
        Int128 v = NumericImage.ParseImage(text, sent);
        if (WriteNumericCell(c, v)) return;
        if (WriteRealCell(c, CobolFloat.ScaledToDouble(v, sent.FractionScale))) return;
        Undeliverable(c, $"the numeric result \"{text}\"");
    }

    /// <summary>String-shaped RETURNING delivery of a returning item with NO numeric description — an
    /// alphanumeric (or other character-class) elementary item, or a group with no table.
    /// <para>⛔ TOTAL OVER THE CARRIERS THIS COMPILER EMITS, AND NEVER A SILENT NO-OP.
    /// §2023:14.9.4.4 GR4 says "the result of the activated program is placed into identifier-3";
    /// nothing happening is the one outcome that rule excludes.</para>
    /// <para>A numeric receiver of a character-class sender is a pair §2023:14.8.3.3 declares non-conforming (it
    /// requires the same PICTURE and USAGE clauses), which §2023:14.9.4.4 GR3d makes EC-PROGRAM-ARG-MISMATCH. The
    /// delivery reads the result's DIGIT IMAGE — the characters the receiver would have seen had the pair
    /// conformed by length — and a result with no such reading is loud rather than lost. A NUMERIC sender never
    /// reaches this leg: it carries its description (<see cref="StoreReturn(CobolArg?, string, NumProfile)"/>).</para></summary>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, string value)
    {
        if (ret is not { Carrier: var c } r) return;               // a CALL without RETURNING discards (GR4 has no receiver)
        // A CHARACTER receiver takes the text. A NUMERIC receiver on a character carrier (an image-stored item —
        // every usage-DISPLAY CALL RETURNING receiver is one) is the non-conforming pair below,
        // and reads the same digit image a native cell does, written back in its own record representation.
        if (c is ManagedPointer<string> sp && r.Num is null) { sp.Value = FitToReceiver(value, r); return; }
        // A table-less fixed group into a variable-length receiver: its one §2023:8.5.1.12 fact is
        // its length (GroupCompatibility.FixedRun).
        if (c is ManagedPointer<CobolVarGroup> vp && r.Atoms is { } ra
            && GroupCompatibility.FixedRun(value.Length) is var runShape && GroupCompatibility.Walk(runShape, ra) is null)
        {
            vp.Value = VarGroupConversion.FromImage(value, runShape, ra);
            return;
        }
        string t = value.Trim();
        if (Int128.TryParse(t, NumberStyles.Integer, CultureInfo.InvariantCulture, out Int128 v))
        {
            if (WriteNumericCell(c, v)) return;
            if (c is ManagedPointer<string> ns && r.Num is { } rn) { ns.Value = NumericImage.FormatImage(v, rn); return; }
        }
        if (double.TryParse(t, NumberStyles.Float,
                CultureInfo.InvariantCulture, out double d) && WriteRealCell(c, d)) return;
        Undeliverable(c, $"the character result \"{value}\"");
    }

    /// <summary>⛔ A FIXED-LENGTH GROUP returning item with a table. <paramref name="atoms"/> are
    /// its §2023:8.5.1.12 atoms. §2023:14.8.3.2: "If either the sending or the receiving operand is a variable length
    /// group, the sending operand and the receiving operand shall be compatible, as described in 8.5.1.12" — so
    /// a VARIABLE-length receiver is legal, and the image reshapes into its carrier over the two shapes
    /// (<see cref="VarGroupConversion.FromImage"/>), the fixed table crossing at its occurrence count (§2023:8.5.1.12.3
    /// sentence 3). A character receiver takes the image as it stands.</summary>
    [GeneratedCodeCallable]
    public static void StoreReturnGroup(CobolArg? ret, string image, GroupAtom[] atoms)
    {
        if (ret is not { Carrier: var c } r) return;
        if (c is ManagedPointer<string> sp) { sp.Value = FitToReceiver(image, r); return; }
        if (c is ManagedPointer<CobolVarGroup> vp && r.Atoms is { } ra && GroupCompatibility.Walk(atoms, ra) is null)
        {
            vp.Value = VarGroupConversion.FromImage(image, atoms, ra);
            return;
        }
        Undeliverable(c, "the group result");
    }

    /// <summary>The §2023:8.5.1.12 shape of a FIXED-length group on a character carrier: the atoms it states, or — for a
    /// group with no table, which states none — the single fixed run of its length
    /// (<see cref="GroupCompatibility.FixedRun"/>).</summary>
    private static GroupAtom[] FixedShapeOf(in CobolArg a, ManagedPointer<string> sp) =>
        a.Atoms is { } atoms ? atoms : GroupCompatibility.FixedRun(sp.Value?.Length ?? 0);

    /// <summary>The fixed-length ARGUMENT's shape when it meets the variable-length group formal of
    /// <paramref name="formalAtoms"/> and the pair is compatible (<see cref="GroupCompatibility.Walk"/>, ISO §2023:8.5.1.12);
    /// null otherwise — the pair does not conform (§2023:14.8.2.2 via §2023:14.9.4.4 GR3d) and the caller takes the loud arm.</summary>
    private static GroupAtom[]? FixedToVariableShape(in CobolArg a, ManagedPointer<string> sp, GroupAtom[] formalAtoms) =>
        FixedShapeOf(a, sp) is var shape && GroupCompatibility.Walk(shape, formalAtoms) is null ? shape : null;

    /// <summary>A fixed-length group argument as a carrier in its own shape: its image, with the occurrences in use when it states them
    /// (<see cref="CobolArg.Occurrences"/>).</summary>
    private static CobolVarGroup FixedCarrier(in CobolArg a, ManagedPointer<string> sp) =>
        CobolVarGroup.OfImage(sp.Value ?? "") is var image && a.Occurrences == CobolArg.Unstated ? image : image.WithOccurrences(a.Occurrences);

    /// <summary>The ARGUMENT's atoms when <paramref name="a"/> is a variable-length group whose shape is not
    /// <paramref name="formalAtoms"/>' — the pair <see cref="VarGroupConversion.Reshape"/> and
    /// <see cref="VarGroupConversion.Overlay"/> convert between; null when the shapes agree (the carrier is aliased whole) or
    /// the activator stated none.</summary>
    private static GroupAtom[]? OtherShape(in CobolArg a, GroupAtom[] formalAtoms) =>
        a.Atoms is { } argAtoms && !GroupCompatibility.SameShape(argAtoms, formalAtoms) ? argAtoms : null;

    /// <summary>The pair's two shapes when a VARIABLE-length group argument <paramref name="a"/> meets a fixed-length
    /// GROUP formal of <paramref name="width"/> characters whose atoms are <paramref name="groupAtoms"/> (the empty array
    /// = a table-less group, <see cref="GroupCompatibility.FixedRun"/>) and the two are compatible
    /// (<see cref="GroupCompatibility.Walk"/>); null for a non-group formal, an argument that carries no atoms, or an
    /// incompatible pair.</summary>
    private static (GroupAtom[] Argument, GroupAtom[] Formal)? VariableToFixedPair(in CobolArg a, GroupAtom[]? groupAtoms,
        int width)
    {
        if (groupAtoms is null || a.Atoms is not { } argAtoms) return null;
        var formal = groupAtoms.Length == 0 ? GroupCompatibility.FixedRun(width) : groupAtoms;
        return GroupCompatibility.Walk(argAtoms, formal) is null ? (argAtoms, formal) : null;
    }

    /// <summary>⛔ THE UNCHECKED RETURNING STORE INTO A TEXT-CARRIED RECEIVER: <paramref name="image"/>
    /// in the receiver's OWN width. §2023:14.9.4.4 GR3d makes a result whose length does not conform an
    /// EC-PROGRAM-ARG-MISMATCH "if checking for it is enabled in both the activated program and activating runtime
    /// element" (<see cref="ProgramTable.CallProgram"/> raises it before the activation); with checking off the rule
    /// leaves the content to the implementor, and the receiver's string carrier is its item's whole image, so an
    /// image of any other length would corrupt the item (<c>FUNCTION LENGTH</c> says 5 while the image is 3). The
    /// store is the alphanumeric receiving rule of §2023:14.6.8.5 — "aligned at the leftmost character position in the data
    /// item with space fill or truncation to the right" — which is what <see cref="CobolString.Store"/> states and
    /// what every other fixed-width character store here does (a JUSTIFIED RIGHT receiver's differing alignment
    /// belongs to the conforming pair, which the checked path guarantees and this one does not have).
    /// A receiver that states no length (<see cref="CobolArg.Unstated"/>) takes the image as it stands.</summary>
    private static string FitToReceiver(string image, in CobolArg receiver) =>
        receiver.Length == CobolArg.Unstated ? image : CobolString.Store(image, receiver.Length);

    /// <summary>A numeric sender's STORAGE image <paramref name="text"/> for a text-carried receiver
    /// (<see cref="StoreReturn(CobolArg?, string, NumProfile)"/>): as it stands when it is the receiver's width — the
    /// conforming pair, and the only one that may hold content that is not a valid numeric representation
    /// — otherwise the unchecked GR3 d) store: the VALUE under the receiver's own description when it
    /// has one (a numeric receiver reads as the number the sender held, as a native-cell receiver does), else the
    /// alphanumeric fit of <see cref="FitToReceiver"/>. A floating-point sender's bytes have no digit reading and
    /// take the fit.</summary>
    private static string ImageForReceiver(string text, in NumProfile sent, in CobolArg receiver) =>
        receiver.Length == CobolArg.Unstated || text.Length == receiver.Length ? text
        : receiver.Num is { } rn && sent.ByteForm is not (NumericByteForm.Ieee32 or NumericByteForm.Ieee64)
            ? NumericImage.FormatImage(NumericImage.ParseImage(text, sent), rn)
            : CobolString.Store(text, receiver.Length);

    /// <summary>The RETURNING delivery has no leg for this (result shape, carrier) pair — §2023:14.9.4.4 GR4's
    /// "placed into identifier-3" cannot be honoured, and §2023:14.8.3's conformance rules are what such a pair
    /// violates (§2023:14.9.4.4 GR3d ⇒ EC-PROGRAM-ARG-MISMATCH). Raised through the same
    /// <see cref="CobolCallException"/> the activation-time GR3d count check uses, so a run unit sees ONE
    /// EC-PROGRAM-ARG-MISMATCH mechanism — never a silent discard, which is what this replaced.</summary>
    private static void Undeliverable(ManagedPointer ret, string what) =>
        throw new CobolCallException(
            $"RETURNING delivery: {what} has no conforming store into the activating element's RETURNING item "
            + $"(carrier {ret.GetType().Name}) — ISO §2023:14.8.3 conformance; §2023:14.9.4.4 GR3d — EC-PROGRAM-ARG-MISMATCH",
            "EC-PROGRAM-ARG-MISMATCH");

    /// <summary>Variable-length-group RETURNING delivery (ISO §2023:14.8.3.2's compatibility sentence — the
    /// returning half of the same admission §2023:14.8.2.2 grants arguments). <paramref name="atoms"/>
    /// are the sending group's §2023:8.5.1.12 atoms: a FIXED-length receiver is legal too (§2023:8.5.1.12.1 "only one of
    /// the operands may be a variable-length group"), and the carrier is rebuilt into its image at the spans the
    /// receiver's layout corresponds at — a dynamic table's occurrences fitted to the fixed table as §2023:14.6.9.2
    /// fits a dynamic sender into a non-dynamic receiver. A VARIABLE-length receiver of another shape
    /// takes the value rebuilt in its own (<see cref="VarGroupConversion.Reshape"/>).</summary>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, CobolVarGroup value, GroupAtom[] atoms)
    {
        if (ret is not { Carrier: var c } r) return;
        if (c is ManagedPointer<CobolVarGroup> vp)
        {
            if (r.Atoms is { } ra && !GroupCompatibility.SameShape(atoms, ra))
            {
                if (GroupCompatibility.Walk(atoms, ra) is not null) Undeliverable(c, "the variable-length-group result of an incompatible shape");
                vp.Value = VarGroupConversion.Reshape(value, atoms, ra);
            }
            else vp.Value = value;
            return;
        }
        if (c is ManagedPointer<string> sp && FixedShapeOf(r, sp) is var imageShape
            && GroupCompatibility.Walk(atoms, imageShape) is null)
        {
            sp.Value = VarGroupConversion.ToImage(value, atoms, imageShape, sp.Value?.Length ?? 0);
            return;
        }
        Undeliverable(c, "the variable-length-group result");
    }

    /// <summary>Data-pointer RETURNING delivery (§2023:14.2.3 GR7 over a USAGE POINTER
    /// item; without it, legal source would draw CS1503 because no overload matches the carrier type).</summary>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, ManagedPointer value)
    {
        if (ret is not { Carrier: var c }) return;
        if (c is ManagedPointer<ManagedPointer> pp) { pp.Value = value; return; }
        Undeliverable(c, "the data-pointer result");
    }

    /// <summary>Program-pointer RETURNING delivery (§2023:13.18.60.4 GR24's identity
    /// struct crosses by value; same CS1503 shape as the data pointer).</summary>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, ProgramPointer value)
    {
        if (ret is not { Carrier: var c }) return;
        if (c is ManagedPointer<ProgramPointer> pp) { pp.Value = value; return; }
        Undeliverable(c, "the program-pointer result");
    }

    /// <summary>Function-pointer RETURNING delivery (§2023:13.18.60.4 GR26's identity struct crosses by value, the
    /// program-pointer twin above). Without this overload a FUNCTION-ID or program RETURNING a USAGE FUNCTION-POINTER item
    /// would generate <c>StoreReturn(__ret, L_RES)</c> that binds only to the object-reference generic and draws CS0315 —
    /// legal source refused by the backend because no overload matches the carrier type, as for the other
    /// two pointer categories.</summary>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, FunctionPointer value)
    {
        if (ret is not { Carrier: var c }) return;
        if (c is ManagedPointer<FunctionPointer> fp) { fp.Value = value; return; }
        Undeliverable(c, "the function-pointer result");
    }

    /// <summary>Message-tag RETURNING delivery (§2023:14.2.2 SR5 admits a level-01 or -77 linkage item of
    /// any usage as the RETURNING item, §2023:14.2.3 GR7 delivers it). A <see cref="MessageTag"/> is a readonly identity struct that
    /// crosses by value like the program-pointer twin above; without this overload the generated <c>StoreReturn(__ret, L_RES)</c>
    /// bound only to the object-reference generic and drew CS0315.</summary>
    [GeneratedCodeCallable]
    public static void StoreReturn(CobolArg? ret, MessageTag value)
    {
        if (ret is not { Carrier: var c }) return;
        if (c is ManagedPointer<MessageTag> mp) { mp.Value = value; return; }
        Undeliverable(c, "the message-tag result");
    }

    /// <summary>Object-reference RETURNING delivery. The CobolObject constraint keeps
    /// this overload away from every numeric/string carrier (a value type or string never derives it), so the
    /// specific lanes above stay untouched. An IDENTICALLY-described returning pair (the §2023:14.8.3 conforming
    /// case a prototype-less CALL can realize today) matches the typed carrier exactly. A DIFFERENTLY-described
    /// pair that conforms — §2023:14.8.3.3 rule 1: "as if a SET statement were performed" with the activated returning
    /// item as the sender, so a subclass-typed sender into a superclass-typed or universal receiver — stores through
    /// the carrier's own type (<see cref="ManagedPointer.TryAssign"/>); the bind-time conformance
    /// (<c>ParameterConformance.ReturningConformanceReason</c>) has already refused the other direction.</summary>
    [GeneratedCodeCallable]
    public static void StoreReturn<T>(CobolArg? ret, T? value) where T : CobolObject
    {
        if (ret is not { Carrier: var c }) return;
        if (c is ManagedPointer<T?> tp) { tp.Value = value; return; }
        if (c.TryAssign(value)) return;
        Undeliverable(c, "the object-reference result");
    }

    /// <summary>⛔ A SUPPLIED ARGUMENT THE FORMAL CANNOT READ — never the omitted carrier. Every
    /// adapter's type switch ends here once its readable arms are exhausted: the argument's carrier is outside the
    /// shapes the formal's crossing form can take, which only a pairing that violates §2023:14.8.2's conformance rules
    /// (or a compiler defect) produces. §2023:14.9.4.4 GR3d: "If a violation of these rules is detected, the
    /// EC-PROGRAM-ARG-MISMATCH exception condition is set to exist if checking for it is enabled in both the
    /// activated program and activating runtime element, the program call is not successful" — so this is an
    /// ACTIVATION failure, raised while the activated element adopts its formals and before any of its
    /// statements runs. It rides the same <see cref="CobolCallException"/> the GR3d argument-count check and
    /// the RETURNING delivery (<see cref="Undeliverable"/>) use — one EC-PROGRAM-ARG-MISMATCH mechanism — marked
    /// <see cref="CobolCallException.RaisedAtAdoption"/> so the activation boundary keeps it attributable to THIS
    /// CALL's GR3h rather than marking it as a condition propagated from the called program (GR3i).
    /// <para>No switch falls to <see cref="Omitted{T}"/>, whose read answers <c>default</c> — a
    /// supplied argument would read as zero, silently, indistinguishable from an omitted one.</para></summary>
    private static ManagedPointer<T> Unreadable<T>(CobolArg[] args, int position, string formal) =>
        throw new CobolCallException(
            $"CALL argument #{position + 1}: its carrier ({args[position].Carrier.GetType().Name}) cannot be read "
            + $"through {formal} — the argument and the formal parameter do not conform (ISO §2023:14.8.2 via "
            + "§2023:14.9.4.4 GR3d — EC-PROGRAM-ARG-MISMATCH)",
            "EC-PROGRAM-ARG-MISMATCH") { RaisedAtAdoption = true };

    /// <summary>The omitted carrier of a fixed-length CHARACTER-IMAGE formal: <see cref="Omitted{T}"/>'s
    /// contract — IsNull true, stores ignored, nothing raised — with reads answering the formal's own unbound value
    /// (<paramref name="unbound"/>, composed once) rather than the empty string, so an omitted formal reads what the
    /// same formal reads unbound at the main-program entry and what an omitted AREA formal's fresh cell holds.</summary>
    private static ManagedPointer<string> OmittedText(Func<string> unbound)
    {
        string value = unbound();
        return ManagedPointer<string>.OmittedArgument(() => value, _ => { });
    }

    /// <summary>The omitted/absent CALL argument's carrier (ISO §2023:14.9.4.4 GR11): IsNull
    /// answers true — what makes the §2023:8.8.4.8 omitted-argument condition and GR1c's TRANSITIVE omission work
    /// through the ordinary Present test. Reads answer the type's benign empty value and stores are ignored.
    /// <para>⛔ The carrier RAISES NOTHING. The *-ARG-OMITTED condition is a fact about the
    /// REFERENCE and about the kind of element that owns the formal (§2023:14.9.4.4 GR12 program, §2023:8.4.3.2.4 GR8
    /// function, §2023:14.9.23.4 GR10 method), so it is raised at the rendered reference by
    /// <see cref="OmittedFormal"/>. A raise of EC-PROGRAM-ARG-OMITTED on read would cite the PROGRAM name
    /// in a function, and never fire for a group formal (whose reference reads the callee's boundary copy, not this
    /// carrier). Checking off, GR12 leaves the content undefined — the benign value is the documented
    /// implementor choice.</para></summary>
    private static ManagedPointer<T> Omitted<T>() => ManagedPointer<T>.OmittedArgument(
        () =>
        {
            // The benign empty value per carrier shape — a REFERENCE carrier must not hand back null and
            // turn a documented GR12 leniency into an NRE.
            if (typeof(T) == typeof(string)) return (T)(object)"";
            if (typeof(T) == typeof(CobolVarGroup)) return (T)(object)CobolVarGroup.Empty;
            // Every other carrier's benign empty value is its NULL (a managed slot: `default` for a
            // data pointer would hand back a CLR null and make the documented GR12 leniency an NRE the first time
            // the callee referenced the formal, the trap the string and var-group arms exist for) or its
            // `default` (a native numeric cell), which PredefinedNull answers for both.
            return PredefinedNull<T>();
        },
        // GR12 leaves a store into the omitted formal undefined: it is ignored (there is no caller storage).
        _ => { });
}
