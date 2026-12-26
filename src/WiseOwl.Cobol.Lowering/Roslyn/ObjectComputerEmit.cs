// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Globalization;
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// THE renderer of the OBJECT-COMPUTER-derived members of a runtime-module TYPE (ISO/IEC 1989:2023 §2023:12.3.6 — the
/// PROGRAM COLLATING SEQUENCE and the CHARACTER CLASSIFICATION): the program emitter
/// calls it for a program class, the OO emitter for an instance class AND a factory class — ONE place, so a clause
/// that the configuration of a CLASS-ID carries (§2023:11.3 — its ENVIRONMENT DIVISION applies to its methods) is
/// declared wherever the renderers reference it: a class with either clause would otherwise be a Roslyn CS0103 on
/// emitted code if only the program class declared <c>__COLLATE</c> / <c>__CLASSIFY</c>.
/// <para>The collating carriers are per-TYPE constants (<c>__COLLATE</c> / <c>__COLLATE_NAT</c>). The
/// classification is per ACTIVATION (§2023:12.3.6.4 GR8 "effective with the initial state of the runtime modules";
/// §2023:14.6.6 GR2 "on activation of a runtime element"): a PROGRAM carries it in a field assigned by its
/// <c>__Activate</c> prologue (a RECURSIVE program and every function get a fresh instance per activation —
/// ProgramTable — so the field IS per activation); a METHOD, which is re-entered on the SAME object, carries it in
/// a LOCAL declared at the top of its body (<see cref="ClassificationLocal"/>) — each invocation resolves its own,
/// and an inner invocation's resolution never leaks into the outer's.</para>
/// </summary>
internal static class ObjectComputerEmit
{
    /// <summary>⛔ THE ONE SPELLING of the type's ALPHANUMERIC program collating carrier field (ISO §2023:12.3.6):
    /// <see cref="Members"/> declares it and every renderer that passes the program collating sequence names it through this
    /// constant, so the declaration and its readers cannot drift apart (a rename of one alone was a CS0103 in every program with a
    /// non-native PROGRAM COLLATING SEQUENCE).</summary>
    public const string ProgramCollation = "__COLLATE";

    /// <summary>The NATIONAL twin of <see cref="ProgramCollation"/> (ISO §2023:12.3.6.4 GR9/GR11).</summary>
    public const string NationalProgramCollation = "__COLLATE_NAT";

    /// <summary>The per-type members: the collating carriers and, for a program type, the <c>__CLASSIFY</c> field, as member nodes in declaration order (kb/Work
    /// PB6902: the program class's and the OO emitter's text both take them where they stand). Stamped with the program shell, which owns this renderer.</summary>
    public static ImmutableArray<EmitMember> Members(EmitBuilder b, DataBindResult data, bool classificationField)
    {
        using var shell = b.Family(EmitFamily.ProgramShell);
        var members = ImmutableArray.CreateBuilder<EmitMember>();
        if (data.Configuration.Collating is { } collate)
            // The NON-native alphanumeric program collating sequence (ISO §2023:12.3.6) as the type's ONE CobolCollation
            // carrier: an AlphanumericCollation for a literal phrase (positions + the §2023:15.15.4 RV2
            // representative array + NextFree + the GR8/GR9 extremes) or a LocaleCollation for the LOCALE
            // phrase; every comparison consumer, MAX/MIN, CHAR/ORD take the object.
            members.Add(Carrier(b, ProgramCollation, CollationEmit.Node(b, collate.Table, collate.Locale, collate.IsNational), null));
        if (classificationField && data.Configuration.Classification is not null)
            // The OBJECT-COMPUTER CHARACTER CLASSIFICATION in effect for this runtime module (ISO §2023:12.3.6.4 GR5–GR8):
            // resolved at EVERY activation (GR8; §2023:14.6.6 GR2), in __Activate's prologue, so the word
            // LOCALE binds the locale current when the program is entered. Read by UPPER-CASE / LOWER-CASE without a
            // LOCALE phrase and by the ALPHABETIC class tests.
            members.Add(b.Stamp(new FieldDecl("__CLASSIFY", RuntimeRefs.Types.CharacterClassification, Nullability.Oblivious, false, false, Visibility.Private, [],
                b.Load(b.FieldAt(null, RuntimeRefs.CharacterClassification.None)))) with { Comments = [Note(b, "CHARACTER CLASSIFICATION (ISO §2023:12.3.6) — resolved at activation")] });
        if (data.Configuration.NationalCollating is { } nat)
            // The NON-native NATIONAL program collating sequence (ISO §2023:12.3.6.4 GR9/GR11): a SPARSE NationalCollation
            // for an ALPHABET … FOR NATIONAL literal phrase (the runtime computes every unspecified character's
            // §2023:12.3.7.4 GR7 1.3 position arithmetically) or a LocaleCollation.
            members.Add(Carrier(b, NationalProgramCollation, CollationEmit.Node(b, nat.Table, nat.Locale, nat.IsNational), null));
        // The collating sequences NAMED by a THROUGH range's `IN alphabet-name-1` phrase (ISO §2023:14.7.8 GR2 —
        // EVALUATE's range-expression and the VALUE clause's condition-name list). One carrier per named alphabet
        // per type, so the range test itself is a field read rather than a per-evaluation table allocation; the
        // registry already collapsed an alphabet that IS the program collating sequence onto __COLLATE.
        foreach (var c in data.RangeCollations.Where(c => c.Declare))
            members.Add(Carrier(b, RangeCollationField(c.Id)!, CollationEmit.Node(b, c.Table, c.Locale, c.National),
                $"ALPHABET {c.Id.Name} — a THROUGH range's IN phrase (ISO §2023:14.7.8 GR2)"));
        return members.ToImmutable();
    }

