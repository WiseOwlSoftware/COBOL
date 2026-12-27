// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Values.Text;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Roslyn;

/// <summary>
/// The renderer of a runtime <see cref="CobolCollation"/> carrier from its bound description: the one place that knows which runtime arm an <see cref="AlphabetDef"/> of either class
/// becomes, an <see cref="AlphanumericCollation"/> / <see cref="NationalCollation"/>
/// for a literal-phrase table (positions + the §2023:15.15.4 RV2 representative array + NextFree + the §2023:12.3.7.4 GR8/GR9
/// extremes), a <see cref="LocaleCollation"/> for the LOCALE phrase. <see cref="ObjectComputerEmit"/> declares the PROGRAM COLLATING
/// SEQUENCE once per type as <c>__COLLATE</c> / <c>__COLLATE_NAT</c>, and renders a
/// statement or file alphabet that is not that sequence inline. No other code builds a carrier node.
/// </summary>
internal static class CollationEmit
{
    /// <summary>The carrier constructor, over the two components every alphabet definition reduces to (the
    /// §2023:12.3.7.4 GR7 k table or the LOCALE arm) and the one bit that chooses the runtime class. A second caller
    /// (<c>RangeCollationCarrier</c>, which holds the components rather than either def record, §2023:14.7.8 GR2's
    /// <c>IN alphabet-name-1</c> phrase) makes a second copy of the construction a drift hazard.
    /// <para>Its in-process twin is <c>CollatingTable.Collation(national)</c>, which constructs the same carrier
    /// as an object rather than as a node, for the compile-time orderings a syntax rule needs (§2023:13.18.63.3 SR27).
    /// The constructor's argument list is therefore stated in two places and only two; a change
    /// to <c>LiteralPhraseCollation</c>'s signature moves <see cref="RuntimeRefs"/> here, so both fail to compile.</para></summary>
    public static EmitExpr Node(EmitBuilder b, CollatingTable? table, LocaleCollatingSpec? locale, bool national)
    {
        if (table is { } t)
            return b.New(national ? RuntimeRefs.NationalCollation.New : RuntimeRefs.AlphanumericCollation.New,
                Values(b, t.Codes), Values(b, t.Positions), Values(b, t.RepByPos), b.Constant(Int, t.NextFree),
                b.Constant(Char, t.HighValue), b.Constant(Char, t.LowValue));
        // The LOCALE arm: the shared current-locale instance (§2023:12.3.7.4 GR7e, resolved at each use) or a carrier bound to one named locale, the
        // locale-name's L1-normalized tag, resolved (and EC-LOCALE-MISSING) at use. A carrier of an edition whose rules for the exception
        // conditions the sequence sets are not COBOL-2023's carries them, so the shared instance serves only COBOL-2023's.
        if (locale is { } l)
            return l.Locale.Tag is null && l.IncompatibleRule is null && l.MissingRule is null
                ? b.Call(RuntimeRefs.LocaleCollation.Current.Getter!, null)
                : b.New(RuntimeRefs.LocaleCollation.New, b.Constant(Str, l.Locale.Tag), b.Constant(Str, l.IncompatibleRule), b.Constant(Str, l.MissingRule));
        throw new InvalidOperationException("an identity alphabet has no carrier — the native fast path emits nothing");
    }

    /// <summary>One table of the carrier, as the runs of evenly spaced values it consists of (<see cref="LiteralPhraseCollation.Values"/>).</summary>
    private static Call Values(EmitBuilder b, ushort[] values)
    {
        var runs = ImmutableArray.CreateBuilder<EmitExpr>();
        for (int first = 0, next; first < values.Length; first = next)
        {
            next = first + 1;
            int step = next < values.Length ? values[next] - values[first] : 0;
            while (next < values.Length && values[next] - values[next - 1] == step) next++;
            runs.AddRange(b.Constant(Int, (int)values[first]), b.Constant(Int, step), b.Constant(Int, next - first));
        }
        return b.Call(RuntimeRefs.LiteralPhraseCollation.Values, null, b.ArrayInit(Int, runs.ToImmutable()));
    }

    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Char = new(Primitive.Char);
    private static readonly PrimitiveType Str = new(Primitive.String);
}
