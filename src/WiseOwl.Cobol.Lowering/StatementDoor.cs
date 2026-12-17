// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE STATEMENT DOOR (kb/Work PB6906 decision 9, PB6939; <see cref="EmitFamilies.Doors"/>): how a converted family's node takes statements another emitter writes
/// inside it (a loop's body, a <c>try</c>'s protected statements), whatever those emitters still are. It opens a run of statements, lets <c>write</c> fill it and closes it as
/// nodes: the statements themselves when every one is a node, otherwise the one <see cref="UnconvertedStatements"/> hatch of their text, recorded under the site of the member that
/// asked, which admission declines by that site. It belongs to no family, so a converted family's members hold no raw text.
/// </summary>
internal static class StatementDoor
{
    /// <summary>The statements <paramref name="write"/> writes through <paramref name="w"/>, as nodes of <paramref name="b"/> (or their one hatch), recorded under the caller's site.</summary>
    public static ImmutableArray<EmitStmt> Capture(CodeWriter w, EmitBuilder b, Action write,
        [CallerFilePath] string file = "", [CallerMemberName] string member = "")
    {
        if (w.CapturesText)
        {
            // inside a text an expression's producer captures no run can open: what write wrote is the text of one hatch statement, the holes in it carried
            string text = w.CaptureText(write);
            if (text.Length == 0) return [];
            string resolved = EmitHole.Resolve(text, out var holes);
            return [new UnconvertedStatements([new RecordedOperation(RecordedKind.Line, resolved, Holes: holes)], SiteName.Of(file, member)) { Origin = EmitFamily.Unconverted }];
        }
        var run = w.OpenStatements(file, member);
        write();
        return run.CloseAsNodes(b);
    }
}
