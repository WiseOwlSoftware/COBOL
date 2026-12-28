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
    /// <summary>The one uniqueness check over a compilation group's definition names, in
    /// the two scopes the standard gives them.
    /// <list type="number">
    /// <item><b>The externalized scope: the whole group</b> (§2023:8.3.2.2, COBOL2213): <see cref="ExternalizedNamespace"/>.
    /// Programs and functions are one namespace there, not two, which is why <see cref="CheckFunctionUnits"/> carries no
    /// duplicate report of its own.</item>
    /// <item><b>The contained scope, one outermost program</b> (§2023:8.4.6.3, COBOL2214): <i>"The names
    /// assigned to programs that are contained directly or indirectly within the same outermost program shall
    /// be unique within that outermost program."</i> A containee's name is not externalized at all, so its
    /// scope is its outermost program and two different outermost programs may each contain an <c>X</c>.</item>
    /// </list></summary>
    internal static void CheckDefinitionNameUniqueness(IReadOnlyList<BoundUnit> units, IReadOnlyList<OoClassUnit> classes, BindSession session)
    {
        var (sources, edition) = (session.Sources, session.Edition);
        // (1) The group-wide externalized namespace.
        new ExternalizedNamespace(session).Check(units, classes);

        // (2) The per-OUTERMOST-PROGRAM contained namespace (§2023:8.4.6.3). "Directly or indirectly", so the
        //     walk is each outermost program's whole containment subtree, flattened onto one set per root.
        foreach (var root in units)
        {
            if (root.Parent is not null || root.IsFunction) continue;
            var contained = new Dictionary<string, BoundUnit>(WiseOwl.Cobol.Runtime.Control.ExternalizedNames.Comparer);
            foreach (var c in Containees(root))
                if (!contained.TryAdd(c.Name, c))
                {
                    using var _ = edition.At(sources.NameOf(c));
                    edition.Error(DiagnosticArms.DuplicateContainedProgramName.ProgramContainedRepeatsNameAnotherProgram, c.WrittenName,
                        root.WrittenName);
                }
        }
    }

    /// <summary>Every program contained directly or indirectly in <paramref name="root"/> (§2023:8.4.6.3's own scope words), in source order.</summary>
    internal static IEnumerable<BoundUnit> Containees(BoundUnit root)
    {
        var pending = new Stack<BoundUnit>(Enumerable.Reverse(root.Children));
        while (pending.TryPop(out var unit))
        {
            yield return unit;
            foreach (var child in Enumerable.Reverse(unit.Children)) pending.Push(child);
        }
    }

    /// <summary>§2023:10.6.2 SR2 and SR3: the same sentence written once per kind: "If a compilation group contains
    /// both a program definition and a program prototype definition with the same externalized name, the
    /// signatures of these two compilation units shall be the same" (SR2), and its function twin (SR3). One check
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
                    && WiseOwl.Cobol.Runtime.Control.ExternalizedNames.Same(d.ExternalizedName, proto.ExternalizedName))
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
            edition.Error(DiagnosticArms.PrototypeDefinitionSignatureMismatch.TheyDifferFirstSignaturesTwoCompilation, kind, proto.Name,
                definition.IsPrototype ? "prototype" : "definition", definition.Name, proto.ExternalizedName, difference,
                proto.IsFunction ? "SR3" : "SR2");
        }

    }

    /// <summary>The per-unit screens of the group's FUNCTION-ID units, run once before any source element searches the
    /// group (<see cref="GroupRepositoryProvider"/> is the search, and
    /// <see cref="GroupRepositoryProvider.FunctionVisibleAt"/> is its table). The §2023:14.2 procedure-division-header rule "The RETURNING phrase
    /// shall be specified in a function definition" is checked here, once per unit: even an uncalled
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
            var signature = binders.SignatureOf(u);
            // A header operand refused where it is written: every activation of the function is that refusal's cascade.
            if (signature.FormalsRefused || signature.ReturningRefused) edition.NoteEntryRefusalReported(u);
            if (signature is { Returning: null, ReturningRefused: false })
            {
                edition.Error(DiagnosticArms.FunctionIdReturningRequired.ReturningPhraseSpecifiedFunctionFunctionCannot, u.WrittenName,
                    u.IsPrototype ? "prototype" : "definition");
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
            edition.Error(DiagnosticArms.RepositorySpecifierUnanswered.NoClassInterfaceDeclaredSameRepository, word,
                externalized is null ? "" : $" AS \"{externalized}\"", externalized ?? word);
        });
    }
}
