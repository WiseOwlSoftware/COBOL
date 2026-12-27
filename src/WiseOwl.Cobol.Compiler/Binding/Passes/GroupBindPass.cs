// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;


namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>The shared spine of the whole-group middle-end passes: the parse root (the terminal
/// <c>VersionConformancePass</c>'s parse-tree arm walks it, carrying it on the GROUP context puts no parse context
/// on any bound node), the collected units + class units, and the group-bind session (turn state, class table,
/// edition, uid bands). Deliberately does not carry the OO bind driver, no group pass needs the
/// emitter-hosted OO bind bodies (they all run before the tail), so a pass reaching for emit state is a compile
/// error by construction. <see cref="SkeletonClasses"/> / <see cref="SkeletonInterfaceData"/> are the unexpanded
/// parameterized definitions' forests: bound for their own rules, never emitted, so
/// they are deliberately outside <see cref="AllBinders"/> (no producing pass runs over them) and are read only by the
/// edition pass, which gates their data and walks their bound method bodies.
/// <para><see cref="Texts"/>, not <see cref="Tree"/>, is what a screen of the source text walks. The written tree
/// does not hold the text of an expansion of a skeleton read from the repository (it is lexed from the recorded text and parsed
/// apart, <c>OoExpansion</c>), so a parse-tree screen that walked only <see cref="Tree"/> would never ask it: the edition gates of the
/// parse-tree arm (COBOL0903 for NEXT SENTENCE), the expression-formation, declined-facility and closed-format screens. Without this an
/// expansion in an assembly of its own would get them from its own compilation and one in the group's assembly would get none.
/// <see cref="Tree"/> stays for the one walk that is about the written source and not its text: the <c>&gt;&gt;FLAG</c> directives
/// bracket lines the user wrote,
/// and the recorded state of a skeleton does not carry them (<c>CompileState</c>), so its expansion's own compilation flags nothing
/// either (<c>FlagConformancePass</c>). Every other pass reads <see cref="Texts"/>.</para></summary>
/// <param name="Tree">The written compilation unit.</param>
/// <param name="Texts">Every text this compilation screens: <paramref name="Tree"/> first, then each expansion of a skeleton read from
/// the repository whose recorded state binds as the group's (<c>SourceUnitForest.Collect</c>).</param>
/// <param name="Units">The bound programs, functions and prototypes, contained ones included.</param>
/// <param name="Classes">The class definitions, expansions included.</param>
/// <param name="InterfaceData">The binder of each interface definition.</param>
/// <param name="SkeletonClasses">The parameterized class definitions, bound as themselves for their diagnostics and never
/// emitted.</param>
/// <param name="SkeletonInterfaceData">The binder of each parameterized interface definition.</param>
/// <param name="Session">The bind of the compilation group, which holds what its source elements share.</param>
internal sealed record GroupBindContext(
    CobolParserCore.CompilationGroupContext Tree,
    IReadOnlyList<Antlr4.Runtime.ParserRuleContext> Texts,
    IReadOnlyList<BoundUnit> Units,
    IReadOnlyList<OoClassUnit> Classes,
    IReadOnlyDictionary<OoInterfaceSymbol, DataBinder> InterfaceData,
    IReadOnlyList<OoClassUnit> SkeletonClasses,
    IReadOnlyDictionary<OoInterfaceSymbol, DataBinder> SkeletonInterfaceData,
    BindSession Session)
{
    /// <summary>Every DataBinder of the group, in one order: class OBJECT + FACTORY forests,
    /// then the program units. The one group-forest enumerator: the pass bodies and the watermark
    /// advance/require loops all ride it. (The INTERFACE forests are deliberately separate,
    /// <see cref="InterfaceData"/>, they carry prototype formals only, which take a storage form because an element that activates the
    /// prototype forms its arguments in the formals' descriptions.)</summary>
    public IEnumerable<DataBinder> AllBinders() =>
        Classes.SelectMany(c => new[] { Session.Binders.ObjectOf(c).Data, Session.Binders.FactoryOf(c).Data })
            .Concat(Units.Select(u => Session.Binders.Of(u).Data));

    /// <summary>The group forests PLUS the interface prototype forests (the storage-form pass's full domain).</summary>
    public IEnumerable<DataBinder> AllBindersAndInterfaces() => AllBinders().Concat(InterfaceData.Values);
}

/// <summary>
/// One declared GROUP pass of the bind pipeline: the <see cref="IPassInfo"/> contract plus the work it
/// runs over the whole compilation (<see cref="GroupBindContext"/>). These are the middle-end passes that need
/// every unit's bound tree (procedure binding, whole-group usage collection, the storage-form computation) and,
/// terminally, the <c>VersionConformancePass</c>. The manifest is <c>CompilationGroupBinder.GroupTail</c>, over
/// <c>BindPipeline.GroupTail</c>; its order is validated together with the per-unit prefix when it is made.
/// </summary>
internal sealed record GroupBindPass(string Name, PassPhase Requires, PassPhase Produces, PassFacility Serves, Action<GroupBindContext> Body)
    : IPassInfo
{
    /// <inheritdoc/>
    public PassViews Views { get; init; }

    public void Run(GroupBindContext ctx) => Body(ctx);
}
