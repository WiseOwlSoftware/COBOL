// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound.Screens;
using WiseOwl.Cobol.Compiler.Binding.DataDescription;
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
internal sealed class ScreenStatementBinder(BinderContext ctx, StatementBindContext host)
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
        var operands = AcceptOperands(accept);
        // The statements of the two phrases are bound whatever the operands gave, so each keeps the reports of its own.
        var (onException, notOnException) = PhraseBlocks.Bind(accept.conditionalPhrases(), ConditionalPhraseFamily.Exception, b => host.Statements.BindBlocks([b]));
        if (operands is not { } bound) return BoundRejected.Reported(ctx.Edition);
        return new BoundAcceptScreen(bound.Item.Record, bound.Item, bound.Line, bound.Column, onException, notOnException)
        {
            SpecialNames = SpecialNames(),
        };
    }

    /// <summary>Screen-name-1 and the AT phrase of an ACCEPT, or no value after a report.</summary>
    private (ScreenItemModel Item, BoundOperand? Line, BoundOperand? Column)? AcceptOperands(Core.AcceptStatementContext accept)
    {
        var format = AcceptGroupRule.Format(ctx.Edition.Edition);
        if (accept.acceptSource() is { } source)
        {
            using var _ = ctx.Edition.At(source);
            ctx.Edition.Error(DiagnosticCatalog.StatementFormatShape,
                $"ACCEPT '{WrittenSource.Of(accept.receivingIdentifier())}' FROM {WrittenSource.Of(source)}: the screen format of ACCEPT "
                + $"prints no FROM phrase ({format} Format 3)");
            return null;
        }
        if (ScreenNameOf(accept.receivingIdentifier().dataReference(), accept.receivingIdentifier(), "ACCEPT", $"{format} Format 3") is not { } item)
            return null;

        // SR4: a group that holds output items shall hold an input item.
        if (item.Spec.IsGroup)
        {
            var fields = ScreenItems.Covered(item).Where(covered => !covered.Spec.IsGroup).ToList();
            if (!fields.Any(field => field.Spec.Behavior.HasFlag(ScreenBehavior.Input))
                && fields.Any(field => field.Spec.Behavior.HasFlag(ScreenBehavior.Output)))
            {
                using var _ = ctx.Edition.At(accept.receivingIdentifier());
                ctx.Edition.Error(DiagnosticCatalog.AcceptScreenGroupWithoutInputItem,
                    $"ACCEPT '{WrittenSource.Of(accept.receivingIdentifier())}': the group holds screen items with a FROM or VALUE clause and none "
                    + "with a TO or USING clause, so the statement has no field to accept into. Screen-name-1 may reference a group item "
                    + "containing screen items with FROM or VALUE clauses only if the group also contains screen items with TO or USING "
                    + $"clauses ({AcceptGroupRule.Cite(ctx.Edition.Edition)})");
                return null;
            }
        }

        if (Position(accept.screenPositionPhrase(), "ACCEPT", DiagnosticCatalog.AcceptScreenPositionOperand, AcceptPositionRule,
                "Identifier-3 and identifier-4") is not { } position)
            return null;
        OverlapWarning(item, ScreenBehavior.Input, "ACCEPT", accept.receivingIdentifier(),
            ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.1.3 GR22", "§2023:14.9.1.4 GR22", "§2014:14.9.1.3 GR22"));
        return (item, position.Line, position.Column);
    }

    /// <summary>docs/rearchitecture/DESIGN-screen-facility.md section 2.13. The statement references the elementary items
    /// subordinate to screen-name-1 that it transfers (the input items for ACCEPT, the output items for DISPLAY), and "If two or
    /// more of these elementary screen items overlap, the EC-SCREEN-FIELD-OVERLAP exception condition is set to exist"
    /// (§2023:14.9.11.4 GR13, §2023:14.9.1.4 GR22). When every LINE and COLUMN operand of the record is an integer the positions
    /// are the same at every execution, so the statement that names an entry holding two such items sets the condition each
    /// time it runs; a record whose overlapping items are shown by statements of their own draws no warning. The positions are
    /// the runtime's own (<see cref="ScreenPlacement"/>), on a screen without an edge; the AT phrase moves every item alike. A record
    /// with a refused entry (the refusal ledger, <see cref="ScreenSectionBinder"/>) has no layout to judge.</summary>
    private void OverlapWarning(ScreenItemModel item, ScreenBehavior kind, string statement, ParserRuleContext operand, string rule)
    {
        var layout = item.Record.Items.Select(entry => entry.Spec).ToArray();
        if (ctx.Edition.IsEntryRefusalReported(item.Record) || !ScreenPlacement.HasConstantPositions(layout)) return;
        var log = new ScreenConditionLog();
        var fields = ScreenPlacement.Place(layout, 1, 1, _ => 0, new TerminalSize(int.MaxValue, int.MaxValue), ref log);
        var (earlier, later) = ScreenPlacement.FindOverlap(layout, fields, item.Index, kind);
        if (earlier < 0) return;
        using var _ = ctx.Edition.At(operand);
        string Name(PlacedField field) => item.Record.Items[field.Item].Name ?? "FILLER";
        ctx.Edition.Warning(DiagnosticCatalog.ScreenItemsOverlap, $"{statement} '{WrittenSource.Of(operand)}': the screen item "
            + $"'{Name(fields[later])}' at line {fields[later].Line}, column {fields[later].Column} occupies a character position of "
            + $"'{Name(fields[earlier])}' at line {fields[earlier].Line}, column {fields[earlier].Column}, and the statement references "
            + $"both, so it sets EC-SCREEN-FIELD-OVERLAP each time it is executed ({rule})");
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
        var operands = DisplayOperands(display);
        // As in an ACCEPT: the phrases are bound whatever the operands gave.
        var (onException, notOnException) = PhraseBlocks.Bind(display.conditionalPhrases(), ConditionalPhraseFamily.Exception, b => host.Statements.BindBlocks([b]));
        if (operands is not { } bound) return BoundRejected.Reported(ctx.Edition);
        return new BoundDisplayScreen(bound.Item.Record, bound.Item, bound.Line, bound.Column, onException, notOnException);
    }

    /// <summary>Screen-name-1 and the AT phrase of a DISPLAY, or no value after a report.</summary>
    private (ScreenItemModel Item, BoundOperand? Line, BoundOperand? Column)? DisplayOperands(Core.DisplayStatementContext display)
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
            ctx.Edition.Error(DiagnosticCatalog.StatementFormatShape,
                $"DISPLAY '{WrittenSource.Of(first!)}': the screen format of DISPLAY prints one operand, screen-name-1, with no UPON and no "
                + $"NO ADVANCING phrase, and this statement also writes '{WrittenSource.Of(second ?? beyondFormat!)}' ({format} Format 2)");
            return null;
        }
        if (ScreenNameOf(first as Core.DataReferenceContext, first!, "DISPLAY", $"{format} Format 2") is not { } item)
            return null;
        if (Position(display.screenPositionPhrase(), "DISPLAY", DiagnosticCatalog.DisplayScreenPositionOperand, DisplayPositionRule,
                "Identifier-2 and identifier-3") is not { } position)
            return null;
        OverlapWarning(item, ScreenBehavior.Output, "DISPLAY", first!,
            ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.10.3 GR12", "§2023:14.9.11.4 GR13", "§2014:14.9.10.3 GR13"));
        return (item, position.Line, position.Column);
    }

    /// <summary>Bind SET format 6: <c>SET screen-name-1 ATTRIBUTE {attribute … {ON | OFF}} …</c>.</summary>
    public BoundStatement BindSetAttribute(Core.SetScreenAttributeStatementContext set)
    {
        string format = SetAttributeRule.Format(ctx.Edition.Edition) + " Format 6";
        if (ScreenNameOf(set.dataReference(), set.dataReference(), "SET ATTRIBUTE", format) is not { } item)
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
                        $"'{WrittenSource.Of(name)}' is written more than once in SET '{WrittenSource.Of(set.dataReference())}' ATTRIBUTE. Any "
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
                        $"'{WrittenSource.Of(name)}' is the second intensity in SET '{WrittenSource.Of(set.dataReference())}' ATTRIBUTE. HIGHLIGHT and LOWLIGHT shall "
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
        var name = DataNameOperands.KeyReference(reference);
        var found = ScreenNames.Resolve(ctx.Data.State.Screens, name.Name, name.Qualifiers);
        // An entry of a SCREEN SECTION that was refused where it stands (in a method, §2023:13.9.3 SR1), or one refused by its
        // level-number (§2023:13.18.33.3 SR6), is bound to no record: the statement is the consequence of that report.
        if (found.Count == 0 && ctx.Data.Symbols.DataNames.RefusedScreenDeclarationOf(name.Name) is { } refused
            && ctx.Edition.NoteCauseReportedAtEntry(refused)) return null;
        return found.Count switch
        {
            1 => found[0],
            0 => Refuse("no entry of the SCREEN SECTION has this name"),
            _ => Refuse($"{found.Count} entries of the SCREEN SECTION have this name, so the reference is not unique and needs qualification"),
        };
    }

    /// <summary>The operands of the AT phrase, each null when its LINE or COLUMN phrase is not written; no value after a report.
    /// An identifier, in any format, is an unsigned integer data item (<paramref name="rule"/>); an integer, written or named by a constant-name
    /// (§2023:13.10.3 SR2), is unsigned and nonzero (§2023:5.5 SR1). Each of LINE and COLUMN is written at most once (§2023:5.2.6.4).</summary>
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
                ctx.Edition.Error(DiagnosticCatalog.StatementFormatShape, $"{statement}, {WrittenSource.Of(leg)}: the {word} phrase is written "
                    + $"twice. The AT phrase holds the LINE phrase and the COLUMN phrase once each, in either order ({rule.Format(ctx.Edition.Edition)}; "
                    + ctx.Edition.Edition.CiteFrom2002("§2002:5.1.5.3", "§2023:5.2.6.4", "§2014:5.2.5.3") + ")");
                failed = true;
                continue;
            }
            if (isLine) hasLine = true; else hasColumn = true;
            if (!isLine && leg.COLUMN() is null && leg.COL() is null)
            {
                ctx.Edition.Error(DiagnosticCatalog.StatementFormatShape, $"{statement}, {WrittenSource.Of(leg)}: the phrase is written COLUMN or "
                    + $"COL ({rule.Format(ctx.Edition.Edition)})");
                failed = true;
                continue;
            }
            BoundOperand? operand;
            // An integer is unsigned and not zero (§2023:5.5 SR1): IntegerOperandPass asks that of the literal, and the one
            // reader of an integer constant-name of the constant that stands for it (§2023:13.10.3 SR2).
            if (leg.integerLiteral() is { } integer)
                operand = new BoundNumericLiteral(integer.Digits());
            else if (leg.sendingIdentifier()?.dataReference() is { } constant && ctx.Data.Constants.ConstantOf(constant) is not null)
            {
                if (ctx.Data.IntegerOperands.ConstantIntegerText(constant, constant.cobolWord(), statement) is not { } digits) { failed = true; continue; }
                operand = new BoundNumericLiteral(digits);
            }
            else
            {
                var identifier = leg.sendingIdentifier();
                operand = order.Operand(() => host.SendingId.Bind(identifier, statement));
                if (operand is BoundOperandError) { failed = true; continue; }
                if (NotAnUnsignedIntegerItem(operand) is { } why)
                {
                    using var atOperand = ctx.Edition.At(identifier);
                    ctx.Edition.Error(descriptor, $"{statement}, {word} '{WrittenSource.Of(identifier)}': the operand of the {word} phrase "
                        + $"{why}. {identifiers} shall be unsigned integer data items ({rule.Cite(ctx.Edition.Edition)})");
                    failed = true;
                    continue;
                }
            }
            if (isLine) line = operand; else column = operand;
        }
        if (failed) return null;
        return (order.Of(line), order.Of(column));
    }

    /// <summary>Why the identifier of a LINE or COLUMN phrase references no unsigned integer data item (§2023:14.9.1.3 SR5,
    /// §2023:14.9.11.3 SR3), or null when it references one. The identifier has any format (§2023:8.4.3.1.3 SR1). A declared item, and the
    /// result of a method, a property or a user-defined function, is judged by its description. A counter register is "a temporary
    /// unsigned integer data item" (§2023:8.4.3.14.4 GR1, §2023:8.4.3.15.4 GR1). An intrinsic function is judged by its type: the
    /// integer form of ABS may stand where an unsigned integer is required, and no other integer or numeric function (§2023:8.4.3.2.3 SR11
    /// and SR12).</summary>
    private string? NotAnUnsignedIntegerItem(BoundOperand operand) => operand switch
    {
        BoundFieldOperand { Place.DenotedItem.Pic: { IsIntegerDescription: true, Signed: false } } => null,
        BoundFieldOperand { Place.DenotedItem.Pic.IsRecovery: true } => null,   // its description was refused at its entry, the one report
        BoundFieldOperand => NoUnsignedIntegerItem,
        _ when IntegerArgumentRules.UnsignedIntegerViolation(operand, ctx.Edition.Edition) is { } why => why,
        _ => OperandClass.IsIntegerOperand(operand) ? null : NoUnsignedIntegerItem,
    };

    private const string NoUnsignedIntegerItem = "is not an unsigned integer data item";
}
