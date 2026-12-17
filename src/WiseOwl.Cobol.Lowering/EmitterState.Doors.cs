// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE TEXT DOOR OF THE DISPATCH STATE (<c>EmitFamilies.Doors</c>; DESIGN-emit-tree.md section 5): the return to the activator as C# text, for the statements still
/// written as text (the method GOBACK of <c>StatementEmitter</c>, the GOBACK and EXIT PROGRAM forms of <c>CallEmitter.Doors</c>). It is the text of
/// <see cref="ReturnToActivatorNodes"/>, which states the rule; the door belongs to no family and dies with its last text caller at the switchover.
/// </summary>
internal sealed partial class DispatchState
{
    /// <summary>The direct return value, as emitted C#.</summary>
    private const string Returned = $"{RuntimeApi.Access.ElementReturnReturned}";

    /// <summary>The source element's return signal: <c>MethodReturn</c> in a method (§2023:14.9.18.4 GR4), <c>ProgramReturn</c>
    /// in a program or a function (GR2, GR3, GR5).</summary>
    public static string ReturnSignal(bool inMethod) => inMethod ? "MethodReturn" : "ProgramReturn";

    /// <summary>Render the return of the element being emitted to its activator, from a statement of a dispatch frame: the
    /// direct return when the frame's <see cref="DirectParam"/> says every frame above it tests for it, the thrown
    /// <see cref="ReturnSignal"/> otherwise. <see cref="ReturnToActivatorNodes"/>'s text, for the text callers that write it. An operand-evaluation step may run inside a lambda, where no <c>return</c> leaves
    /// the frame, so it always throws (the rule <see cref="MarkTransfer"/> states for a <c>goto</c>).</summary>
    public string ReturnToActivator(bool inMethod) =>
        InOperandEvaluation
            ? $"throw new {ReturnSignal(inMethod)}();"
            : $"if ({DirectParam}) return {Returned}; throw new {ReturnSignal(inMethod)}();";
}
