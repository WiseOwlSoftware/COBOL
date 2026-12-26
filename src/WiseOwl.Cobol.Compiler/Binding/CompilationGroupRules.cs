// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>The rules asked of a compilation group's units together, which no unit's own bind can ask: the uniqueness of definition names,
/// the pairs a prototype makes with its definition, the header of every function and the PROPERTY specifiers of the REPOSITORY paragraphs.
/// <c>CompilationGroupBinder.Bind</c> asks each once, at the phase that has the facts it reads.</summary>
internal static class CompilationGroupRules
{
    /// <summary>⛔ THE ONE UNIQUENESS CHECK OVER A COMPILATION GROUP'S DEFINITION NAMES, in
    /// the two scopes the standard gives them.
    /// <list type="number">
    /// <item><b>The EXTERNALIZED scope — the whole group</b> (§2023:8.3.2.2, COBOL2213): <see cref="ExternalizedNamespace"/>.
    /// Programs and functions are ONE namespace there, not two, which is why <see cref="CheckFunctionUnits"/> carries no
    /// duplicate report of its own.</item>
    /// <item><b>The CONTAINED scope — one outermost program</b> (§2023:8.4.6.3, COBOL2214): <i>"The names
    /// assigned to programs that are contained directly or indirectly within the same outermost program shall
    /// be unique within that outermost program."</i> A containee's name is not externalized at all, so its
    /// scope is its outermost program and two different outermost programs may each contain an <c>X</c>.</item>
    /// </list>
    /// <para>MEASURED BEFORE WRITING, because the note claimed the contained half was already enforced:
    /// NEITHER half was. Two outermost <c>PROGRAM-ID. P3DND.</c> definitions compiled and ran the SECOND; the
    /// same pair under one <c>AS "P3DUPX"</c> ran the FIRST; two same-named CONTAINED programs ran the first;
    /// and a program and a function sharing one name both registered and both ran. The registrar emitted
    /// <c>ProgramRegistry.Register("P3DND", …)</c> twice under one path — order-dependent, and silent.</para></summary>
    internal static void CheckDefinitionNameUniqueness(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes, BindSession session)
    {
        var (sources, edition) = (session.Sources, session.Edition);
        // (1) The group-wide EXTERNALIZED namespace.
        new ExternalizedNamespace(session).Check(units, classes);

        // (2) The per-OUTERMOST-PROGRAM contained namespace (§2023:8.4.6.3). "Directly or indirectly", so the
        //     walk is each outermost program's whole containment subtree, flattened onto ONE set per root.
        foreach (var root in units)
        {
            if (root.Parent is not null || root.IsFunction) continue;
            var contained = new Dictionary<string, BoundUnit>(WiseOwl.Cobol.Runtime.ExternalizedNames.Comparer);
            foreach (var c in Containees(root))
                if (!contained.TryAdd(c.Name, c))
                {
                    using var _ = edition.At(sources.NameOf(c));
                    edition.Error(DiagnosticCatalog.DuplicateContainedProgramName,
                        $"program '{c.WrittenName}' contained in '{root.WrittenName}' repeats the name of another program "
                        + $"contained in '{root.WrittenName}' — "
                        + edition.Edition.Cite(
                            "when two programs in a run unit are identically named, at least one of them must be directly or indirectly "
                            + "contained within another separately compiled program which does not contain the other (§1985:X.1.3.8.1)",
                            "the names assigned to programs that are contained directly or indirectly within the same outermost program "
                            + "shall be unique within that outermost program (ISO §2023:8.4.6.3)",
                            y2002: "the names assigned to programs that are contained directly or indirectly within the same outermost program "
                            + "shall be unique within that outermost program (ISO §2002:8.4.5.2)",
                            y2014: "the names assigned to programs that are contained directly or indirectly within the same outermost program "
                            + "shall be unique within that outermost program (ISO §2014:8.4.5.2)"));
                }
        }

        // Every program contained directly or indirectly in `root` — §2023:8.4.6.3's own scope words.
        static IEnumerable<BoundUnit> Containees(BoundUnit root)
        {
            foreach (var child in root.Children)
            {
                yield return child;
                foreach (var g in Containees(child)) yield return g;
            }
        }
    }

