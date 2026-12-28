// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// One CALL argument crossing the opaque ABI: the pass mode, the carrier, and the description of
/// the storage that carrier holds, the one fact the callee-side adapters need to reinterpret a native numeric
/// cell through a differently-scaled or character-shaped formal (the one category boundary at which a numeric cell is
/// reinterpreted).
/// <para>The description is a whole <see cref="NumProfile"/>, not a (digits, scale) pair. A
/// native cell holds a value; the storage it stands for has a representation, the operational sign and where it
/// sits (§2023:13.18.52), the usage's byte form (§2023:13.18.60.4), and a formal that sees the argument as characters
/// sees that representation: §2023:14.2.3 GR8 "operates as if the formal parameter occupies the same storage area as
/// the argument", and GR9's first branch moves the argument into its record "without conversion". A digit count and a
/// scale alone would describe only an unsigned digit run: an image built from them would lose the sign of <c>-12.34</c>
/// in a <c>PIC S9(4)V99</c> argument (<c>00123M</c> in storage) and would give a <c>PIC X(2)</c> formal a zoned digit run
/// for a <c>COMP-5</c> argument instead of its two binary bytes. Carrying the profile makes every attribute the image needs
/// travel with it, including any that a new usage adds.</para>
/// <para>When the activating element has performed GR9/GR10's COMPUTE into a record of the formal's
/// description (<see cref="CobolArgAdapt.LandForFormal{T}"/>), the description it carries from then on is the
/// formal's, GR11 resolves every reference to data-name-1 "in accordance with their description in the linkage
/// section", so the one field answers both of GR9's branches.</para>
/// </summary>
/// <param name="Mode">The pass mode (ISO §2023:14.9.4.4 GR5 transitivity resolved at bind time).</param>
/// <param name="Carrier">The storage carrier (<see cref="ManagedPointer.Null"/> for OMITTED, GR11).</param>
/// <param name="Num">The numeric description of the carried storage; null for character, group, pointer,
/// object-reference and index storage, whose carrier needs no numeric reinterpretation.</param>
/// <param name="Atoms">The GROUP description of the carried storage: its §2023:8.5.1.12 atoms
/// (<see cref="GroupAtom"/>, the model the one compatibility walk <see cref="GroupCompatibility.Walk(GroupAtom[], GroupAtom[], GroupCharTally?)"/> reads), stated
/// for a group that has a table or a variable-length member, the one fact a boundary needs to put a FIXED-length group
/// opposite a VARIABLE-length one, or two VARIABLE-length groups of different shapes opposite each other
/// (<see cref="VarGroupConversion.Reshape"/> / <see cref="VarGroupConversion.Overlay"/>). §2023:8.5.1.12.2's correspondence is a
/// relation between the two groups' layouts and the two sides of a CALL are compiled apart, so the atoms travel with
/// the storage exactly as <see cref="Num"/> does; null for every other carrier, and for a group with neither (whose
/// one §2023:8.5.1.12 fact is its length, <see cref="GroupCompatibility.FixedRun"/>). The character layout is derived
/// from the atoms (<see cref="GroupCompatibility.Layout"/>); a layout alone could not drive a reshape.</param>
/// <param name="Length">The CHARACTER LENGTH of the carried storage: the width of the string
/// image a text-carried item always holds, stated for an item whose length is FIXED at compile time. §2023:14.8.2.3.2
/// rule 1 and §2023:14.8.3.3 give a conforming pair "the same … PICTURE" and so the same length, and a string carrier
/// whose image is not exactly its item's width is a corrupt item, so the length travels with the carrier exactly as
/// <see cref="Num"/> and <see cref="Atoms"/> do, for the activating element to check a result against (§2023:14.9.4.4
/// GR3 d)) and for the delivery to fit one to (the unchecked store). <see cref="Unstated"/> for every item with no
/// fixed character length: a native cell, a pointer, a DYNAMIC LENGTH or ANY LENGTH item (§2023:8.5.1.10; §2023:14.8.3.3 rule
/// 5, an ANY LENGTH sender "matches" whatever length the receiver has), and a variable-length group, whose
/// description is its <see cref="Atoms"/>. A native numeric cell states its storage width too (the BYTE-LENGTH of the
/// item, <c>DataItem.ImageWidth</c>), so §2023:14.8.2.3.2 rule 1's "same length" is one comparison across every fixed-length
/// item. A RETURNING item always states it; an argument states it only at a CALL site that checks EC-PROGRAM-ARG-MISMATCH:
/// that is the one place the activated unit's registered formal descriptions are compared with it.</param>
/// <param name="Description">The item's §2023:14.8.2 / §2023:14.8.3 description (<see cref="ActivationDescription"/>)
/// (the same description a universal INVOKE carries, built by the compiler's one builder) stated only at a CALL
/// site that checks EC-PROGRAM-ARG-MISMATCH and whose activated program it cannot know at compile time, so that
/// §2023:14.9.4.4 GR3d can compare it with the activated program's registered formal or RETURNING item
/// (<see cref="BoundaryItem.ArgumentViolation"/>, <see cref="BoundaryItem.ReturningViolation"/>). Null otherwise.</param>
/// <remarks>A RETURNING item crosses as a <see cref="CobolArg"/> too. Its storage is
/// the activating element's (§2023:14.2.3 GR6 NOTE 1), so the delivery performed at the activated element's return
/// needs the receiver's description as much as an argument's adapter needs the argument's: a group receiver's
/// layout to meet a compatible group of a different shape (§2023:14.8.3.2), a numeric receiver's profile. A bare
/// carrier could state neither.</remarks>
/// <param name="Area">The argument's storage area, when the activating element's storage for it lives in a
/// <see cref="StorageCell"/>: the cell and the character offset at which the argument begins, and, for
/// a variable-length group, the component ordinal it begins at and its §2023:8.5.1.12 atoms (<see cref="CellPointer.DynBase"/>,
/// <see cref="CellPointer.Shape"/>). ISO
/// §2023:14.2.3 GR8: "If the argument is passed by reference, the activated runtime element operates as if the formal
/// parameter occupies the same storage area as the argument." An elementary formal already aliases through
/// <see cref="Carrier"/>'s per-access accessors; a formal whose storage is an area (a group, a redefined or an
/// addressed formal, <see cref="CobolArgAdapt.Area(CobolArg[], int, int, bool, GroupAtom[], Func{StorageCell})"/>) is laid over this cell at this offset, so every store either
/// side makes, through the formal, through a second formal passed the same argument, or through the activating
/// element's own description while the activated one is active, is the same store. Null for an argument whose
/// storage is not a cell (it then crosses through <see cref="Carrier"/> alone and an area formal holds a copy).</param>
/// <param name="Sending">The argument as the sending operand of §2023:14.2.3 GR9's MOVE (<see cref="MoveSending"/>),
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

    /// <summary>The occurrences in use of an OCCURS DEPENDING group passed by content: the value of the DEPENDING operand, by which "the length of
    /// the argument is determined" (§2023:14.8.2.2) and which is the capacity of its table opposite a dynamic-capacity one (§2023:8.5.1.12.3). Stated when
    /// the occurrences share bytes (<see cref="GroupAtom.Packed"/>), because the length of the image on <see cref="Carrier"/> then does not tell it;
    /// <see cref="Unstated"/> for every other argument.</summary>
    [GeneratedCodeCallable]
    public int Occurrences { get; init; } = Unstated;

    /// <summary>What the binary floating-point value of an argument that is no data item is where the formal's record converts it to decimal
    /// (<see cref="RealKind"/>); a data item's content is told by its description.</summary>
    [GeneratedCodeCallable]
    public FloatKind ExpressionKind { get; init; }

    /// <summary>The value the COMPUTE of §2023:14.2.3 GR9 and GR10 transfers to a numeric formal, where the operand conversion of that statement, made in the arithmetic of the
    /// activating element (§2023:11.9.5), gives another value than <see cref="Carrier"/> holds: a floating-point item under standard-decimal arithmetic, and a computed value
    /// no cell holds with every digit (<see cref="CobolArgAdapt.ComputedValue"/>). A formal that is not numeric, and one that receives the argument without conversion, reads the
    /// carrier. Null for every other argument, and for one landed already.</summary>
    [GeneratedCodeCallable]
    public ManagedPointer<CobolExact>? ComputeSent { get; init; }

    /// <summary>The argument as a formal of a native usage takes it (<see cref="NumProfile.IsNativeUsage"/>), stated under ARITHMETIC IS STANDARD: a COMPUTE whose resultant is of such a
    /// usage is native (§2002:8.8.1.3, §2014:8.8.1.3) and any other formal's is standard, and only the activation boundary knows the formal. A data item is itself there, and an
    /// expression or function has the value native arithmetic gives it. Null where the COMPUTE is one for every formal.</summary>
    [GeneratedCodeCallable]
    public ManagedPointer<CobolArg>? NativeSent { get; init; }

    /// <summary>The argument as a floating-point formal takes it: a COMPUTE forms an arithmetic expression for its resultant (docs/conformance DOC-A.1-123), in binary64 for a
    /// floating-point one, and only the activation boundary knows the formal. Null for an argument with one value for every formal.</summary>
    [GeneratedCodeCallable]
    public ManagedPointer<CobolArg>? FloatSent { get; init; }

    /// <summary>What the binary floating-point value on <see cref="Carrier"/> is where it converts to decimal.</summary>
    internal FloatKind RealKind => Num is { ByteForm: NumericByteForm.Ieee32 or NumericByteForm.Ieee64 } item ? item.FloatKind
        : ExpressionKind == FloatKind.Long && Carrier is ManagedPointer<float> ? FloatKind.Short : ExpressionKind;

    /// <summary>The activating element's question how much of the result is in use (<see cref="ResultLength"/>), stated for a RETURNING item whose
    /// data-name-1 lies outside it; null for every other item.</summary>
    [GeneratedCodeCallable]
    public ResultLength? Asked { get; init; }

    /// <summary>Stated for an argument <c>ADDRESS OF FUNCTION identifier-1</c> passed by content or by value, whose function is located when it is
    /// evaluated: whether the activating statement checks EC-FUNCTION-PTR-INVALID, for the SET that the activation performs into the
    /// formal's record (<see cref="FunctionLanding"/>). Null for every other argument.</summary>
    [GeneratedCodeCallable]
    public bool? LocatedFunctionChecking { get; init; }

    /// <summary>The description facts of this item that a dynamic CALL can compare with the activated unit's own
    /// (<see cref="BoundaryItem"/>).</summary>
    public BoundaryItem Item => new(Num, Length, Description);

    /// <summary>The carried storage's net scale (§2023:13.18.40, may be negative); 0 when <see cref="Num"/> is null.</summary>
    public int Scale => Num?.FractionScale ?? 0;
}
