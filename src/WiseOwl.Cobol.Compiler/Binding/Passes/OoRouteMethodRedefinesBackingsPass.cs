// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The OoRouteMethodRedefinesBackings pass of the per-unit resolve pipeline (RedefinesClassified to
/// StrongTypeChecked), which routes the character area of a METHOD's Tier-B REDEFINES class to the class's field channel.
/// <para>The rule code lives with the concern it belongs to, not with the pass: the OO data rules are
/// <see cref="OoDataBinder.RouteMethodRedefinesBackings"/> and its neighbours, so this pass only schedules it.</para>
/// </summary>
internal sealed class OoRouteMethodRedefinesBackingsPass : IBindPass
{
    /// <inheritdoc/>
    public string Name => "OoRouteMethodRedefinesBackings";

    /// <inheritdoc/>
    public PassPhase Requires => PassPhase.RedefinesClassified;

    /// <inheritdoc/>
    public PassPhase Produces => PassPhase.StrongTypeChecked;

    /// <inheritdoc/>
    public PassViews Views => PassViews.None;

    /// <inheritdoc/>
    public PassFacility Serves => PassFacility.MethodScopedRoots;

    /// <inheritdoc/>
    public void Run(DataBinder binder) => binder.Oo.RouteMethodRedefinesBackings();
}
