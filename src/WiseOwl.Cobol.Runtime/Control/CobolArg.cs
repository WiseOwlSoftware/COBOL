// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime;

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
