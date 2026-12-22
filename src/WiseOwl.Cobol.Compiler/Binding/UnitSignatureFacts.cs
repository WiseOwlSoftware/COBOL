// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>What the signature of a source unit holds beside its parameters and returning item (ISO §2023:8.13, §2014:8.13, §2002:8.13): "the
/// entry convention of the source unit, if any", "whether the DECIMAL-POINT IS COMMA clause is specified in the source unit", "any
/// currency symbols and their corresponding currency strings defined in the source unit" and "the exceptions that may be raised by
/// the runtime element, if any". The parameters and the returning item, with their external locale identifications, are
/// <see cref="PrototypeSignatures.FirstDifference"/>'s. The one comparison of these facts: a prototype with its definition in one
/// compilation group (§2023:10.6.2 SR2, SR3) and a unit with what the external repository holds for it (<see cref="RepositoryCheck"/>).</summary>
internal sealed record UnitSignatureFacts(string EntryConvention, bool DecimalPointIsComma, RecordList<CurrencyRecord> Currencies, RecordList<RaisingRecord> Raising)
{
    /// <summary>The facts <paramref name="record"/> states.</summary>
    public static UnitSignatureFacts Of(RepositoryRecord record) =>
        new(record.EntryConvention, record.DecimalPointIsComma, record.Currencies, record.Raising);

    /// <summary>Where the two units' facts first differ, or null when they are the same.</summary>
    /// <param name="a">One unit's facts.</param>
    /// <param name="b">The other's.</param>
    /// <param name="raising">False leaves the RAISING phrases out: a group with an error may hold a phrase whose refused element the
    /// binder dropped.</param>
    public static string? FirstDifference(UnitSignatureFacts a, UnitSignatureFacts b, bool raising = true)
    {
        if (a.EntryConvention != b.EntryConvention) return "the entry convention";
        if (a.DecimalPointIsComma != b.DecimalPointIsComma) return "the DECIMAL-POINT IS COMMA clause";
        if (!Signs(a).SetEquals(Signs(b))) return "the currency symbols and their currency strings";
        return raising && RaisingDiffers(a.Raising, b.Raising) ? "the RAISING phrase" : null;

        static HashSet<(char, string)> Signs(UnitSignatureFacts facts) => [.. facts.Currencies.Select(c => (c.Symbol, c.Text))];
    }

    /// <summary>Whether two RAISING phrases, of two units or of two methods, name different exceptions. The order they are written in
    /// says nothing.</summary>
    public static bool RaisingDiffers(IEnumerable<RaisingRecord> mine, IEnumerable<RaisingRecord> theirs)
    {
        return !Folded(mine).SetEquals(Folded(theirs));

        static HashSet<RaisingRecord> Folded(IEnumerable<RaisingRecord> raising) =>
            [.. raising.Select(r => r with { Identity = CobolNames.Fold(r.Identity) })];
    }
}
