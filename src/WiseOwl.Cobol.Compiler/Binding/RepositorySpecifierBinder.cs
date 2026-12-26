// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Compiler.Oo;

namespace WiseOwl.Cobol.Compiler.Binding;

using Core = CobolParserCore;

/// <summary>
/// The specifiers of the REPOSITORY paragraph (ISO §2023:12.3.8), bound as declarations: the words they declare, the externalized name of each
/// (§2023:12.3.8.3 SR1, SR2) and the intrinsic functions they name. What an externalized name resolves to is its consumer's
/// (<see cref="RepositoryPrototypeBinder"/>, <c>RepositorySpecifierAnswers</c>).
/// </summary>
internal sealed class RepositorySpecifierBinder(DataBinder data)
{
    private readonly DataBinder _d = data;
    private readonly EditionContext Edition = data.Edition;

    private SymbolTable Symbols => _d.Symbols;

    /// <summary>Bind the REPOSITORY paragraph of <paramref name="program"/>.</summary>
    internal void Bind(Core.ProgramUnitContext program)
    {
        // REPOSITORY PROPERTY specifiers (§2023:12.3.8 :14727-14729) — §2023:8.4.3.9.3 SR1 makes a property-specifier
        // a PRECONDITION of every object-property reference in the unit; captured here, checked at the
        // property-reference desugar (0843). FUNCTION specifiers WITHOUT the INTRINSIC phrase declare
        // user-defined functions (§2023:12.3.8.4 GR12 — the name then refers to the user function, never a
        // same-named intrinsic; the `FUNCTION ALL INTRINSIC` alternative carries no functionName and the
        // per-name INTRINSIC form is excluded by its phrase). CLASS/INTERFACE specifiers stay declarative
        // (names resolve through the group-wide pass-1 table).
        // The REPOSITORY's own user-defined words, declared AFTER the loop: a specifier written before
        // `FUNCTION ALL INTRINSIC` is inside its scope all the same (§2023:12.3.8.3 SR13).
        var specifierWords = new List<(Antlr4.Runtime.ParserRuleContext At, string Word, UserWordKind Kind)>();
        foreach (var re in program.environmentDivision()?.configurationSection()?.configurationParagraph()
                     .Select(p => p.repositoryParagraph()).FirstOrDefault(r => r is not null)
                     ?.repositoryEntry() ?? [])
        {
            // REPOSITORY PROPERTY/INTERFACE/CLASS (§2023:12.3.8, OO): the COBOL-2002 introduction gates are now
            // EnvironmentConstructGate.CheckRepositoryEntry. The PROPERTY name still registers here for
            // reference resolution; INTERFACE/CLASS names are declarative-only in this loop (the pass-1 table resolves
            // them), so they need no branch.
            // Every specifier's `[ AS literal-n ]` (§2023:12.3.8.2) is screened HERE, once — §2023:12.3.8.3 SR2 (the literal's
            // class) and SR1 (a repeated name shall be specified identically) — by BindSpecifierExternalizedName;
            // what each externalized name RESOLVES to is its consumer's.
            if (re.PROPERTY() is not null && re.propertyName() is { } pn)
            {
                specifierWords.Add((pn, pn.GetText(), UserWordKind.PropertyName));
                string? propertyExternalized = BindSpecifierExternalizedName(re, "PROPERTY", pn.GetText());
                Symbols.Properties.DeclarePropertySpecifier(pn.GetText(), propertyExternalized ?? pn.GetText());   // the word stays declared (§2023:8.4.3.9.3 SR1) even when literal-4 was refused
                // §2023:12.3.8.3 SR16: checked once every class's roster is complete (RepositorySpecifierAnswers.CheckPropertySpecifiers, run by CompilationGroupBinder).
                // A refused literal-4 (reported by SR2) leaves nothing to search for: the word is not the name the source gave,
                // so a REPO-1 sentence over it would say what the source never said.
                if (propertyExternalized is not null)
                    _d.RepositoryAnswers?.DeferPropertySpecifier(re, pn.GetText(), re.externalizedNamePhrase() is null ? null : propertyExternalized);
            }
            // §2023:12.3.8.2's program-specifier: `PROGRAM program-prototype-name-1 [AS literal-3]`.
            else if (re.PROGRAM() is not null && re.programPrototypeName() is { } ppn)
            {
                specifierWords.Add((ppn, ppn.GetText(), UserWordKind.ProgramPrototypeName));
                BindProgramSpecifier(re, ppn.GetText());
            }
            else if (re.CLASS() is not null && re.className() is { } cn)
            {
                specifierWords.Add((cn, cn.GetText(), UserWordKind.ObjectClassName));
                BindClassOrInterfaceSpecifier(re, cn.GetText(), isInterface: false);
            }
            else if (re.INTERFACE() is not null && re.interfaceName() is { } inm)
            {
                specifierWords.Add((inm, inm.GetText(), UserWordKind.InterfaceName));
                BindClassOrInterfaceSpecifier(re, inm.GetText(), isInterface: true);
            }
            // §2023:12.3.8.2 user-defined-function-specifier `FUNCTION function-prototype-name-1 [AS literal-5]`.
            else if (re.FUNCTION() is not null && re.INTRINSIC() is null && re.functionName() is [var fn])
            {
                specifierWords.Add((fn, fn.GetText(), UserWordKind.FunctionPrototypeName));
                // A refused literal-5 registers NO specifier (the program specifier's posture): the word is
                // declared, but resolving it by the word would answer REPO-1 about a name the source never gave.
                if (BindSpecifierExternalizedName(re, "FUNCTION", fn.GetText()) is { } functionExternalized)
                    Symbols.Prototypes.DeclareFunctionSpecifier(fn, re, new FunctionSpecifier(fn.GetText(), functionExternalized, re.externalizedNamePhrase() is not null, re));
                else
                {
                    Symbols.Prototypes.DeclareFunctionSpecifier(fn, re, specifier: null);
                    Edition.NoteEntryRefusalReported(re);   // reported by BindSpecifierExternalizedName
                }
            }
            // FUNCTION … INTRINSIC (§2023:12.3.8): `ALL` (GR14) or a LIST of intrinsic-function-names (§2023:12.3.8.2's
            // `{ intrinsic-function-name-1 } …`) — the §2023:8.4.3.2.3 SR2 keyword-omission enabler
            // (M2-UDF-4). `FUNCTION ALL INTRINSIC` carries no functionName.
            else if (re.FUNCTION() is not null && re.INTRINSIC() is not null)
                BindIntrinsicSpecifier(re);
        }
        // ⛔ A specifier that names THIS unit is IGNORED (§2023:12.3.8.3 SR11 for a function-specifier, SR15 for a
        // program-specifier — "references … are to the named … definition and this … specifier is ignored"), so it
        // declares nothing: the unit's own PROGRAM-ID / FUNCTION-ID word is the one declaration of that name
        // (declaring both would make one word a program-prototype-name AND a program-name). SR11 is of the FUNCTION definition
        // and SR15 of the PROGRAM definition, so a function-specifier spelled like the program is a second type of the one word
        // (§2023:8.3.2.2), as a class-specifier so spelled is.
        foreach (var (at, word, kind) in specifierWords)
        {
            if (Symbols.Prototypes.SpecifierNamesOwnUnit(word, kind)) continue;
            using (Edition.At(at)) _d.Words.DeclareUserWord(word, kind);
        }
    }

