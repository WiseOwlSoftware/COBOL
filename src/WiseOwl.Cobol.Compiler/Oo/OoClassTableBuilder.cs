// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Compiler.Oo;

using Core = CobolParserCore;

/// <summary>
/// ⛔ THE PASS-1 BUILD OF A COMPILATION GROUP'S CLASS TABLE AND ITS STRUCTURAL SCREENS (OO deep-dive D1; docs/rearchitecture/
/// DESIGN-architecture-review.md §8.3 (13)): <see cref="Build"/> makes the <see cref="OoClassTable"/> from every class and
/// interface definition the expansion left (<see cref="OoExpansion.Result"/>), before any unit binds, declaring each name in the group
/// tier (<see cref="ObjectClassNames"/>) and asking the §2023:11.3.3 / §2023:11.6.3 / §2023:11.7.3 rules a definition's header and
/// roster answer alone. A static type: the table holds the result, this type holds nothing.
/// </summary>
internal static class OoClassTableBuilder
{
    /// <summary>
    /// Build the table from the group's class definitions (pass-1: identity + roster only — no data or statement
    /// binding). Structural diagnostics raised here, each through its own <c>DiagnosticCatalog</c> descriptor (one
    /// rule, one code): a class or interface name declared twice (§2023:8.4.6.4 / §2023:8.3.2.2,
    /// <c>OoDefinitionNameNotUnique</c>); an INHERITS or IMPLEMENTS name that resolves to nothing in scope (§2023:11.3.3 SR2
    /// <c>InheritedClassNotInScope</c> — never silently a root class — and §2023:11.6.3 SR2 / §2023:11.4.3 SR1 / §2023:11.8.3 SR1
    /// <c>InterfaceNameNotInScope</c>); the INHERITS clauses' own rules, §2023:11.3.3 SR3 / SR4 / SR5 / SR7 and §2023:11.6.3 SR3
    /// / SR6 (<c>InheritsClauseRule</c>), over every class and interface definition, the parameterized ones
    /// (<paramref name="parameterizedClasses"/>, kept out of the table) included; OVERRIDE / FINAL in a prototype
    /// (§2023:11.7.3 SR2 / SR8); and the two declined Annex A.4.10 items — multiple class inheritance (item 1) and a
    /// method-name defined twice in one definition (item 3: parametric polymorphism, ISO §2023:9.3.5.3, whose support this
    /// implementation does not claim, deep-dive D9).
    /// <para>§2023:9.3.5.3 is "Parametric polymorphism", whose rule 7 is "Parametric polymorphism is an optional feature
    /// in this Working Draft International Standard"; Annex A.4.10 item 3 is "Parametric polymorphism (9.3.5.3)".</para>
    /// <para><paramref name="expansionAssembly"/> is true for the compilation of an expansion's own assembly (<c>ExpansionAssemblies</c>), whose
    /// one class is an expansion though its text names no EXPANDS entry here.</para>
    /// </summary>
    /// <summary>The rule that class and interface definitions within a compilation group have unique names, at the edition in
    /// force: §2002:8.4.5.3 and §2014:8.4.5.3 (one paragraph for both kinds), §2023:8.4.6.4. COBOL-85 has no class.</summary>
    static string UniqueNamesRule(EditionContext edition) =>
        edition.Edition.CiteRuleFrom2002("§2002:8.4.5.3", "§2023:8.4.6.4", "§2014:8.4.5.3");

