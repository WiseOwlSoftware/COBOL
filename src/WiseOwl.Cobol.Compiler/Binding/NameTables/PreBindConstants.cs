// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

using Core = CobolParserCore;

/// <summary>The one reading of a constant-name before any data division binds. An AS phrase's
/// literal (§2023:8.3.2.2; <c>externalizedNamePhrase</c>) may be a constant-name (§2023:13.10.3 SR2), and three of its readers run
/// before the constant entry it names is bound: the unit builder (PROGRAM-ID / FUNCTION-ID, <c>ProgramIdParagraphBinder.Bind</c>),
/// the class table (CLASS-ID, INTERFACE-ID, METHOD-ID, a prototype method, <c>OoClassTableBuilder.Build</c>) and the OO
/// repository scope (a REPOSITORY class- or interface-specifier, <c>RepositoryScope</c>). They read the constant
/// entry from the parse tree here; the readers inside the data bind ask <c>DataBinder.ReadConstant</c>, which binds the
/// same entry. Both decode through the same two functions (<see cref="ConstantOperandEvaluator.LiteralTokenValue"/>,
/// <see cref="ConstantOperandEvaluator.VariableStringValue"/>), so they agree on every constant they both can see.
/// <para>It is a type of the name tables' namespace:
/// a constant-name written in an AS phrase is a reference, and the namespace
/// holds the binder's only comparison of names. It is static because no table exists yet: the unit's binder is made after these
/// readers run. It takes the word as the parser read it, and, like
/// <see cref="SymbolTable.Identify{T}(Antlr4.Runtime.ParserRuleContext, NameClassOf{T}, bool, NameReach, ReportSite)"/>, keys that one token.</para>
/// <para>The scope is the source element whose paragraph carries the word (§2023:13.10.3 SR2 names the constant-name the
/// element declares): its own DATA DIVISION, and for a method definition the containing factory or object definition's
/// too, §2023:11.7.4 GR5, "If a given user-defined word is defined in the data division of this method definition and in
/// the data division of the containing object definition, the use of that word in this method refers to the
/// declaration in this method", so the method's own entry is read first. No containing program is read: no pre-bind
/// position stands in a contained program, §2023:11.10.3 SR2 ("Literal-1 shall not be specified in a program that is
/// contained within another program"), §2023:12.3.3 SR1 ("The configuration section shall not be specified in a program that
/// is contained within another program"), and a CLASS-ID, INTERFACE-ID or class REPOSITORY has no DATA DIVISION of its
/// own, so a word there names no constant. A data-name of the same spelling declared nearer is the item the word names,
/// never a constant.</para>
/// <para>It reports nothing: a constant entry's own faults are the data bind's to report, once, at the entry
/// (<see cref="ConstantReadingKind.Refused"/>).</para></summary>
internal static class PreBindConstants
{
    /// <summary>The constant the word <paramref name="written"/> names where it is written, before any data division binds.</summary>
    /// <param name="written">The word, whose place in the tree says which source element's constants it can name.</param>
    /// <param name="variables">The compilation group's &gt;&gt;DEFINE timeline, for a FROM constant (§2023:13.10.2).</param>
    internal static ConstantReading Identify(Core.CobolWordContext written,
        DirectiveTimeline<CompilationVariableEvent> variables) => ConstantBeforeBind(written, variables, hops: 0);

    /// <summary>The longest chain of constant entries, each written AS the next one's name, that is read through; a
    /// longer chain is a circular dependence (ISO §2023:13.10.3 SR5), which the data bind reports at the entry.</summary>
    private const int MaxHops = 64;

    private static ConstantReading ConstantBeforeBind(Core.CobolWordContext written,
        DirectiveTimeline<CompilationVariableEvent> variables, int hops)
    {
        var name = NameKeys.Key(written.GetText());
        for (RuleContext? c = written; c is not null; c = c.Parent)
        {
            if (DataDivisionOf(c) is { } dd)
            {
                foreach (var (entryName, body, line) in Entries(dd))
                {
                    if (NameKeys.Key(entryName) != name) continue;
                    // A data-name declared in this element is the item the word names (§2023:11.7.4 GR5's nearer
                    // declaration; §2023:8.4.6), never a constant of an enclosing element.
                    return body is null ? ConstantReading.NotAConstant : ValueOf(body, line, written.GetText(), variables, hops);
                }
            }
            // §2023:11.7.4 GR5: a method sees its factory / object definition's data; every other source element is the
            // end of the walk.
            if (c is Core.ProgramUnitContext or Core.NestedProgramContext or Core.ClassDefinitionContext
                    or Core.InterfaceDefinitionContext or Core.FactoryParagraphContext or Core.ObjectParagraphContext)
                break;
        }
        return ConstantReading.NotAConstant;
    }

