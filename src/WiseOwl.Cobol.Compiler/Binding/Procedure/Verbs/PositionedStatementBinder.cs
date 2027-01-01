// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.ScreenSection;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Screens;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// The binder of the vendors' ACCEPT and DISPLAY at a screen position (docs/conformance §3.2). <see cref="ScreenStatementPredicates"/> tells them from the standard's
/// statements. They run on the engine of the SCREEN SECTION (<see cref="PositionedScreen"/>): a DISPLAY's operand has the characters a DISPLAY without a position shows,
/// and an ACCEPT's field is described as its item is and transferred by the rules of a screen item (<see cref="ScreenTransferBinder.BindField"/>).
/// </summary>
internal sealed class PositionedStatementBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>Whether the ACCEPT writes CONVERSION and nothing else, neither a position nor another option: the ACCEPT from the device, which converts what it reads to the number of a
    /// numeric item without being asked.</summary>
    public static bool IsConversionAlone(Core.PositionedAcceptContext accept) =>
        accept.screenCell() is null && accept.positionedPhrase().All(static phrase => OptionOf(phrase) is ScreenStatementOption.Conversion);

    private static ScreenStatementOption? OptionOf(Core.PositionedPhraseContext phrase) =>
        phrase.positionedOption() is { } option ? ScreenStatementOptions.Of(option.GetText()) : null;

    /// <summary>Bind the DISPLAY.</summary>
    public BoundStatement BindDisplay(Core.DisplayStatementContext display)
    {
        ctx.Edition.Extension(ExtensionIds.PositionedDisplay, "DISPLAY at a screen position");
        var order = host.OperandOrder.Operands();
        var operands = new List<PositionedOperand>();
        bool refused = false;
        using (ctx.Data.Procedure.ShowsValues.Push(true))
            foreach (var item in display.positionedDisplay().positionedDisplayItem())
            {
                var placing = PlacingOf(item.screenCell(), item.positionedPhrase(), "DISPLAY", order);
                refused |= placing is null;
                var shown = item.sendingOperand().Select(operand => host.Accept.ShownOperand(FormatOf(operand), order)).ToList();
                if (placing is null) continue;
                if (item.ERASE() is not null)
                {
                    operands.Add(new(null, placing with { Behavior = placing.Behavior | ScreenBehavior.EraseScreen }));
                    continue;
                }
                // The position, and what is cleared, are the first operand's; the attributes and the colors are those of each.
                operands.Add(new(shown[0], placing));
                operands.AddRange(shown.Skip(1).Select(operand => new PositionedOperand(operand,
                    placing with { Cell = null, Line = null, Column = null, Behavior = ScreenBehavior.None, Attributes = placing.Attributes & ~ScreenAttributes.Bell })));
            }
        var (onException, notOnException) = Phrases(display.conditionalPhrases());
        if (refused) return BoundRejected.Reported(ctx.Edition);
        return new BoundPositionedDisplay([.. operands.Select(shown => new PositionedOperand(order.Of(shown.Operand), Ordered(shown.Placing, order)))], onException, notOnException);
    }

    /// <summary>Bind the ACCEPT.</summary>
    public BoundStatement BindAccept(Core.AcceptStatementContext statement)
    {
        ctx.Edition.Extension(ExtensionIds.PositionedAccept, "ACCEPT at a screen position");
        var accept = statement.positionedAccept();
        var order = host.OperandOrder.Operands();
        var placing = PlacingOf(accept.screenCell(), accept.positionedPhrase(), "ACCEPT", order);
        var field = FieldOf(accept, placing);
        var (onException, notOnException) = Phrases(statement.conditionalPhrases());
        if (placing is null || field is not { } bound) return BoundRejected.Reported(ctx.Edition);
        var (target, size, category, fullDigits, load, store) = bound;
        return new BoundPositionedAccept(target, Ordered(placing, order), size, category, fullDigits, load, store, onException, notOnException)
        {
            SpecialNames = host.Screen.SpecialNames(),
        };
    }

    private (Place Target, int Size, ScreenFieldCategory Category, int FullDigits, Bound.Screens.ScreenLoad? Load, Bound.Screens.ScreenStore Store)? FieldOf(
        Core.PositionedAcceptContext accept, ScreenPlacing? placing)
    {
        using var _ = ctx.Edition.At(accept.receivingIdentifier());
        if (host.Receiving.ResolveReceiving(accept.receivingIdentifier()) is not { } target) return null;
        if (host.Accept.ExcludedReceiver(target, temporal: false) is { } excluded)
        {
            BoundRejected.Report(ctx.Edition, excluded);
            return null;
        }
        if (VariableLengthCompatibility.IsVariableLength(target.Item))
        {
            BoundRejected.Report(ctx.Edition, DiagnosticArms.AcceptVariableLengthGroup.AcceptReceiverReferencesVariableLengthGroup, target.Item.DisplayName);
            return null;
        }
        if (target.Item.IsDynamicLength && target is not RefModPlace)
        {
            Refuse("ACCEPT", "receiving item", accept.receivingIdentifier(), "has no number of positions of its own: it is a dynamic-length item");
            return null;
        }
        if (target.Item.Pic is { IsFloat: true } && target is not RefModPlace)
        {
            Refuse("ACCEPT", "receiving item", accept.receivingIdentifier(), "is a floating-point item, which has no number of positions the operator could fill");
            return null;
        }
        if (placing is null) return null;
        var identification = new OperandIdentification(ctx.Data);
        target = identification.Identify(target);
        identification.Queue();
        bool update = accept.positionedPhrase().Any(static phrase => OptionOf(phrase) is ScreenStatementOption.Update);
        return new ScreenTransferBinder(ctx, host).BindField(target, update) is { } field
            ? (target, field.Size, field.Category, field.FullDigits, field.Load, field.Store) : null;
    }

    private (IReadOnlyList<BoundStatement>? On, IReadOnlyList<BoundStatement>? NotOn) Phrases(Core.ConditionalPhrasesContext phrases) =>
        PhraseBlocks.Bind(phrases, ConditionalPhraseFamily.Exception, b => host.Statements.BindBlocks([b]));

    /// <summary>The context of the format an operand is written in.</summary>
    private static ParserRuleContext FormatOf(Core.SendingOperandContext operand) =>
        (ParserRuleContext?)operand.literal() ?? (ParserRuleContext)operand.sendingIdentifier().GetChild(0);

    private static ScreenPlacing Ordered(ScreenPlacing placing, OperandOrder.Sequence order) => placing with
    {
        Cell = order.Of(placing.Cell), Line = order.Of(placing.Line), Column = order.Of(placing.Column),
        Foreground = order.Of(placing.Foreground), Background = order.Of(placing.Background),
    };

    /// <summary>The position, the attributes and the colors that <paramref name="phrases"/> and the leading <paramref name="cell"/> write, or null after a report.</summary>
    private ScreenPlacing? PlacingOf(Core.ScreenCellContext? cell, Core.PositionedPhraseContext[] phrases, string statement, OperandOrder.Sequence order)
    {
        var placing = new ScreenPlacing(null, 100, null, null, ScreenAttributes.None, ScreenBehavior.None, null, null);
        bool refused = false;
        if (cell is not null)
            placing = placing with { Line = Number(cell.screenCellNumber(0), statement, "line", order), Column = Number(cell.screenCellNumber(1), statement, "column", order) };
        foreach (var phrase in phrases)
        {
            using var _ = ctx.Edition.At(phrase);
            if (phrase.screenPositionLeg() is { } leg)
            {
                bool line = leg.LINE() is not null;
                string word = line ? "LINE" : "COLUMN";
                Once(line ? placing.Line ?? placing.Cell : placing.Column ?? placing.Cell, word, phrase);
                var number = Number(leg, statement, word, order);
                placing = line ? placing with { Line = number } : placing with { Column = number };
            }
            else if (phrase.POSITION() is not null)
            {
                Once(placing.Column ?? placing.Cell, "POSITION", phrase);
                placing = placing with { Column = Number(phrase.screenCellNumber(), statement, "POSITION", order) };
            }
            else if (phrase.screenCellNumber() is { } at)
            {
                Once(placing.Cell ?? placing.Line ?? placing.Column, "AT", phrase);
                placing = placing with { Cell = Number(at, statement, "AT", order) };
                int? digits = at.integerLiteral() is { } literal ? literal.Digits().Length
                    : placing.Cell switch
                    {
                        BoundNumericLiteral constant => constant.Text.Length,
                        BoundFieldOperand { Place.DenotedItem.Pic: { } picture } => picture.Digits,
                        _ => null,
                    };
                bool written = placing.Cell is BoundNumericLiteral;
                if (digits is { } count && (count > 6 || written && count is not (4 or 6)))
                {
                    Refuse(statement, "AT phrase", at, $"is a number of {count} digits: the position is four digits, two for the line and two for the column, or six, three and three");
                    refused = true;
                }
                placing = placing with { CellColumns = digits > 4 ? 1000 : 100 };
            }
            else if (phrase.screenBlankClause() is { } blank)
                placing = placing with { Behavior = placing.Behavior | (blank.SCREEN() is not null ? ScreenBehavior.BlankScreen : ScreenBehavior.BlankLine) };
            else if (phrase.screenEraseClause() is { } erase)
                placing = placing with { Behavior = placing.Behavior | (erase.EOS() is not null || erase.SCREEN() is not null ? ScreenBehavior.EraseScreen : ScreenBehavior.EraseLine) };
            else if (phrase.ERASE() is not null)
                placing = placing with { Behavior = placing.Behavior | ScreenBehavior.EraseScreen };
            else if (phrase.screenForegroundColorClause() is { } foreground)
                placing = placing with { Foreground = Color(foreground, statement, "FOREGROUND-COLOR", order) };
            else if (phrase.screenBackgroundColorClause() is { } background)
                placing = placing with { Background = Color(background, statement, "BACKGROUND-COLOR", order) };
            else if (OptionOf(phrase) is { } option)
                placing = With(placing, option);
        }
        return refused ? null : placing;

        void Once(BoundOperand? before, string word, ParserRuleContext phrase)
        {
            if (before is null) return;
            Refuse(statement, $"{word} phrase", phrase, "gives the operand a second position");
            refused = true;
        }

        BoundOperand? Number(ParserRuleContext at, string verb, string phrase, OperandOrder.Sequence sequence)
        {
            var operand = NumberOf(at.GetRuleContext<Core.IntegerLiteralContext>(0), at.GetRuleContext<Core.SendingIdentifierContext>(0) is { } identifier
                ? (ParserRuleContext)identifier.GetChild(0) : null, verb, phrase, sequence);
            refused |= operand is null;
            return operand;
        }

        BoundOperand? Color(ParserRuleContext clause, string verb, string phrase, OperandOrder.Sequence sequence)
        {
            var operand = NumberOf(clause.GetRuleContext<Core.IntegerLiteralContext>(0), clause.GetRuleContext<Core.DataReferenceContext>(0), verb, phrase, sequence);
            refused |= operand is null;
            if (operand is not BoundNumericLiteral { Text: var text } || text.TrimStart('0') is "" or [>= '1' and <= '7']) return operand;
            Refuse(verb, $"{phrase} phrase", clause, "is no color: a color is a number from 0 to 7");
            refused = true;
            return operand;
        }
    }

    /// <summary>The number of a position or a color: an integer, a constant-name that stands for one, or an identifier of an integer item. Null after a report.</summary>
    private BoundOperand? NumberOf(Core.IntegerLiteralContext? integer, ParserRuleContext? identifier, string statement, string phrase, OperandOrder.Sequence order)
    {
        if (integer is not null) return new BoundNumericLiteral(integer.Digits());
        if (identifier is Core.DataReferenceContext constant && ctx.Data.Constants.ConstantOf(constant) is not null)
            return ctx.Data.IntegerOperands.ConstantIntegerText(constant, constant.cobolWord(), statement) is { } digits ? new BoundNumericLiteral(digits) : null;
        var operand = order.Operand(() => host.SendingId.BindFormat(identifier!, statement));
        if (operand is BoundOperandError) return null;
        if (OperandClass.IsIntegerOperand(operand)) return operand;
        Refuse(statement, $"{phrase} phrase", identifier!, "is not an integer item");
        return null;
    }

    private void Refuse(string statement, string part, ParserRuleContext written, string why)
    {
        using var _ = ctx.Edition.At(written);
        ctx.Edition.Error(DiagnosticArms.PositionedScreenOperand.OperandOfStatementAtScreenPosition, statement, part, WrittenSource.Of(written), why);
    }

    /// <summary><paramref name="placing"/> with what <paramref name="option"/> asks. An option of the ACCEPT's field says nothing in a DISPLAY, whose engine reads none of them.</summary>
    private static ScreenPlacing With(ScreenPlacing placing, ScreenStatementOption option)
    {
        const ScreenAttributes intensities = ScreenAttributes.Highlight | ScreenAttributes.Lowlight;
        return option switch
        {
            ScreenStatementOption.Highlight => placing with { Attributes = placing.Attributes & ~intensities | ScreenAttributes.Highlight },
            ScreenStatementOption.Lowlight => placing with { Attributes = placing.Attributes & ~intensities | ScreenAttributes.Lowlight },
            ScreenStatementOption.Blink => placing with { Attributes = placing.Attributes | ScreenAttributes.Blink },
            ScreenStatementOption.Bell => placing with { Attributes = placing.Attributes | ScreenAttributes.Bell },
            ScreenStatementOption.ReverseVideo => placing with { Attributes = placing.Attributes | ScreenAttributes.ReverseVideo },
            ScreenStatementOption.Underline => placing with { Attributes = placing.Attributes | ScreenAttributes.Underline },
            ScreenStatementOption.Auto => placing with { Behavior = placing.Behavior | ScreenBehavior.Auto },
            ScreenStatementOption.Secure => placing with { Behavior = placing.Behavior | ScreenBehavior.Secure },
            ScreenStatementOption.Full => placing with { Behavior = placing.Behavior | ScreenBehavior.Full },
            ScreenStatementOption.Required => placing with { Behavior = placing.Behavior | ScreenBehavior.Required },
            ScreenStatementOption.None or ScreenStatementOption.Update or ScreenStatementOption.Conversion => placing,
            _ => throw new ArgumentOutOfRangeException(nameof(option), option, "no option of a statement at a screen position"),
        };
    }
}
