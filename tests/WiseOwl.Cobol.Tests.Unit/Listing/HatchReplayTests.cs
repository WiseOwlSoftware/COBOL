// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Backend.CSharp;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;

namespace WiseOwl.Cobol.Tests.Unit.Listing;

/// <summary>
/// The C# printer's replay of a migration-hatch recording (<see cref="UnconvertedStatements"/>; DESIGN-emit-tree.md section 5): each recorded operation reaches the
/// line-directive writer. The whole-population oracle holds the population's output; this test holds that no operation kind is skipped.
/// </summary>
public sealed class HatchReplayTests
{
    private static RecordedOperation Op(RecordedKind kind, string? text = null, StatementSpan? span = null) => new(kind, text, span);

    private static string Replayed(params RecordedOperation[] operations) =>
        CSharpPrinter.Print(new EmitModule([new EmitUnit("u", new UnconvertedStatements([.. operations], "test"))], new ModuleDecl("m", [], [])));

    /// <summary>Each <see cref="RecordedKind"/> has a replay arm in the printer, proved by replaying one operation sequence per kind and reading the effect only that
    /// kind can have: a kind the printer skips (its <c>switch</c> has no default, a hand throw arm over a closed enum being the shape that hides a new kind) leaves the
    /// text unchanged and fails here, and a kind with no probe fails the coverage assertion, so a new kind is a red test whichever file the person forgets.</summary>
    [Fact]
    public void EveryRecordedKind_HasAReplayArm()
    {
        var span = new StatementSpan("prog.cob", 12, 8, 12, 30, 15);
        var probes = new Dictionary<RecordedKind, Action>
        {
            [RecordedKind.Line] = () => Assert.Equal("x\n", Replayed(Op(RecordedKind.Line, "x"))),
            [RecordedKind.Indent] = () => Assert.Equal("    x\n", Replayed(Op(RecordedKind.Indent), Op(RecordedKind.Line, "x"))),
            [RecordedKind.Outdent] = () => Assert.Equal("    x\n",
                Replayed(Op(RecordedKind.Indent), Op(RecordedKind.Indent), Op(RecordedKind.Outdent), Op(RecordedKind.Line, "x"))),
            [RecordedKind.HideUnmappedLines] = () => Assert.StartsWith("#line hidden\n", Replayed(Op(RecordedKind.HideUnmappedLines), Op(RecordedKind.Line, "x"))),
            [RecordedKind.BeginStatement] = () => Assert.Contains("#line (12, 8) - (12, 29)",
                Replayed(Op(RecordedKind.HideUnmappedLines), Op(RecordedKind.BeginStatement, span: span), Op(RecordedKind.Line, "int a = 1;"), Op(RecordedKind.EndStatement)),
                StringComparison.Ordinal),
            // A converted statement is printed where the recording stands (kb/Work PB6863): `x = 1;` is the statement's own text, in no operation's.
            [RecordedKind.Statement] = () => Assert.Equal("    x = 1;\n", Replayed(Op(RecordedKind.Indent), new RecordedOperation(RecordedKind.Statement,
                Node: new ExprStmt(new WiseOwl.Cobol.Lowering.Tree.Store(new LocalPlace(new Local(0, "x", new PrimitiveType(Primitive.Int32))) { Origin = EmitFamily.Move },
                    new Constant(new PrimitiveType(Primitive.Int32), 1) { Origin = EmitFamily.Move }) { Origin = EmitFamily.Move }) { Origin = EmitFamily.Move }))),
            // An EndStatement with no statement open is the writer's refusal: a skipped kind would not throw.
            [RecordedKind.EndStatement] = () => Assert.ThrowsAny<System.Exception>(() => Replayed(Op(RecordedKind.EndStatement))),
            // A converted member in a type's text is printed where the recording stands, with its trivia.
            [RecordedKind.Member] = () => Assert.Equal("\n    private long N = 7L;   // N\n", Replayed(Op(RecordedKind.Indent), new RecordedOperation(RecordedKind.Member,
                Member: new FieldDecl("N", new PrimitiveType(Primitive.Int64), Nullability.Oblivious, false, false, Visibility.Private, [],
                    new Constant(new PrimitiveType(Primitive.Int64), 7L) { Origin = EmitFamily.ZonedIntegerData })
                { Origin = EmitFamily.ZonedIntegerData, BlankLinesBefore = 1, Comments = [new Comment("N", CommentPlacement.EndOfLine) { Origin = EmitFamily.ZonedIntegerData }] }))),
        };
        Assert.Equal(System.Enum.GetValues<RecordedKind>().Order(), probes.Keys.Order());
        foreach (var probe in probes.Values) probe();
    }
}