    internal static OoClassTable Build(OoExpansion.Result expanded, SourceElementScopes elements, SourceMap sources, EditionContext edition,
        CompileInputs inputs, IOoImporter? importer = null, bool expansionAssembly = false)
    {
        var variables = inputs.Variables;
        var classes = expanded.Classes;
        var interfaces = expanded.Interfaces;
        var parameterizedClasses = expanded.ParameterizedClasses;
        var parameterizedInterfaces = expanded.ParameterizedInterfaces;
        var expansionNames = expanded.Names;
        var table = new OoClassTable(elements, expanded.Names, importer, sources, expanded.Skeletons);
        var usedCsNames = new HashSet<string>(StringComparer.Ordinal);

        // §2023:11.3.3 SR1 / §2023:11.6.3 SR1 / §2023:11.7.3 SR1 — the AS phrase's literal, screened by the ONE screen
        // every AS site shares. §2023:11.3.3 SR1 is the outlier: it omits the zero-length
        // exclusion its four siblings carry, so CLASS-ID passes rejectZeroLength: false. Absent, or on a
        // rejected literal, the externalized name IS the declared word, mapped as the implementor defines (§2023:8.3.2.2).
        string Externalized(Core.ExternalizedNamePhraseContext? phrase, string declared,
            string kind, string rule, bool rejectZeroLength = true)
        {
            if (phrase is null) return declared;
            using var _ = edition.At(phrase);
            // No DATA DIVISION is bound yet, so a constant-name operand (§2023:13.10.3 SR2) is read off the parse tree:
            // a METHOD-ID's from its own and its object's or factory's entries (§2023:11.7.4 GR5).
            string? formed = ExternalizedName.Screen(phrase, k => PreBindConstants.Identify(k, variables), edition,
                       DiagnosticCatalog.ExternalizedNameLiteral,
                       $"{kind} '{declared}' AS {ExternalizedName.Written(phrase)}", "literal-1", rule,
                       LiteralEnvironment.Unscoped, rejectZeroLength);
            // The implementor's formation rule (§2023:8.3.2.2): the standard class's own identities are no program's (DOC-A.1-68).
            if (kind is "CLASS-ID" or "INTERFACE-ID"
                && formed?.StartsWith(OoStandardClasses.ReservedIdentityPrefix, StringComparison.OrdinalIgnoreCase) is true)
            {
                edition.Error(DiagnosticCatalog.ExternalizedNameLiteral,
                    $"{kind} '{declared}' AS {ExternalizedName.Written(phrase)}: an externalized name that begins with "
                    + $"\"{OoStandardClasses.ReservedIdentityPrefix}\" names the standard class {OoStandardClasses.BaseName} or one of its "
                    + $"interfaces ({edition.Edition.CiteRuleFrom2002("§2002:8.3.1.1.1", "§2023:8.3.2.2", y2014: "§2014:8.3.1.1.1")})");
                return declared;
            }
            return formed ?? declared;
        }

        // ── INTERFACES first (§2023:11.6) — classes' IMPLEMENTS then resolve regardless of source order ──
        foreach (var ictx in interfaces ?? [])
        {
            string iname = ictx.interfaceName(0).GetText();
            using var atInterface = edition.At(ictx.interfaceName(0));   // every pass-1 report is positioned
            // COBOL-2002 introduction gate: VersionConformancePass ParseArm.VisitInterfaceDefinition (rearch 14g.3,
            // recognition — fires per parse node, so a duplicate/colliding definition dropped below still names its edition).
            var isym = NewInterfaceSymbol(ictx);
            string icsName = isym.ClrName;
            if (table.Names.NamesInterface(isym.Name) || table.Names.NamesClass(isym.Name)
                || !usedCsNames.Add(icsName))
            {
                edition.Error(DiagnosticCatalog.OoDefinitionNameNotUnique,
                    $"duplicate interface definition '{iname}' — interface definitions within a compilation group "
                    + $"shall have unique interface-names ({UniqueNamesRule(edition)})");
                continue;
            }
            table.Names.DeclareInterface(isym, ictx.interfaceName(0).Start);
            table.AddInterface(isym);
            // The END INTERFACE and END METHOD names are §2023:10.7.3 SR6 / SR5, asked by Validation.EndMarkerPass.
            AddPrototypes(isym);
        }
        // The PARAMETERIZED interface definitions: out of the table and every lookup, but interface
        // definitions all the same — their INTERFACE-ID and prototype rules are asked here, their formals bound later.
        // A definition some expansion re-binds is asked through that expansion only (one fact, one diagnostic:
        // ExpansionNames.IsExpanded).
        foreach (var ictx in parameterizedInterfaces ?? [])
        {
            if (expansionNames.IsExpanded(ictx.interfaceName(0).GetText())) continue;
            using var atInterface = edition.At(ictx.interfaceName(0));
            var isym = NewInterfaceSymbol(ictx);
            AddPrototypes(isym);
            table.AddParameterized(isym);
            table.Names.DeclareParameterNames(ictx.ooParameterName());   // bound as itself: its formals are entries (section 6.7.1)
        }

        // The name the table holds a definition under: its word, or an expansion's name in the group (ExpansionNames.GroupNameOf).
        string GroupName(Antlr4.Runtime.ParserRuleContext definition, string word) => expanded.Origins.GetValueOrDefault(definition)?.GroupName ?? word;

        // The C# type a definition emits. An expansion's type is named by its EXTERNALIZED name, which is its identity (§2023:9.3.12): two groups
        // that give it different words name one type, in its own assembly and in either group's. A written definition's is named by its
        // word (what ObjectRefDescriptor.ClrTypeName gives a description with no type name of its own), or, when an expansion of that
        // externalized name takes the word's, by the word and a space, which no externalized name ends in (ExternalizedNames.Form).
        string TypeName(Antlr4.Runtime.ParserRuleContext definition, string word, string externalized) =>
            (expansionAssembly || expanded.Origins.ContainsKey(definition)) && Runtime.ExternalizedNames.Form(externalized) is { Length: > 0 } identity
                ? DataItem.WordIdentifier(identity)
                : DataItem.WordIdentifier(expansionNames.ExpansionTakesTypeNameOf(word) ? word + " " : word);

        // One interface definition's symbol (the table's and the parameterized ones); §2023:11.6.3 SR1 screens the AS literal.
        OoInterfaceSymbol NewInterfaceSymbol(Core.InterfaceDefinitionContext ictx)
        {
            string iname = ictx.interfaceName(0).GetText();
            string externalized = Externalized(ictx.externalizedNamePhrase(), iname,
                "INTERFACE-ID", edition.Edition.CiteRule("§2023:11.6.3 SR1", "§2023:11.6.3 SR1", y2002: "§2002:11.5.2 SR1", y2014: "§2014:11.6.2 SR1"));
            var isym = new OoInterfaceSymbol(GroupName(ictx, iname), TypeName(ictx, iname, externalized), OoSymbolOrigin.Source)
            {
                DeclaredName = iname,
                WrittenName = CobolWordRule.WrittenSpelling(ictx.interfaceName(0), iname),
                ExternalizedName = externalized,
            };
            sources.Add(isym, ictx, expanded.Origins.GetValueOrDefault(ictx));
            return isym;
        }

        // ⛔ THE ONE METHOD-HEADER BUILDER: a method symbol from its METHOD-ID paragraph, for an interface's
        // prototype (owner null), a class's instance method and its factory method alike. A GET/SET PROPERTY METHOD-ID
        // (§2023:11.7.4 GR6/GR7; a prototype too, §2023:11.7.2's format is shared by method definitions and
        // prototypes) joins the roster under the pinned accessor name (§2023:11.7.4 GR1a), so IMPLEMENTS conformance and
        // NameMethodSlots pair a prototype accessor with a class accessor by ONE roster key. §2023:11.7.2 prints
        // [AS literal-1] on the method-name-1 arm only: a property method's name is implementor-defined, so its selector
        // never has one. OVERRIDE and FINAL are a class method's attributes (a prototype's are refused, §2023:11.7.3
        // SR2/SR8). The word is what the METHOD-ID wrote: the method-name, or the property-name of a property method.
        OoMethodSymbol MethodHeader(Core.MethodDefinitionContext m, OoClassSymbol? owner, bool isFactory)
        {
            var sel = m.methodPropertySelector();
            string word = MethodWord(m);
            string written = CobolWordRule.WrittenSpelling(MethodWordNode(m), word);
            string rosterName = RosterName(word);
            var pd = m.procedureDivision();
            // The word's own spelling; a method named like a type that declares its slot is renamed by the one slot-naming
            // rule (NameMethodSlots), once every slot is known.
            var method = new OoMethodSymbol(
                rosterName,
                hasUsing: pd?.usingClause() is not null,
                hasReturning: pd?.returningClause() is not null,
                OoSymbolOrigin.Source)
            {
                ClrName = sel is null ? DataItem.WordIdentifier(word) : rosterName,
                Owner = owner!,
                IsFactory = isFactory,
                HasOverride = owner is not null && m.OVERRIDE() is not null,
                IsFinal = owner is not null && m.FINAL() is not null,
                Accessor = sel is null ? '\0' : sel.GET() is not null ? 'G' : 'S',
                PropertyName = sel is null ? null : word,
                WrittenName = written,
                ExternalizedName = Externalized(m.externalizedNamePhrase(), rosterName, "METHOD-ID", edition.Edition.CiteRule("§2023:11.7.3 SR1", "§2023:11.7.3 SR1", y2002: "§2002:11.6.2 SR1", y2014: "§2014:11.7.2 SR1")),
            };
            return method;

            // A property method's roster name is the pinned accessor name of its property-name (§2023:11.7.4 GR1a).
            string RosterName(string w) => sel is null ? w
                : sel.GET() is not null ? NamingConvention.GetAccessorName(w)
                : NamingConvention.SetAccessorName(w);
        }

        static string MethodWord(Core.MethodDefinitionContext m) => MethodWordNode(m)?.GetText() ?? "?";

        static Antlr4.Runtime.ParserRuleContext? MethodWordNode(Core.MethodDefinitionContext m) =>
            m.methodPropertySelector() is { } sel ? sel.propertyName() : m.methodName().FirstOrDefault();

        // PROTOTYPES (§2023:10.6.2 SR4): a header + optional LINKAGE-only data division, NO procedure body,
        // NO OVERRIDE/FINAL attributes (§2023:11.7.3 SR2/SR8 — the OVERRIDE/FINAL wave's forward obligation).
        void AddPrototypes(OoInterfaceSymbol isym)
        {
            var ictx = sources.Of(isym);
            string iname = isym.Name;
            foreach (var m in ictx.methodDefinition())
            {
                string pname = MethodWord(m);
                using var atPrototype = edition.At(m);
                var pd = m.procedureDivision();
                if (m.OVERRIDE() is not null)
                    edition.Error(DiagnosticCatalog.MethodPrototypeOverrideOrFinal,
                        $"interface '{iname}', method '{pname}': the OVERRIDE phrase shall not be specified in a "
                        + "method prototype (ISO §2023:11.7.3 SR2)");
                if (m.FINAL() is not null)
                    edition.Error(DiagnosticCatalog.MethodPrototypeOverrideOrFinal,
                        $"interface '{iname}', method '{pname}': the FINAL clause shall not be specified in a "
                        + "method prototype (ISO §2023:11.7.3 SR8)");
                // §2023:10.6.2 SR4 (its restrictions a) to f)) — the ONE prototype-body screen every prototype kind shares, asking
                // of a method prototype only what the method placement tables that also screen it do not.
                PrototypeUnitRules.ScreenBody($"interface '{iname}', method '{pname}'", m.optionsParagraph(),
                    m.environmentDivision(), m.dataDivision(), pd, methodPrototype: true, edition);
                var proto = MethodHeader(m, owner: null, isFactory: false);
                sources.Add(proto, m);
                if (!isym.TryAddPrototype(proto))
                    edition.Declined(DiagnosticCatalog.ParametricPolymorphismDeclined,
                        $"interface '{iname}': a second method prototype named '{pname}'");
            }
        }
        // Interface INHERITS resolution + cycle check (§2023:11.6.3 SR2/SR3/SR6). The INHERITS clause of a PARAMETERIZED
        // interface is asked too: nothing resolves to a skeleton, so it cannot close a cycle, and a
        // base written as one of its parameter-names resolves as a formal, which each expansion's own clause answers.
        foreach (var isym in table.InterfaceDefinitions)
        {
            // §2023:11.6.3 SR6: "A given interface-name shall not appear more than once in an INHERITS clause" — the rule is
            // about the WRITTEN NAME (two spellings are one name under the Annex C fold, §2023:8.1.3.2 GR3b/GR4 b)), not the interface it resolves to:
            // two different REPOSITORY names for one externalized interface (§2023:12.3.8.3 — INTERFACE R6X AS "E" and
            // INTERFACE R6Y AS "E") are two interface-names, which no sentence of the standard forbids, so both are
            // legal and name ONE base (docs/CONFORMANCE.md D-INH1).
            var inherits = sources.Of(isym).interfaceName().Skip(1).Take(sources.Of(isym).interfaceName().Length - 2).ToList();
            var repeated = ObjectClassNames.RepeatsAnEarlierWord(inherits);
            for (int k = 0; k < inherits.Count; k++)
            {
                var inhCtx = inherits[k];
                string inh = inhCtx.GetText();
                using var atInherits = edition.At(inhCtx);
                // SR6 is asked of the written list before any name resolves, as the class twin's SR7 is
                // (ScreenInheritsNames): a repeated name that resolves to nothing is the repetition, reported once.
                if (repeated[k])
                {
                    edition.Error(DiagnosticCatalog.InheritsClauseRule,
                        $"interface '{isym.DisplayName}': INHERITS FROM names '{inh}' more than once; a given interface-name "
                        + $"shall not appear more than once in an INHERITS clause ({edition.Edition.CiteRule("§2023:11.6.3 SR6", "§2023:11.6.3 SR6", y2002: "§2002:11.2.2 SR8", y2014: "§2014:11.6.2 SR6")})");
                    continue;
                }
                // §2023:11.6.3 SR2: "Interface-name-2 shall be the name of an interface specified in the REPOSITORY
                // paragraph of this source element" — the class-INHERITS rule's twin, same funnel.
                // A name refused there that the group defines is inherited all the same: the refusal is reported, and the interface the
                // programmer wrote is the recovery (ObjectClassNames.DefinedInterface).
                if (OoNameResolution.Resolve(table.Names, edition, sources.Of(isym), inhCtx, OoNameWant.Interface,
                        $"interface '{isym.DisplayName}': INHERITS FROM", DiagnosticCatalog.InterfaceNameNotInScope.Code,
                        edition.Edition.CiteRuleFrom2002("§2002:11.5.2 SR2", "§2023:11.6.3 SR2", y2014: "§2014:11.6.2 SR2")) is var inherited
                    && (inherited.Interface ?? (inherited.IsFormal ? null : table.Names.DefinedInterface(inh))) is { } b)
                {
                    if (!isym.Inherits.Contains(b)) isym.Inherits.Add(b);   // an alias of a base already inherited adds nothing (one C# base)
                }
                else if (!inherited.IsFormal) isym.NoteInheritanceRefused();
            }
        }
        foreach (var isym in table.Interfaces)
        {
            // isym is on a cycle when it is an interface one of its own inherited interfaces inherits from (or names itself).
            if (!isym.Inherits.Any(b => ReferenceEquals(b, isym) || b.InheritedClosure(includeSelf: false).Contains(isym))) continue;
            using var atInterface = edition.At(sources.Of(isym).interfaceName(0));
            edition.Error(DiagnosticCatalog.InheritsClauseRule,
                $"interface '{isym.DisplayName}': the INHERITS graph is cyclic; interface-name-2 shall not "
                + $"inherit directly or indirectly from interface-name-1 ({edition.Edition.CiteRule("§2023:11.6.3 SR3", "§2023:11.6.3 SR3", y2002: "§2002:11.5.2 SR3", y2014: "§2014:11.6.2 SR3")})");
        }

        // §2023:11.7.3 SR4b: "if this method definition is contained in an interface definition, no inherited method
        // prototype shall have the same method resolution signature as the method prototype declared by this method
        // definition" — the interface twin of the class arm's SR4 a) (the OVERRIDE marking below). Since SR2 forbids
        // OVERRIDE in a prototype there is no legal way to redeclare an inherited prototype, so ANY inherited
        // prototype of the same roster key (the v1 method resolution signature is the method-name, kb/Work PB1519) is a
        // violation. Asked after the INHERITS graph resolved (it needs the closure) and before any formal binds (the
        // key needs none); a cyclic graph is reported above and the closure walk terminates over it.
        foreach (var isym in table.InterfaceDefinitions)
            foreach (var own in isym.Prototypes)
                foreach (var inherited in isym.InheritedClosure(includeSelf: false))
                    if (inherited.FindOwnPrototype(own.RosterKey) is not null)
                    {
                        using var atPrototype = edition.At(sources.Of(own));
                        edition.Error(DiagnosticCatalog.InterfacePrototypeRedeclaresInherited,
                            $"interface '{isym.DisplayName}', method '{own.DisplayName}': the method prototype has the same "
                            // What the rule compares: the name in COBOL-2002, the method resolution signature from 2014.
                            + $"{edition.Edition.Choose("name", "method resolution signature", y2002: "name", y2014: "method resolution signature")} as one inherited from interface '{inherited.DisplayName}' ({edition.Edition.CiteRuleFrom2002("§2002:11.6.2 SR4b", "§2023:11.7.3 SR4b", y2014: "§2014:11.7.2 SR4b")}; "
                            + "OVERRIDE, the only way to redeclare an inherited method, is forbidden in a prototype by SR2)");
                        break;
                    }

        foreach (var ctx in classes)
        {
            var id = ctx.classIdParagraph();
            string name = id.className(0).GetText();
            using var atClass = edition.At(id.className(0));
            // COBOL-2002 introduction gate: VersionConformancePass ParseArm.VisitClassDefinition (rearch 14g.3,
            // recognition — fires per parse node, so a duplicate/colliding definition dropped below still names its edition).
            var sym = NewClassSymbol(ctx);
            string csName = sym.ClrName;
            ScreenInheritsNames(id, name, edition);
            // A class named like an interface is ONE report, not two: the interface already holds the emitted name, so
            // the duplicate-class arm below would also have fired on the same definition.
            if (table.Names.NamesInterface(sym.Name))
            {
                edition.Error(DiagnosticCatalog.OoDefinitionNameNotUnique,
                    $"'{name}' is defined as both a class and an interface — two kinds of entity cannot share one "
                    + $"externalized name ({edition.Edition.CiteRuleFrom2002("§2002:8.3.1.1.1", "§2023:8.3.2.2", y2014: "§2014:8.3.1.1.1")})");
                continue;
            }
            if (!table.Names.TryDeclareClass(sym, id.className(0).Start) || !usedCsNames.Add(csName))
            {
                edition.Error(DiagnosticCatalog.OoDefinitionNameNotUnique,
                    $"duplicate class definition '{name}' — object class definitions within a compilation group shall "
                    + $"have unique {edition.Edition.ObjectClassName}s ({UniqueNamesRule(edition)}; class names compare case-insensitively and map to "
                    + "one emitted type)");
                continue;
            }
            // The factory class's name is a NamingConvention prefix family no class-name spells, so it
            // is free whenever the class's own name was: a failure here is a defect of the naming convention.
            if (!usedCsNames.Add(sym.FactoryClrName))
                throw new InvalidOperationException(
                    $"factory class name '{sym.FactoryClrName}' of class '{name}' is already taken (kb/Work PB2921)");
            table.AddClass(sym);
            // The END CLASS and END METHOD names are §2023:10.7.3 SR4 / SR5, asked by Validation.EndMarkerPass.
            AddMethods(sym);
        }

        // One class definition's symbol: its names, its CLASS-ID attributes (§2023:11.3.3 SR1 screens the AS literal), its
        // INHERITS operands as written. Shared by the table's classes and the parameterized definitions,
        // so a CLASS-ID rule asked here is asked of every class definition the source holds.
        // A copy source (copyOf, the imported class) is named by that class's own C# type.
        OoClassSymbol NewClassSymbol(Core.ClassDefinitionContext ctx, OoClassSymbol? copyOf = null)
        {
            var id = ctx.classIdParagraph();
            string name = id.className(0).GetText();
            // §2023:11.3.3 SR1 alone omits the zero-length exclusion (verified on the printed page).
            string externalized = Externalized(id.externalizedNamePhrase(), name,
                "CLASS-ID", edition.Edition.CiteRule("§2023:11.3.3 SR1", "§2023:11.3.3 SR1", y2002: "§2002:11.2.2 SR1", y2014: "§2014:11.3.2 SR1"), rejectZeroLength: false);
            string csName = copyOf?.ClrName ?? TypeName(ctx, name, externalized);
            var bases = id.className().Skip(1).Select(c => c.GetText()).ToList();
            var sym = new OoClassSymbol(GroupName(ctx, name), csName, OoSymbolOrigin.Source)
            {
                DeclaredName = name,
                WrittenName = CobolWordRule.WrittenSpelling(id.className(0), name),
                CopyOf = copyOf,
                ExternalizedName = externalized,
                Bases = bases,
                BaseName = bases.Count >= 1 ? bases[0] : null,
                IsFinal = id.FINAL() is not null,
            };
            sources.Add(sym, ctx, expanded.Origins.GetValueOrDefault(ctx));
            return sym;
        }

        // The instance and factory method rosters of one class definition (the table's and the parameterized ones), in ONE
        // loop over the two halves. FACTORY methods (§2023:11.4) are a SEPARATE roster/interface (the factory and instance
        // definitions each describe their own interface, §2002:11.6.2 SR9, so an instance method and a factory method may share a
        // name: kb/Work PB7659). A factory METHOD-ID named NEW is an ordinary method:
        // New belongs to the standard class BASE's factory interface (§2023:16.2), so outside BASE's hierarchy NEW
        // is just a method-name, and inside it `METHOD-ID. NEW OVERRIDE.` overrides BASE's New (§2023:11.7.3 SR3 — §2023:16.2
        // does not declare New FINAL) while `METHOD-ID. NEW.` is the SR4 a) redefinition (ResolveOverrides). No CS0542
        // guard on the factory half: its enclosing type is the factory class, a NamingConvention prefix family no
        // method-name or accessor name spells. §2023:11.7.3 SR6/SR7 (an accessor's header shape) are asked
        // of the BOUND header, by OoDataBinder.BindMethodData — the parameter count and the ACTIVE-CLASS descriptor.
        void AddMethods(OoClassSymbol sym)
        {
            var ctx = sources.Of(sym);
            foreach (bool isFactory in new[] { false, true })
                foreach (var m in (isFactory ? ctx.factoryParagraph()?.methodDefinition() : ctx.objectParagraph()?.methodDefinition()) ?? [])
                {
                    using var atMethod = edition.At(m);
                    var method = MethodHeader(m, sym, isFactory);
                    sources.Add(method, m);
                    if (!(isFactory ? sym.TryAddFactoryMethod(method) : sym.TryAddMethod(method)))
                        edition.Declined(DiagnosticCatalog.ParametricPolymorphismDeclined,
                            $"class '{sym.DisplayName}': a second {(isFactory ? "factory " : "")}method named '{method.DisplayName}'");
                }
        }

        // Resolve the superclass links AFTER all classes are registered (a base may be defined later in the file): every
        // class-name the INHERITS clause writes, in the order written (§2002:9.3.9 — a subclass "inherits from one or more
        // classes"). A name written twice is §2023:11.3.3 SR7 (ScreenInheritsNames) and links once.
        var linkedAt = new Dictionary<(OoClassSymbol Sub, OoClassSymbol Super), int>();   // which className() of the CLASS-ID paragraph made each link
        foreach (var sym in table.Classes) LinkSuperclasses(sym);
        void LinkSuperclasses(OoClassSymbol sym)
        {
            var written = sources.Of(sym).classIdParagraph().className().Skip(1).ToList();
            var repeated = ObjectClassNames.RepeatsAnEarlierWord(written);
            for (int k = 0; k < written.Count; k++)
            {
                if (repeated[k]) continue;
                using var atBase = edition.At(written[k]);
                // §2023:11.3.3 SR2: "Object-class-name-2 shall be the name of a class specified in the REPOSITORY
                // paragraph of this source element" — an INSTANCE of §2023:8.4.6.4, so it resolves through the ONE
                // funnel and NOT through this table's group-wide Find.
                if (OoNameResolution.Resolve(table.Names, edition, sources.Of(sym), written[k], OoNameWant.Class,
                        $"class '{sym.DisplayName}': INHERITS FROM", DiagnosticCatalog.InheritedClassNotInScope.Code,
                        edition.Edition.CiteRuleFrom2002("§2002:11.2.2 SR2", "§2023:11.3.3 SR2", y2014: "§2014:11.3.2 SR2")).Class
                    is not { } baseSym)
                {
                    sym.NoteInheritanceRefused();
                    continue;
                }
                sym.AddSuperclass(baseSym);
                linkedAt.TryAdd((sym, baseSym), k + 1);
                if (baseSym.IsFinal)
                    edition.Error(DiagnosticCatalog.InheritsClauseRule,
                        $"class '{sym.DisplayName}': INHERITS FROM '{written[k].GetText()}', which is declared FINAL; {edition.Edition.ObjectClassName}-2 "
                        + $"shall not be the name of a class defined with the FINAL clause ({edition.Edition.CiteRule("§2023:11.3.3 SR5", "§2023:11.3.3 SR5", y2002: "§2002:11.2.2 SR5", y2014: "§2014:11.3.2 SR5")} / {edition.Edition.Cite("§2023:11.3.4 GR3", "§2023:11.3.4 GR3", y2002: "§2002:11.2.3 GR3", y2014: "§2014:11.3.3 GR3")})");
            }
        }

        // §2023:11.3.3 SR3 / SR4 over the RESOLVED links (an AS-literal alias of the class's own name is still itself), and
        // a cycle would emit circular C# base declarations — so the links are CUT and downstream walks stay finite.
        // Every class ON a cycle breaks SR4 (one of its object-class-name-2s inherits from it), and one that merely
        // inherits INTO a cycle breaks nothing: so the cycle members are found first, over the uncut links, and only
        // then reported and cut — cutting while walking left the later members of a cycle unreported and reported the
        // class that led into it.
        var onCycle = new List<(OoClassSymbol Sym, OoClassSymbol Through, List<string> Chain)>();
        foreach (var sym in table.Classes)
            foreach (var first in sym.Superclasses)
            {
                var chain = new List<string>();
                bool found = false;
                foreach (var b in first.Lineage())   // ends at a cycle that does not pass through sym: its own members report it
                {
                    chain.Add(b.DisplayName);
                    if (ReferenceEquals(b, sym)) { found = true; break; }
                }
                if (!found) continue;
                onCycle.Add((sym, first, chain));
                break;   // one report per class
            }
        foreach (var (sym, through, chain) in onCycle)
        {
            int written = linkedAt[(sym, through)];
            using var atClass = edition.At(sources.Of(sym).classIdParagraph().className(written));   // the name in the INHERITS clause
            edition.Error(DiagnosticCatalog.InheritsClauseRule, chain.Count == 1
                ? InheritedExpansionOfItself(sym, written)
                  ?? $"class '{sym.DisplayName}': INHERITS FROM '{through.DisplayName}' names the class itself; {edition.Edition.ObjectClassName}-2 "
                  + $"shall not be the name of the class declared by this class definition ({edition.Edition.CiteRule("§2023:11.3.3 SR3", "§2023:11.3.3 SR3", y2002: "§2002:11.2.2 SR3", y2014: "§2014:11.3.2 SR3")})"
                : $"class '{sym.DisplayName}': INHERITS FROM '{through.DisplayName}', which inherits from '{sym.DisplayName}' (the chain "
                  + $"{string.Join(" -> ", chain)}); {edition.Edition.ObjectClassName}-2 shall not inherit from {edition.Edition.ObjectClassName}-1 "
                  + $"directly or indirectly ({edition.Edition.CiteRule("§2023:11.3.3 SR4", "§2023:11.3.3 SR4", y2002: "§2002:11.2.2 SR4", y2014: "§2014:11.3.2 SR4")})");
        }
        foreach (var (sym, _, _) in onCycle) sym.CutSuperclasses();

        // An expansion that inherits from itself because the DEFINITION it expands names it in its INHERITS clause (not because an actual
        // parameter does): the fault is the definition's, and the message names the definition. COBOL-2002 has the rule in words, the
        // second sentence of §2002:11.2.2 SR4; the later editions have no such sentence, and there the class the expansion declares
        // (§2023:12.3.8.4 GR5) names itself (§2023:11.3.3 SR3). Null when the class is no such expansion.
        string? InheritedExpansionOfItself(OoClassSymbol sym, int written)
        {
            if (sources.ExpansionOf(sym)?.Skeleton is not { } skeleton) return null;
            var definition = ((Core.ClassDefinitionContext)skeleton.Ctx).classIdParagraph();
            var named = definition.className(written);
            if (ObjectClassNames.NamesOneOf(named, definition.ooParameterName()) || ObjectClassNames.NamesOneOf(named, [definition.className(0)]))
                return null;
            string later = $", so '{sym.DisplayName}' would inherit from itself; {edition.Edition.ObjectClassName}-2 shall not be the name of the class declared "
                + $"by this class definition ({edition.Edition.CiteRuleFrom2002("§2002:11.2.2 SR3", "§2023:11.3.3 SR3", y2014: "§2014:11.3.2 SR3")})";
            return $"parameterized class '{skeleton.Name}': INHERITS FROM '{named.GetText()}', a class that expands '{skeleton.Name}'"
                + edition.Edition.CiteFrom2002("; class-name-2 shall not be the name of a parameterized class that expands class-name-1 directly or "
                    + "indirectly (ISO §2002:11.2.2 SR4)", later, y2014: later);
        }

        // ⛔ THE EMITTED BASES AND THE CARRIED CLASSES: each class of several superclasses derives its emitted
        // halves from one of them (ChooseEmittedBase) and carries every other class of its lineage as a COPY of its definitions
        // (OoClassSymbol.CopiedSuperclasses). A carried class has objects whose emitted type does not derive from its own, so every
        // reference to it is typed by its class interface. Decided here, once the links are final and before any data binds.
        // A class of this group is copied from its own bound source; an imported class only from the definition its module carries
        // (ClassRecord.Definition), and only when no class of the lineage that needs no such copy serves as the emitted base: a copy of
        // an imported class binds its definition a second time, here.
        foreach (var sym in table.Classes.Where(c => c.Superclasses.Count > 1))
        {
            if ((ChooseEmittedBase(sym, c => c.Origin is OoSymbolOrigin.Source) ?? ChooseEmittedBase(sym, CarriesItsDefinition)) is { } derived)
            {
                if (!ReferenceEquals(derived, sym.Base)) sym.DeriveFrom(derived);
                continue;
            }
            // Only BASE and the imported classes published without their definitions cannot be copied, and BASE alone always serves as
            // the class derived from (its lineage is itself), so at least one imported class of the lineage is published without one.
            var withheld = sym.Lineage().Skip(1).Where(c => c.Origin is OoSymbolOrigin.Imported && !CarriesItsDefinition(c))
                .Select(c => $"'{c.DisplayName}' ({Path.GetFileName(c.Imported!.AssemblyFile)})");
            using var atClause = edition.At(sources.Of(sym).classIdParagraph().className(1));
            edition.Error(DiagnosticCatalog.InheritedCopyWithoutDefinition,
                $"class '{sym.DisplayName}' inherits {string.Join(", ", withheld)}, imported from the external repository without its "
                + "definition, and no one class of its lineage inherits every class it cannot copy in the order this class's lineage "
                + "inspects them, so the class would have to be copied into the subclass from its definition: recompile its module with "
                + $"--repository-definitions on ({edition.Edition.CiteFrom2002("§2002:9.3.9", "§2023:9.3.9", y2014: "§2014:9.3.9")})");
        }
        var bindsCopy = new HashSet<OoClassSymbol>(ReferenceEqualityComparer.Instance);   // each imported class's definition binds once
        foreach (var sym in table.Classes)
            foreach (var carried in sym.CopiedSuperclasses())
            {
                carried.IsCarried = true;
                // An imported class published without its definition is copied only by a class refused COBOL9467 above.
                if (carried.Origin is OoSymbolOrigin.Imported && CarriesItsDefinition(carried) && bindsCopy.Add(carried))
                    BindCopySource(carried, sym);
            }

        // ⛔ THE COPY SOURCE OF AN IMPORTED CLASS (docs/OO_DESIGN.md, "A copy of an imported class"): its carried definition, lexed again
        // under the edition and words map it was compiled under, becomes a class symbol by the same steps a written class takes (its
        // CLASS-ID, its method headers, its INHERITS links), named by the imported class's own C# type and in no name table, so every
        // reference its text makes to its own name or to another class reaches the class the repository answers. It binds here only as it
        // was compiled: under the same state on every line it occupies and with every specifier of its REPOSITORY paragraph naming the
        // class or interface it named there; otherwise the copy is refused, since it would not run the definition the module published.
        void BindCopySource(OoClassSymbol imported, OoClassSymbol subclass)
        {
            var definition = imported.Record!.Class!.Definition!;
            string module = Path.GetFileName(imported.Imported!.AssemblyFile);
            var clause = sources.Of(subclass).classIdParagraph().className(1);
            using var atClause = edition.At(clause);
            var state = definition.State;
            var wordsMap = CobolWordsDirectiveProcessor.ReadRecorded(state.CobolWordsMap);
            var recorded = wordsMap is null ? null : FragmentParse.ParseUnit(definition.Source, EditionInfo.Of(state.Edition, state.Permissive), wordsMap);
            // The text is another group's, recorded as one line, which this compilation never read as a file: as an expansion of a skeleton
            // read from the repository is (OoExpansion), it is bound at the line of the INHERITS clause that asks for the copy, the line
            // every directive fold of the group reads it at, and every diagnostic about it is reported there, naming the copy.
            var region = new DiagnosticRegion($"copy of {imported.DisplayName}", new DiagnosticCursor(clause.Start.Line, clause.Start.Column));
            var ctx = recorded?.compilationGroup().SelectMany(g => g.classDefinition()).FirstOrDefault() is { } written
                ? FragmentParse.ParseTokens([.. OoExpansion.Terminals(written).Select(t => new ExpansionToken(t, region) { Line = clause.Start.Line })],
                    edition.Edition, inputs.Words, p => p.classDefinition())
                : null;
            string? unbound = ctx is null ? "it does not parse from the source it recorded"
                : !state.BindsAs(inputs.At(clause.Start.Line))
                    ? "this compilation is compiled under another state (an edition, an option or a directive in force at the INHERITS clause) "
                      + "than the one it was compiled under"
                    : null;
            OoClassSymbol? copy = null;
            if (unbound is null)
            {
                copy = NewClassSymbol(ctx!, imported);
                AddMethods(copy);
                LinkSuperclasses(copy);
                var resolutions = definition.Resolutions;
                var specifiers = RepositoryScope.SpecifierEntries(ctx!.environmentDivision()).ToList();
                for (int i = 0; i < specifiers.Count && unbound is null; i++)
                    if (CarriedDefinitions.Resolution(table, elements, specifiers[i]) is var here && (i >= resolutions.Count || here != resolutions[i]))
                        unbound = $"its REPOSITORY {(here.IsInterface ? "INTERFACE" : "CLASS")} '{here.Word}' names '{here.Identity}' here, not "
                            + $"'{(i < resolutions.Count ? resolutions[i].Identity : "nothing")}'";
            }
            if (unbound is not null)
            {
                edition.Error(DiagnosticCatalog.InheritedCopyUnbound,
                    $"class '{subclass.DisplayName}' carries a copy of '{imported.DisplayName}', which {module} publishes with its definition, but the "
                    + $"definition does not bind here as it was compiled: {unbound}; the copy would not run the class its module published "
                    + $"({edition.Edition.CiteFrom2002("§2002:9.3.9", "§2023:9.3.9", y2014: "§2014:9.3.9")})");
                return;
            }
            imported.CopySource = copy;
            table.AddCopySource(copy!, region);
        }
        // ⛔ EVERY CLASS THAT MAY BE INHERITED IS REFERENCED THROUGH ITS CLASS INTERFACES (docs/OO_DESIGN.md, "A copy of an imported
        // class", R3): a module compiled later may carry it as a copy on a lineage this compilation cannot see, and an object of that
        // subclass is an object of it (§2002:9.3.9) whose emitted type does not derive from its own. So every class this group
        // defines that is not FINAL (§2023:11.3.4 GR3: a FINAL class "shall not be the superclass for any other class") is carried.
        // An expansion is one of them wherever it is placed: it is "treated in all respects the same as if it were a class that is not a
        // parameterized class" (§2023:9.3.12), a superclass among several included.
        foreach (var sym in table.Classes.Where(c => c.Origin is OoSymbolOrigin.Source && !c.IsFinal))
            sym.IsCarried = true;

        // The PARAMETERIZED class definitions. OoExpansion keeps each out of the table — it is a
        // skeleton, and its expansions are the classes — but it is a class definition all the same, and §2023:11.3.3's rules
        // on object-class-name-2 are syntax rules of its CLASS-ID paragraph. SR7 is the shared ScreenInheritsNames
        // (each written name links in order); SR3 compares the written name (the skeleton's own name resolves to no
        // class); SR2 and SR5 resolve the base through the one §2023:8.4.6.4 funnel. A base written as one of the
        // definition's own parameter-names (§2023:11.3.4 GR6 permits it wherever an object-class-name is) names the actual
        // of each expansion, where the expansion's own CLASS-ID answers these rules.
        foreach (var skeleton in parameterizedClasses ?? [])
        {
            var id = skeleton.classIdParagraph();
            string name = id.className(0).GetText();
            // The definition binds as itself only when nothing expands it; an expanded one is asked through
            // its expansions, which re-bind every line of it (one fact, one diagnostic: ExpansionNames.IsExpanded).
            OoClassSymbol? sym = null;
            if (!expansionNames.IsExpanded(name))
                using (edition.At(id.className(0)))
                {
                    sym = NewClassSymbol(skeleton);
                    AddMethods(sym);
                    table.AddParameterized(sym);
                    table.Names.DeclareParameterNames(id.ooParameterName());   // bound as itself: its formals are entries (section 6.7.1)
                }
            ScreenInheritsNames(id, name, edition);
            var writtenBases = id.className().Skip(1).ToList();
            var repeatedBase = ObjectClassNames.RepeatsAnEarlierWord(writtenBases);
            for (int k = 0; k < writtenBases.Count; k++)
            {
                if (repeatedBase[k]) continue;
                var baseCtx = writtenBases[k];
                string baseName = baseCtx.GetText();
                if (ObjectClassNames.NamesOneOf(baseCtx, id.ooParameterName()))
                {
                    // The base is a formal: the method search SUPER starts (§2023:8.4.3.8.4 GR3) and SELF continues through is
                    // the actual's, known only in an expansion.
                    if (sym is not null) sym.FormalBaseName ??= baseName;
                    continue;
                }
                using var atBase = edition.At(baseCtx);
                if (ObjectClassNames.NamesOneOf(baseCtx, [id.className(0)]))
                {
                    edition.Error(DiagnosticCatalog.InheritsClauseRule,
                        $"parameterized class '{name}': INHERITS FROM '{baseName}' names the class itself; {edition.Edition.ObjectClassName}-2 "
                        + $"shall not be the name of the class declared by this class definition ({edition.Edition.CiteRule("§2023:11.3.3 SR3", "§2023:11.3.3 SR3", y2002: "§2002:11.2.2 SR3", y2014: "§2014:11.3.2 SR3")})");
                    continue;
                }
                var resolvedBase = OoNameResolution.Resolve(table.Names, edition, skeleton, baseCtx, OoNameWant.Class,
                    $"parameterized class '{name}': INHERITS FROM", DiagnosticCatalog.InheritedClassNotInScope.Code,
                    edition.Edition.CiteRuleFrom2002("§2002:11.2.2 SR2", "§2023:11.3.3 SR2", y2014: "§2014:11.3.2 SR2")).Class;
                if (resolvedBase is null) sym?.NoteInheritanceRefused();
                // A written class is the skeleton's superclass exactly as it is an ordinary class's (§2023:9.3.9): the search
                // SUPER starts and the methods SELF inherits are its, whether or not anything expands the definition
                // (the skeleton's bodies bind as themselves). A FINAL one is refused and not inherited, as below.
                if (sym is not null && resolvedBase is { IsFinal: false }) sym.AddSuperclass(resolvedBase);
                if (resolvedBase is { IsFinal: true })
                    edition.Error(DiagnosticCatalog.InheritsClauseRule,
                        $"parameterized class '{name}': INHERITS FROM '{baseName}', which is declared FINAL; {edition.Edition.ObjectClassName}-2 "
                        + $"shall not be the name of a class defined with the FINAL clause ({edition.Edition.CiteRule("§2023:11.3.3 SR5", "§2023:11.3.3 SR5", y2002: "§2002:11.2.2 SR5", y2014: "§2014:11.3.2 SR5")} / {edition.Edition.Cite("§2023:11.3.4 GR3", "§2023:11.3.4 GR3", y2002: "§2002:11.2.3 GR3", y2014: "§2014:11.3.3 GR3")})");
            }
        }

        // OVERRIDE / FINAL resolution is NOT done here: a roster is complete only once its class's data has bound,
        // because the accessors a PROPERTY clause defines (§2023:13.18.42.4 GR1/GR2) are a fact of the BOUND data — see
        // ResolveOverrides, which BinderDriver runs after every class's data binds.

        // IMPLEMENTS capture (§2023:11.8.2 — the OBJECT/FACTORY paragraph headers). §2023:11.8.3 SR1 (OBJECT) and
        // §2023:11.4.3 SR1 (FACTORY) are the SAME sentence — "Interface-name-1 shall be the name of an interface
        // specified in the REPOSITORY paragraph of the containing class definition" — and both resolve
        // through the §2023:8.4.6.4 funnel: a REPOSITORY requirement left
        // "staged" would accept an illegal program, so it is enforced. A
        // PARAMETERIZED class's IMPLEMENTS clauses are asked too; a parameter-name there resolves as a
        // formal, and conformance to whatever it names is each expansion's (§2023:9.3.8.2.4).
        foreach (var sym in table.ClassDefinitions)
        {
            CaptureImplements(sources.Of(sym).objectParagraph()?.implementsClause(), sym.Implements,
                "OBJECT", edition.Edition.CiteRuleFrom2002("§2002:11.7.2 SR1", "§2023:11.8.3 SR1", y2014: "§2014:11.8.2 SR1"));
            CaptureImplements(sources.Of(sym).factoryParagraph()?.implementsClause(), sym.FactoryImplements,
                "FACTORY", edition.Edition.CiteRuleFrom2002("§2002:11.3.2 SR1", "§2023:11.4.3 SR1", y2014: "§2014:11.4.2 SR1"));

            void CaptureImplements(Core.ImplementsClauseContext? impl, List<OoInterfaceSymbol> into,
                string where, string citation)
            {
                foreach (var iref in impl?.interfaceName() ?? [])
                {
                    using var atImplements = edition.At(iref);
                    // The site is the CLASS definition (§2023:11.8.3 SR1 says "of the containing class
                    // definition"), which is also where the OBJECT/FACTORY paragraph's own scope comes from:
                    // §2023:12.3.3 SR3 forbids a REPOSITORY inside either paragraph.
                    // A name refused there that the group defines is implemented all the same: the refusal is reported, and the
                    // interface the programmer wrote is the recovery (ObjectClassNames.DefinedInterface), so an object of the class is
                    // not refused again as conforming to no such interface wherever it is used (kb/Work PB7362).
                    if (OoNameResolution.Resolve(table.Names, edition, sources.Of(sym), iref,
                            OoNameWant.Interface, $"class '{sym.DisplayName}' ({where}): IMPLEMENTS",
                            DiagnosticCatalog.InterfaceNameNotInScope.Code, citation) is var implemented
                        && (implemented.Interface ?? (implemented.IsFormal ? null : table.Names.DefinedInterface(iref.GetText()))) is { } isym)
                    {
                        // A REPEATED interface-name is legal and changes nothing: §2023:11.8.2/§2023:11.4.2
                        // print `IMPLEMENTS { interface-name-1 } …`, §2023:11.8.3/§2023:11.4.3 have exactly two syntax rules
                        // (REPOSITORY membership; conformance) and neither forbids a repeat — where the standard
                        // DOES forbid one it says so, §2023:11.3.3 SR7 and §2023:11.6.3 SR6 for the two INHERITS clauses. The
                        // implemented set is what §2023:11.8.4 GR2 consumes, so the second occurrence is absorbed.
                        if (!into.Contains(isym))
                            into.Add(isym);
                    }
                }
            }
        }
        return table;
    }

