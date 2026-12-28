// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.NameTables;                // EditionContext, the At(ParserRuleContext) cursor
using WiseOwl.Cobol.Editions.Diagnostics;   // DiagnosticCatalog
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;     // CobolParserCore

namespace WiseOwl.Cobol.Compiler.Validation;

using Core = CobolParserCore;

/// <summary>
/// The one screen of ISO §2023:10.7.3: every end marker of every source unit, asked once, over the raw parse tree.
/// The general format (§2023:10.7.2) prints nine alternatives; the syntax rules pair each with the ID
/// paragraph of the definition it ends:
/// <list type="bullet">
/// <item>SR1, "An end marker shall be present in every source unit that contains, is contained in, or precedes
/// another source unit."</item>
/// <item>SR2 / SR7 / SR8 / SR9, program-name-1, user-function-name-1, program-prototype-name-1 and
/// function-prototype-name-1 "shall be identical to" the name the PROGRAM-ID / FUNCTION-ID paragraph declared;
/// SR4 / SR6 the same of END CLASS and END INTERFACE.</item>
/// <item>SR3, the END PROGRAM marker of a program whose PROGRAM-ID is stated inside another program "shall
/// precede" the container's.</item>
/// <item>SR5, "Method-name-1 shall be identical to the method-name declared in the corresponding METHOD-ID
/// paragraph. If the PROPERTY phrase is specified in the METHOD-ID paragraph, method-name-1 shall be
/// omitted."</item>
/// </list>
/// <para>A missing marker is named by the PROGRAM that lacks it. The stream carries the marker where the program ends
/// (<c>MissingProgramMarkers</c>), and this pass reads the markers the source writes, as a sequence, each against the
/// programs still open (<see cref="ScreenPrograms"/>).</para>
/// <para>Why one walk, pre-bind. The grammar pairs every marker with the innermost open definition, so a wrong
/// name, a reversed nesting or a missing marker parses: §2023:10.7.4 GR1 ("An end marker indicates the end of the
/// specified source unit") then means the program does not say what the parse assumed. The rule lives here alone, for every
/// kind of definition: programs and functions, classes, interfaces, and methods (the interface's method prototypes and
/// PROPERTY methods included). A pure syntax
/// rule over the tree needs nothing the binder produces, so it runs beside <see cref="LevelNumberPass"/>, before
/// binding: over every definition the source states, parameterized skeletons included (an expansion is renamed
/// at both ends, so it is never asked again).</para>
/// <para>The marker's keyword (END PROGRAM versus END FUNCTION) and the presence of the unconditionally printed
/// markers of the prototype and function formats are §2023:10.6.1's, asked by <c>SourceUnitShape</c>; SR1 here is the
/// positional rule a program definition's bracketed marker answers to.</para>
/// </summary>
internal static class EndMarkerPass
{
    /// <summary>One PROGRAM-ID / FUNCTION-ID unit, whichever of the two grammar rules (<c>programUnit</c>, a unit of
    /// the compilation group; <c>nestedProgram</c>, a contained one) parsed it.</summary>
    private readonly record struct ProgramShape(
        Core.IdentificationDivisionContext Id, Core.NestedProgramContext[] Nested, Core.EndProgramHeaderContext? End);

    /// <summary>Screen every end marker in the group's raw parse tree.</summary>
    internal static void Run(Core.CompilationGroupContext tree, EditionContext edition)
    {
        var units = (tree.children?.OfType<ParserRuleContext>() ?? []).ToList();
        // Consecutive program units are read as one text: a marker may end a program before the one it follows.
        var programs = new List<ProgramShape>();
        foreach (var unit in units)
        {
            if (unit is Core.ProgramUnitContext p)
            {
                programs.Add(new(p.identificationDivision(), p.nestedProgram(), p.WrittenEnd()));
                continue;
            }
            ScreenPrograms(programs, precedeAnother: true, edition);
            programs.Clear();
            if (unit is Core.ClassDefinitionContext c) ScreenClass(c, edition);
            else if (unit is Core.InterfaceDefinitionContext f) ScreenInterface(f, edition);
        }
        ScreenPrograms(programs, precedeAnother: false, edition);
    }

    /// <summary>One PROGRAM-ID or FUNCTION-ID definition: the name its ID paragraph declares, and the steps of the definitions it
    /// contains, at any depth, <paramref name="First"/> the first of them in <paramref name="Text"/>, the steps of the whole run.</summary>
    private sealed record Unit(Core.ProgramNameContext Declared, ParserRuleContext Paragraph, bool IsProgram, bool IsPrototype, List<Step> Text, int First)
    {
        /// <summary>The step after the last one of the contained definitions.</summary>
        public int End { get; set; } = First;

        /// <summary>Whether it contains a definition.</summary>
        public bool Contains => End > First;

