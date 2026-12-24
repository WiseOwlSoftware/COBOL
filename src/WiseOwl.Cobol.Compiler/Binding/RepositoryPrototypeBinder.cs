// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Repository;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// ⛔ THE PASS THAT RESOLVES ONE SOURCE ELEMENT'S REPOSITORY SPECIFIERS TO THEIR PROTOTYPES, AND REPORTS (docs/rearchitecture/
/// DESIGN-architecture-review.md section 8.3 (10) step 7: the store answers and a pass reports). The element's table declares the
/// specifiers in the order written and keeps the prototypes they resolve to (<see cref="PrototypeNames.ProgramSpecifiersInScope"/>,
/// <see cref="PrototypeNames.FunctionSpecifiersInScope"/>, <see cref="PrototypeNames.NamesContainingDefinition"/>, and the one write per
/// resolution, <see cref="PrototypeNames.ProgramPrototypesResolved"/> and <see cref="PrototypeNames.FunctionPrototypesResolved"/>); this
/// pass searches the compilation group's REPOSITORY through <see cref="RepositoryResolver"/> and reports REPO-1 (§2023:12.3.8.3 SR10,
/// SR14) and COBOL2969 at the specifier. Asked by <c>BinderDriver.ResolvePointerRestrictions</c> and again where the element's
/// procedure division binds (<c>BinderDriver.BindUnitProcedure</c>, <c>OoDriver.BindClassBody</c>), with the same inputs; each call
/// makes the table's prototypes anew. The two resolutions are two entries because their callers interleave them with other work.
/// </summary>
internal static class RepositoryPrototypeBinder
{
    /// <summary>Make the program prototypes ONE source element may name (ISO §2023:8.4.6.8, Scope of program-prototype-names:
    /// "Program-prototype-names referenced within a source element shall be either the program-name of a containing program
    /// definition or a program-prototype-name declared in the REPOSITORY paragraph"). Both spellings register, so
    /// §2023:14.9.4.3 SR16 and §2023:14.9.5.3 SR3 are ONE lookup:
    /// <list type="number">
    /// <item>every §2023:12.3.8.2 program-specifier visible to the element (its own and its container's; for a CLASS's OBJECT or
    /// FACTORY forest, the class-level REPOSITORY, which §2023:12.3.4 GR1 applies to every method), resolved
    /// through GR10 by <paramref name="repository"/> AS OF <paramref name="position"/>: a definition specified LATER in the group
    /// is not a) and takes the element down to b) / c), c) being the external repository's entry; a specifier without a literal that
    /// none of the three answers names the program that declares its word (SR14; determination D-R3); one nothing
    /// answers is REPO-1 and is not registered;</item>
    /// <item>for a program <paramref name="unit"/>, its own name and every containing program definition's name, which §2023:8.4.6.8
    /// admits with no specifier at all, and which is also exactly what §2023:12.3.8.3 SR15 means by "references to
    /// program-prototype-name-1 are to the named program definition and this program-specifier is ignored": a self- or
    /// container-named specifier is never resolved, and the definition, registered LAST, is the name's entry. A class forest
    /// (<paramref name="unit"/> null) has neither.</item>
    /// </list>
    /// The table is the same at every edition. COBOL-85 has no program-prototype-names, and the verbs that read a bare word
    /// against this table decide that (<c>CallBinder.ProgramPrototypeNamesExist</c>).</summary>
    internal static void ResolvePrograms(DataBinder data, BoundUnit? unit, RepositoryResolver repository, int position, ElementBinders binders)
    {
        var table = data.Symbols;
        var resolved = new List<(string Word, ProgramPrototype Prototype, object Declaration)>();
        foreach (var (word, spec) in table.Prototypes.ProgramSpecifiersInScope())
        {
            // §2023:12.3.8.3 SR15: a specifier naming the element's own or a containing program definition "is ignored" -- never
            // resolved (it would take c) and draw REPO-1: a definition does not precede itself); the self entry below is the
            // reference's target.
            if (table.Prototypes.NamesContainingDefinition(word, function: false)) continue;
            // GR10 a) / b): the in-group definition SPECIFIED PREVIOUSLY, else the in-group program PROTOTYPE definition,
            // supplies the details; c) the external repository entry that publishes the externalized name; else, without a literal, the
            // program the word alone names, whose own externalized name is what is called. None is REPO-1 (SR14), at the specifier,
            // and registers no prototype: a CALL through it is COBOL1760.
            using var _ = data.Edition.At(spec.At);
            if (repository.ResolveProgram(spec.Name, spec.ExternalizedName, spec.ByLiteral, position) is { } found)
            {
                resolved.Add((word, new ProgramPrototype(spec.Name, found.Answer.ExternalizedName, found.Answer), spec));
                WarnShadowed(found, RepositoryFamily.Program, spec.Name, data.Edition);
            }
            else
            {
                repository.ReportUnanswered(spec.At, RepositoryFamily.Program, spec.Name, spec.ExternalizedName, spec.ByLiteral, data.Edition);
                // The refusal's route, for the CALL / CANCEL sentence: the external repository's finding
                // suppresses REPO-1, so no SR14 refusal exists to cite. The fact is position-independent.
                if (repository.External.Refused(RepositoryFamily.Program, spec.ByLiteral ? null : spec.Name, spec.ExternalizedName))
                    table.Prototypes.RefuseProgramSpecifier(word, ProgramSpecifierRefusal.RepositoryFinding, spec.At);
            }
        }
        // §2023:8.4.6.8's other spelling, registered LAST (it also realizes SR15's "ignored"). The prototype NAME
        // is the referable word, its EXTERNALIZED name what a CALL activates.
        // Each prototype answers the entry of what declared its name: the specifier, or the containing definition's program-name.
        foreach (var u in BinderDriver.ContainingDefinitions(unit))
            if (!u.IsFunction)
                resolved.Add((u.Name, new ProgramPrototype(u.Name, u.ExternalizedName,
                    new ProgramAnswer(u.ExternalizedName, binders.SignatureOf(u), new GroupUnitOrigin(u))), u));
        table.Prototypes.ProgramPrototypesResolved(resolved);
    }

