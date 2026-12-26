// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary><c>SET {{ condition-name-1 } … TO { TRUE | FALSE }} …</c> (ISO §2023:14.9.39 Format 4) — each names a
/// level-88 whose selected VALUE literal is stored into its (already-resolved) parent place.
/// <para><paramref name="ToTrue"/> selects WHICH literal §2023:14.9.39.4 places there, and nothing else: GR6 takes
/// "<i>the literal in the VALUE clause</i>" (the FIRST, when the clause writes several) and GR7 "<i>the literal
/// in the FALSE phrase of the VALUE clause</i>" (§2023:13.18.63.4 GR20's literal-4), both "<i>according to the rules
/// for the VALUE clause</i>" with the same group-length and zero-length provisos. One node, one store path,
/// which is also why the FALSE arm exists at all.</para>
/// <para>⛔ <c>ToTrue</c> IS PER STORE, NOT PER STATEMENT. §2023:14.9.39.2 Format 4 prints an OUTER
/// repetition around the whole <c>{ condition-name-1 } … TO { TRUE | FALSE }</c> unit, so one statement may
/// carry several groups and they need not agree; §2023:14.9.39.4 GR8 — "<i>If multiple condition-names are
/// specified, the results are the same as if a separate SET statement had been written for each
/// condition-name-1</i>" — is what lets the groups flatten into ONE ordered list here instead of a node per
/// group.</para></summary>
public sealed record BoundSetConditions(
    IReadOnlyList<(Place Parent, Condition88 Condition, bool ToTrue)> Sets) : BoundStatement, IBoundImplicitOperands
{
    /// <summary>The conditional variables: the statement names a condition-name, and its store into the variable is the statement's meaning, not an
    /// explicit reference to it (§1985:IV.4.4.1: an explicit reference is "the name of the referenced item … written in a Procedure Division statement";
    /// X3.23-1985 USE FOR DEBUGGING general rules 5 and 6).</summary>
    IEnumerable<object> IBoundImplicitOperands.ImplicitOperands => Sets.Select(set => set.Parent);
}

/// <summary><c>SET receivers… TO value</c> (ISO §2023:14.9.39 Format 1): the sender (an occurrence number — in the
/// §2023:3.5 model an index IS its 1-based occurrence number) is determined ONCE (GR2), then stored per receiver kind.</summary>
/// <param name="Targets">The receiving operands, in the order written.</param>
/// <param name="Value">The sending operand.</param>
/// <param name="ValueIsArithmeticExpression">Whether the sender is arithmetic-expression-1 (§2002:14.8.35.3 GR2a.1), as opposed to
/// index-name-2 or identifier-2 whose content §2002:14.8.35.3 GR2a.2/GR2a.3 places in the index unchanged: only the first is
/// "a subscript" tested against the table (<see cref="WiseOwl.Cobol.Runtime.DialectBehavior.SetIndexOutsideTableStored"/>).</param>
public sealed record BoundSetTo(IReadOnlyList<BoundSetTarget> Targets, BoundExpr Value, bool ValueIsArithmeticExpression) : BoundStatement;

/// <summary><c>SET index-name… {UP|DOWN} BY amount</c> (ISO §2023:14.9.39 Format 2): the amount is determined ONCE
/// (GR3), then each index is incremented/decremented by it (GR4).</summary>
public sealed record BoundSetUpDown(IReadOnlyList<BoundSetTarget> Targets, BoundExpr Amount, bool Down) : BoundStatement;

/// <summary>How SET Format 14 changes a dynamic table's current capacity (ISO §2023:13.18.38 Format 4 / §2023:14.9.39.4 GR29;
/// data-model D9).</summary>
public enum SetCapacityKind { To, UpBy, DownBy }

