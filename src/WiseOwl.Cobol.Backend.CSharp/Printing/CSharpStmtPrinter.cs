// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.CSharp.Printing;

/// <summary>
/// ⛔ THE C# PRINTER'S STATEMENTS (kb/Work PB6838, PB6863; DESIGN-emit-tree.md section 2.3): each statement node is written as lines into the line-directive writer, as the emitters wrote
/// the same statement through the <c>CodeWriter</c> (<c>stmt;</c> on one line, a block as its header, <c>{</c>, the indented body and <c>}</c>), so a converted site prints as it did and
/// the writer's directives and sequence points are the writer's, unchanged. A comment of <see cref="CommentPlacement.EndOfLine"/> follows its statement after three spaces, as the 500
/// citations of the emitted text do. A statement kind no converted family builds yet throws <see cref="NotSupportedException"/> naming the package that adds its arm.
/// </summary>
internal sealed class CSharpStmtPrinter(CSharpDirectiveWriter writer, CSharpExprPrinter expressions) : IEmitStmtVisitor<bool>
{
    /// <summary>Write <paramref name="statement"/> into <paramref name="writer"/>.</summary>
    public static void Print(EmitStmt statement, CSharpDirectiveWriter writer, CSharpExprPrinter expressions) =>
        new CSharpStmtPrinter(writer, expressions).Statement(statement);

    /// <summary>The one line of a statement that is one line (an expression statement, a declaration, a return, a throw), as a captured text holds it.</summary>
    public static string OneLine(EmitStmt statement, CSharpExprPrinter expressions)
    {
        if (statement.Comments.Length != 0) throw new NotSupportedException("a statement with a comment cannot stand inside a text");
        return Line(statement, expressions);
    }

    private static string Line(EmitStmt statement, CSharpExprPrinter expressions) => statement switch
    {
        ExprStmt s => expressions.Print(s.Expr) + ";",
        // a ref local (a CORRESPONDING operand's anchor, kb/Work PB6873) declares its kind; its initializer is the address, which prints `ref place`
        LocalDecl d => (d.Local.Type is ByRefType { Kind: EmitRefKind.Ref } ? "ref " : "") + $"{CSharpTypeText.Of(d.Local.Type)} {d.Local.Name}"
            + (d.Init is { } init ? $" = {expressions.Target(init)};" : ";"),
        Return r => r.Value is { } value ? $"return {expressions.Target(value)};" : "return;",
        Throw t => $"throw {expressions.Print(t.Exception)};",
        Rethrow => "throw;",
        _ => throw new NotSupportedException($"a {statement.GetType().Name} is more than one line and cannot stand inside a text (kb/Work PB6863)"),
    };

    private void Statement(EmitStmt statement)
    {
        foreach (var comment in statement.Comments.Where(c => c.Placement == CommentPlacement.OwnLine)) writer.Line("// " + comment.Text);
        statement.Accept(this);
    }

    private void Simple(EmitStmt statement)
    {
        string text = Line(statement, expressions);
        var trailing = statement.Comments.Where(c => c.Placement == CommentPlacement.EndOfLine).ToList();
        writer.Line(trailing.Count == 0 ? text : text + "   // " + string.Join(" ", trailing.Select(c => c.Text)));
    }

    private void Braced(string header, Block body)
    {
        writer.Line(header);
        Braces(body);
    }

    private void Braces(Block body)
    {
        writer.Line("{");
        writer.Indent();
        foreach (var inner in body.Statements) Statement(inner);
        writer.Outdent();
        writer.Line("}");
    }

    bool IEmitStmtVisitor<bool>.Visit(Block n) { Braces(n); return true; }

    bool IEmitStmtVisitor<bool>.Visit(LocalDecl n) { Simple(n); return true; }

    bool IEmitStmtVisitor<bool>.Visit(ExprStmt n) { Simple(n); return true; }

    bool IEmitStmtVisitor<bool>.Visit(If n)
    {
        Braced($"if ({expressions.Print(n.Condition)})", n.Then);
        if (n.Else is { } otherwise) Braced("else", otherwise);
        return true;
    }

    bool IEmitStmtVisitor<bool>.Visit(While n) { Braced($"while ({expressions.Print(n.Condition)})", n.Body); return true; }

    bool IEmitStmtVisitor<bool>.Visit(DoWhile n) => throw Unbuilt(n);

    bool IEmitStmtVisitor<bool>.Visit(Loop n) => throw Unbuilt(n);

    bool IEmitStmtVisitor<bool>.Visit(Switch n) => throw Unbuilt(n);

    bool IEmitStmtVisitor<bool>.Visit(StringSwitch n) => throw Unbuilt(n);

    bool IEmitStmtVisitor<bool>.Visit(Label n) => throw Unbuilt(n);

    bool IEmitStmtVisitor<bool>.Visit(Goto n) => throw Unbuilt(n);

    bool IEmitStmtVisitor<bool>.Visit(Return n) { Simple(n); return true; }

    bool IEmitStmtVisitor<bool>.Visit(Throw n) { Simple(n); return true; }

    bool IEmitStmtVisitor<bool>.Visit(Rethrow n) { Simple(n); return true; }

    /// <summary><c>try { … }</c>, each <c>catch (Type name) when (filter) { … }</c> in order, then <c>finally { … }</c> (kb/Work PB6902).</summary>
    bool IEmitStmtVisitor<bool>.Visit(Try n)
    {
        Braced("try", n.Body);
        foreach (var c in n.Catches)
        {
            string variable = c.Variable is { } v ? " " + v.Name : "";
            string filter = c.Filter is { } f ? $" when ({expressions.Print(f)})" : "";
            Braced($"catch ({CSharpTypeText.Of(c.ExceptionType)}{variable}){filter}", c.Body);
        }
        if (n.Finally is { } final) Braced("finally", final);
        return true;
    }

    /// <summary>A COBOL statement boundary: the writer maps the lines of the body to the statement's span. The body's statements are written at the scope's own
    /// indentation (the scope is no C# block).</summary>
    bool IEmitStmtVisitor<bool>.Visit(StatementScope n)
    {
        writer.BeginStatement(n.Span);
        foreach (var inner in n.Body.Statements) Statement(inner);
        writer.EndStatement();
        return true;
    }

    bool IEmitStmtVisitor<bool>.Visit(DisplayClassDecl n) => throw Unbuilt(n);

    bool IEmitStmtVisitor<bool>.Visit(UnconvertedStatements n)
    {
        CSharpPrinter.Replay(n.Recording, writer, expressions);
        return true;
    }

    private static NotSupportedException Unbuilt(EmitStmt node) =>
        new($"the C# printer prints no {node.GetType().Name} yet: the family package that first builds one adds its arm (kb/Work PB6838, PB6863)");
}
