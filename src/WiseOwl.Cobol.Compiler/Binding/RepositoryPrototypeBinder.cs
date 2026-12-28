// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>
/// The pass that resolves one source element's REPOSITORY specifiers to their prototypes and reports the specifiers it cannot
/// resolve (the symbol table holds the answers and this pass does the reporting). The element's table declares the
/// specifiers in the order written and keeps the prototypes they resolve to (<see cref="PrototypeNames.ProgramSpecifiersInScope"/>,
/// <see cref="PrototypeNames.FunctionSpecifiersInScope"/>, <see cref="PrototypeNames.NamesContainingDefinition"/>, and the one write per
/// resolution, <see cref="PrototypeNames.ProgramPrototypesResolved"/> and <see cref="PrototypeNames.FunctionPrototypesResolved"/>); this
/// pass searches the compilation group's REPOSITORY through <see cref="RepositoryResolver"/> and reports REPO-1 (§2023:12.3.8.3 SR10,
/// SR14) and COBOL2969 at the specifier. Asked by <c>PointerRestrictionResolver.Resolve</c> and again where the element's
/// procedure division binds (<c>ProcedureBindPass.BindUnitProcedure</c>, <c>OoDriver.BindClassBody</c>), with the same inputs; each call
/// makes the table's prototypes anew. The two resolutions are two entries because their callers interleave them with other work.
/// </summary>
internal static class RepositoryPrototypeBinder
{
    /// <summary>Make the program prototypes one source element may name (ISO §2023:8.4.6.8, Scope of program-prototype-names:
    /// "Program-prototype-names referenced within a source element shall be either the program-name of a containing program
    /// definition or a program-prototype-name declared in the REPOSITORY paragraph"). Both spellings register, so
    /// §2023:14.9.4.3 SR16 and §2023:14.9.5.3 SR3 are one lookup:
    /// <list type="number">
    /// <item>every §2023:12.3.8.2 program-specifier visible to the element (its own and its container's; for a CLASS's OBJECT or
    /// FACTORY forest, the class-level REPOSITORY, which §2023:12.3.4 GR1 applies to every method), resolved
    /// through GR10 by <paramref name="repository"/> AS OF <paramref name="position"/>: a definition specified later in the group
    /// is not a) and takes the element down to b) / c), c) being the external repository's entry; a specifier without a literal that
    /// none of the three answers names the program that declares its word (SR14; determination D-R3); one nothing
    /// answers is REPO-1 and is not registered;</item>
    /// <item>for a program <paramref name="unit"/>, its own name and every containing program definition's name, which §2023:8.4.6.8
    /// admits with no specifier at all, and which is also exactly what §2023:12.3.8.3 SR15 means by "references to
    /// program-prototype-name-1 are to the named program definition and this program-specifier is ignored": a self- or
    /// container-named specifier is never resolved, and the definition is the name's entry. A class forest
    /// (<paramref name="unit"/> null) has neither.</item>
    /// </list>
    /// A contained program takes what the containing program's specifiers resolved to (<see cref="TakesContainers"/>).
    /// The table is the same at every edition. COBOL-85 has no program-prototype-names, and the verbs that read a bare word
    /// against this table decide that (<c>CallTargetResolver.ProgramPrototypeNamesExist</c>).</summary>
    internal static void ResolvePrograms(DataBinder data, BoundUnit? unit, RepositoryResolver repository, int position, ElementBinders binders)
    {
        var table = data.Symbols;
        if (TakesContainers(table.Prototypes, unit))
        {
            // the unit's own name is a containing definition's name, so a specifier of it is ignored here and refers to the unit
            if (table.Prototypes.ProgramSpecifierNamed(unit.Name) is { } own) table.Prototypes.RecordSpecified(own.At, unit);
            table.Prototypes.ProgramPrototypesInherited(Definition);
            return;
        }
        List<(string Word, ProgramPrototype Prototype, ProgramSpecifier Declaration)> resolved = [], inside = [];
        foreach (var (word, spec) in table.Prototypes.ProgramSpecifiersInScope())
        {
            // §2023:12.3.8.3 SR15: a specifier naming the element's own or a containing program definition "is ignored" -- never
            // resolved (it would take c) and draw REPO-1: a definition does not precede itself); the self entry below is the
            // reference's target.
            if (table.Prototypes.NamesContainingDefinition(word, function: false))
            {
                table.Prototypes.RecordSpecified(spec.At, table.Prototypes.ContainingDefinition(word));
                continue;
            }
            // GR10 a) / b): the in-group definition specified previously, else the in-group program PROTOTYPE definition,
            // supplies the details; c) the external repository entry that publishes the externalized name; else, without a literal, the
            // program the word alone names, whose own externalized name is what is called. None is REPO-1 (SR14), at the specifier,
            // and registers no prototype: a CALL through it is COBOL1760.
            using var _ = data.Edition.At(spec.At);
            var named = Resolve(word, spec, position, resolved);
            // A program contained in this one starts after it, so this one is specified previously to it: a specifier that names it by its externalized name is another there.
            if (unit is { Parent: null, Children.Count: > 0 } && (ExternalizedNames.Same(spec.ExternalizedName, unit.ExternalizedName) || named.Unit.ExternalizedName is { } name && ExternalizedNames.Same(name, unit.ExternalizedName)))
                Resolve(word, spec, position + 1, inside);
        }
        table.Prototypes.ProgramPrototypesResolved(resolved, inside, Definition);

        // The prototype of a containing definition: its NAME is the referable word, its externalized name what a CALL activates (§2023:8.4.6.8).
        ProgramPrototype Definition(BoundUnit u) => new(u.Name, u.ExternalizedName, new ProgramAnswer(u.ExternalizedName, binders.SignatureOf(u), new GroupUnitOrigin(u)));

        // What a specifier names as of a position, registered when a definition, a prototype or an entry of the external repository answers it.
        RepositoryResolution<ProgramAnswer> Resolve(string word, ProgramSpecifier spec, int at, List<(string, ProgramPrototype, ProgramSpecifier)> prototypes)
        {
            var found = repository.ResolveProgram(spec.Name, spec.ExternalizedName, spec.ByLiteral, at);
            var (named, answer) = found;
            if (answer is not null)
            {
                prototypes.Add((word, new ProgramPrototype(spec.Name, answer.ExternalizedName, answer), spec));
                if (answer.Origin is GroupUnitOrigin { Unit: var program }) table.Prototypes.RecordSpecified(spec.At, program);
                RepositoryNameRule.ReportShadowed(RepositoryFamily.Program, spec.Name, named, data.Edition);
            }
            else
            {
                repository.ReportUnanswered(spec.At, RepositoryFamily.Program, spec.Name, spec.ExternalizedName, spec.ByLiteral, named, data.Edition);
                // The refusal's route, for the CALL / CANCEL sentence: the external repository's finding
                // suppresses REPO-1, so no SR14 refusal exists to cite. The fact is position-independent.
                if (repository.Refused(RepositoryFamily.Program, spec.ExternalizedName, named))
                    table.Prototypes.RefuseProgramSpecifier(word, ProgramSpecifierRefusal.RepositoryFinding, spec.At);
                else if (named.Others.Count > 0)
                    table.Prototypes.RefuseProgramSpecifier(word, ProgramSpecifierRefusal.SeveralUnits, spec.At);
            }
            return found;
        }
    }

