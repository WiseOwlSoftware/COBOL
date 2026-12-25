// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.ScreenSection;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// The binder of the three screen statements (docs/rearchitecture/DESIGN-screen-facility.md section 3.3): ACCEPT format 3
/// (ISO §2023:14.9.1), DISPLAY format 2 (§2023:14.9.11) and SET format 6 (§2023:14.9.39). <see cref="AcceptDisplayBinder"/> and
/// <see cref="SetBinder"/> tell the format and call here at an edition that has it.
/// Each statement names one entry of a screen record; the record's transfers are the record's own, so a statement binds only its
/// operand, the AT phrase and the exception phrases.
/// </summary>
internal sealed class ScreenStatementBinder(BinderContext ctx, StatementBinder host)
{
    /// <summary>One syntax rule of a screen statement: the statement's clause in each edition and the rule's number, which the three
    /// editions share. The general formats are subclause 2 and the syntax rules subclause 3 in 2023; 1 and 2 in 2002 and 2014.</summary>
    private readonly record struct Rule(string Y2023, string Y2002, string Y2014, int Number)
    {
        public string Cite(EditionInfo edition) =>
            edition.CiteRuleFrom2002($"§2002:{Y2002}.2 SR{Number}", $"§2023:{Y2023}.3 SR{Number}", $"§2014:{Y2014}.2 SR{Number}");

        public string Format(EditionInfo edition) => edition.CiteFrom2002($"§2002:{Y2002}.1", $"§2023:{Y2023}.2", $"§2014:{Y2014}.1");
    }

    private static readonly Rule AcceptGroupRule = new("14.9.1", "14.8.1", "14.9.1", 4);
    private static readonly Rule AcceptPositionRule = new("14.9.1", "14.8.1", "14.9.1", 5);
    private static readonly Rule DisplayPositionRule = new("14.9.11", "14.8.10", "14.9.10", 3);
    private static readonly Rule SetAttributeRule = new("14.9.39", "14.8.35", "14.9.35", 15);
    private static readonly Rule SetIntensityRule = SetAttributeRule with { Number = 16 };

    /// <summary>Bind ACCEPT format 3. The statement holds a positioning phrase, or its operand is a screen-name
    /// (<c>AcceptDisplayBinder.ScreenFormatOf</c>).</summary>
    public BoundStatement BindAccept(Core.AcceptStatementContext accept)
    {
        var format = AcceptGroupRule.Format(ctx.Edition.Edition);
        if (accept.acceptSource() is { } source)
        {
            using var _ = ctx.Edition.At(source);
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape,
                $"ACCEPT '{WrittenSource.Of(accept.receivingIdentifier())}' FROM {WrittenSource.Of(source)}: the screen format of ACCEPT "
                + $"prints no FROM phrase ({format} Format 3)");
        }
        if (ScreenNameOf(accept.receivingIdentifier().dataReference(), accept.receivingIdentifier(), "ACCEPT", $"{format} Format 3") is not { } item)
            return BoundRejected.Reported(ctx.Edition);

