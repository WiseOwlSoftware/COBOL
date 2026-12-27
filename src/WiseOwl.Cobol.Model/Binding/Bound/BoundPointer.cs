// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary>One receiving operand of SET Format 7, as §2023:14.9.39.2's printed brace writes it
/// (<c>{ ADDRESS OF data-name-1 | identifier-5 }</c>) carrying its own kind.
/// <para>Exactly one member is non-null. <paramref name="Pointer"/> is identifier-5, the data-pointer item
/// §2023:14.9.39.3 SR17 screens and §2023:14.9.39.4 GR12 stores the address INTO; <paramref name="Based"/> is
/// data-name-1, the based item SR18 screens and GR13 assigns the address TO (its implicit data-address
/// pointer, §2023:8.6.5). The two spellings are independent per operand and may be mixed in one statement, because
/// the printed `…` sits outside the brace, so the KIND belongs to the operand and never to the
/// statement.</para></summary>
public sealed record BoundPointerReceiver(Place? Pointer, DataItem? Based)
{
    /// <summary>The based item data-name-1 as the statement wrote it, set exactly when <see cref="Based"/> is: the operand the statement
    /// explicitly references (X3.23-1985 USE FOR DEBUGGING general rule 5). Read only by the debug reference walk.</summary>
    public Place? BasedWritten { get; init; }
}

/// <summary>SET data-pointer assignment (ISO §2023:14.9.39 Format 7): the address identified by identifier-6 is
/// stored in / assigned to each receiving operand in the order specified (§2023:14.9.39.4 GR12 and GR13, one loop
/// over <paramref name="Receivers"/>, which is why the receivers are one list and not two node shapes).
/// <para><paramref name="ToNull"/> ⇔ the sender is the predefined address NULL (SR19; renders
/// <c>ManagedPointer.Null</c>); <paramref name="Address"/> ⇔ the sender is a §2023:8.4.3.11 data-address-identifier
/// <c>ADDRESS OF identifier</c>; otherwise <paramref name="Source"/> is the data-pointer sender. The sender is
/// one operand outside the printed repetition and is therefore evaluated once.</para>
/// <para>One node serves the one printed format: a separate node of arity one for the data-name-1 half could not
/// express a Format-7 statement that mixes the two spellings.</para></summary>
public sealed record BoundSetPointer(
    IReadOnlyList<BoundPointerReceiver> Receivers, Place? Source, bool ToNull,
    BoundAddressOf? Address = null) : BoundStatement;

/// <summary><c>ADDRESS OF identifier</c> as a pointer VALUE (ISO §2023:8.4.3.11.4 GR1): for a
/// BASED item the value is its implicit data-address pointer (§2023:8.6.5); for a cell-backed record the
/// emitter renders <c>ManagedPointer.At(cell, classOffset)</c> over the item's forced/EXTERNAL storage cell.
/// <paramref name="OccursDisplacement"/> carries a subscripted operand's occurrence displacement, the typed
/// <c>(idx − 1) × width</c> terms (<see cref="OffsetTerm"/>) added to the item's class offset, in bytes and for a bit item in bits,
/// as its class offset then is (<see cref="DataItem.ClassBitOffset"/>; §2023:8.5.1.6.3)
/// (the occurrences lie end-to-end in the one cell image, §2023:8.4.3.11.4 GR1, the address of the occurrence); null for an
/// unsubscripted operand.
/// <paramref name="RefMod"/> carries a reference-modified operand's leftmost position (null when none
/// is written): the address is then the one of the unique data item reference modification creates, which §2023:8.4.3.3.4
/// GR5 makes a subset of identifier-1 starting at that position.</summary>
public sealed record BoundAddressOf(DataItem Item, IReadOnlyList<OffsetTerm>? OccursDisplacement = null, AddressRefMod? RefMod = null)
{
    /// <summary>identifier-1 as the operand wrote it, with its subscripts: the data item the statement explicitly references (X3.23-1985 USE
    /// FOR DEBUGGING general rule 5). The emitter forms the address from <see cref="Item"/> and the displacement; this place is read
    /// only by the debug reference walk. Null for a shape the place builder does not model.</summary>
    public Place? Written { get; init; }
}