/// <summary>THE ONE spelling of a Format-14 capacity phrase (§2023:14.9.39.2 Format 14), shared by the binder's
/// receiver diagnostics and by the emitter's GR29 exception detail — the two had a private copy each.</summary>
public static class SetCapacityKinds
{
    /// <inheritdoc cref="SetCapacityKinds"/>
    public static string Text(SetCapacityKind kind) =>
        kind switch { SetCapacityKind.To => "TO", SetCapacityKind.UpBy => "UP BY", _ => "DOWN BY" };
}

/// <summary><c>SET dynamic-capacity-register {TO | UP BY | DOWN BY} amount</c> (ISO §2023:14.9.39 SET Format 14; the
/// COBOL-2014 OCCURS DYNAMIC feature, data-model D9). The register is a VIEW over its owning table, so the emitter
/// calls the table's <c>SetCapacity</c>/<c>CapacityUpBy</c>/<c>CapacityDownBy</c> (via <paramref name="Table"/>, the
/// whole-table access path) — raising or lowering the current capacity, seeding new occurrences (§2023:8.5.1.9.5), clamped
/// to the minimum, and raising EC-FLOW-SEARCH if a SEARCH of that same table is active (GR31).</summary>
public sealed record BoundSetCapacity(AccessPath Table, BoundExpr Amount, SetCapacityKind Kind) : BoundStatement;

/// <summary>SET [SIZE OF] data-name TO n (ISO §2023:14.9.39 Format 16, COBOL-2023): set the current length of the
/// dynamic-length elementary item at <paramref name="Target"/> to <paramref name="Amount"/> characters. Growing
/// space-fills the added positions (GR39); shrinking drops the trailing ones; a value above <paramref name="Limit"/>
/// (the LIMIT character count, −1 = unbounded) clamps, a negative value yields 0 (GR37/GR38). The clamp/negative
/// legs also raise the nonfatal EC-STORAGE-NOT-AVAIL — through the runtime's ambient
/// (EC-STORAGE-NOT-AVAIL → StorageNotAvailChecking) pair, which the statement's own EC wrapper arms, so the raise
/// runs the §2023:14.6.13.1.4 #3 declarative selection like every other ambient-gated condition. (The node carries no bind-time
/// <c>CheckStorage</c> bool: a second enablement mechanism would keep the raise outside the selection.) A
/// self-identifying node — the VersionConformancePass bound-tree arm gates it (SetDynLengthSize2023) for both the
/// explicit SIZE OF form and the bare re-routed form.</summary>
public sealed record BoundSetSize(Place Target, BoundExpr Amount, int MaxSize) : BoundStatement;

/// <summary>One receiving operand of a Format-15 SET, with the content computed FOR IT (ISO §2023:14.9.39.4 GR32–GR36
/// each say "the content of identifier-14 is set …", and every value they name is a property of that receiver's own
/// data description — so a statement with several receivers stores a DIFFERENT value into each).</summary>
/// <param name="Target">One occurrence of identifier-14.</param>
/// <param name="Store">The implicit elementary MOVE that deposits GR32/GR36's extreme of <paramref name="Target"/>'s
/// own description (already carrying its sign, GR32 c / GR36 c) into it — the ONE store path, so conversion,
/// truncation and an unsigned receiver's sign drop are the ordinary store rules and not a second copy of them.
/// ⛔ BUILT AT BIND TIME like every other <see cref="BoundMove"/>: a move constructed in the
/// emitter is downstream of the storage facts codegen itself consumes. Null exactly when <paramref name="IeeeBits"/>
/// is set.</param>
/// <param name="IeeeBits">The canonical encoding GR33/GR34/GR35 name, in the receiver's own ISO/IEC 60559:2020 basic interchange
/// format (binary32 or binary64, by the receiver's description): an infinity, a quiet NaN or a signaling NaN, with the SIGN phrase's
/// sign applied ("otherwise the sign is positive"). None of the three can be spelled by any COBOL numeric literal, so this arm writes
/// the receiver's carrier directly instead of routing through a numeric store; §2023:14.9.39.3 SR32 has already confined that carrier to a
/// standard floating-point usage. ⛔ The bound node states the FACT the standard requires, and the binder computes it from the
/// receiver's description (<c>IeeeSpecials.Bits</c>, DOC-A.1-176), so a code generator reads the bits and never the binding rule.
/// How to spell them is the code generator's question (<c>CobolFloat.FromBinary32Bits</c> / <c>FromBinary64Bits</c>). Null exactly when <paramref name="Store"/> is set.</param>
public sealed record SetContentStore(Place Target, BoundMove? Store, ulong? IeeeBits = null);

