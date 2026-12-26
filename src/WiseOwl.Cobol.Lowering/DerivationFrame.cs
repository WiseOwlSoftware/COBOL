// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Lowering.Verbs;

namespace WiseOwl.Cobol.Lowering;

/// <summary>⛔ THE TYPE OF A CLASS'S EMITTED DERIVATION BEING RENDERED: <see cref="Stack"/>'s own type (<see cref="Position"/> 0) or its <see cref="Position"/>-th copy
/// (<see cref="ClassUnitEmitter.EmitCopy"/>), one half of it. It decides what a SUPER call in its method bodies reaches (<see cref="OoClassSymbol.SuperCallReaches"/>), which of its
/// methods override one below (<see cref="Overrides"/>), and which SUPER targets it renders (<see cref="OoClassSymbol.SuperTargets"/>). With <see cref="Publishes"/> it renders every
/// method's SUPER target, not only those a SUPER of the compilation reaches.</summary>
internal readonly record struct DerivationFrame(OoClassSymbol Stack, int Position, bool Factory, bool Publishes)
{
    /// <summary>The class whose definitions this type renders: the stack's own class, or the class it carries a copy of.</summary>
    public OoClassSymbol Rendered => Position == 0 ? Stack : Stack.CopiedSuperclasses()[Position - 1];

    /// <summary>The emitted C# type at <paramref name="position"/> of <paramref name="stack"/>'s derivation, one half of it: the
    /// class's own type (0) or its copy (see <see cref="ClassUnitEmitter.CopyBaseOf"/>).</summary>
    public static ClrTypeName TypeName(OoClassSymbol stack, int position, bool factory)
    {
        ClrTypeName type = position == 0 ? stack.ClrName : NamingConvention.CopyClassName(stack.ClrName, position);
        return factory ? NamingConvention.FactoryClassName(type) : type;
    }

    /// <summary>The emitted type of <paramref name="stack"/>'s derivation that declares <paramref name="m"/>'s C# method: the runtime's <c>BASE</c> or <c>__FACTORY_BASE</c> for a
    /// method of the standard class BASE (§2023:16.2), else the type that renders its owner's definitions (<see cref="OoClassSymbol.DefinitionSite"/>).</summary>
    public static EmitType DeclaringTypeOf(OoClassSymbol stack, OoMethodSymbol m)
    {
        if (m.Standard is not StandardMethod.None) return m.IsFactory ? RuntimeRefs.Types.__FACTORY_BASE : RuntimeRefs.Types.BASE;
        var (host, position) = stack.DefinitionSite(m.Owner);
        return CarrierTypes.OfClass(TypeName(host, position, m.IsFactory));
    }

    /// <summary>Whether <paramref name="m"/>'s C# method overrides one below it in the type being rendered: in a copy, whenever a base
    /// call there reaches a method of its name (<see cref="OoClassSymbol.BaseCallReach"/>), whatever its OVERRIDE marking in its own
    /// class; elsewhere the marking decides.</summary>
    public bool Overrides(OoMethodSymbol m) => Position > 0 ? Stack.BaseCallReach(Position, m.Slot) is not null : m.OverrideOf is not null;
}