    /// <summary>Bind ONE <c>PROGRAM program-prototype-name-1 [AS literal-3]</c> entry of the REPOSITORY paragraph
    /// (ISO §2023:12.3.8.2's program-specifier, PDF page 334). Two declaration rules apply and both are checked here:
    /// §2023:12.3.8.3 syntax rule 2 (literal-3's class), and syntax rule 1 — "If any … program-prototype-name-1 … is
    /// specified more than once in the REPOSITORY paragraph, all the specifications for that name shall be
    /// identical", which for a program-specifier means the same externalized name.
    /// <para>What the specifier RESOLVES to — §2023:12.3.8.4 GR10's a)/b)/c) search of the compilation group, and
    /// §2023:12.3.8.3 SR15's "this specifier is ignored" for the unit's own or a containing program's name — needs the
    /// unit's identity and its siblings, which this binder does not have. Those run in
    /// <see cref="RepositoryPrototypeBinder.ResolvePrograms"/>, exactly where the function twin's GR11 search runs
    /// (<c>RepositoryPrototypeBinder.ResolveFunctions</c>, through <c>RepositoryResolver</c>). Collecting the SYNTAX here and resolving
    /// it there is the same split. The specifier is the symbol table's (<see cref="PrototypeNames.DeclareProgramSpecifier"/>).</para></summary>
    private void BindProgramSpecifier(Core.RepositoryEntryContext re, string name)
    {
        // A rejected literal-3 registers NO prototype (a CALL through it then draws the
        // undeclared-prototype diagnostic rather than silently activating the declared word), but the word IS declared by
        // the paragraph: it is remembered apart, so that diagnostic never calls it undeclared.
        if (BindSpecifierExternalizedName(re, "PROGRAM", name) is { } externalized)
            Symbols.Prototypes.DeclareProgramSpecifier(new ProgramSpecifier(name, externalized, re.externalizedNamePhrase() is not null, re));
        else
        {
            Symbols.Prototypes.RefuseProgramSpecifier(name, ProgramSpecifierRefusal.Literal3, re);
            Edition.NoteEntryRefusalReported(re);   // reported by BindSpecifierExternalizedName
        }
    }

