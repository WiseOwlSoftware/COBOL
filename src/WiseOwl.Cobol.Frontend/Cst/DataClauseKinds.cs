// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Frontend.Cst;

using Core = CobolParserCore;

/// <summary>The grammar-alternative → <see cref="DataClauseKind"/> map, and the §2023:13.16.3 permitted-set constants
/// derived from it. One declaration: the clause extension <c>Kind</c> (<see cref="DataDescriptionCst"/>) reads it and
/// <c>DataClauseKindDriftTests</c> checks it against the generated parser, so there is no second copy to drift.</summary>
public static class DataClauseKinds
{
    /// <summary>Every alternative of the <c>dataDescriptionClause</c> grammar rule, by the context type ANTLR
    /// generates for it. A <see cref="FrozenDictionary{TKey,TValue}"/> rather than a type-pattern <c>switch</c>
    /// because it must be enumerable: the drift test compares its key set against the generated context's
    /// sub-rule accessors, which a switch body cannot expose. Data-division binding walks a handful of clauses
    /// per entry, so the lookup is not on any hot path.</summary>
    public static readonly FrozenDictionary<Type, DataClauseKind> ByContextType =
        new Dictionary<Type, DataClauseKind>
        {
            [typeof(Core.PictureClauseContext)] = DataClauseKind.Picture,
            [typeof(Core.UsageClauseContext)] = DataClauseKind.Usage,
            [typeof(Core.OccursClauseContext)] = DataClauseKind.Occurs,
            [typeof(Core.RedefinesClauseContext)] = DataClauseKind.Redefines,
            [typeof(Core.ValueClauseContext)] = DataClauseKind.Value,
            [typeof(Core.SignClauseContext)] = DataClauseKind.Sign,
            [typeof(Core.SyncClauseContext)] = DataClauseKind.Synchronized,
            [typeof(Core.JustifiedClauseContext)] = DataClauseKind.Justified,
            [typeof(Core.BlankWhenZeroClauseContext)] = DataClauseKind.BlankWhenZero,
            [typeof(Core.AlignedClauseContext)] = DataClauseKind.Aligned,
            [typeof(Core.ConstantRecordClauseContext)] = DataClauseKind.ConstantRecord,
            [typeof(Core.PropertyClauseContext)] = DataClauseKind.Property,
            [typeof(Core.ExternalClauseContext)] = DataClauseKind.External,
            [typeof(Core.GlobalClauseContext)] = DataClauseKind.Global,
            [typeof(Core.TypeClauseContext)] = DataClauseKind.Type,
            [typeof(Core.TypedefClauseContext)] = DataClauseKind.Typedef,
            [typeof(Core.SameAsClauseContext)] = DataClauseKind.SameAs,
            [typeof(Core.BasedClauseContext)] = DataClauseKind.Based,
            [typeof(Core.AnyLengthClauseContext)] = DataClauseKind.AnyLength,
            [typeof(Core.DynamicLengthClauseContext)] = DataClauseKind.DynamicLength,
            [typeof(Core.GroupUsageClauseContext)] = DataClauseKind.GroupUsage,
            [typeof(Core.SelectWhenClauseContext)] = DataClauseKind.SelectWhen,
            [typeof(Core.ValidationClauseContext)] = DataClauseKind.Validation,
            [typeof(Core.UnrecognizedDataClauseContext)] = DataClauseKind.Unrecognized,
        }.ToFrozenDictionary();

    /// <summary>The clause words as the standard spells them, for a diagnostic that must name the offending
    /// clause rather than say "some other clause". Keyed by the single bit; <see cref="Name"/> is the accessor.</summary>
    private static readonly (DataClauseKind Bit, string Word)[] Words =
    [
        (DataClauseKind.Picture, "PICTURE"),
        (DataClauseKind.Usage, "USAGE"),
        (DataClauseKind.Occurs, "OCCURS"),
        (DataClauseKind.Redefines, "REDEFINES"),
        (DataClauseKind.Value, "VALUE"),
        (DataClauseKind.Sign, "SIGN"),
        (DataClauseKind.Synchronized, "SYNCHRONIZED"),
        (DataClauseKind.Justified, "JUSTIFIED"),
        (DataClauseKind.BlankWhenZero, "BLANK WHEN ZERO"),
        (DataClauseKind.Aligned, "ALIGNED"),
        (DataClauseKind.ConstantRecord, "CONSTANT RECORD"),
        (DataClauseKind.Property, "PROPERTY"),
        (DataClauseKind.External, "EXTERNAL"),
        (DataClauseKind.Global, "GLOBAL"),
        (DataClauseKind.Type, "TYPE"),
        (DataClauseKind.Typedef, "TYPEDEF"),
        (DataClauseKind.SameAs, "SAME AS"),
        (DataClauseKind.Based, "BASED"),
        (DataClauseKind.AnyLength, "ANY LENGTH"),
        (DataClauseKind.DynamicLength, "DYNAMIC LENGTH"),
        (DataClauseKind.GroupUsage, "GROUP-USAGE"),
        (DataClauseKind.SelectWhen, "SELECT WHEN"),
        (DataClauseKind.Validation, "a validation clause"),
        (DataClauseKind.Unrecognized, "an unrecognized word"),
    ];

    /// <summary>The clause words present in <paramref name="set"/>, comma-separated in §2023:13.16.2 format order:
    /// the operand of "…shall not be specified…" made concrete. Empty string for <see cref="DataClauseKind.None"/>.</summary>
    public static string Name(DataClauseKind set)
    {
        var sb = new System.Text.StringBuilder();
        foreach (var (bit, word) in Words)
            if ((set & bit) != 0)
            {
                if (sb.Length > 0) sb.Append(", ");
                sb.Append(word);
            }
        return sb.ToString();
    }

