// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>
/// The exception-condition (EC) bind state: the per-unit mutable state that the EC binders (<c>EcBinder</c> and its
/// siblings) and the declaratives binding share, held on <see cref="BinderContext.EcState"/>.
/// <see cref="Turn"/>/<see cref="ProgramName"/> are configured per bound unit (<c>ConfigureEc</c>);
/// <see cref="PdRaising"/>/<see cref="PdRaisingObjects"/> hold the PROCEDURE DIVISION header RAISING lists
/// (§2023:14.2.1/§2023:14.2.2, reset per method by <c>EcLoadPdRaising</c>); the boolean properties at the end
/// accumulate the emitter's <see cref="EcFeatures"/> gating summary.
/// </summary>
internal sealed class EcBindState(int dialectLevel)
{
    /// <summary>The compilation group's checking (<see cref="GroupChecking"/>), which the exception-checking PERFORM binder tells the state each of
    /// its phrases is bound under; null for a binder no group configured.</summary>
    public GroupChecking? Group { get; set; }

    /// <summary>The checking state of the statements being bound: the compilation group's source-ordered &gt;&gt;TURN fold (§2023:7.3.25), in the group's
    /// edition, and inside an exception-checking PERFORM that fold with the PERFORM's implicit TURN directives (§2023:14.9.28.4 GR14).</summary>
    public TurnState Turn { get; set; } = TurnState.None(dialectLevel);

    /// <summary>The compilation group's position-ruled directive sites (ISO §2023:7.3.20.3 SR4, §2023:7.3.22.3 SR4,
    /// §2023:7.3.25.3 SR5): where each &gt;&gt;TURN / &gt;&gt;PUSH / &gt;&gt;POP was written, in final line numbers.
    /// The exception-checking PERFORM binder reads them to find a directive written inside the statement.</summary>
    public IReadOnlyList<Frontend.Preprocessor.DirectiveSite> DirectiveSites { get; set; } = [];

    /// <summary>The directive sites already reported inside an exception-checking PERFORM. Nested Format-3
    /// PERFORMs both contain the same directive line, and the rule is about the directive: it is one violation
    /// and one warning, whichever statement's bind reaches it first.</summary>
    public HashSet<int> ReportedDirectiveBans { get; } = [];

    /// <summary>This unit's PROGRAM-ID name: the §2023:15.30.3 RV2 location element.</summary>
    public string ProgramName { get; set; } = "";

    /// <summary>PD-header RAISING exception-names (§2023:14.2.1; the GOBACK/EXIT SR2 check).</summary>
    public HashSet<string> PdRaising { get; } = new(CobolNames.Comparer);

    /// <summary>PD-header RAISING object alternatives: `[FACTORY OF] object-class-name-1` and
    /// `interface-name-1` (§2023:14.2.1 / §2023:14.2.2 SR8-SR9), as the <see cref="Model.RaisingTarget"/> tuples the
    /// GOBACK §2023:14.9.18.3 SR4 / EXIT §2023:14.9.14.3 SR5 identifier check compares against.</summary>
    public List<Model.RaisingTarget> PdRaisingObjects { get; } = [];

    // "Am I binding inside a WHEN phrase of an exception-checking PERFORM?" is not a flag here: several syntax rules
    //    ask it, among them §2023:14.9.33.3 SR1 (RESUME, including its NEXT STATEMENT requirement) and
    //    §2023:14.9.14.3 SR6 and §2023:14.9.18.3 SR5 (the RAISING LAST placement). It is a frame of the one bind
    //    position probe: `ctx.Enclosing.InPerformWhen` (see EnclosingContext), pushed by EcBindExceptionPerform
    //    around each handler body and popped with it, so a nested bind cannot leave it set.

    /// <summary>This unit contains at least one exception-checking (Format-3) PERFORM → the emitter must install
    /// the ambient F3-frame stack and route raise sites through <c>__EcPerform</c> even when the unit declares no
    /// F3 USE declaratives (so <c>ConditionRaiseEmitter.Selector</c> asks this before whether the unit has F3
    /// declaratives, §2023:5.4/§2023:5.2-6).</summary>
    public bool F3Perform { get; set; }

    /// <summary>Allocate the next per-unit Format-3 PERFORM id (0-based): disambiguates nested F3 PERFORMs for the
    /// emitted try/catch(<c>HandlerExitSignal</c>)-<c>when(Id==n …)</c> boundary and the imp-1/FINALLY labels
    /// (<c>__f3fin{n}</c>/<c>__f3end{n}</c>). Reset per unit.</summary>
    private int _f3PerformCounter;
    public int NextF3PerformId() => _f3PerformCounter++;

    // EcFeatures accumulators (the emitter's gating summary, BoundProgram.Ec); with F3Perform above, in the order of the EcFeatures constructor.
    public bool Checked { get; set; }
    public bool IoChecked { get; set; }
    public bool Raise { get; set; }
    public bool Resume { get; set; }
    public bool F3 { get; set; }
    public bool Functions { get; set; }
    public bool Raising { get; set; }

    public EcFeatures BuildFeatures() => new(Checked, IoChecked, Raise, Resume, F3, Functions, Raising, F3Perform);
}