        // SR4: a group that holds output items shall hold an input item.
        if (item.Spec.IsGroup)
        {
            var fields = ScreenItems.Covered(item).Where(covered => !covered.Spec.IsGroup).ToList();
            if (!fields.Any(field => field.Spec.Behavior.HasFlag(ScreenBehavior.Input))
                && fields.Any(field => field.Spec.Behavior.HasFlag(ScreenBehavior.Output)))
            {
                using var _ = ctx.Edition.At(accept.receivingIdentifier());
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.AcceptScreenGroupWithoutInputItem,
                    $"ACCEPT '{WrittenSource.Of(accept.receivingIdentifier())}': the group holds screen items with a FROM or VALUE clause and none "
                    + "with a TO or USING clause, so the statement has no field to accept into. Screen-name-1 may reference a group item "
                    + "containing screen items with FROM or VALUE clauses only if the group also contains screen items with TO or USING "
                    + $"clauses ({AcceptGroupRule.Cite(ctx.Edition.Edition)})");
            }
        }

        if (Position(accept.screenPositionPhrase(), "ACCEPT", DiagnosticCatalog.AcceptScreenPositionOperand, AcceptPositionRule,
                "Identifier-3 and identifier-4") is not { } position)
            return BoundRejected.Reported(ctx.Edition);
        var (line, column) = position;
        var (onException, notOnException) = PhraseBlocks.Bind(accept.conditionalPhrases(), ConditionalPhraseFamily.Exception, b => host.BindBlocks([b]));
        return new BoundAcceptScreen(item.Record, item, line, column, onException, notOnException)
        {
            SpecialNames = SpecialNames(),
        };
    }

    /// <summary>The CRT status item and the cursor locator as places of this unit: made when its first ACCEPT screen statement
    /// binds and held by its configuration, so every later statement refers to the same instance.</summary>
    private ScreenSpecialNames SpecialNames()
    {
        var slice = ctx.Data.State.Configuration;
        return slice.Screen ??= new ScreenSpecialNames(PlaceOf(slice.ScreenClauses.CrtStatus), PlaceOf(slice.ScreenClauses.Cursor));

        Place? PlaceOf(DataItem? item) => item is null ? null : ctx.Refs.Places.ResolveItem(item);
    }

    /// <summary>Bind DISPLAY format 2. The statement holds a positioning phrase, or one of its operands is a screen-name.</summary>
    public BoundStatement BindDisplay(Core.DisplayStatementContext display)
    {
        var format = DisplayPositionRule.Format(ctx.Edition.Edition);
        // Format 2 prints one operand, screen-name-1, and neither UPON nor NO ADVANCING.
        ParserRuleContext? beyondFormat = (ParserRuleContext?)display.displayUpon() ?? display.displayNoAdvancing();
        int operands = 0;
        ParserRuleContext? first = null, second = null;
        foreach (var child in StatementBinder.Children(display))
        {
            if (child is not ParserRuleContext operand
                || operand is Core.DisplayUponContext or Core.DisplayNoAdvancingContext or Core.ScreenPositionPhraseContext or Core.ConditionalPhrasesContext)
                continue;
            if (operands++ == 0) first = operand; else second ??= operand;
        }
        if (second is not null || beyondFormat is not null)
        {
            using var _ = ctx.Edition.At(second ?? beyondFormat);
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.StatementFormatShape,
                $"DISPLAY '{WrittenSource.Of(first!)}': the screen format of DISPLAY prints one operand, screen-name-1, with no UPON and no "
                + $"NO ADVANCING phrase, and this statement also writes '{WrittenSource.Of(second ?? beyondFormat!)}' ({format} Format 2)");
        }
        if (ScreenNameOf(first as Core.DataReferenceContext, first!, "DISPLAY", $"{format} Format 2") is not { } item)
            return BoundRejected.Reported(ctx.Edition);
        if (Position(display.screenPositionPhrase(), "DISPLAY", DiagnosticCatalog.DisplayScreenPositionOperand, DisplayPositionRule,
                "Identifier-2 and identifier-3") is not { } position)
            return BoundRejected.Reported(ctx.Edition);
        var (line, column) = position;
        var (onException, notOnException) = PhraseBlocks.Bind(display.conditionalPhrases(), ConditionalPhraseFamily.Exception, b => host.BindBlocks([b]));
        return new BoundDisplayScreen(item.Record, item, line, column, onException, notOnException);
    }

    /// <summary>Bind SET format 6: <c>SET screen-name-1 ATTRIBUTE {attribute … {ON | OFF}} …</c>.</summary>
    public BoundStatement BindSetAttribute(Core.SetScreenAttributeStatementContext set)
    {
        string format = SetAttributeRule.Format(ctx.Edition.Edition) + " Format 6";
        if (ScreenNameOf(set.dataReference(), set.dataReference(), "SET … ATTRIBUTE", format) is not { } item)
            return BoundRejected.Reported(ctx.Edition);
        var changes = new List<ScreenAttributeChange>();
        var seen = ScreenAttributes.None;
        bool refused = false;
        foreach (var setting in set.screenAttributeSetting())
        {
            bool on = setting.ON() is not null;
            foreach (var name in setting.screenAttributeName())
            {
                var attribute = AttributeOf(name);
                if (seen.HasFlag(attribute))
                {
                    // SR15, reported once for each repetition, at the word that repeats.
                    using var _ = ctx.Edition.At(name);
                    ctx.Edition.Error(DiagnosticCatalog.SetScreenAttributeRepeated,
                        $"SET '{WrittenSource.Of(set.dataReference())}' ATTRIBUTE: {WrittenSource.Of(name)} is written more than once. Any "
                        + $"particular screen-attribute shall not be specified more than once in a SET statement ({SetAttributeRule.Cite(ctx.Edition.Edition)})");
                    refused = true;
                    continue;
                }
                const ScreenAttributes intensities = ScreenAttributes.Highlight | ScreenAttributes.Lowlight;
                if ((attribute & intensities) != ScreenAttributes.None && (seen & intensities) != ScreenAttributes.None)
                {
                    // SR16, reported once, at the second of the two words: whether each is turned on or off is not asked.
                    using var _ = ctx.Edition.At(name);
                    ctx.Edition.Error(DiagnosticCatalog.SetScreenAttributeBothIntensities,
                        $"SET '{WrittenSource.Of(set.dataReference())}' ATTRIBUTE names HIGHLIGHT and LOWLIGHT. HIGHLIGHT and LOWLIGHT shall "
                        + $"not both be specified in the same SET statement ({SetIntensityRule.Cite(ctx.Edition.Edition)})");
                    refused = true;
                }
                seen |= attribute;
                changes.Add(new ScreenAttributeChange(attribute, on));
            }
        }
        return refused ? BoundRejected.Reported(ctx.Edition) : new BoundSetScreenAttribute(item.Record, item, changes);
    }

    private static ScreenAttributes AttributeOf(Core.ScreenAttributeNameContext name) =>
        name.BELL() is not null ? ScreenAttributes.Bell
        : name.BLINK() is not null ? ScreenAttributes.Blink
        : name.HIGHLIGHT() is not null ? ScreenAttributes.Highlight
        : name.LOWLIGHT() is not null ? ScreenAttributes.Lowlight
        : name.REVERSE_VIDEO() is not null ? ScreenAttributes.ReverseVideo
        : ScreenAttributes.Underline;

    /// <summary>The entry that screen-name-1 names, or null after the report. <paramref name="reference"/> is the operand when it is
    /// written as a data reference; <paramref name="written"/> is the operand whatever it is.</summary>
    private ScreenItemModel? ScreenNameOf(Core.DataReferenceContext? reference, ParserRuleContext written, string statement, string format)
    {
        using var _ = ctx.Edition.At(written);
        string text = WrittenSource.Of(written);
        ScreenItemModel? Refuse(string why)
        {
            ctx.Edition.Error(DiagnosticCatalog.ScreenNameOperand, $"{statement} '{text}': {why}. The operand of the screen format is screen-name-1, "
                + $"the name of an entry of the SCREEN SECTION ({format})");
            return null;
        }

        if (reference?.cobolWord() is null) return Refuse("the operand is not a screen-name");
        // A screen-name is a user-defined word that qualification may make unique (§2023:8.4.2.2); a screen item is no data item, so it
        // takes no subscript and no reference modifier.
        if (reference.dataReferenceSuffix().Any(suffix => suffix.qualification() is null))
            return Refuse("a screen-name takes no subscript and no reference modifier");
        var name = DataBinder.KeyReference(reference);
        var found = ctx.Data.State.Screens.Resolve(name.Name, name.Qualifiers);
        return found.Count switch
        {
            1 => found[0],
            0 => Refuse("no entry of the SCREEN SECTION has this name"),
            _ => Refuse($"{found.Count} entries of the SCREEN SECTION have this name, so the reference is not unique and needs qualification"),
        };
    }

    /// <summary>The operands of the AT phrase, each null when its LINE or COLUMN phrase is not written; no value after a report.
    /// An identifier is an unsigned integer data item (<paramref name="rule"/>); an integer is unsigned and nonzero
    /// (§2023:5.5 SR1). Each of LINE and COLUMN is written at most once (§2023:5.2.6.4).</summary>
    private (BoundOperand? Line, BoundOperand? Column)? Position(Core.ScreenPositionPhraseContext? phrase, string statement,
        DiagnosticDescriptor descriptor, Rule rule, string identifiers)
    {
        if (phrase is null) return (null, null);
        BoundOperand? line = null, column = null;
        bool hasLine = false, hasColumn = false, failed = false;
        var order = host.OperandOrder.Operands();
        foreach (var leg in phrase.screenPositionLeg())
        {
            using var _ = ctx.Edition.At(leg);
            bool isLine = leg.LINE() is not null;
            string word = isLine ? "LINE" : "COLUMN";
            if (isLine ? hasLine : hasColumn)
            {
                ctx.Edition.Error(DiagnosticCatalog.StatementFormatShape, $"{statement} … {WrittenSource.Of(leg)}: the {word} phrase is written "
                    + $"twice. The AT phrase holds the LINE phrase and the COLUMN phrase once each, in either order ({rule.Format(ctx.Edition.Edition)}; "
                    + ctx.Edition.Edition.CiteFrom2002("§2002:5.1.5.3", "§2023:5.2.6.4", "§2014:5.2.5.3") + ")");
                failed = true;
                continue;
            }
            if (isLine) hasLine = true; else hasColumn = true;
            if (!isLine && leg.COLUMN() is null && leg.COL() is null)
            {
                ctx.Edition.Error(DiagnosticCatalog.StatementFormatShape, $"{statement} … {WrittenSource.Of(leg)}: the phrase is written COLUMN or "
                    + $"COL ({rule.Format(ctx.Edition.Edition)})");
                failed = true;
                continue;
            }
            BoundOperand? operand;
            if (leg.integerLiteral() is { } integer)
            {
                string digits = integer.Digits();
                if (integer.Sign() is not null || digits.TrimStart('0').Length == 0)
                {
                    ctx.Edition.Error(descriptor, $"{statement} … {word} {WrittenSource.Of(integer)}: the integer of the {word} phrase is an "
                        + "unsigned integer that is not zero ("
                        + ctx.Edition.Edition.CiteRuleFrom2002("§2002:5.4 SR1", "§2023:5.5 SR1", "§2014:5.5 SR1") + ")");
                    failed = true;
                    continue;
                }
                operand = new BoundNumericLiteral(digits);
            }
            else
            {
                var reference = leg.dataReference();
                operand = order.Operand(() => host.SendingId.BindFormat(reference, statement));
                if (operand is BoundOperandError) { failed = true; continue; }
                if (operand is not BoundFieldOperand { Place.DenotedItem.Pic: { IsIntegerDescription: true, Signed: false } })
                {
                    ctx.Edition.Error(descriptor, $"{statement} … {word} '{WrittenSource.Of(reference)}': the operand of the {word} phrase is "
                        + $"not an unsigned integer data item. {identifiers} shall be unsigned integer data items ({rule.Cite(ctx.Edition.Edition)})");
                    failed = true;
                    continue;
                }
            }
            if (isLine) line = operand; else column = operand;
        }
        if (failed) return null;
        return (order.Of(line), order.Of(column));
    }
}
