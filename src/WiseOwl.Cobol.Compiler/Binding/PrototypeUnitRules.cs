// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// The one home of the prototype source-unit rules. ISO §2023:10.6 writes the rules once for all
/// three prototype kinds, "The following restrictions apply to program prototypes, function prototypes, and
/// method prototypes" (§2023:10.6.2 SR4), so they are screened once here and every prototype-bearing construct asks:
/// <list type="bullet">
/// <item><b>§2023:10.6.2 SR4 a)-f)</b>, the body of a prototype (<see cref="ScreenBody"/>, COBOL2272). Called by
/// <c>ProgramIdParagraphBinder.Bind</c> for a PROGRAM-ID or FUNCTION-ID prototype and by <c>OoClassTable</c> for an
/// interface's method prototypes. Every prototype kind gets all of them, so a FUNCTION
/// prototype carrying WORKING-STORAGE or procedure statements is refused rather than compiling clean while its
/// statements silently vanish (a prototype emits no body).</item>
/// <item><b>§2023:10.6.1's source-unit formats</b> are screened elsewhere: every unit kind, the two prototype kinds and
/// the program and function definitions, by the one table in <see cref="SourceUnitShape"/>
/// (COBOL2274).</item>
/// <item><b>§2023:10.6.2 SR1</b>, prototypes precede every other source unit of the compilation group
/// (<see cref="ScreenOrder"/>, COBOL2273).</item>
/// </list>
/// §2023:10.6.2 SR2 / SR3 (the prototype-and-definition signature pair) live beside the tables that pair them,
/// <c>CompilationGroupRules.CheckPrototypeSignaturePairs</c>, because they need the bound LINKAGE descriptions.
/// </summary>
internal static class PrototypeUnitRules
{
    /// <summary>§2023:10.6.2 SR4 a)-f) over the four parts a prototype may carry. <paramref name="what"/> names the
    /// prototype in the message (<c>PROGRAM-ID 'P' IS PROTOTYPE</c>, <c>interface 'I', method 'M'</c>).
    /// <para>One diagnostic per misplaced part of a method prototype. A method prototype is a method
    /// definition (§2023:9.3.7: "Method definitions within an interface definition define method prototypes"), so the
    /// method-definition placement tables screen it as they screen every method (<c>OoDataBinder.BindMethodData</c>):
    /// <see cref="OoEnvironmentRules"/> refuses its CONFIGURATION SECTION (§2023:12.3.3 SR2) and INPUT-OUTPUT SECTION
    /// (§2023:12.4.3 SR1), and <see cref="OoDefinitionRules"/> its FILE, WORKING-STORAGE, REPORT and SCREEN sections
    /// (§2023:13.4.3 / §2023:13.5.3 / §2023:13.8.3 / §2023:13.9.3 SR1). For a <paramref name="methodPrototype"/> this screen
    /// asks only the restrictions no method rule covers: a) the ARITHMETIC clause, e) the LOCAL-STORAGE SECTION (a method
    /// definition's own section, refused in a prototype by SR4 e) alone) and f) the procedure body. b) and c) restrict
    /// paragraphs of a section the method rule refuses whole, and d) and the rest of e) are that rule's own sections, so
    /// asking them here too would draw two errors for one section.</para></summary>
    internal static void ScreenBody(string what, Core.OptionsParagraphContext? options,
        Core.EnvironmentDivisionContext? environment, Core.DataDivisionContext? data,
        Core.ProcedureDivisionContext? procedure, bool methodPrototype, EditionContext edition)
    {
        void Refuse(ParserRuleContext at, DiagnosticMessage message)
        {
            using var _ = edition.At(at);
            edition.Error(message);
        }

        // a) "The identification division shall not contain an ARITHMETIC clause."
        foreach (var clause in options?.optionsClause() ?? [])
            if (clause.arithmeticClause() is { } arithmetic)
                Refuse(arithmetic, DiagnosticArms.PrototypeBody.PrototypeIdentificationDivisionNotContainArithmetic.With(what));

        if (!methodPrototype && environment?.configurationSection() is { } configuration)
            foreach (var paragraph in configuration.configurationParagraph())
            {
                // b) "The environment division shall not contain an object-computer paragraph."
                if (paragraph.objectComputerParagraph() is { } objectComputer)
                    Refuse(objectComputer, DiagnosticArms.PrototypeBody.PrototypeEnvironmentDivisionNotContainObject.With(what));
                // c) "The only clauses that may be specified in the SPECIAL-NAMES paragraph are the ALPHABET
                //    clause, the CURRENCY clause, the DECIMAL-POINT clause, the LOCALE clause, and the
                //    SYMBOLIC-CHARACTERS clause." (§2023:10.6.2 SR4c; §2014:10.6.2 SR4c and §2002:10.5.2 SR5c list
                //    only the LOCALE, CURRENCY and DECIMAL-POINT clauses: DialectBehavior.PrototypeSpecialNamesAdmitAlphabetAndSymbolic.)
                //    An unrecognized clause is refused BY NAME elsewhere
                //    (ClosedFormatPass, COBOL1970), so it is not reported twice here.
                foreach (var entry in paragraph.specialNamesParagraph()?.specialNameEntry() ?? [])
                    if (!AdmittedInPrototype(entry, edition))
                        Refuse(entry, DiagnosticArms.PrototypeBody.OnlyClausesPrototypeSpecialNamesParagraph.With(what));
            }
        // d) "The environment division shall not contain an input-output section."
        if (!methodPrototype && environment?.inputOutputSection() is { } io)
            Refuse(io, DiagnosticArms.PrototypeBody.PrototypeEnvironmentDivisionNotContainInput.With(what));

        // e) "The data division may contain only a linkage section."
        if (data is not null)
            foreach (var (section, kind) in ((ParserRuleContext?, OoDataSection)[])[(data.fileSection(), OoDataSection.File),
                         (data.workingStorageSection(), OoDataSection.WorkingStorage),
                         (data.localStorageSection(), OoDataSection.LocalStorage), (data.reportSection(), OoDataSection.Report),
                         (data.screenSection(), OoDataSection.Screen)])
                if (section is not null && !(methodPrototype && OoDefinitionRules.RefusedBy(OoDefinition.Method, kind) is not null))
                    Refuse(section, DiagnosticArms.PrototypeBody.PrototypeDataDivisionMayContainOnly.With(what));

        // f) "The procedure division shall contain only a procedure division header."
        if (procedure is not null
            && (procedure.declarativePart().Length > 0 || procedure.sentence().Length > 0
                || procedure.paragraphDefinition().Length > 0 || procedure.sectionDefinition().Length > 0))
            Refuse(procedure, DiagnosticArms.PrototypeBody.PrototypeProcedureDivisionContainOnlyProcedure.With(what));
    }

