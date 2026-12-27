// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Oo;

/// <summary>
/// The one funnel for resolving a written object-class-name OR interface-name, and the one reporter of its
/// refusal: the compilation group's name table answers (<see cref="ObjectClassNames.Lookup"/>, then
/// <see cref="ObjectClassNames.ParameterizedGround"/> and <see cref="ObjectClassNames.WhyUnresolved"/>) and this words the
/// refusal with the caller's site, code and rule (the
/// store answers and a pass reports).
/// </summary>
internal static class OoNameResolution
{
    /// <summary>
    /// Resolve <paramref name="written"/>, one word, in the scope of the source element <paramref name="site"/> lies in, reporting
    /// through <paramref name="code"/> when it is not. The rule is ISO §2023:8.4.6.4: "The object-class-name of an object class
    /// referenced within a source element shall be either the name of the containing object class definition or declared in
    /// the REPOSITORY paragraph of that or a containing source element", and the same sentence for interface-names. Every
    /// per-statement rule that says "shall be the name of a class specified in the REPOSITORY paragraph" (§2023:11.3.3 SR2,
    /// §2023:11.4.3 SR1, §2023:11.6.3 SR2, §2023:11.8.3 SR1, §2023:14.2.2 SR8 and SR9, §2023:14.9.49.3 SR16 and SR17) is an
    /// instance of it. The message distinguishes the failures, because their fixes differ: a name DEFINED in the group but
    /// not declared in scope needs a REPOSITORY entry; a name defined nowhere needs a definition. The census of the element
    /// is the site's (<see cref="Binding.SourceElementScopes.RecordReferenceUse"/>), so <paramref name="site"/> may enclose the word (an
    /// INHERITS or IMPLEMENTS operand is asked at its class definition).
    /// </summary>
    /// <param name="names">The group's class and interface names.</param>
    /// <param name="edition">Where a word that resolves to none is reported.</param>
    /// <param name="site">A node of the source element the reference stands in; it may enclose the word.</param>
    /// <param name="written">The word itself, where the report stands.</param>
    /// <param name="want">Whether the position takes a class, an interface or either.</param>
    /// <param name="where">The reference site, e.g. <c>"declarative section 'EO-SEC': USE AFTER EXCEPTION OBJECT"</c>.</param>
    /// <param name="code">The referencing construct's own diagnostic code: each site keeps the code its goldens pin.</param>
    /// <param name="ruleCitation">The referencing construct's own syntax rule, e.g. <c>"ISO §2023:14.9.49.3 SR16/SR17"</c>.</param>
    internal static OoNameResult Resolve(ObjectClassNames names, EditionContext edition, RuleContext? site, ParserRuleContext written,
        OoNameWant want, string where, DiagnosticDescriptor code, string ruleCitation)
    {
        var found = names.Lookup(site, written, want);
        if (found.Ok || found.IsFormal) return found;
        string name = written.GetText();
        string nameWritten = WrittenSource.Of(written);

        // A parameterized definition is a skeleton, not a class or interface, so it is never in the table and a reference to
        // it can never resolve. Say which rule, rather than "not defined": the definition is in the source.
        // ISO §2023:12.3.8.4 GR1 (class) and GR7 (interface) confine the name to the REPOSITORY paragraph, where its only use is
        // as an EXPANDS operand.
        if (names.ParameterizedGround(edition.Edition, site, name, nameWritten, ruleCitation) is { } ground)
        {
            edition.Error(DiagnosticArms.ObjectClassNameNotResolvable.Parameterized.With(where, nameWritten, ground).For(code));
            return default;
        }

        // A REPOSITORY specifier that declared the word and was refused where it is written (REPO-1, or its AS literal) declares
        // nothing to resolve to: the reference is that refusal's cascade, and the specifier's one diagnostic is the report.
        if (edition.NoteCauseReportedAtEntry(names.SpecifierEntries(site, name, want)))
            return default;

        string kind = want switch
        {
            OoNameWant.Class => "a class",
            OoNameWant.Interface => "an interface",
            _ => "a class or interface",
        };
        string notDeclared = "it is not the name of the containing class or interface definition and is not "
            + "declared in the REPOSITORY paragraph of this source element or a containing one "
            + $"({ruleCitation}; {EditionInfo.Designated(edition.Edition.CiteFrom2002("§2002:8.4.5.3", "§2023:8.4.6.4", y2014: "§2014:8.4.5.3"))})";
        edition.Error(names.WhyUnresolved(name, want) switch
        {
            // The standard class is reached exactly like a written one, through a REPOSITORY class-specifier
            // (§2023:12.3.8.3 SR6: name the missing entry, which is the whole fix.
            OoNameUnresolved.StandardClassNotDeclared =>
                DiagnosticArms.ObjectClassNameNotResolvable.StandardClassBaseAddClassRepository.For(code).With(where, nameWritten,
            notDeclared),
            OoNameUnresolved.StandardInterfaceNotDeclared =>
                DiagnosticArms.ObjectClassNameNotResolvable.InterfaceStandardClassBaseAddInterface.For(code).With(where, nameWritten,
            notDeclared),
            OoNameUnresolved.DefinedNotDeclared =>
                DiagnosticArms.ObjectClassNameNotResolvable.NameDefinedCompilationGroup.For(code).With(where, nameWritten, kind,
            notDeclared),
            OoNameUnresolved.NotDefined =>
                DiagnosticArms.ObjectClassNameNotResolvable.NoNameDefinedCompilationGroup.For(code).With(where, nameWritten,
            kind[(kind.IndexOf(' ') + 1)..], ruleCitation),
            var other => throw new System.Diagnostics.UnreachableException(other.ToString()),
        });
        return default;
    }
}
