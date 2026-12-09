// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// THE renderer of a runtime <see cref="CobolCollation"/> carrier from its bound description (kb/Work PB101;
/// DESIGN-locale-facility §4.4): the ONE place that knows which runtime arm an <see cref="AlphabetDef"/> of either class
/// becomes — an <see cref="AlphanumericCollation"/> / <see cref="NationalCollation"/>
/// for a literal-phrase table (positions + the §2023:15.15.4 RV2 representative array + NextFree + the §2023:12.3.7.4 GR8/GR9
/// extremes), a <see cref="LocaleCollation"/> for the LOCALE phrase. The program emitter renders the PROGRAM COLLATING
/// SEQUENCE once as <c>__COLLATE</c> / <c>__COLLATE_NAT</c>; the SORT/MERGE and indexed-file emitters render a
/// statement or file alphabet that is NOT the PCS inline. Nothing else spells a carrier's constructor.
/// </summary>
internal static class CollationEmit
{
    /// <summary>The carrier of a NON-identity alphabet of either class, as the C# text an unconverted emitter composes around it: the node
    /// <see cref="Node(EmitBuilder, CollatingTable?, LocaleCollatingSpec?, bool)"/> builds, carried as a hole (<see cref="EmitHole.Text"/>), so the constructor is
    /// spelled once.</summary>
    public static string New(AlphabetDef def) => New(def.Table, def.Locale, def.IsNational);

    /// <summary>The text form of <see cref="Node(EmitBuilder, CollatingTable?, LocaleCollatingSpec?, bool)"/> (a hole), for an emitter that still writes text.</summary>
    public static string New(CollatingTable? table, LocaleCollatingSpec? locale, bool national)
    {
        var b = new EmitBuilder();
        using var shell = b.Family(EmitFamily.ProgramShell);
        return EmitHole.Text(Node(b, table, locale, national));
    }

    /// <summary>⛔ THE carrier constructor, over the two components EVERY alphabet definition reduces to — the
    /// §2023:12.3.7.4 GR7 k table or the LOCALE arm — and the ONE bit that chooses the runtime class (kb/Work PB6902: a node, so a converted
    /// member states it and a text emitter takes it as a hole through <see cref="New(CollatingTable?, LocaleCollatingSpec?, bool)"/>). A second caller
    /// (<c>RangeCollationCarrier</c>, which holds the components rather than either def record — §2023:14.7.8 GR2's
    /// <c>IN alphabet-name-1</c> phrase) is what made the duplication a drift hazard instead of a curiosity (kb/Work PB6537).
    /// <para>⚠ ITS IN-PROCESS TWIN IS <c>CollatingTable.Collation(national)</c>, which constructs the SAME carrier
    /// as an object rather than as a node, for the compile-time orderings a syntax rule needs (§2023:13.18.63.3 SR27 —
    /// kb/Work PB555). The constructor's argument list is therefore stated in two places and only two; a change
    /// to <c>LiteralPhraseCollation</c>'s signature moves <see cref="RuntimeRefs"/> here, so both fail to compile.</para></summary>
    public static EmitExpr Node(EmitBuilder b, CollatingTable? table, LocaleCollatingSpec? locale, bool national)
    {
        if (table is { } t)
            return b.New(national ? RuntimeRefs.NationalCollation.New : RuntimeRefs.AlphanumericCollation.New,
                UShorts(b, t.Codes), UShorts(b, t.Positions), UShorts(b, t.RepByPos), b.Constant(Int, t.NextFree),
                b.Constant(Char, t.HighValue), b.Constant(Char, t.LowValue));
        // The LOCALE arm: the shared current-locale instance (§2023:12.3.7.4 GR7e — resolved at each use) or a carrier bound to one named locale, the
        // locale-name's L1-normalized tag, resolved (and EC-LOCALE-MISSING) at use.
        if (locale is { } l)
            return l.Locale.Tag is not { } tag
                ? b.Call(RuntimeRefs.LocaleCollation.Current.Getter!, null)
                : b.New(RuntimeRefs.LocaleCollation.New, b.Constant(Str, tag));
        throw new InvalidOperationException("an identity alphabet has no carrier — the native fast path emits nothing");
    }

    private static ArrayInit UShorts(EmitBuilder b, ushort[] values) => b.ArrayInit(UShort, [.. values.Select(v => (EmitExpr)b.Constant(UShort, v))]);

    private static readonly PrimitiveType UShort = new(Primitive.UInt16);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Char = new(Primitive.Char);
    private static readonly PrimitiveType Str = new(Primitive.String);
}