    /// <summary>Bind ONE class-specifier or interface-specifier of the REPOSITORY paragraph, which declares <paramref name="word"/>.
    /// §2023:12.3.8.3 SR6 and SR9: without EXPANDS, "there shall be information in the external repository for the class" (the
    /// interface) — REPO-1 at the specifier when nothing answers it, COBOL1508 when several declare its word, and COBOL2969 when a second one declares the word (determination
    /// D-R3). The class table resolves the specifier (<see cref="RepositorySpecifierAnswers"/>); a program- or function-specifier waits
    /// for the group's units (<see cref="RepositoryPrototypeBinder"/>).</summary>
    private void BindClassOrInterfaceSpecifier(Core.RepositoryEntryContext re, string word, bool isInterface)
    {
        if (BindSpecifierExternalizedName(re, isInterface ? "INTERFACE" : "CLASS", word) is not { } identity)
        {
            Edition.NoteEntryRefusalReported(re);   // SR2 reported it; nothing remains to search for
            return;
        }
        if (re.expandsPhrase() is not null || _d.RepositoryAnswers is not { } answers) return;
        bool byLiteral = re.externalizedNamePhrase() is not null;
        var family = isInterface ? RepositoryFamily.Interface : RepositoryFamily.Class;
        using var _ = Edition.At(re);
        if (answers.Ask(re, word, identity, isInterface) is not { } answer) return;
        if (answer.Outcome is SpecifierOutcome.Unanswered)
        {
            RepositoryNameRule.ReportUnanswered(family, word, identity, byLiteral, answer.Unit, () => answers.Searched(identity, isInterface), Edition);
            Edition.NoteEntryRefusalReported(re);
        }
        else if (answer.Outcome is SpecifierOutcome.Answered) RepositoryNameRule.ReportShadowed(family, word, answer.Unit, Edition);
    }

    /// <summary>The number the edition's general format gives the literal of a specifier: §2023:12.3.8.2 writes the class, interface,
    /// program, property and function specifiers in that order; §2002:12.2.7.1 and §2014:12.3.7.1 write the function's third.</summary>
    private string SpecifierLiteral(string kind) => kind switch
    {
        "CLASS" => "literal-1",
        "INTERFACE" => "literal-2",
        "FUNCTION" => Edition.Edition.CiteFrom2002("literal-3", "literal-5", y2014: "literal-3"),
        "PROGRAM" => Edition.Edition.CiteFrom2002("literal-4", "literal-3", y2014: "literal-4"),
        "PROPERTY" => Edition.Edition.CiteFrom2002("literal-5", "literal-4", y2014: "literal-5"),
        _ => throw new InvalidOperationException($"a REPOSITORY {kind} specifier writes no AS literal"),
    };

