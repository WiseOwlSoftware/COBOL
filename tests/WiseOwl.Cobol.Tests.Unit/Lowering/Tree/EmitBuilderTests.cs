// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;
using Xunit;
using static WiseOwl.Cobol.Tests.Unit.Lowering.Tree.EmitTreeSamples;

namespace WiseOwl.Cobol.Tests.Unit.Lowering.Tree;

/// <summary>The builder's family scopes (kb/Work PB6848; DESIGN-emit-tree.md §4): <see cref="EmitNode.Origin"/> is the innermost open scope at construction, so cross-family use is
/// recorded by the code that makes the decision.</summary>
public sealed class EmitBuilderTests
{
    [Fact]
    public void ANode_CarriesTheInnermostOpenFamily_AndTheScopeRestoresItsParent()
    {
        var b = new EmitBuilder();
        using var move = b.Family(EmitFamily.Move);
        var outer = b.Constant(Int, 1);
        EmitExpr inner;
        using (b.Family(EmitFamily.Locale)) inner = b.Constant(Int, 2);
        var after = b.Constant(Int, 3);
        Assert.Equal(EmitFamily.Move, outer.Origin);
        Assert.Equal(EmitFamily.Locale, inner.Origin);
        Assert.Equal(EmitFamily.Move, after.Origin);
    }

    [Fact]
    public void ANodeBuiltOutsideEveryScope_IsRefusedAtOnce()
    {
        var b = new EmitBuilder();
        Assert.Throws<InvalidOperationException>(() => b.Constant(Int, 1));
        Assert.Throws<ArgumentException>(() => b.Family(EmitFamily.None));
    }

    /// <summary>A builder that outlives a unit makes nodes and allocates no identity: an environment of its numbering has, in some compilation, the id of one of the body its node
    /// stands in, and that compilation is refused by the CIL back ends (kb/Work PB8001).</summary>
    [Fact]
    public void ABuilderWithoutIdentities_BuildsNodes_AndRefusesEveryIdentity()
    {
        var b = EmitBuilder.WithoutIdentities();
        using (b.Family(EmitFamily.Conditions)) Assert.Equal(EmitFamily.Conditions, b.Constant(Int, 1).Origin);
        Assert.Throws<InvalidOperationException>(() => b.NewLocal("v", Int));
        Assert.Throws<InvalidOperationException>(() => b.NewLabel("l"));
        Assert.Throws<InvalidOperationException>(() => b.NewEnvironment());
        Assert.Throws<InvalidOperationException>(() => b.NewLocalFunction("f", Int));
    }

    [Fact]
    public void ScopesClosedOutOfOrder_AreRefused()
    {
        var b = new EmitBuilder();
        var outer = b.Family(EmitFamily.Move);
        var inner = b.Family(EmitFamily.Display);
        Assert.Throws<InvalidOperationException>(() => outer.Dispose());
        inner.Dispose();
        outer.Dispose();
        Assert.Throws<InvalidOperationException>(() => b.Current);
    }

    [Fact]
    public void LocalsLabelsAndEnvironments_GetUniqueIdsFromTheUnit()
    {
        var b = new EmitBuilder();
        var a = b.NewLocal("a", Int);
        var c = b.NewLocal("c", Int);
        Assert.Equal([0, 1], [a.Id, c.Id]);
        Assert.Equal([0, 1], [b.NewLabel("l").Id, b.NewLabel("m").Id]);
        Assert.Equal([0, 1], [b.NewEnvironment(), b.NewEnvironment()]);
    }

    [Fact]
    public void EveryFactory_StampsItsNode()
    {
        // Every node kind the builder makes carries the family: built through the whole sample, none is left unattributed.
        Assert.Empty(EmitTreeChecker.Check(Sound()).Where(f => f.Message.Contains("outside every EmitBuilder.Family scope", StringComparison.Ordinal)));
    }

    [Fact]
    public void ACommentAndAStamp_KeepTheNodesKindAndTakeTheCurrentFamily()
    {
        var b = new EmitBuilder();
        using var scope = b.Family(EmitFamily.Arithmetic);
        var statement = b.Commented(b.Do(b.Constant(Int, 1)), "§2023:14.9.1", CommentPlacement.OwnLine);
        Assert.IsType<ExprStmt>(statement);
        var comment = Assert.Single(statement.Comments);
        Assert.Equal((EmitFamily.Arithmetic, CommentPlacement.OwnLine), (comment.Origin, comment.Placement));
        var handBuilt = new ModuleDecl("M", [], []);
        Assert.Equal(EmitFamily.None, handBuilt.Origin);
        Assert.Equal(EmitFamily.Arithmetic, b.Stamp(handBuilt).Origin);
    }

    // ── a concatenation's constant operands (kb/Work PB6864) ──────────────────────────────────────────────────────────────────────────────────

    [Fact]
    public void AConcatenationOfConstantsAlone_IsOneConstantOfTheirCharactersInOrder()
    {
        var b = new EmitBuilder();
        using var display = b.Family(EmitFamily.Display);
        EmitExpr folded = b.Concat(b.Constant(Str, "HELLO"), b.Constant(Str, " "), b.Constant(Str, "WORLD"));
        Constant constant = Assert.IsType<Constant>(folded);
        Assert.Equal("HELLO WORLD", constant.Value);
        Assert.Equal(Str, constant.ConstantType);
        Assert.Equal(EmitFamily.Display, constant.Origin);
    }

    [Fact]
    public void EachRunOfAdjacentConstants_FoldsAndEveryOtherOperandKeepsItsPlace()
    {
        var b = new EmitBuilder();
        using var display = b.Family(EmitFamily.Display);
        EmitExpr s = b.Load(b.LocalAt(b.NewLocal("s", Str))), t = b.Load(b.LocalAt(b.NewLocal("t", Str)));
        var concat = Assert.IsType<StringConcat>(b.Concat(b.Constant(Str, "a"), b.Constant(Str, "b"), s, b.Constant(Str, "c"), t, b.Constant(Str, "d"), b.Constant(Str, "e")));
        Assert.Equal(5, concat.Parts.Length);
        Assert.Equal("ab", Assert.IsType<Constant>(concat.Parts[0]).Value);
        Assert.Same(s, concat.Parts[1]);
        Assert.Equal("c", Assert.IsType<Constant>(concat.Parts[2]).Value);
        Assert.Same(t, concat.Parts[3]);
        Assert.Equal("de", Assert.IsType<Constant>(concat.Parts[4]).Value);
    }

    [Fact]
    public void ANullConstantAndALoneOperand_AreNotFolded()
    {
        var b = new EmitBuilder();
        using var display = b.Family(EmitFamily.Display);
        var withNull = Assert.IsType<StringConcat>(b.Concat(b.Constant(Str, "a"), b.Constant(Str, null), b.Constant(Str, "b")));
        Assert.Equal(3, withNull.Parts.Length);
        var lone = Assert.IsType<StringConcat>(b.Concat(b.Constant(Str, "a")));
        Assert.Single(lone.Parts);
        EmitExpr s = b.Load(b.LocalAt(b.NewLocal("s", Str)));
        Assert.Collection(Assert.IsType<StringConcat>(b.Concat(s, s)).Parts, p => Assert.Same(s, p), p => Assert.Same(s, p));
    }
}