    /// <summary>A type's <c>private static readonly CobolCollation</c> carrier field, initialized with the carrier <paramref name="carrier"/> constructs.</summary>
    private static EmitMember Carrier(EmitBuilder b, string name, EmitExpr carrier, string? note)
    {
        var field = b.Stamp(new FieldDecl(name, RuntimeRefs.Types.CobolCollation, Nullability.Oblivious, IsStatic: true, IsReadOnly: true, Visibility.Private, [],
            b.Convert(carrier, RuntimeRefs.Types.CobolCollation, ConversionKind.Reference, isImplicit: true)));
        return note is null ? field : field with { Comments = [Note(b, note)] };
    }

    private static Comment Note(EmitBuilder b, string text) => b.Stamp(new Comment(text, CommentPlacement.EndOfLine));

    /// <summary>⛔ THE ONE SPELLING of a THROUGH range carrier's field in the type of the unit that made it (ISO §2023:14.7.8 GR2):
    /// that unit's <c>__COLLATE</c> / <c>__COLLATE_NAT</c> when the alphabet IS its program collating sequence, a field of its own named by
    /// its ordinal, or null for the native order, whose two-argument comparison IS the sequence. The declaration above and the range
    /// reader (<c>RangeCollationFields</c>) both spell it here.</summary>
    public static string? RangeCollationField(RangeCollationId id) => id.Sequence switch
    {
        RangeCollationSequence.Native => null,
        RangeCollationSequence.ProgramCollating => ProgramCollation,
        RangeCollationSequence.NationalProgramCollating => NationalProgramCollation,
        RangeCollationSequence.Own => $"{ProgramCollation}_R{id.Ordinal}",
        _ => throw new InvalidOperationException($"range collation '{id.Name}': no spelling for {id.Sequence}"),
    };

    /// <summary>Each range-collation carrier <paramref name="data"/>'s unit made, as its identity and its field's spelling
    /// (<see cref="RangeCollationField"/>), in the order the carriers were made: what the range reader
    /// (<c>RangeCollationFields</c>) indexes, so the reader names the identities alone and never the carrier, which only the
    /// declaration above reads.</summary>
    public static IEnumerable<(RangeCollationId Id, string? Field)> RangeCollationFieldsOf(DataBindResult data)
        => data.RangeCollations.Select(c => (c.Id, RangeCollationField(c.Id)));

    /// <summary>The activation-time resolution of a classification (§2023:12.3.6.4 GR5 a–j; GR8; §2023:14.6.6 GR2): <c>CharacterClassification.Resolve</c> of its two locale phrases.</summary>
    public static EmitExpr ClassificationResolve(EmitBuilder b, ClassificationSpec cls)
    {
        EmitExpr Kind(LocalePhrase? p) => b.Constant(RuntimeRefs.Types.LocalePhraseKind, (int)(p?.Kind ?? LocalePhraseKind.None));
        EmitExpr Tag(LocalePhrase? p) => b.Constant(new PrimitiveType(Primitive.String), p?.Tag);
        return b.Call(RuntimeRefs.CharacterClassification.Resolve, null, Kind(cls.Alphanumeric), Tag(cls.Alphanumeric), Kind(cls.National), Tag(cls.National));
    }