    /// <summary>Whether the prototypes of <paramref name="unit"/> are those of the containing program that writes the REPOSITORY paragraph (§2023:12.3.4 GR1): a contained program may write none (§2023:12.3.3
    /// SR1), and what a specifier names does not depend on which contained program asks. A group whose shape is refused (a function that contains a program, a paragraph in a contained program) is resolved
    /// for each unit.</summary>
    private static bool TakesContainers(PrototypeNames prototypes, [System.Diagnostics.CodeAnalysis.NotNullWhen(true)] BoundUnit? unit) =>
        unit is { Parent: not null, IsFunction: false, Outermost.IsFunction: false } && !prototypes.WritesSpecifier;

    /// <summary>Make the user-defined functions one source element may reference, by the function-prototype-name it writes -- the
    /// function twin of <see cref="ResolvePrograms"/>, resolved by
    /// <see cref="RepositoryResolver.ResolveFunction"/> as of <paramref name="position"/> (determination D-R3):
    /// §2023:12.3.8.4 GR11 a) / b) keyed by the externalized name -- literal-5 when the specifier
    /// writes <c>AS literal-5</c>, else the name itself (NOTE 2) -- over the definitions specified BEFORE this element and then the
    /// prototypes, then c) the external repository's entry of that externalized name; when all miss and no literal is written, the function the word names
    /// (§2023:8.4.6.7), in the group and then in the repository. No hit is REPO-1 at the specifier (SR10) and leaves the name
    /// unmapped; a definition that follows the element and has no prototype is such a name. A hit that is not the function the word
    /// names, while a different function does carry the word, warns (COBOL2969): the externalized name wins, as GnuCOBOL's does.
    /// <para>A word that no specifier answers is asked of the group's functions as of <paramref name="position"/>
    /// (<see cref="GroupRepositoryProvider.FunctionVisibleAt"/>), which lets a reference to a function the
    /// element did not declare say which function it could have meant. A specifier naming the function definition it is written in
    /// is ignored (§2023:12.3.8.3 SR11; the definition is <see cref="BoundUnit.SelfAndContainers"/>' function member) and the
    /// name resolves to its own signature, registered LAST, as <see cref="ResolvePrograms"/> registers its self entry: a
    /// function definition's own name is always referable inside it (§2023:8.4.6.6), and a definition does not start strictly before
    /// itself. A class forest (<paramref name="unit"/> null) has the class REPOSITORY's specifiers (§2023:12.3.4 GR1)
    /// and no self entry.</para></summary>
    internal static void ResolveFunctions(DataBinder data, BoundUnit? unit, RepositoryResolver repository, int position, ElementBinders binders)
    {
        var table = data.Symbols;
        if (TakesContainers(table.Prototypes, unit))
        {
            table.Prototypes.FunctionPrototypesInherited();
            return;
        }
        var resolved = new List<(string Word, UserFunctionSignature? Signature)>();
        foreach (var (name, specifier) in table.Prototypes.FunctionSpecifiersInScope())
        {
            // §2023:12.3.8.3 SR11: "If the specified function-prototype-name-1 is the name of the function definition in which this
            // REPOSITORY paragraph is specified, references to function-prototype-name-1 are to that function definition and this
            // function-specifier is ignored" -- whatever its AS literal says, so it is never resolved (a remap there would bind the
            // recursive self-call against another function's signature); the self entry below is the target.
            if (table.Prototypes.NamesContainingDefinition(name, function: true))
            {
                table.Prototypes.RecordSpecified(specifier.At, table.Prototypes.ContainingDefinition(name));
                continue;
            }
            using var _ = data.Edition.At(specifier.At);
            var (named, answer) = repository.ResolveFunction(name, specifier.ExternalizedName, specifier.ByLiteral, position);
            if (answer is null)
            {
                // None of SR10's three alternatives, nor §2023:8.4.6.7's word for an entry without a literal, holds (REPO-1), or the word
                // is several functions' (COBOL1508): refused at the specifier, and the name is no
                // function of the element.
                resolved.Add((name, null));
                repository.ReportUnanswered(specifier.At, RepositoryFamily.Function, name, specifier.ExternalizedName, specifier.ByLiteral, named, data.Edition);
                continue;
            }
            resolved.Add((name, answer.Signature with { Name = name }));
            if (answer.Origin is GroupUnitOrigin { Unit: var function }) table.Prototypes.RecordSpecified(specifier.At, function);
            RepositoryNameRule.ReportShadowed(RepositoryFamily.Function, name, named, data.Edition);
        }
        // §2023:8.4.6.6's no-specifier leg: the containing function definition, i.e. the element's own when it is one.
        foreach (var u in (unit?.SelfAndContainers() ?? []).Where(static u => u.IsFunction))
            resolved.Add((u.Name, new UserFunctionSignature(u.Name, u.ExternalizedName, binders.SignatureOf(u),
                DefinitionCompiledHere: true) { Definition = u }));   // §2023:8.4.6.6: the element's own definition
        table.Prototypes.FunctionPrototypesResolved(word => repository.Group.FunctionVisibleAt(word, position)?.Signature, resolved);
    }
}