        /// <summary>The names of the definitions it contains, at any depth.</summary>
        public IEnumerable<Core.ProgramNameContext> Contained => Text.GetRange(First, End - First).Select(static s => s.Opens?.Declared).OfType<Core.ProgramNameContext>();

        /// <summary>SR1 is asked of a program definition alone: its format brackets the end marker (§2023:10.6.1); the other three
        /// formats print it unconditionally, and <c>SourceUnitShape</c> asks that.</summary>
        public bool AnswersToTheMarkerRule => IsProgram && !IsPrototype;
    }

    /// <summary>One step of the text: a definition opens (<paramref name="Opens"/>), or an end marker is written.</summary>
    private readonly record struct Step(Unit? Opens, Core.ProgramNameContext? Marker);

    /// <summary>Screen the end markers of a run of program units and of everything they contain: each marker, in source order,
    /// against the definitions still open. <paramref name="precedeAnother"/>: a class or interface follows the run.</summary>
    private static void ScreenPrograms(IReadOnlyList<ProgramShape> shapes, bool precedeAnother, EditionContext edition)
    {
        List<Step> steps = [];
        foreach (var shape in shapes) AddSteps(shape, steps);
        var last = steps.FindLast(static s => s.Opens is not null).Opens;
        var open = new List<Unit>();   // the innermost last
        for (int i = 0; i < steps.Count; i++)
        {
            if (steps[i].Opens is { } opened) { open.Add(opened); continue; }
            if (steps[i].Marker is not { } marker || open.Count == 0) continue;
            int ended = open.FindLastIndex(u => EndMarkerNames.Agrees(marker, u.Declared));
            // The marker of a containing program, and no marker after it of the programs still open inside: those programs
            // have none (SR1). With one of theirs written later, the markers are in the wrong order (SR3).
            if (ended >= 0 && ended < open.Count - 1)
            {
                var inner = open.GetRange(ended + 1, open.Count - ended - 1);
                if (inner.All(static u => u.AnswersToTheMarkerRule)
                    && !steps.Skip(i + 1).Any(s => s.Marker is { } later && inner.Any(u => EndMarkerNames.Agrees(later, u.Declared))))
                {
                    foreach (var u in inner) ReportMissing(u, "is contained in", nesting: true, edition);
                    open.RemoveRange(ended + 1, inner.Count);
                }
            }
            var innermost = open[^1];
            open.RemoveAt(open.Count - 1);
            if (!EndMarkerNames.Agrees(marker, innermost.Declared))
                ReportMismatch(marker, innermost, outOfOrder: ended >= 0 || EndMarkerNames.NamesAny(marker, innermost.Contained), edition);
        }
        foreach (var u in open.Where(static u => u.AnswersToTheMarkerRule))
            if (u.Contains) ReportMissing(u, "contains", nesting: true, edition);
            else if (precedeAnother || !ReferenceEquals(u, last)) ReportMissing(u, "precedes", nesting: false, edition);
    }

    /// <summary>Adds the definitions and end markers of <paramref name="shape"/> to <paramref name="steps"/> in source order. A unit the parser could not recover an ID
    /// paragraph for has no declared name to compare, and its text is not read: the syntax error already reported is the
    /// diagnostic.</summary>
    private static void AddSteps(ProgramShape shape, List<Step> steps)
    {
        var body = shape.Id?.identificationBody();
        var pid = body?.programIdParagraph();
        var fid = body?.functionIdParagraph();
        if ((pid?.programName() ?? fid?.programName()) is not { } declared) return;
        var unit = new Unit(declared, (ParserRuleContext?)pid ?? fid!, pid is not null, (pid?.prototypePhrase() ?? fid?.prototypePhrase()) is not null, steps, steps.Count + 1);
        steps.Add(new(unit, null));
        foreach (var n in shape.Nested) AddSteps(new(n.identificationDivision(), n.nestedProgram(), n.WrittenEnd()), steps);
        unit.End = steps.Count;
        if (shape.End?.programName() is { } marker) steps.Add(new(null, marker));
    }

    /// <summary>SR1 for a program with no end marker, named by its own PROGRAM-ID. <paramref name="position"/> is what the rule says of
    /// it; COBOL-85 has one rule for a program that contains or is contained in another (<paramref name="nesting"/>) and one for a
    /// program that precedes another.</summary>
    private static void ReportMissing(Unit unit, string position, bool nesting, EditionContext edition)
    {
        string name = WrittenSource.Of(unit.Declared);   // as written, for the messages
        // At COBOL-85 the reason is the rule cited, worded as 1985 words it.
        // §2002:10.6.2 SR1 and §2014:10.7.2 SR1 print 2023's sentence.
        Report(unit.Paragraph, (nesting
            ? DiagnosticArms.EndMarkerRule.ProgramIdAnotherSourceUnitEnd
            : DiagnosticArms.EndMarkerRule.ProgramIdAnotherSourceUnitEndMarker).With(name,
            position, nesting
                    ? "the end program header must be present in every program which either contains or is contained within another program"
                    : "all separately compiled source programs in a sequence of programs must be terminated by an end program header "
                      + "except for the last program in the sequence"), edition);
    }