    /// <summary>§2023:10.6.2 SR2 and SR3 — the SAME sentence written once per kind: "If a compilation group contains
    /// both a program definition and a program prototype definition with the same externalized name, the
    /// signatures of these two compilation units shall be the same" (SR2), and its function twin (SR3). ONE check
    /// for both, over the two halves of what §2023:8.13 calls the signature: the formals and the returning item
    /// (<see cref="PrototypeSignatures.FirstDifference"/>), and the unit's other facts (<see cref="UnitSignatureFacts"/>). Two prototypes of
    /// one externalized name without a definition "refer to the same instance" (§2023:8.3.2.2), which has one signature, so they are
    /// asked the same.</summary>
    internal static void CheckPrototypeSignaturePairs(IReadOnlyList<BoundUnit> units, SourceMap sources, EditionContext edition,
        ElementBinders binders)
    {
        bool raising = !edition.HasErrors;
        foreach (var proto in units)
        {
            // A prototype written inside a program is refused where it stands (§2023:10.6.1); it is no compilation unit to pair.
            if (!proto.IsPrototype || proto.Parent is not null) continue;
            // The definition, else the group's first prototype of the same externalized name, which may be this one.
            var definition = units.Where(d => d.Parent is null && d.IsFunction == proto.IsFunction
                    && WiseOwl.Cobol.Runtime.ExternalizedNames.Same(d.ExternalizedName, proto.ExternalizedName))
                .OrderBy(static d => d.IsPrototype).First();
            if (ReferenceEquals(definition, proto)) continue;
            var mismatch = PrototypeSignatures.FirstMismatch(binders.SignatureOf(proto), binders.SignatureOf(definition));
            string? difference = mismatch?.What
                ?? UnitSignatureFacts.FirstDifference(RepositoryCodec.SignatureFactsOf(proto, binders.Of(proto).Data),
                    RepositoryCodec.SignatureFactsOf(definition, binders.Of(definition).Data), raising);
            if (difference is null) continue;
            string kind = proto.IsFunction ? "function" : "program";
            // Descriptions that differ are reported at the prototype's entry; any other difference at the prototype's name.
            using var _ = mismatch?.Described is { } entry ? edition.At(entry.ReferenceSite) : edition.At(sources.NameOf(proto));
            edition.Error(DiagnosticCatalog.PrototypeDefinitionSignatureMismatch,
                $"{kind} prototype '{proto.Name}' and the {kind} {(definition.IsPrototype ? "prototype" : "definition")} '{definition.Name}' share the "
                + $"externalized name \"{proto.ExternalizedName}\" but not a signature: they differ first in {difference}; "
                + "the signatures of these two compilation units shall be the same (ISO "
                + $"§2023:10.6.2 {(proto.IsFunction ? "SR3" : "SR2")}; §2023:8.13; §2023:13.7.3 SR2)");
        }

    }

    /// <summary>The per-unit screens of the group's FUNCTION-ID units, run once before any source element searches the
    /// group (<see cref="GroupRepositoryProvider"/> is the search, and
    /// <see cref="GroupRepositoryProvider.FunctionsVisibleAt"/> is its table). The §2023:14.2 procedure-division-header rule "The RETURNING phrase
    /// shall be specified in a function definition" (:23666) is checked HERE, once per unit — even an uncalled
    /// function without RETURNING is ill-formed. Two functions of one name are legal: a REPOSITORY entry of the name that cannot tell
    /// them apart is refused (<see cref="RepositoryNameRule"/>, COBOL1508), and two definitions of one externalized name are
    /// <see cref="CheckDefinitionNameUniqueness"/>'s.</summary>
    internal static void CheckFunctionUnits(IReadOnlyList<BoundUnit> units, SourceMap sources,
        EditionContext edition, ElementBinders binders)
    {
        foreach (var u in units)
        {
            if (!u.IsFunction) continue;
            using var functionAt = edition.At(sources.NameOf(u));   // the FUNCTION-ID word: a group-level pass has no walker cursor
            if (binders.Of(u).Data.Linkage.Returning is null)
            {
                edition.Error(DiagnosticCatalog.FunctionIdReturningRequired,
                    $"FUNCTION-ID '{u.WrittenName}': the RETURNING phrase shall be specified in a function {(u.IsPrototype ? "prototype" : "definition")} "
                    + "(" + edition.Edition.CiteRuleFrom2002("§2002:14.1.2 SR3", "§2023:14.2.2 SR3", "§2014:14.2.2 SR3") + ") — the function cannot deliver a result without it");
                // Every activation of the function is this refusal's cascade (UdfBinder.UdfActivate).
                edition.NoteEntryRefusalReported(u);
            }
        }
    }

    /// <summary>§2023:12.3.8.3 SR16, asked once every roster is complete (the classes' data bound, <c>ResolveOverrides</c> run) and every
    /// REPOSITORY paragraph seen: a PROPERTY specifier needs a property of the classes and interfaces of its own paragraph.</summary>
    internal static void CheckPropertySpecifiers(RepositorySpecifierAnswers answers, EditionContext edition)
    {
        answers.CheckPropertySpecifiers((entry, word, externalized) =>
        {
            using var at = edition.At(entry);
            edition.Error(DiagnosticCatalog.RepositorySpecifierUnanswered,
                $"REPOSITORY PROPERTY {word}{(externalized is null ? "" : $" AS \"{externalized}\"")} names no property: no class or interface "
                + $"declared in the same REPOSITORY paragraph has an accessor of the property \"{externalized ?? word}\", in the compilation group "
                + $"or in the external repository — {edition.Edition.CiteRule("§2023:12.3.8.3 SR16", "§2023:12.3.8.3 SR16", y2002: "§2002:12.2.7.2 SR16", y2014: "§2014:12.3.7.2 SR16")}");
        });
    }
}