/// <summary>The reference modifier of an <c>ADDRESS OF identifier-1(leftmost:length)</c> operand: everything the emitter
/// needs to turn the written leftmost position into a byte displacement and to range-check it exactly as a read of
/// the same reference does (§2023:8.4.3.3.4 GR5 b/c; EC-BOUND-REF-MOD). <paramref name="Spec"/> is the screened modifier;
/// <paramref name="Positions"/> the positions identifier-1 has (<see cref="RefModPlace.PositionCount"/>), or null
/// when its size is a run-time fact (an ANY LENGTH item) and only the lower bound is checked;
/// <paramref name="CurrentExtent"/> the occurs-depending group place whose current extent is the size when identifier-1
/// holds an OCCURS DEPENDING ON table (§2023:13.18.38.4 GR8), it replaces <paramref name="Positions"/>, the
/// maximum, which a read of the same reference never measures against;
/// <paramref name="UnitBits"/> the storage width of one position (<see cref="RefModPlace.PositionBits"/>: 8 for a
/// character, 16 for a national character, 1 for a bit item, whose SR4 b) alignment proof guarantees that the
/// slice itself starts on a byte boundary).</summary>
public sealed record AddressRefMod(RefModSpec Spec, int? Positions, int UnitBits,
    OdoGroupPlace? CurrentExtent = null);

/// <summary>A bound §2023:8.4.3.13 program-address-identifier (<c>ADDRESS OF PROGRAM …</c>) as a pointer VALUE: the
/// program named by a compile-time <paramref name="NameLiteral"/> (literal-1, or program-prototype-name-1's
/// externalized name, §2023:8.4.3.13.4 GR2) or by the run-time content of <paramref name="NamePlace"/>
/// (identifier-1, GR1a). <paramref name="Prototype"/> is set exactly for the program-prototype-name-1 arm, which
/// GR3 makes a program-pointer restricted to that prototype. Produced by the one operand binder
/// (<c>AddressIdentifierBinder.BindProgramAddress</c>) for both surfaces that take it: the SET Format-9 sender and the
/// CALL argument.</summary>
public sealed record BoundProgramAddress(string? NameLiteral, Place? NamePlace, string? Prototype);

/// <summary>A bound §2023:8.4.3.12 function-address-identifier (<c>ADDRESS OF FUNCTION …</c>) as a pointer VALUE, the function twin of
/// <see cref="BoundProgramAddress"/>: the function named by a compile-time <paramref name="NameLiteral"/> (function-prototype-name-1's
/// externalized name, §2023:8.4.3.12.4 GR2, or a folded identifier-1) or by the run-time content of <paramref name="NamePlace"/>
/// (identifier-1, GR1a). <paramref name="Prototype"/> (the name as written) is set exactly for the function-prototype-name-1 arm, which
/// GR3 makes a function-pointer restricted to that prototype (<see cref="Restriction"/>). Produced by the one operand binder (<c>AddressIdentifierBinder.BindFunctionAddress</c>).</summary>
/// <param name="NameLiteral">The externalized function-name when it is known at compile time; null when
/// <paramref name="NamePlace"/> gives it.</param>
/// <param name="NamePlace">Identifier-1, whose content names the function each time the statement runs; null when
/// <paramref name="NameLiteral"/> is set.</param>
/// <param name="Prototype">Function-prototype-name-1 as the source writes it, null for the identifier-1 form.</param>
/// <param name="RenamedPrototypes">For the GR1 a form, the function-prototype-names in scope whose externalized name is another word, each
/// followed by that name: the content of identifier-1 is a function-prototype-name, and the function is located by the externalized
/// name the REPOSITORY gives it. Empty for a compile-time name, which is that name already.</param>
public sealed record BoundFunctionAddress(string? NameLiteral, Place? NamePlace, string? Prototype, IReadOnlyList<string> RenamedPrototypes)
{
    /// <summary>The prototype <see cref="Prototype"/> names; null for the identifier-1 arm and when its signature is not known.</summary>
    internal RestrictedPrototype? Restriction { get; init; }

    /// <summary>The identity of the signature of <see cref="Restriction"/>, as a function-pointer restricted to it has it
    /// (<see cref="DataItem.PointerRestrictionIdentity"/>); null with it.</summary>
    internal string? Signature { get; init; }
}

