// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// ⛔ THE TEXT DOORS OF THE OBJECT-ORIENTED FAMILIES (<see cref="EmitFamilies.Doors"/>; DESIGN-emit-tree.md section 5): the runs of members and statements that producers
/// outside these families still write as text inside an OO class, interface or method — the data division's members of a class half and an interface (<see cref="DataDivision.DataEmitter"/>),
/// the report writer's members and its construction (<see cref="ReportWriterEmitter"/>), the dispatcher a method's statements run in (<see cref="DispatchEmitter.EmitDispatchMethod"/>),
/// and the staging of a RAISING phrase whose condition is an exception object or the last exception status (<see cref="CallEmitter.EmitRaisingStage"/>). Each opens the run, lets
/// the producer fill it and hands back what it wrote: the nodes themselves where every one is a node, else the one hatch of their text. The doors belong to no family and die
/// with those producers' text at the switchover.
/// </summary>
internal sealed partial class OoEmitter
{
    /// <summary>The members of a class half or an interface in declaration order: each member node written into the run where it stands (<see cref="CodeWriter.Member"/>) and
    /// each stretch a producer still writes as text recorded in place between them, as <c>ProgramClassEmitter.ClassBody</c> does for a program class.</summary>
    private static ImmutableArray<EmitMember> ClassBody(CodeWriter w, Action write)
    {
        var run = w.OpenMembers();
        write();
        return run.Close();
    }

    /// <summary>The statements a producer writes through <paramref name="w"/> while <paramref name="write"/> runs, as nodes of <paramref name="b"/> or their one hatch
    /// (<see cref="StatementDoor.Capture"/>), each statement the producer hands back as a node (<paramref name="write"/>'s argument) placed where it stands among them.</summary>
    private static ImmutableArray<EmitStmt> StatementsAround(CodeWriter w, EmitBuilder b, Action<Action<EmitStmt>> write)
    {
        var statements = ImmutableArray.CreateBuilder<EmitStmt>();
        var run = w.OpenStatements();
        void Place(EmitStmt statement)
        {
            statements.AddRange(run.CloseAsNodes(b));
            statements.Add(statement);
            run = w.OpenStatements();
        }
        write(Place);
        statements.AddRange(run.CloseAsNodes(b));
        return statements.ToImmutable();
    }

    /// <summary>The REPORT SECTION's engines a class half constructs after its files register (<see cref="ReportWriterEmitter.EmitReportConstruction"/>, the report writer's text).</summary>
    private ImmutableArray<EmitStmt> ReportConstruction(CodeWriter w, EmitBuilder b) =>
        StatementDoor.Capture(w, b, () => U.ReportWriter.EmitReportConstruction(w));

    /// <summary>The staging of a method GOBACK's RAISING phrase (§2023:14.9.18.4 GR1b) whose condition is an exception object or the last exception status, which the
    /// termination family's nodes do not state (<see cref="CallEmitter.EmitRaisingStage"/>, the text of those two legs).</summary>
    private ImmutableArray<EmitStmt> RaisingStage(CodeWriter w, EmitBuilder b, BoundRaising raising, string verb) =>
        StatementDoor.Capture(w, b, () => U.Call.EmitRaisingStage(raising, verb));
}