    private static bool AlphabetAndSymbolicAdmitted(EditionContext edition) =>
        DialectBehaviors.IsActive(DialectBehavior.PrototypeSpecialNamesAdmitAlphabetAndSymbolic, edition.DialectLevel);

    private static bool AdmittedInPrototype(Core.SpecialNameEntryContext e, EditionContext edition) =>
        e.currencySignClause() is not null || e.decimalPointClause() is not null || e.localeClause() is not null
        || e.unrecognizedClause() is not null
        || (AlphabetAndSymbolicAdmitted(edition)
            && (e.alphabetClause() is not null || e.symbolicCharactersClause() is not null));

    /// <summary>§2023:10.6.2 SR1: "Within a compilation group, function-prototypes and program-prototypes shall precede
    /// all other types of source units." Walked over the group's children in source order, so a class or
    /// interface definition counts as an "other type" exactly like a program or function definition. A compilation of several sources
    /// asks it of each (<see cref="EditionContext.Sources"/>): their order is the compiler's, not the programmer's.</summary>
    internal static void ScreenOrder(Core.CompilationGroupContext group, EditionContext edition)
    {
        bool sawOther = false;
        int source = 0;
        foreach (var child in group.children ?? [])
        {
            while (source < edition.Sources.Count && child is ParserRuleContext { Start.Line: var line } && edition.Sources[source].FirstLine <= line)
            {
                sawOther = false;
                source++;
            }
            if (child is Core.ProgramUnitContext unit
                && unit.identificationDivision()?.identificationBody() is { } id
                && (id.programIdParagraph()?.prototypePhrase() ?? id.functionIdParagraph()?.prototypePhrase()) is { } tail)
            {
                if (!sawOther) continue;
                using var _ = edition.At(tail);
                edition.Error(DiagnosticArms.PrototypeOrder.WithinCompilationGroupFunctionPrototypesProgram);
            }
            else if (child is ParserRuleContext)
                sawOther = true;
        }
    }
}