    /// <summary>⛔ THE ONE SCREEN OF A REPOSITORY SPECIFIER'S <c>[ AS literal-n ]</c> — class, interface, program, property and
    /// user-defined function, numbered by <see cref="SpecifierLiteral"/>.
    /// Returns the externalized name — the literal's
    /// value, or the declared name when there is no AS phrase (§2023:12.3.8.4 GR10 NOTE 1 / GR11 NOTE 2) — or null when
    /// the literal was rejected (and reported).
    /// <para>§2023:12.3.8.3 SR2: "Literal-1, literal-2, literal-3, literal-4, and literal-5 shall be alphanumeric literals
    /// or national literals and shall be neither figurative constants nor zero-length literals" — the SAME sentence
    /// the identification paragraphs restate, so the ONE <c>ExternalizedName.Screen</c>. SR1 is asked
    /// of the WHOLE specification by <see cref="RepeatedRepositorySpecification"/>.</para></summary>
    private string? BindSpecifierExternalizedName(Core.RepositoryEntryContext re, string kind, string name)
    {
        using var _ = Edition.At(re);   // the sink stamps every report below with THIS entry's position
        string externalized = name;
        if (re.externalizedNamePhrase() is { } asPhrase)
        {
            if (ExternalizedName.Screen(asPhrase, _d.ReadConstant, Edition, DiagnosticCatalog.RepositoryProgramSpecifier,
                    $"REPOSITORY {kind} '{name}' AS {ExternalizedName.Written(asPhrase)}", SpecifierLiteral(kind), "ISO " + Edition.Edition.CiteFrom2002("§2002:12.2.7.2 SR2", "§2023:12.3.8.3 SR2", y2014: "§2014:12.3.7.2 SR2") + "",
                    _d.LiteralEnv) is not { } literal) return null;
            externalized = literal;
        }
        var spec = new RepositorySpecification(kind, re.externalizedNamePhrase() is null ? null : externalized,
            ExpandsText(re.expandsPhrase()));
        return RepeatedRepositorySpecification(name, spec, externalized) ?? externalized;
    }

    /// <summary>⛔ THE ONE REPORTER OF THE §2023:12.3.8.3 SR1 DIFFERENCE: the table compares the whole specification
    /// with the name's first (<see cref="PrototypeNames.RepeatOfRepositorySpecification"/>), and this reports a difference. Returns the
    /// FIRST specification's externalized name when <paramref name="name"/> repeats; null when the name is new.</summary>
    private string? RepeatedRepositorySpecification(string name, RepositorySpecification specification, string externalized)
    {
        if (Symbols.Prototypes.RepeatOfRepositorySpecification(name, specification, externalized) is not { } repeat) return null;
        if (repeat.DifferentFirst is { } prior)
            Edition.Error(DiagnosticCatalog.RepositoryProgramSpecifier,
                $"REPOSITORY '{name}' is specified more than once with different specifications ('{prior}' then "
                + $"'{specification}'); {Edition.Edition.CiteRuleFrom2002("§2002:12.2.7.2 SR1", "§2023:12.3.8.3 SR1", y2014: "§2014:12.3.7.2 SR1")} "
                + "requires all the specifications for one name to be identical");
        return repeat.Externalized;
    }

    /// <summary>The kind an intrinsic-function-name-1 of <c>FUNCTION { intrinsic-function-name-1 } … INTRINSIC</c>
    /// is specified with.</summary>
    private const string IntrinsicKind = "FUNCTION … INTRINSIC";