/// <summary><c>SET CONTENT OF identifier-14 … TO { FARTHEST-FROM-ZERO | NEAREST-TO-ZERO } [IN-ARITHMETIC-RANGE]
/// [SIGN …]</c> / <c>… TO { FLOAT-INFINITY | FLOAT-NOT-A-NUMBER | FLOAT-NOT-A-NUMBER-SIGNALING } [SIGN …]</c>
/// (ISO §2023:14.9.39.2 Format 15, numeric-content; COBOL-2014). Every value is a compile-time property
/// of the receiver's data description and the arithmetic mode, so the whole statement resolves at BIND time to one
/// store per receiver; a self-identifying node whose edition gate fires on RECOGNITION in the ConformanceWalk
/// (set-numeric-content-2014), not here.</summary>
public sealed record BoundSetContent(IReadOnlyList<SetContentStore> Stores) : BoundStatement;

/// <summary>What a <c>SET LOCALE … TO</c> operand names (ISO §2023:14.9.39.2 format 11's TO brace).</summary>
public enum LocaleSetSource
{
    /// <summary><c>locale-name-1</c> — a SPECIAL-NAMES LOCALE clause's name (§2023:14.9.39.3 SR26; GR23a / GR22).</summary>
    LocaleName,
    /// <summary><c>identifier-10</c> — a data-pointer holding a saved locale (SR27; GR21 / GR23a / GR22).</summary>
    SavedPointer,
    /// <summary><c>USER-DEFAULT</c> (GR23b).</summary>
    UserDefault,
    /// <summary><c>SYSTEM-DEFAULT</c> (GR23c).</summary>
    SystemDefault,
}

/// <summary><c>SET LOCALE {category… | USER-DEFAULT} TO {identifier-10 | locale-name-1 | USER-DEFAULT | SYSTEM-DEFAULT}</c>
/// (ISO §2023:14.9.39 Format 11, set-locale): <paramref name="SetsUserDefault"/> for the USER-DEFAULT-first
/// form (§2023:14.9.39.4 GR22 — the user default is set; SR25 — then the source is a locale-name or a pointer), else the
/// categories to switch (<paramref name="Categories"/> — a SET, per the format's choice indicators; GR23 — taken from the
/// source, GR25 — until another SET names them). Exactly one of <paramref name="Locale"/> (LocaleName) /
/// <paramref name="SavedPointer"/> (SavedPointer) is set; the defaults carry neither. GR24 (EC-LOCALE-MISSING) and GR21
/// (EC-LOCALE-INVALID-PTR) are runtime outcomes of <c>LocaleState</c>.</summary>
public sealed record BoundSetLocale(LocaleCategorySet Categories, bool SetsUserDefault, LocaleSetSource Source,
    LocaleSymbol? Locale, Place? SavedPointer) : BoundStatement;

/// <summary><c>SET identifier-11 TO LOCALE {LC_ALL | USER-DEFAULT}</c> (ISO §2023:14.9.39 Format 12, save-locale): the current locale (GR26) or the user default (GR27, <paramref name="UserDefault"/>) is saved and a reference to
/// it — a <c>SavedLocalePointer</c> handle (DETERMINATION L4) — is placed into the data-pointer (SR28).</summary>
public sealed record BoundSaveLocale(Place Target, bool UserDefault) : BoundStatement;
