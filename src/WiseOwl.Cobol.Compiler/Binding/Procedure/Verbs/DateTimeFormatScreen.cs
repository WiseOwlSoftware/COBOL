// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>The rules of the date and time format that a function takes as argument-1 (<see cref="DateTimeFormatArgument"/>).</summary>
internal sealed class DateTimeFormatScreen(BinderContext ctx)
{
    private static string Name(DateTimeFormatKind k) => k switch
    {
        DateTimeFormatKind.Date => "DATE",
        DateTimeFormatKind.Time => "TIME",
        _ => "COMBINED date-and-time",
    };

    /// <summary>The rules of the date and time format a function takes as argument-1: that it is a literal, that it is a format of a kind the
    /// function admits, and that no offset argument is written beside a local time.</summary>
    internal void ScreenDateTimeFormat(IntrinsicSig sig, IReadOnlyList<BoundOperand> args, DateTimeFormatArgument format)
    {
        using var _ = ctx.Edition.On(args[0]);
        if (args[0] is not BoundStringLiteral)
            ctx.Edition.Error(DiagnosticCatalog.FormattedDateFormatNotLiteral, $"FUNCTION {sig.Name} argument-1 shall be a national or alphanumeric "
                + $"literal, the date and time format ({EditionInfo.Designated(format.LiteralRule)})");

        // §2023:15.38.3/§2023:15.39.3/§2023:15.40.3/§2023:15.41.3/§2023:15.48.3/§2023:15.79.3/§2023:15.92.3 AR2 — the format's CONTENT.
        // The literal screen above establishes only that argument-1 IS a literal; this asks
        // the further question: is it one of the §2023:15.3.1–§2023:15.3.3 formats, and is it a kind THIS
        // function admits? Character-wise validation cannot answer that — every counter-example is assembled
        // from individually legal subfields.
        // §2023:15.40.3 AR6 / §2023:15.41.3 AR5 — the OFFSET ARGUMENT vs the format's ZONE.
        // "Argument-4 [argument-3] shall not be specified if the time portion of the format in argument-1 is
        // neither a UTC format nor an offset format." Decidable HERE because rule 1 above already established
        // argument-1 is a literal, so `Describe` knows the zone, and the argument's presence is syntactic.
        // ⚠ ONE-SIDED, deliberately: the CONVERSE is explicitly legal — omitting the argument for a UTC/offset
        // format "shall be evaluated as though 0 were specified" (§2023:15.40.3 AR7 / §2023:15.41.3 AR6), which the emitter
        // already does by passing an offset of 0. Screening that too would reject conforming source.
        // Without this the argument would bind cleanly and then be SILENTLY DISCARDED by a local format.
        if (args[0] is BoundStringLiteral { NoValue: false } zoneFmt
            && format is { Offset: (int offIx, string offsetRule) } && args.Count > offIx
            && DateTimeFormatGrammar.Describe(zoneFmt.Value, ctx.Data.State.Configuration.DecimalPointIsComma) is { } zoneInfo
            && zoneInfo.Zone is DateTimeZone.Local)
            using (ctx.Edition.On(args[offIx]))
                ctx.Edition.Error(DiagnosticCatalog.DateTimeOffsetArgumentNotPermitted,
                    $"FUNCTION {sig.Name} is given an offset-from-UTC argument (argument-{offIx + 1}), but its format "
                    + $"'{zoneFmt.Value}' has a LOCAL time portion — neither a UTC format (a trailing 'Z') nor an "
                    + "offset format (an explicit '+hhmm' / '+hh:mm' subformat), " + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.3.3.4") + "–" + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.3.3.6") + ". "
                    + IntrinsicCitations.BareRule(ctx.Edition.Edition, offsetRule)
                    + " bars the argument there. Use a UTC or offset format, or drop the argument");

        if (args[0] is BoundStringLiteral { NoValue: false } fmt
            && format is { Kinds: var admitted, KindRule: var kindRule })
        {
            var actual = DateTimeFormatGrammar.Classify(fmt.Value, ctx.Data.State.Configuration.DecimalPointIsComma);
            if (actual is null || !admitted.Contains(actual.Value))
                ctx.Edition.Error(DiagnosticCatalog.DateTimeFormatKindMismatch,
                    $"FUNCTION {sig.Name} argument-1 is '{fmt.Value}', which is "
                    + (actual is null
                        ? "not a date, time or combined date-and-time format at all (" + IntrinsicCitations.Rule(ctx.Edition.Edition, "§2023:15.3.1.1") + " / " + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.3.2") + " / "
                          + IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.3.3.7") + " — note that basic and extended forms never mix)"
                        : $"a {Name(actual.Value)} format; this function admits "
                          + string.Join(" or ", admitted.Select(Name)))
                    + $" ({IntrinsicCitations.Rule(ctx.Edition.Edition, kindRule)}).");
        }
    }
}