    /// <summary>Bind ONE <c>FUNCTION { intrinsic-function-name-1 } … INTRINSIC</c> or <c>FUNCTION ALL INTRINSIC</c> entry of the
    /// REPOSITORY paragraph (§2002:12.2.7.1 Format 2; §2014:12.3.7.1; §2023:12.3.8.2). Each intrinsic-function-name-1 is one
    /// of the names §2023:12.3.8.3 SR1 compares, and each must BE an intrinsic-function-name: "a COBOL word that identifies a
    /// specific intrinsic function. The list of intrinsic function names is given in 8.11" (§2002:8.3.1.1.5; §2014:8.3.1.1.5;
    /// §2023:8.3.2.6) — the list of the edition in force, as the &gt;&gt;COBOL-WORDS directive left it, which is the one
    /// membership <see cref="UserWordDeclarations.TryIntrinsicOfThisCompilation"/>. A word outside it is refused here, at the
    /// specifier, by <see cref="ScreenIntrinsicFunctionName"/>. ALL names no word: GR14 makes it "as if each of the
    /// intrinsic-function-names defined in 8.11 … were specified", the same edition's list, so it is screened by construction.
    /// The members are recorded (<see cref="UserWordDeclarations.AddRepositoryIntrinsics"/>) whatever the screen said: the
    /// membership asks the same question of every word it is handed, so a refused name is never a member.</summary>
    private void BindIntrinsicSpecifier(Core.RepositoryEntryContext re)
    {
        foreach (var inf in re.functionName())
            using (Edition.At(re))
            {
                RepeatedRepositorySpecification(inf.GetText(), new RepositorySpecification(IntrinsicKind, null, null),
                    inf.GetText());
                ScreenIntrinsicFunctionName(inf);
            }
        _d.Words.AddRepositoryIntrinsics(re);
    }

    /// <summary>Refuse an intrinsic-function-name-1 of the REPOSITORY paragraph that names no intrinsic function of this
    /// compilation, by its cause, in the words the function-identifier uses for the same cause
    /// (<see cref="IntrinsicAvailability"/>): COBOL5776 for a function a &gt;&gt;COBOL-WORDS directive withdrew, COBOL1502 /
    /// COBOL1503 for a function outside the edition's window (TRIM at COBOL-2002), and COBOL1501 for a word that names no
    /// intrinsic function of any edition.</summary>
    private void ScreenIntrinsicFunctionName(Core.FunctionNameContext inf)
    {
        var word = FunctionWord.OfToken(inf.Start, _d.CobolWords);
        if (_d.Words.TryIntrinsicOfThisCompilation(word, out _)) return;
        string written = inf.GetText();
        string upper = written.ToUpperInvariant();
        string specifier = $"REPOSITORY FUNCTION {written} INTRINSIC";
        if (word.RemovedByDirective && IntrinsicCatalog.TryGet(word.Written, out _) && _d.CobolWords.RemovedBy(word.Written) is { } removedBy)
            Edition.Error(DiagnosticCatalog.IntrinsicRemovedByCobolWords,
                $"{specifier}: {upper} is not an intrinsic-function-name in this compilation group: "
                + IntrinsicAvailability.RemovalClause(removedBy, Edition));
        else if (word.Canonical is { } canonical && IntrinsicCatalog.TryGet(canonical, out var sig))
            IntrinsicAvailability.ReportOutsideWindow(sig, Edition, $"{specifier} names FUNCTION {sig.Name}, which");
        else
            Edition.Error(DiagnosticCatalog.IntrinsicFunctionUnknown,
                $"{specifier}: {upper} is not an intrinsic-function-name — "
                + Edition.Edition.CiteFrom2002("§2002:8.3.1.1.5", "§2023:8.3.2.6", y2014: "§2014:8.3.1.1.5")
                + " defines one as \"a COBOL word that identifies a specific intrinsic function\", and the list of "
                + Edition.Edition.CiteFrom2002("§2002:8.11", "§2023:8.11", y2014: "§2014:8.11") + " has no " + upper);
    }

    /// <summary>The canonical text of an EXPANDS phrase — <c>EXPANDS target USING actual …</c>, each word
    /// in its one spelling <see cref="CobolNames.UpperFold"/>, so two spellings of one phrase compare equal and two class-names
    /// the edition keeps apart do not.</summary>
    private static string? ExpandsText(Core.ExpandsPhraseContext? ep) => ep is null ? null
        : $"EXPANDS {CobolNames.UpperFold(ep.expandsTarget().GetText())} USING "
          + string.Join(" ", ep.expandsActual().Select(a => CobolNames.UpperFold(a.GetText())));
}
