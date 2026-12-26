// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ WHAT THE MODULE BEING EMITTED REACHES IN OTHER MODULES: which types are theirs (an imported class or interface, an expansion placed in an assembly of its own), and the one way
/// a call of a method one of them declares is made. One instance per module, over the module's <see cref="MethodLinkTable"/>.
/// </summary>
internal sealed class OtherModules(MethodLinkTable links, ImportedTypes imported, ExpansionPlacements expansions)
{
    /// <summary>Whether the class or factory type <paramref name="clrName"/> lives in another assembly: a class or interface IMPORTED
    /// from the external repository, or an EXPANSION placed in one (imported, or written to an assembly of its own; DESIGN-external-repository
    /// §2023:10.5), which this module names through a <c>using</c> alias of its local name. The owner's internal profile fields are that
    /// assembly's own, named by ITS binder's uids, so they are never spelled through the owner.</summary>
    public bool Declares(ClrTypeName? clrName) =>
        clrName is { } name && (imported.Declares(name) || expansions.LivesElsewhere(name));

    /// <summary>⛔ THE ONE WAY A STATEMENT CALLS A METHOD THAT MAY BE ANOTHER MODULE'S: <paramref name="call"/> through its link (<see cref="MethodLinkTable"/>) when a type of
    /// another module declares it, so a method the deployed module does not have is EC-OO-METHOD where the statement executes it (§2023:14.9.23.4 GR7b); a call within the module
    /// is itself. <paramref name="method"/> is the method's name for the reason a user reads.</summary>
    public Call Linked(EmitBuilder b, Call call, string method) =>
        call.Target.Definition.DeclaringType is ModuleType type && (type.OfAnotherModule || expansions.LivesElsewhere(new(type.QualifiedName)))
            ? links.Through(b, call, NamingConvention.ClassOfType(type.QualifiedName[(type.QualifiedName.LastIndexOf('.') + 1)..]), method)
            : call;
}
