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
        if (w.IsCapturingText)
        {
            // A text capture (an operand-evaluation window's IIFE, ConditionRenderer.PreOpText) cannot open a run: what the producer writes is captured on its own and stands as the one
            // hatch of its lines, in the order they were written, which the printer splices where the captured text lands.
            string text = w.CaptureText(write);
            if (text.Length == 0) return [];
            var lines = ImmutableArray.CreateBuilder<RecordedOperation>();
            foreach (string line in text.TrimEnd('\n').Split('\n'))
            {
                string resolved = EmitHole.Resolve(line, out var holes);
                lines.Add(holes.IsDefaultOrEmpty ? new RecordedOperation(RecordedKind.Line, resolved) : new RecordedOperation(RecordedKind.Line, resolved, Holes: holes));
            }
            return [b.Stamp(new UnconvertedStatements(lines.ToImmutable(), SiteName.Of(file, member)))];
        }
        var run = w.OpenStatements(file, member);
        write();
        return run.CloseAsNodes(b);
    }

    /// <summary>A run of statements that spans calls rather than one <c>write</c> (a checking scope's protected statements, <c>EcEmitter.OpenGateScope</c>): opened here, filled by
    /// whatever the caller's emitters write until the owner closes it as nodes (<see cref="CodeWriter.StatementRun.CloseAsNodes"/>). A text capture cannot hold a run, so a scope
    /// opened inside one is a shape this door does not build.</summary>
    public static CodeWriter.StatementRun Open(CodeWriter w, [CallerFilePath] string file = "", [CallerMemberName] string member = "") =>
        w.IsCapturingText
            ? throw new InvalidOperationException($"a statement run opened by {member} inside a text capture, which holds no run (an operand-evaluation window's statements are text)")
            : w.OpenStatements(file, member);
}
