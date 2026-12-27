// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

/// <summary>
/// The *-ARG-OMITTED rule, bind half. ISO §2023:14.9.4.4 GR12, §2023:8.4.3.2.4 GR8 and §2023:14.9.23.4 GR10 are
/// one rule written three times, keyed to the kind of the activated element that owns the formal: "If a parameter
/// for which the omitted-argument condition is true is referenced in [a called program | an activated function |
/// an invoked method], except as an argument or in the omitted-argument condition, the [EC-PROGRAM | EC-FUNCTION
/// | EC-OO]-ARG-OMITTED exception condition is set to exist."
/// <para>Two facts realize it, and both key on <see cref="ElementKindOf"/> so they cannot disagree about which of
/// the three names applies:</para>
/// <list type="number">
/// <item>the REFERENCE: every formal parameter's root item carries an <see cref="OmittedFormalGuard"/>
/// (<see cref="MarkFormals(IReadOnlyList{LinkageFormal}, SourceElementKind, GroupChecking, int)"/>), so every access path rooted at it renders through the runtime guard
/// <see cref="OmittedFormal"/>, the raise site.</item>
/// <item>the checking scope: every statement of the element queries >>TURN for the kind's name
/// (the per-element-kind rows of <see cref="StatementRaiseDeclarations.AmbientRaises"/>), so the statement's §2023:7.3.25.4 scope sets the
/// flag the raise tests. The name is queried for every statement, not only for a CALL or CANCEL (which would treat the activator as
/// raising it): the callee's referencing statement would otherwise never enable it, and the condition could not be raised at all, in any of
/// the three kinds.</item>
/// </list>
/// </summary>
internal static class OmittedArgumentBinder
{
    /// <summary>The activated-element kind of a source element: the one mapping from the binder's
    /// <see cref="SourceElementKind"/> to the runtime's key. A prototype's procedure division is its kind's
    /// (§2023:14.2.2 SR10's nouns).</summary>
    internal static ActivatedElementKind ElementKindOf(SourceElementKind kind) => kind switch
    {
        SourceElementKind.Program or SourceElementKind.ProgramPrototype => ActivatedElementKind.Program,
        SourceElementKind.FunctionDefinition or SourceElementKind.FunctionPrototype => ActivatedElementKind.Function,
        SourceElementKind.MethodDefinition => ActivatedElementKind.Method,
        _ => throw new System.ArgumentOutOfRangeException(nameof(kind)),
    };

    /// <summary>Mark a PROGRAM or FUNCTION unit's formals (called once the unit's data is bound, before any
    /// contained program bridges its GLOBAL roots, the bridge carries the presence member too). A no-op when the
    /// compilation group enables the kind's condition nowhere: the reference then renders unguarded, because the
    /// raise could never fire (a program that does not enable it carries no code for it). The condition is the one the edition names for the element
    /// (<see cref="ExceptionNameRule.OmittedArgumentConditionName"/>: EC-PROGRAM-ARG-OMITTED for a function at 2002), and
    /// the guard carries the kind whose raise that is (<see cref="ExceptionNameRule.OmittedArgumentRaisedKind"/>).</summary>
    internal static void MarkFormals(IReadOnlyList<LinkageFormal> formals, SourceElementKind element, GroupChecking checking, int editionYear)
    {
        var kind = ElementKindOf(element);
        if (formals.Count == 0 || !checking.CanEnable(ExceptionNameRule.OmittedArgumentConditionName(kind, editionYear))) return;
        var raised = ExceptionNameRule.OmittedArgumentRaisedKind(kind, editionYear);
        foreach (var f in formals)
            f.Item.OmittedGuard = new OmittedFormalGuard(f.Probe, raised,
                f.Item.CobolName ?? "", PassesCarrier: f.CarrierResident);
    }

    /// <summary>Mark every method's formals (§2023:14.9.23.4 GR10). The presence is the method's own omitted flag
    /// parameter (<see cref="OoFormal.OmittedFlag"/>), in scope throughout the method body. A PROPERTY clause's SET accessor has no formal to mark
    /// (<see cref="OoMethodSymbol.LinkageFormals"/>): the guard would ride the object's own data item, whose references in every method of the class would then ask that method's
    /// first presence flag, and in a method or accessor without parameters one that does not exist.</summary>
    internal static void MarkFormals(IEnumerable<OoMethodSymbol> methods, GroupChecking checking, int editionYear)
    {
        if (!checking.CanEnable(ExceptionNameRule.OmittedArgumentConditionName(ActivatedElementKind.Method, editionYear))) return;
        var raised = ExceptionNameRule.OmittedArgumentRaisedKind(ActivatedElementKind.Method, editionYear);
        foreach (var m in methods)
            foreach (var f in m.LinkageFormals)
                // A resident formal's root is its carrier, passed through the guard.
                f.Item.OmittedGuard = new OmittedFormalGuard(f.Probe, raised,
                    f.Item.CobolName ?? "", PassesCarrier: f.CarrierResident);
    }
}