    /// <summary>The program prologue statement — assigns the program class <paramref name="self"/>'s <c>__CLASSIFY</c> field the resolution of
    /// <paramref name="cls"/> (<see cref="ClassificationResolve"/>).</summary>
    public static EmitStmt ClassificationPrologue(EmitBuilder b, ModuleType self, ClassificationSpec cls)
    {
        var field = b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, ClassificationField, RuntimeRefs.Types.CharacterClassification, false));
        return b.Commented(b.Do(b.Store(field, ClassificationResolve(b, cls))), "CHARACTER CLASSIFICATION (ISO §2023:12.3.6.4 GR5; §2023:14.6.6 GR2)");
    }

    /// <summary>The type's classification field (<see cref="Members"/> declares it; a method declares a local of the same name, <see cref="ClassificationLocal"/>).</summary>
    private const string ClassificationField = "__CLASSIFY";

    /// <summary>The identity of the method-body classification local (<see cref="ClassificationLocal"/>), which <see cref="Classification"/> asks the place tree for.</summary>
    private static readonly CSharpLocal ClassificationLocalIdentity = new(ClassificationField);

    /// <summary>The method-body local — a method is re-entered on the same object, so its classification is an activation LOCAL the method's dispatch local function captures,
    /// declared to <paramref name="tree"/>'s places so every selector of the method reads it (<see cref="Classification"/>).</summary>
    public static EmitStmt ClassificationLocal(TreeEmission tree, ClassificationSpec cls)
    {
        var b = tree.Builder;
        var local = b.NewLocal(ClassificationField, RuntimeRefs.Types.CharacterClassification);
        tree.Places.Declare(ClassificationLocalIdentity, local);
        return b.Commented(b.LocalDecl(local, ClassificationResolve(b, cls)),
            "CHARACTER CLASSIFICATION of the class (ISO §2023:12.3.6.4 GR5; §2023:14.6.6 GR2 — per method activation)");
    }

    /// <summary>⛔ THE ONE SELECTOR of which character classification governs an operand, <c>__CLASSIFY.For(national)</c>, for BOTH consumers ISO §2023:12.3.6.4 GR7 names:
    /// a) "the uppercase and lowercase mappings of characters for the UPPER-CASE and LOWER-CASE intrinsic functions" (and the ANYCASE matchers, whose "LOWER-CASE function
    /// without the LOCALE argument" fold takes the classification by §2023:15.57.4 RV3) and b) "the classification of characters for class tests ALPHABETIC, ALPHABETIC-LOWER,
    /// ALPHABETIC-UPPER". GR5 a)–e) establish the initial ALPHANUMERIC classification and f)–j) the initial NATIONAL one, so the operand's class chooses between them — asked of
    /// the class face of THE ONE operand-category reader (<see cref="CollatingSelection.OperandCategory"/>), never a raw <c>Pic</c>: a numeric-edited item of usage national is class national (§2023:8.5.2.1 Table 2), a national GROUP is category national (§2023:13.18.29.4 GR2b),
    /// a ref-modified national item keeps class national (§2023:8.4.3.3.4 GR6), and a national function result carries its own category. The receiver is the method's own local
    /// in an object's method (<see cref="ClassificationLocal"/>), the program class's field otherwise. <paramref name="b"/> is the builder of the caller's family.</summary>
    public static EmitExpr Classification(EmitBuilder b, TreeEmission tree, WiseOwl.Cobol.Compiler.Binding.Bound.BoundOperand op)
    {
        EmitExpr classification = tree.Places.TryLocal(ClassificationLocalIdentity, out var local)
            ? b.Load(b.LocalAt(local))
            : b.Load(b.FieldAt(b.Load(b.ThisAt(tree.Self)), new FieldRef(tree.Self, ClassificationField, RuntimeRefs.Types.CharacterClassification, false)));
        return b.Call(RuntimeRefs.CharacterClassification.For, classification,
            b.Constant(new PrimitiveType(Primitive.Boolean), CollatingSelection.OperandCategory(op) is PicCategory.National));
    }

    /// <summary>The unit's program collating sequence carrier (§2023:12.3.6.4 GR11), <see cref="ProgramCollation"/>, or its national twin <see cref="NationalProgramCollation"/>
    /// (GR9): the static field <see cref="Members"/> declares in the unit's own type. <paramref name="b"/> is the builder of the caller's family.</summary>
    public static EmitExpr CollationCarrier(EmitBuilder b, TreeEmission tree, bool national) =>
        b.Load(b.FieldAt(null, new FieldRef(tree.Self, national ? NationalProgramCollation : ProgramCollation, RuntimeRefs.Types.CobolCollation, true)));

    /// <summary>⛔ THE ONE COLLATION ARGUMENT of a statement or a key whose collating sequence the binder resolved to <paramref name="def"/>: null for the native order; the unit's
    /// program collating sequence carrier (<see cref="CollationCarrier"/>) when <paramref name="def"/> IS that sequence, the alphanumeric one (§2023:12.3.6.4 GR11) or, for
    /// <paramref name="national"/>, the national one (GR9); else the alphabet's own carrier, built inline (<see cref="CollationEmit.Node"/>: a statement or key alphabet that is
    /// not the program's sequence has no field of its own). SORT and MERGE (§2023:14.9.40.4 GR5, §2023:14.9.24.4 GR5), a table SORT and a file key's §2023:12.4.5.7 sequence
    /// ask it.</summary>
    public static EmitExpr? CollationOf(EmitBuilder b, TreeEmission tree, ConfigurationFacts configuration, AlphabetDef? def, bool national)
    {
        if (def is null) return null;
        if (ReferenceEquals(def, national ? configuration.NationalCollating : configuration.Collating)) return CollationCarrier(b, tree, national);
        return b.Convert(CollationEmit.Node(b, def.Table, def.Locale, def.IsNational), RuntimeRefs.Types.CobolCollation, ConversionKind.Reference);
    }
}