    // ── The §2023:13.16.3 permitted / excluded sets, one constant per rule ──────────────────────────────────────
    // Each is transcribed from the rule's own sentence; level-number and entry-name are always permitted and
    // carry no bit. `Unrecognized` is in no permitted set: an unrecognized word is never a permitted co-clause,
    // so an entry carrying one draws its own COBOL1941 and does not silently satisfy a permitted-set rule.

    /// <summary>§2023:13.16.3 SR12: "The SAME AS clause shall not be specified in the same data description entry
    /// with any clauses except CONSTANT RECORD, entry-name, EXTERNAL, GLOBAL, level-number, and OCCURS."
    /// Co-permitted clauses only: the SAME AS bit itself is the subject and is OR-ed in at the check site.</summary>
    public const DataClauseKind SameAsCoPermitted =
        DataClauseKind.ConstantRecord | DataClauseKind.External
        | DataClauseKind.Global | DataClauseKind.Occurs;

    /// <summary>§2023:13.16.3 SR14: "The TYPE clause shall not be specified in the same data description entry with
    /// any clauses except BASED, CLASS, CONSTANT RECORD, DEFAULT, DESTINATION, entry-name, EXTERNAL, GLOBAL,
    /// INVALID, level-number, OCCURS, PRESENT WHEN, PROPERTY, TYPEDEF, VALIDATE-STATUS, VALUE, and VARYING."
    /// <para>CLASS, DEFAULT, DESTINATION, INVALID, PRESENT WHEN, VALIDATE-STATUS and VARYING are exactly the
    /// seven clauses §2023:13.16.2's <c>validation-clauses</c> meta-term names, so they arrive here as the single
    /// <see cref="DataClauseKind.Validation"/> bit, the same way SR13 ¶1 reads them.</para>
    /// <para>Co-permitted clauses only: the TYPE bit itself is the subject and is OR-ed in at the check site. This is
    /// SR12's twin, and the pair is the warrant for <c>DescriptionCopier</c>'s receiver-wins
    /// copy (the source's description is given only where the receiver has none): the subject of either clause can
    /// own none of the clauses that copy carries. Without SR14 a TYPE subject's own illegal PICTURE / USAGE /
    /// REDEFINES would silently discard the type's declared description: a wrong answer, not mere acceptance.</para></summary>
    public const DataClauseKind TypeCoPermitted =
        DataClauseKind.Based | DataClauseKind.ConstantRecord | DataClauseKind.External
        | DataClauseKind.Global | DataClauseKind.Occurs | DataClauseKind.Property
        | DataClauseKind.Typedef | DataClauseKind.Validation | DataClauseKind.Value;

    /// <summary>The clauses that give an entry its role rather than its description: TYPEDEF makes it a type
    /// declaration (§2023:13.18.58), BASED a storage template (§2023:13.18.5), PROPERTY an object property (§2023:13.18.42). They are
    /// the clauses a reference to the entry depends on (<c>TYPE x</c> needs the TYPEDEF, <c>ALLOCATE x</c> and
    /// <c>SET ADDRESS OF x</c> the BASED), so the recovery from a §2023:13.16.3 SR12 / SR14 refusal keeps them even where the
    /// rule names them as refused: dropping one would cascade a new false diagnostic onto every reference to the entry.
    /// The recovery drops the description clauses, which are what the referenced description replaces.</summary>
    public const DataClauseKind EntryRoleClauses =
        DataClauseKind.Typedef | DataClauseKind.Based | DataClauseKind.Property;

    /// <summary>§2023:13.16.3 SR13 ¶1: "The ANY LENGTH, BASED, BLANK WHEN ZERO, DYNAMIC LENGTH, select-when,
    /// SYNCHRONIZED, and TYPEDEF clauses and validation-clauses shall not be specified in the same data
    /// description entry with the CONSTANT RECORD clause…"</summary>
    public const DataClauseKind ConstantRecordExcluded =
        DataClauseKind.AnyLength | DataClauseKind.Based | DataClauseKind.BlankWhenZero
        | DataClauseKind.DynamicLength | DataClauseKind.SelectWhen | DataClauseKind.Synchronized
        | DataClauseKind.Typedef | DataClauseKind.Validation;

    /// <summary>§2023:13.16.3 SR17: "If the ANY LENGTH clause is specified, the only other clauses permitted are
    /// level-number, entry-name, PICTURE, USAGE, and VALUE." SR18 says the same of DYNAMIC LENGTH, so one
    /// constant serves both rules: they are the same set, and writing it twice would let the two drift apart.
    /// <para>Co-permitted clauses only, so neither length clause is in it: the subject's own bit is OR-ed in at the check
    /// site, which is exactly what makes <c>ANY LENGTH DYNAMIC LENGTH</c> on one entry a violation of both rules
    /// rather than of neither.</para>
    /// <para>COBOL-2002's ANY LENGTH list has no VALUE (§2002:13.14.2 SR16): the binder removes it there
    /// (<c>LengthClauseRules.AnyLengthCoPermitted</c>, through <c>DialectBehavior.AnyLengthAdmitsValue</c>). DYNAMIC LENGTH begins in
    /// 2014, where its list is this one.</para></summary>
    public const DataClauseKind LengthClauseCoPermitted =
        DataClauseKind.Picture | DataClauseKind.Usage | DataClauseKind.Value;
}