    /// <summary>A marker that does not name the innermost open definition: SR3 where it names another program of the same nesting
    /// (<paramref name="outOfOrder"/>), otherwise the name rule of the definition's kind.</summary>
    private static void ReportMismatch(Core.ProgramNameContext marker, Unit unit, bool outOfOrder, EditionContext edition)
    {
        string name = WrittenSource.Of(unit.Declared);
        string paragraph = unit.IsProgram ? "PROGRAM-ID" : "FUNCTION-ID";
        if (outOfOrder)
        {
            Report(marker, DiagnosticArms.EndMarkerRule.EndProgramMarkerReferencingProgramWhose.With(unit.IsProgram ? "PROGRAM" : "FUNCTION",
                WrittenSource.Of(marker), paragraph, name), edition);
            return;
        }
        var (rule, noun) = (unit.IsProgram, unit.IsPrototype) switch
        {
            (true, false) => ("SR2", "program-name"),
            (true, true) => ("SR8", "program-prototype-name"),
            (false, false) => ("SR7", "user-function-name"),
            (false, true) => ("SR9", "function-prototype-name"),
        };
        Report(marker, DiagnosticArms.EndMarkerRule.EndMarkerNamesDeclaredParagraphEnds.With(WrittenSource.Of(marker), noun, paragraph,
            name, rule), edition);
    }

    private static void ScreenClass(Core.ClassDefinitionContext c, EditionContext edition)
    {
        var declared = c.classIdParagraph()?.className(0);
        var endName = c.endClassHeader()?.className();
        if (declared is not null && endName is not null && !EndMarkerNames.Agrees(endName, declared))
            Report(endName, DiagnosticArms.EndMarkerRule.EndClassEndsClassId1.With(WrittenSource.Of(endName), WrittenSource.Of(declared),
                edition.Edition.ObjectClassName), edition);
        foreach (var m in (c.factoryParagraph()?.methodDefinition() ?? []).Concat(c.objectParagraph()?.methodDefinition() ?? []))
            ScreenMethod(m, edition);
    }

    private static void ScreenInterface(Core.InterfaceDefinitionContext f, EditionContext edition)
    {
        // `interfaceName()` lists the INTERFACE-ID name, then the INHERITS names, then the END INTERFACE name.
        var names = f.interfaceName();
        if (names.Length > 1 && f.END() is not null && !EndMarkerNames.Agrees(names[^1], names[0]))
            Report(names[^1], DiagnosticArms.EndMarkerRule.EndInterfaceEndsInterfaceIdInterface.With(WrittenSource.Of(names[^1]),
                WrittenSource.Of(names[0])), edition);
        foreach (var m in f.methodDefinition())
            ScreenMethod(m, edition);
    }

    /// <summary>SR5, for a method of a class's factory or object definition and for an interface's method prototype
    /// alike: one rule, one arm. With a property selector, <c>methodName()</c> holds only the END METHOD name;
    /// without one, [0] is the METHOD-ID's and [1] (if written) the end marker's.</summary>
    private static void ScreenMethod(Core.MethodDefinitionContext m, EditionContext edition)
    {
        var names = m.methodName();
        if (m.methodPropertySelector() is { } sel)
        {
            if (names.Length > 0)
                Report(names[0], DiagnosticArms.EndMarkerRule.EndMethodNamesPropertyMethodProperty.With(WrittenSource.Of(names[0]),
                    WrittenSource.Of(sel.GetChild(0)).ToUpperInvariant(), WrittenSource.Of(sel.propertyName())), edition);
        }
        else if (names.Length > 1 && !EndMarkerNames.Agrees(names[1], names[0]))
            Report(names[1], DiagnosticArms.EndMarkerRule.EndMethodEndsMethodIdMethod.With(WrittenSource.Of(names[1]),
                WrittenSource.Of(names[0])), edition);
    }

    /// <summary>Report one end-marker rule. <paramref name="message"/> says where each edition states it: for a
    /// rule COBOL-85 has no counterpart of (the class, interface, method and function markers, which COBOL-2002 introduced),
    /// it cites the COBOL-2002 rule at COBOL-85 too. The rule numbers are the same in every edition's
    /// end-marker syntax rules (§2002:10.6.2, §2014:10.7.2, §2023:10.7.3); each edition cites its own clause.</summary>
    private static void Report(ParserRuleContext at, DiagnosticMessage message, EditionContext edition)
    {
        using var _ = edition.At(at);
        edition.Error(message);
    }
}