    private static Core.DataDivisionContext? DataDivisionOf(RuleContext c) => c switch
    {
        Core.ProgramUnitContext p => p.dataDivision(),
        Core.NestedProgramContext n => n.dataDivision(),
        Core.MethodDefinitionContext m => m.dataDivision(),
        Core.FactoryParagraphContext f => f.dataDivision(),
        Core.ObjectParagraphContext o => o.dataDivision(),
        _ => null,
    };

    /// <summary>Every named entry of <paramref name="dd"/> in source order: a constant entry with its body, or a data
    /// description entry with a null body.</summary>
    private static IEnumerable<(string Name, Core.ConstantEntryBodyContext? Body, int Line)> Entries(
        Core.DataDivisionContext dd)
    {
        var pending = new Stack<Antlr4.Runtime.Tree.IParseTree>();
        pending.Push(dd);
        while (pending.Count > 0)
        {
            var node = pending.Pop();
            switch (node)
            {
                case Core.DataDescriptionEntryContext e when e.dataName()?.GetText() is { } n:
                    yield return (n, e.dataDescriptionBody()?.constantEntryBody(), e.Start.Line);
                    break;
                case Core.ConstantEntryContext k when k.dataName()?.GetText() is { } n:
                    yield return (n, k.constantEntryBody(), k.Start.Line);
                    break;
            }
            for (int i = node.ChildCount - 1; i >= 0; i--) pending.Push(node.GetChild(i));
        }
    }

    /// <summary>The literal a constant entry's operand stands for (§2023:13.10.4 GR1/GR2). A numeric form, an arithmetic
    /// expression (a single numeric literal included, §2023:13.10.3 SR1) or a LENGTH / BYTE-LENGTH phrase (GR3-GR6), is of
    /// class numeric; its value is no reader's business here, because every pre-bind position admits only the
    /// alphanumeric and national classes.</summary>
    private static ConstantReading ValueOf(Core.ConstantEntryBodyContext body, int line, string name,
        DirectiveTimeline<CompilationVariableEvent> variables, int hops)
    {
        string where = $"constant entry '{name}'";
        if (body.cobolWord() is { } variable)   // FROM compilation-variable-name-1, read as of the entry's line
        {
            if (variables.DefinitionAt(variable.GetText(), line) is not { Value: { } value })
                return ConstantReading.Refused;   // §2023:13.10.3 SR8, reported at the entry
            return ConstantReading.Of(value.Category == CtCategory.Numeric
                ? new ConcatFolder.Folded(PicCategory.Numeric, value.Text)
                : ConstantOperandEvaluator.VariableStringValue(value, where));
        }
        // An operand written as one constant-name is that constant's literal-1 (§2023:13.10.3 SR2, §2023:13.10.4 GR1), whatever its
        // class - the data bind's ConstantEntryBinder.ConstantLiteralOperand reading, so the two agree.
        if (SoleOperand.DataRef(body.constantValue()?.arithmeticExpression()) is { } word
            && word.dataReferenceSuffix().Length == 0 && word.cobolWord() is { } spelled)
        {
            if (hops >= MaxHops) return ConstantReading.Refused;
            var named = ConstantBeforeBind(spelled, variables, hops + 1);
            if (named.Kind != ConstantReadingKind.NotAConstant) return named;
        }
        if (body.constantValue()?.nonNumericLiteral() is not { } nn)
            return ConstantReading.Of(new ConcatFolder.Folded(PicCategory.Numeric, body.constantValue()?.GetText() ?? ""));
        if (ConstantEntryBinder.IsLevel78(body) && nn.figurativeConstant() is { } figurative
            && ConcatFolder.FigurativeChar(figurative, PicCategory.Alphanumeric, LiteralEnvironment.Unscoped) is { } character)
            return ConstantReading.Of(new ConcatFolder.Folded(figurative.zeroWord() is null ? PicCategory.Alphanumeric : PicCategory.Numeric, character.ToString()));
        if (nn.figurativeConstant() is not null || nn.predefinedNull() is not null)
            return ConstantReading.Refused;   // §2023:13.10.3 SR6 / SR7, reported at the entry
        if (nn.concatenationExpression() is { } ce)
        {
            // Folded reporting nothing: a fault of the operand is the entry's to report (the data bind does).
            return ConcatFolder.FoldOrNull(ce, LiteralEnvironment.Unscoped) is { } folded ? ConstantReading.Of(folded) : ConstantReading.Refused;
        }
        return ConstantReading.Of(ConstantOperandEvaluator.LiteralTokenValue(nn, where));
    }
}
