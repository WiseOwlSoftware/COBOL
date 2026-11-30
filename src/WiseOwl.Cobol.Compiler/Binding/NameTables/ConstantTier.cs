// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.NameTables;

/// <summary>⛔ THE CONSTANT-NAMES OF ONE SOURCE ELEMENT (kb/Work PB3164): the binder's own element (a program, a function, or
/// a class's object, factory or interface definition: <c>ConstantNames._ownConstants</c>), or one METHOD
/// (held by its <see cref="MethodTier"/>). A method definition is a source unit of its own, and so a source element (§2023:3.164,
/// "source unit excluding any contained source units"), which "may use identical user-defined words to name items
/// independent of the use of these user-defined words by other source elements" (§2023:8.4.6.1). A method's constant-name is
/// a local name (§2023:8.4.6.2.2; §2023:13.18.27.3 SR4 bars GLOBAL in a method definition), invisible to its sibling methods
/// and to its object, while the object's own constant-names are global names its methods see. §2023:11.7.4 GR5 makes the
/// method's constant-name, and every other word the method's data division defines, hide a same-spelled word of the
/// containing object or factory definition inside that method.</summary>
internal sealed class ConstantTier
{
    /// <summary>The bound constants by name (§2023:13.10.4 GR1 substitution source): this element's OWN entries only. The
    /// GLOBAL constants of the containing programs are <c>ConstantNames._inheritedConstants</c>, read after these (kb/Work
    /// PB1009).</summary>
    internal Dictionary<CobolName, ConstantDef> Bound { get; } = [];

    /// <summary>The element's constant entries by name, in source order (a duplicated name, §2023:13.10.3 SR9, has
    /// several), declared before any of them binds (kb/Work PB1231).</summary>
    internal Dictionary<CobolName, List<DeclaredConstant>> Declared { get; } = [];

    /// <summary>The words a METHOD's data division defines as anything but a constant-name: its data-names,
    /// condition-names, index-names and type-names, but not the names inside a type declaration, which "may be
    /// referenced only as subordinate items of groups defined using the type-name" (§2023:13.18.58.4 GR1) and so hide
    /// nothing (kb/Work PB3192). §2023:11.7.4 GR5 makes each hide a word of the same spelling in the containing object or
    /// factory definition, from before the entry that defines it binds (<see cref="MethodTiers.Declares(OoMethodDataScope, CobolName)"/>). Empty for the
    /// binder's own element, whose data-names cannot repeat one of its own constant-names (§2023:8.3.2.2) and whose
    /// containers' constants it shadows through <c>ConstantNames.DropShadowedConstants</c>.</summary>
    internal HashSet<CobolName> OtherWords { get; } = [];

    /// <summary>Whether the element has any constant, bound or still to bind.</summary>
    internal bool Any => Bound.Count > 0 || Declared.Count > 0;
}
