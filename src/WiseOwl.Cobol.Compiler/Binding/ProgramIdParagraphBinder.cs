// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>Binds the PROGRAM-ID or FUNCTION-ID paragraph of one source unit (ISO §2023:11.10, §2023:11.5): the unit it declares, with the
/// paragraph's syntax rules.</summary>
internal static class ProgramIdParagraphBinder
{
    /// <summary>Build one <see cref="BoundUnit"/> from a program unit's IDENTIFICATION DIVISION: the DECLARED
    /// name (program-name-1 / user-function-name-1), the EXTERNALIZED name the <c>AS</c> phrase gives it, and the
    /// COMMON / INITIAL / RECURSIVE attributes with their per-edition + placement gates (§2023:11.10.3 SR4–6).
    /// <para>ISO §2023:11.10.4 GR1 keeps the two names DISTINCT — "Program-name-1 names the program declared by this
    /// program definition. Literal-1, if specified, is the name of the program that is externalized to the
    /// operating environment" — so this keeps them in separate fields: one field would
    /// break §2023:10.7.3 SR2's END PROGRAM match, §2023:14.9.4.3 SR15's AS NESTED lookup and the §2023:15.65.4 RV4 MODULE-NAME
    /// determination.</para></summary>
    internal static BoundUnit Bind(
        Core.ProgramUnitContext ctx, BoundUnit? parent, int index, HashSet<string> usedClassNames, EditionContext edition,
        DirectiveTimeline<CompilationVariableEvent> variables)
    {
        var idBody = ctx.identificationDivision()?.identificationBody();
        var pid = idBody?.programIdParagraph();
        var fid = idBody?.functionIdParagraph();
        var nameWord = pid?.programName() ?? fid?.programName();
        string name = nameWord?.GetText() ?? $"PROGRAM{index}";
        // The spelling every message below and the symbol table's program entry print (the lexer's edition spelling may hold a
        // stand-in for a character the edition does not fold).
        string written = CobolWordRule.WrittenSpelling(nameWord, name);
        bool isFunction = pid is null && fid is not null;
        // A signature-only prototype unit — a FUNCTION-ID prototype (M2-UDF-3) or a §2023:11.10.2 Format-2 PROGRAM-ID
        // prototype (§2023:11.10.4 GR6 — program-prototype-name-1 identifies the prototype, literal-1
        // its externalized name, which the AS arm below already reads for either paragraph). ONE grammar node,
        // `prototypePhrase`, answers for both kinds. The COBOL-2002 introduction gates are
        // VersionConformancePass.Run (bound-arm over group.Units — BoundUnit.IsPrototype is drop-proof).
        bool isPrototype = (pid?.prototypePhrase() ?? fid?.prototypePhrase()) is not null;
        string what = $"{(isFunction ? "FUNCTION-ID" : "PROGRAM-ID")} '{written}'{(isPrototype ? " IS PROTOTYPE" : "")}";
        var unitKind = SourceUnitShape.KindOf(isFunction, isPrototype);
        // A unit kind the edition's gate already refuses (COBOL0900 at --std 85) is asked nothing more.
        if (!SourceUnitShape.GateRefuses(unitKind, edition))
        {
            if (isPrototype)
                // §2023:10.6.2 SR4 — the BODY of a prototype, one screen for every prototype kind.
                PrototypeUnitRules.ScreenBody(what,
                    idBody?.identificationParagraph().Select(p => p.optionsParagraph()).FirstOrDefault(o => o is not null),
                    ctx.environmentDivision(), ctx.dataDivision(), ctx.procedureDivision(), methodPrototype: false, edition);
            // §2023:10.6.1 — the SHAPE of EVERY unit kind (containment, end marker, the procedure-division bracket), one
            // table.
            SourceUnitShape.Screen(what, unitKind,
                parent is null ? null : SourceUnitShape.KindOf(parent.IsFunction, parent.IsPrototype), ctx, edition);
        }
        // §2023:11.10.2 Format 1's attribute group is a §2023:5.2.6.4 choice-indicator group — any order, each alternative at
        // most ONCE — and the grammar's `programIdAttribute+` is the superset the only-once half is read from.
        var attributes = pid?.programIdAttributes()?.programIdAttribute() ?? [];
        string group = $"PROGRAM-ID '{written}'";
        using var attributePosition = edition.At(pid);   // the PROGRAM-ID paragraph, for the repeat / 0886 / 0887 messages
        var initialAttr = ChoiceIndicators.AtMostOnce(edition,
            attributes.Where(a => a.commonProgramAttribute().INITIAL_() is not null).ToArray(),
            group, "the INITIAL attribute", "11.10.2", clause2014: "11.10.1", clause2002: "11.9.1", clause1985: "X.3.1.2",
            construct: null);
        var commonAttr = ChoiceIndicators.AtMostOnce(edition,
            attributes.Where(a => a.commonProgramAttribute().COMMON() is not null).ToArray(),
            group, "the COMMON attribute", "11.10.2", clause2014: "11.10.1", clause2002: "11.9.1", clause1985: "X.3.1.2",
            construct: null);
        var recursiveAttr = ChoiceIndicators.AtMostOnce(edition,
            attributes.Where(a => a.commonProgramAttribute().RECURSIVE() is not null).ToArray(),
            group, "the RECURSIVE attribute", "11.10.2", clause2014: "11.10.1", clause2002: "11.9.1", clause1985: null,
            ConstructRegistry.Row(Constructs.ProgramIdRecursive2002));
        bool initial = initialAttr is not null, common = commonAttr is not null, recursive = recursiveAttr is not null;

        // §2023:11.10.3 SR5 / SR6 — the CONTAINER chain ("directly or indirectly contains this program"). SR5 reads the
        // container's EFFECTIVE recursive attribute (the one §2023:11.10.4 GR4 hands down is still "a recursive program");
        // SR6 reads a container's INITIAL clause, which is never inherited. The nearest offending container is named.
        if (initialAttr is not null)
            for (var anc = parent; anc is not null; anc = anc.Parent)
                if (anc.Recursive)
                {
                    using var _ = edition.At(initialAttr);
                    edition.Error(DiagnosticCatalog.ProgramAttributeContainment,
                        $"program '{written}' is INITIAL but is contained in the recursive program '{anc.WrittenName}': the "
                        + "INITIAL clause shall not be specified if any program that directly or indirectly "
                        + "contains this program is a recursive program ("
                        + edition.Edition.CiteRuleFrom2002("§2002:11.9.2 SR5", "§2023:11.10.3 SR5", "§2014:11.10.2 SR5") + ")");
                    break;
                }
        if (recursiveAttr is not null)
            for (var anc = parent; anc is not null; anc = anc.Parent)
                if (anc.Initial)
                {
                    using var _ = edition.At(recursiveAttr);
                    edition.Error(DiagnosticCatalog.ProgramAttributeContainment,
                        $"program '{written}' is RECURSIVE but is contained in the initial program '{anc.WrittenName}': the "
                        + "RECURSIVE clause shall not be specified if any program that directly or indirectly "
                        + "contains this program is an initial program ("
                        + edition.Edition.CiteRuleFrom2002("§2002:11.9.2 SR6", "§2023:11.10.3 SR6", "§2014:11.10.2 SR6") + ")");
                    break;
                }

        // §2023:11.10.2 / §2023:11.5.2's `[ AS literal-1 ]` — the externalized name. Absent, §2023:8.3.2.2 2)
        // externalizes the user-defined word itself, so the two names coincide.
        string externalized = name;
        if ((pid?.externalizedNamePhrase() ?? fid?.externalizedNamePhrase()) is { } asPhrase)
        {
            using var _ = edition.At(asPhrase);
            string kind = isFunction ? "FUNCTION-ID" : "PROGRAM-ID";
            string rule = isFunction ? edition.Edition.CiteRule("§2023:11.5.3 SR1", "§2023:11.5.3 SR1", y2002: "§2002:11.4.2 SR1", y2014: "§2014:11.5.2 SR1") : edition.Edition.CiteRule("§2023:11.10.3 SR1", "§2023:11.10.3 SR1", y2002: "§2002:11.9.2 SR1", y2014: "§2014:11.10.2 SR1");
            // §2023:11.10.3 SR2 — FORMAT 1 only: "Literal-1 shall not be specified in a program that is contained
            // within another program." §2023:8.3.2.2 2) externalizes "program-names of OUTERMOST programs", so a
            // containee has no externalized name for the phrase to give. §2023:11.5.3 states no such rule (a
            // function definition is never contained), so the gate keys on the containment, not the kind.
            if (parent is not null)
                edition.Error(DiagnosticCatalog.ExternalizedNameContained,
                    $"{kind} '{written}' AS {ExternalizedName.Written(asPhrase)}: literal-1 shall not be specified in a "
                    + "program that is contained within another program ("
                    + edition.Edition.CiteRuleFrom2002("§2002:11.9.2 SR2", "§2023:11.10.3 SR2", "§2014:11.10.2 SR2") + ")");
            // The unit's DATA DIVISION is not bound yet, so a constant-name operand (§2023:13.10.3 SR2) is read off the
            // parse tree.
            else if (ExternalizedName.Screen(asPhrase, k => PreBindConstants.Identify(k, variables), edition,
                         DiagnosticCatalog.ExternalizedNameLiteral,
                         $"{kind} '{written}' AS {ExternalizedName.Written(asPhrase)}", "literal-1", rule,
                         LiteralEnvironment.Unscoped) is { } lit1)
                externalized = lit1;
        }

        // program-id-recursive-2002: the pass owns the edition gate (Exec Step E).
        if (initial && recursive)
            edition.Error(DiagnosticCatalog.ProgramInitialRecursiveExclusive,
                $"program '{written}': INITIAL and RECURSIVE are mutually exclusive — the definition format of the PROGRAM-ID "
                + "paragraph prints them as the alternatives of ONE brace "
                + $"({edition.Edition.CiteRuleFrom2002("§2002:11.9.1", "§2023:11.10.2", y2014: "§2014:11.10.1")})");
        if (common && parent is null)
            edition.Error(DiagnosticCatalog.CommonProgramNotContained,
                $"program '{written}': COMMON may be specified only in a CONTAINED program ("
                + edition.Edition.CiteRuleByChain("§2023:11.10.3 SR4", y2002: "§2002:11.9.2 SR4", y2014: "§2014:11.10.2 SR4") + ")");

        // §2023:8.6.6 (:8821) "Functions and methods are always recursive" / §2023:9.4 (:12529) "a user defined
        // function always possesses the recursive attribute and may call itself" — implicit, never the
        // explicit PROGRAM-ID attribute, so it rides AFTER the 0885/0886 gates. Registering Recursive here
        // is what keeps ProgramTable's §2023:14.9.4.4 GR3f re-entry rejection (EC-PROGRAM-RECURSIVE-CALL) from
        // firing on a function's self-activation and selects the per-activation instance model (D3/D4).
        if (isFunction) recursive = true;
        // §2023:11.10.4 GR4: "The RECURSIVE clause specifies that the program AND ANY PROGRAMS
        // CONTAINED WITHIN IT are recursive" — the attribute inherits down the containment tree (parents are
        // built before their children, so one parent read cascades transitively). The inherited attribute is
        // what SR5 reads of a container ("a recursive program"), so an INITIAL containee of a recursive
        // container is the nonconforming source SR5 refuses above — never a legal program carrying both
        // attributes. This is what lets the legal
        // R→C→R→C cycle through GR3f's re-entry check and lets a contained program call ITSELF (§2023:8.4.6.3 SR1's "in
        // the program itself") — both drew EC-PROGRAM-RECURSIVE-CALL / NOT-FOUND without it.
        if (parent is { Recursive: true }) recursive = true;

        string baseName = "_PRG_" + CsNames.WordIdentifier(name);
        string className = baseName;
        for (int n = 2; !usedClassNames.Add(className); n++) className = $"{baseName}_{n}";
        return new BoundUnit
        {
            Name = name, WrittenName = written, ExternalizedName = externalized, ClassName = className,
            SourcePosition = SourceUnitExtent.FirstToken(ctx)?.StartIndex ?? 0,
            DeclaredAt = SourceUnitExtent.FirstToken(ctx) is { } first ? new(first.Line, first.Column) : default,
            Parent = parent, Initial = initial, Common = common, Recursive = recursive,
            IsFunction = isFunction, IsPrototype = isPrototype,
        };
    }
}