/// <summary>A bound address-identifier used as an ordinary operand, ISO §2023:8.4.3.1.2 identifier FORMAT 9, exactly
/// one of its three arms set: <paramref name="Data"/> (§2023:8.4.3.11, category data-pointer, §2023:8.4.3.11.4 GR1),
/// <paramref name="Program"/> (§2023:8.4.3.13, category program-pointer, §2023:8.4.3.13.4 GR1) or <paramref name="Function"/>
/// (§2023:8.4.3.12, category function-pointer, §2023:8.4.3.12.4 GR1). Each arm "creates a unique
/// data item of class pointer", which is why it is a <see cref="BoundOperand"/> of its own rather than a
/// <see cref="BoundFieldOperand"/>: the item has no storage of the program's, so there is no <see cref="Place"/>
/// to read or write, and §2023:8.4.3.11.3 SR5 / §2023:8.4.3.13.3 SR4 / §2023:8.4.3.12.3 SR3 forbid it as a receiving operand.
/// <para>Produced by the one binder of the rule (<c>AddressIdentifierBinder.BindAddressIdentifier</c>) for every surface that
/// takes the identifier as an operand: the relation condition (§2023:8.8.4.2.2 Format 3), the INVOKE argument
/// (§2023:14.9.23.3 SR9/SR19) and the CALL argument (§2023:14.9.4.3 SR3).</para></summary>
public sealed record BoundAddressOperand(BoundAddressOf? Data, BoundProgramAddress? Program, BoundFunctionAddress? Function = null) : BoundOperand
{
    /// <summary>The §2023:8.5.2.1 Table 2 category of the unique data item the identifier creates.</summary>
    public PicCategory Category => Data is not null ? PicCategory.Pointer
        : Program is not null ? PicCategory.ProgramPointer : PicCategory.FunctionPointer;

    /// <summary>Whether the identifier is <c>ADDRESS OF FUNCTION identifier-1</c>: the content of identifier-1 names the function
    /// (§2023:8.4.3.12.4 GR1 a), so its signature is known when the address is, and not when the statement is compiled.</summary>
    public bool LocatesFunctionAtRunTime => Function is { Prototype: null };

    /// <summary>The identifier as the source writes it, for a message about it; empty for an operand the compiler made.</summary>
    public string Written { get; init; } = "";

    /// <summary>The usage that describes an item of <see cref="Category"/>.</summary>
    public Usage Usage => Data is not null ? Usage.Pointer : Program is not null ? Usage.ProgramPointer : Usage.FunctionPointer;
}

/// <summary><c>SET program-pointer… TO {NULL | program-pointer}</c> (ISO §2023:14.9.39 Format 9; SR21, both sides
/// category program-pointer): a straight carrier copy, the data-pointer Format-7 twin.</summary>
public sealed record BoundSetProgramPointer(IReadOnlyList<Place> Targets, Place? Source, bool ToNull) : BoundStatement;

/// <summary><c>SET program-pointer… TO ENTRY {literal | identifier}</c> (ISO §2023:14.9.39 Format 9 with the
/// §2023:8.4.3.13 program-address-identifier sender): resolve the named outermost program through the run-unit
/// ProgramTable at statement time. Exactly one of <paramref name="NameLiteral"/> (the decoded literal) /
/// <paramref name="NamePlace"/> (a runtime name read, GR1a) is set. Not locatable → GR4: the targets take
/// NULL and EC-PROGRAM-NOT-FOUND is set to exist (the emitter's checking-gated block).</summary>
public sealed record BoundSetEntry(IReadOnlyList<Place> Targets, string? NameLiteral, Place? NamePlace) : BoundStatement;

/// <summary><c>SET function-pointer… TO {NULL | function-pointer}</c> (ISO §2023:14.9.39.2 Format 8; §2023:14.9.39.3 SR20,
/// both sides category function-pointer and the associated function-prototypes of the same signature, checked
/// at bind; §2023:14.9.39.4 GR14, "The address identified by identifier-13 is stored in each data item referenced by
/// identifier-12 in the order specified"): the Format-9 twin with GR14's run-time screen, as <see cref="BoundSetFunctionAddress"/>
/// has it: SR20 compares the prototypes of the two definitions, and the sender's CONTENT is storage that a program can write
/// through a based item, a redefinition or a group, so it can be neither NULL nor the address of a function.</summary>
public sealed record BoundSetFunctionPointer(IReadOnlyList<Place> Targets, Place? Source, bool ToNull) : BoundStatement
{
    /// <summary>Whether this is the compiler's own copy of a value it reads twice (<c>SendingValueTemp</c>), not a SET statement: no
    /// general rule of SET speaks of it, and a comparison of the pointer raises nothing.</summary>
    public bool IsInternalCopy { get; init; }