    /// <summary>Make the user-defined functions ONE source element may reference, by the function-prototype-name it WRITES -- the
    /// function twin of <see cref="ResolvePrograms"/>, resolved by
    /// <see cref="RepositoryResolver.ResolveFunction"/> as of <paramref name="position"/> (determination D-R3,
    /// DESIGN-external-repository §8.3): §2023:12.3.8.4 GR11 a) / b) keyed by the EXTERNALIZED name -- literal-5 when the specifier
    /// writes <c>AS literal-5</c>, else the name itself (NOTE 2) -- over the definitions specified BEFORE this element and then the
    /// prototypes, then c) the external repository's entry of that externalized name; when all miss and no literal is written, the function the WORD names
    /// (§2023:8.4.6.7), in the group and then in the repository. No hit is REPO-1 at the specifier (SR10) and leaves the name
    /// unmapped; a definition that FOLLOWS the element and has no prototype is such a name. A hit that is NOT the function the word
    /// names, while a different function does carry the word, warns (COBOL2969): the externalized name wins, as GnuCOBOL's does.
    /// <para>The table starts from the group's functions by word as of <paramref name="position"/>
    /// (<see cref="GroupRepositoryProvider.FunctionsVisibleAt"/>: each word's first answer), which lets a reference to a function the
    /// element did not declare say which function it could have meant. A specifier naming the function definition it is written in
    /// is IGNORED (§2023:12.3.8.3 SR11; the definition is <see cref="BinderDriver.ContainingDefinitions"/>' function member) and the
    /// name resolves to its own signature, registered LAST, as <see cref="ResolvePrograms"/> registers its self entry: a
    /// function definition's own name is ALWAYS referable inside it (§2023:8.4.6.6), and a definition does not start strictly before
    /// itself. A class forest (<paramref name="unit"/> null) has the class REPOSITORY's specifiers (§2023:12.3.4 GR1)
    /// and no self entry.</para></summary>
    internal static void ResolveFunctions(DataBinder data, BoundUnit? unit, RepositoryResolver repository, int position, ElementBinders binders)
    {
        var table = data.Symbols;
        var groupFunctions = repository.Group.FunctionsVisibleAt(position).Select(static a => a.Signature).ToList();
        var resolved = new List<(string Word, UserFunctionSignature? Signature)>();
        foreach (var (name, specifier) in table.Prototypes.FunctionSpecifiersInScope())
        {
            // §2023:12.3.8.3 SR11: "If the specified function-prototype-name-1 is the name of the function definition in which this
            // REPOSITORY paragraph is specified, references to function-prototype-name-1 are to that function definition and this
            // function-specifier is ignored" -- whatever its AS literal says, so it is never resolved (a remap there bound the
            // recursive self-call against another function's signature); the self entry below is the target.
            if (table.Prototypes.NamesContainingDefinition(name, function: true)) continue;
            using var _ = data.Edition.At(specifier.At);
            if (repository.ResolveFunction(name, specifier.ExternalizedName, specifier.ByLiteral, position) is not { } found)
            {
                // None of SR10's three alternatives, nor §2023:8.4.6.7's word for an entry without a literal, holds: REPO-1 at the specifier
                // (DESIGN-external-repository §8.3), and the name is no function of the element.
                resolved.Add((name, null));
                repository.ReportUnanswered(specifier.At, RepositoryFamily.Function, name, specifier.ExternalizedName, specifier.ByLiteral, data.Edition);
                continue;
            }
            resolved.Add((name, found.Answer.Signature with { Name = name }));
            WarnShadowed(found, RepositoryFamily.Function, name, data.Edition);
        }
        // §2023:8.4.6.6's no-specifier leg: the containing function definition, i.e. the element's own when it is one.
        foreach (var u in BinderDriver.ContainingDefinitions(unit).Where(static u => u.IsFunction))
        {
            var signature = binders.SignatureOf(u);
            resolved.Add((u.Name, new UserFunctionSignature(u.Name, u.ExternalizedName, signature.Returning, signature.Formals,
                DefinitionCompiledHere: true) { Definition = u }));   // §2023:8.4.6.6: the element's own definition
        }
        table.Prototypes.FunctionPrototypesResolved(groupFunctions, resolved);
    }

    /// <summary>D-R3 step 3 (<see cref="RepositoryNameRule.ReportShadowed"/>), at the edition's current position.</summary>
    private static void WarnShadowed<T>(RepositoryResolution<T> found, RepositoryFamily family, string word, EditionContext edition)
        where T : class, IRepositoryAnswer
    {
        if (found.Shadowed is { } other)
            RepositoryNameRule.ReportShadowed(family, word, found.Answer.ExternalizedName,
                other.Origin.Describe(RepositoryIndexCache.KindWord(family)), other.ExternalizedName, edition);
    }
}