    /// <summary>The rules on the WRITTEN object-class-name-2 list of a CLASS-ID's INHERITS clause, asked of every class
    /// definition (a parameterized one included): ISO §2023:11.3.3 SR7 — "A given class name shall not appear more than once
    /// in an INHERITS clause". Several DISTINCT names are multiple inheritance, which every edition with
    /// classes provides (§2002:9.3.9): the links resolve in <c>Build</c>. The names compare as written words
    /// (§2023:8.3.2.2 — case-insensitively), the reading the interface twin (§2023:11.6.3 SR6) takes.</summary>
    private static void ScreenInheritsNames(Core.ClassIdParagraphContext id, string name, EditionContext edition)
    {
        var inherits = id.className().Skip(1).ToList();
        var repeated = ObjectClassNames.RepeatsAnEarlierWord(inherits);
        for (int k = 0; k < inherits.Count; k++)
        {
            if (!repeated[k]) continue;
            using var _ = edition.At(inherits[k]);
            edition.Error(DiagnosticCatalog.InheritsClauseRule,
                $"class '{name}': INHERITS FROM names '{inherits[k].GetText()}' more than once; a given class name shall not appear more "
                + $"than once in an INHERITS clause ({edition.Edition.CiteRule("§2023:11.3.3 SR7", "§2023:11.3.3 SR7", y2002: "§2002:11.2.2 SR8", y2014: "§2014:11.3.2 SR7")})");
        }
    }
    /// <summary>⛔ THE CLASS A CLASS OF SEVERAL SUPERCLASSES DERIVES ITS EMITTED HALVES FROM (docs/OO_DESIGN.md,
    /// "multiple inheritance"). Every class of the lineage off that class's lineage is re-emitted from its own source as a copy
    /// stacked above it (§2002:9.3.9 NOTE: "as if their source code had a copy of the superclass definitions"), so the choice is
    /// the first class of <paramref name="sym"/>'s lineage, the superclasses in the order written before every other ancestor in
    /// lineage order, whose lineage (a) holds every class this compilation cannot copy (every class <paramref name="copyable"/> refuses:
    /// the standard class BASE, which the runtime implements, always, and a class imported from the external repository unless its
    /// module carries its definition, <see cref="CarriesItsDefinition"/>), and (b)
    /// appears in <paramref name="sym"/>'s lineage in its own order, so C# dispatch below the copies inspects its classes in the
    /// order method resolution does (§2002:9.3.5 GRL2.2). The first superclass always meets (b), and an ancestor serves when no
    /// superclass does: P58UC INHERITS FROM P58UA P58UB, whose lineage is P58UC P58UA P58UZ P58UB BASE, derives from BASE and
    /// copies the other three, since P58UA's lineage lacks BASE and P58UB's (P58UB P58UZ BASE) orders P58UZ after P58UB. Null
    /// only when no class's lineage holds every class it cannot copy, chiefly two imported classes on two lineages, one published
    /// without its definition (COBOL9467; BASE alone always serves).</summary>
    private static OoClassSymbol? ChooseEmittedBase(OoClassSymbol sym, Func<OoClassSymbol, bool> copyable)
    {
        var lineage = sym.Lineage().ToList();
        var candidates = sym.Superclasses.Concat(lineage.Skip(1).Where(c => !sym.Superclasses.Contains(c, ReferenceEqualityComparer.Instance)));
        foreach (var candidate in candidates)
        {
            var derived = candidate.Lineage().ToList();
            var held = new HashSet<OoClassSymbol>(derived, ReferenceEqualityComparer.Instance);
            if (lineage.Skip(1).Any(c => !copyable(c) && !held.Contains(c))) continue;
            if (lineage.Where(held.Contains).SequenceEqual(derived, ReferenceEqualityComparer.Instance)) return candidate;
        }
        return null;
    }


    /// <summary>Whether an imported class can be copied: its module carries its definition (<see cref="ClassRecord.Definition"/>, written
    /// under <c>--repository-definitions on</c>).</summary>
    private static bool CarriesItsDefinition(OoClassSymbol c) =>
        c.Origin is OoSymbolOrigin.Source || c.Origin is OoSymbolOrigin.Imported && c.Record?.Class?.Definition is not null;

}