    /// <summary>Whether §2023:14.9.39.4 GR14 screens the sender's address: a SET whose sender is a function-pointer.</summary>
    public bool IsScreened => !ToNull && !IsInternalCopy;
}

/// <summary><c>SET message-tag TO {NULL | message-tag}</c> (ISO §2023:14.9.39.2 Format 17; SR35, "Data-name-4 and
/// data-name-5 shall be message-tag data items"): a straight carrier copy, the Format-9 twin over the
/// <c>MessageTag</c> struct. <paramref name="Target"/> is data-name-4, the receiver in both rules (the chosen
/// reading of GR40's "moved to data-name-5" and GR41's "the content of data-name-5", docs/conformance D-SET17);
/// <paramref name="Source"/> is data-name-5, null with <paramref name="ToNull"/> (the null content).</summary>
public sealed record BoundSetMessageTag(Place Target, Place? Source, bool ToNull) : BoundStatement;

/// <summary><c>SET function-pointer… TO ADDRESS OF FUNCTION {function-prototype-name-1 | identifier-1}</c>
/// (ISO §2023:14.9.39.2 Format 8 with the §2023:8.4.3.12 function-address-identifier sender): resolve the named function
/// through the run-unit ProgramTable at statement time (§2023:8.4.3.12.4 GR2, the externalized function-name).
/// <paramref name="Address"/> names the function. Not locatable → GR4: the targets take NULL
/// and EC-FUNCTION-NOT-FOUND is set to exist. A located function whose signature does not match
/// <paramref name="Signature"/> → §2023:14.9.39.4 GR14: EC-FUNCTION-PTR-INVALID, "no data items are changed,
/// and the execution of the SET statement is terminated".</summary>
/// <param name="Targets">The function-pointer items that receive the address, in the order written.</param>
/// <param name="Address">The function-address-identifier, located once for all the receivers.</param>
/// <param name="Signature">The identity of the signature of the receiving items' function-prototype, which the located function is
/// screened against. Every receiver carries the same one: SR20 requires it. Null when there is none to compare: the receiver is the
/// compiler's own temporary, or its prototype was refused where it was declared.</param>
public sealed record BoundSetFunctionAddress(IReadOnlyList<Place> Targets, BoundFunctionAddress Address, string? Signature) : BoundStatement;

/// <summary><c>SET pointer… {UP|DOWN} BY integer</c> (ISO §2023:14.9.39 Format 10; 2002+): the address moves by
/// bytes (GR20, character positions in this model); NULL → EC-DATA-PTR-NULL at runtime (GR18).</summary>
public sealed record BoundSetPointerUpDown(IReadOnlyList<Place> Targets, BoundExpr Amount, bool Down) : BoundStatement;

/// <summary><c>ALLOCATE</c> (ISO §2023:14.9.3): form 1, <paramref name="Chars"/> characters (GR1 rounds a
/// fractional request UP; GR2 ≤0 ⇒ NULL, no EC) RETURNING <paramref name="Returning"/> (SR2, required with
/// CHARACTERS); form 2, storage sized for the BASED <paramref name="Based"/> (GR3), its implicit pointer set
/// (GR4a) and <paramref name="Returning"/> also set when present (GR4b). <paramref name="Initialized"/>: GR6
/// binary-zero fill (form 1) / the GR7 INITIALIZE lowering (form 2).</summary>
public sealed record BoundAllocate(
    DataItem? Based, BoundExpr? Chars, bool Initialized, Place? Returning) : BoundStatement
{
    /// <summary>The based item data-name-1 as the statement wrote it: the operand it explicitly references (X3.23-1985 USE FOR DEBUGGING general
    /// rule 5). The emitter allocates from <see cref="Based"/>; this place is read only by the debug reference walk.</summary>
    public Place? Written { get; init; }
}

/// <summary><c>FREE pointer…</c> (ISO §2023:14.9.15): per-operand left to right (GR2); each operand runs the GR1
/// three-way (release-and-null / NULL no-op / EC-STORAGE-NOT-ALLOC nonfatal, reported through the
/// TurnState-gated status block).</summary>
public sealed record BoundFree(IReadOnlyList<Place> Operands) : BoundStatement;
