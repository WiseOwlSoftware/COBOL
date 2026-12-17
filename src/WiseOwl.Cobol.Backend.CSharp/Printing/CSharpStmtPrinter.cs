// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Lowering;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.CSharp.Printing;

/// <summary>
/// ⛔ THE C# PRINTER'S STATEMENTS (kb/Work PB6838, PB6863; DESIGN-emit-tree.md section 2.3): each statement node is written as lines into the line-directive writer, as the emitters wrote
/// the same statement through the <c>CodeWriter</c> (<c>stmt;</c> on one line, a block as its header, <c>{</c>, the indented body and <c>}</c>), so a converted site prints as it did and
/// the writer's directives and sequence points are the writer's, unchanged. A comment of <see cref="CommentPlacement.EndOfLine"/> follows its statement after three spaces, as the 500
/// citations of the emitted text do. A statement kind no converted family builds yet throws <see cref="NotSupportedException"/> naming the package that adds its arm.
/// </summary>
internal sealed class CSharpStmtPrinter(CSharpDirectiveWriter writer, CSharpExprPrinter expressions) : IEmitStmtVisitor<bool>, ISwitchCaseVisitor<string>
{
    /// <summary>Write <paramref name="statement"/> into <paramref name="writer"/>.</summary>
    public static void Print(EmitStmt statement, CSharpDirectiveWriter writer, CSharpExprPrinter expressions) =>
        new CSharpStmtPrinter(writer, expressions).Statement(statement);

    /// <summary>The one line of a statement that is one line (an expression statement, a declaration, a return, a throw), as a captured text or a lambda's body holds it.
    /// Its comments are delimited (<c>/* … */</c>), before it when they stand on their own line and after it when they end it: a <c>//</c> comment would swallow what
    /// follows on the line.</summary>
    public static string OneLine(EmitStmt statement, CSharpExprPrinter expressions)
    {
        string line = Line(statement, expressions);
        if (statement.Comments.IsEmpty) return line;
        string Delimited(CommentPlacement placement) =>
            string.Concat(statement.Comments.Where(c => c.Placement == placement).Select(c => $"/* {c.Text.Replace("*/", "* /", StringComparison.Ordinal)} */"));
        string before = Delimited(CommentPlacement.OwnLine), after = Delimited(CommentPlacement.EndOfLine);
        return (before.Length > 0 ? before + " " : "") + line + (after.Length > 0 ? " " + after : "");
    }

    /// <summary>The one-line statements of a block, a space apart; a line break follows one that holds a <c>//</c> comment (a captured text's trailing comment), which would otherwise swallow the next.</summary>
    internal static string JoinOneLines(IEnumerable<string> lines)
    {
        var text = new System.Text.StringBuilder();
        foreach (string line in lines)
        {
            if (text.Length > 0) text.Append(text.ToString().Contains("//") && text.ToString().LastIndexOf("//", StringComparison.Ordinal) > text.ToString().LastIndexOf('\n') ? '\n' : ' ');
            text.Append(line);
        }
        return text.ToString();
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
        Label l => l.Target.Name + ": ;",
        Goto g => "goto " + g.Target.Name + ";",
        // a block of one-line statements is one line too, a scope for its locals (ECMA-334 clause 13.3): an operand's evaluation step that a captured
        // text holds (a variable-length group MOVE, which names its sending image in a local before the store)
        Block b => b.Statements.IsEmpty ? "{ }" : "{ " + JoinOneLines(b.Statements.Select(inner => OneLine(inner, expressions))) + " }",
        // a run of text a producer wrote inside a captured text: its lines as they were written, which the text that holds it splices
        // (the indentation and mapping calls the text made carry no C#; a converted statement it nested prints as it would stand in a text)
        UnconvertedStatements { Recording: var lines } when lines.All(static op => op.Kind is RecordedKind.Line or RecordedKind.Indent or RecordedKind.Outdent
            or RecordedKind.BeginStatement or RecordedKind.EndStatement or RecordedKind.Statement) =>
            string.Join("\n", lines.Where(static op => op.Kind is RecordedKind.Line or RecordedKind.Statement)
                .Select(op => op.Kind == RecordedKind.Line ? HolePrinter.Splice(op, expressions) : Line(op.Node!, expressions))),
        // a closure environment in a one-line body (kb/Work PB7251): a lambda whose parameter a lambda nested in it reads, or a CALL standing in an operand's evaluation step (a
        // user-defined function's activation) that captures its identified storage; its variables' declarations, then its scope's statements, in the scope that holds it, as it
        // prints on lines of its own
        DisplayClassDecl d => JoinOneLines(d.Fields.Select(f => $"{CSharpTypeText.Of(f.Type)} {f.Name};").Concat(d.Scope.Statements.Select(inner => OneLine(inner, expressions)))),
        // an if and a try are the statements of a size error's two phases (kb/Work PB6863: an arithmetic statement standing in an operand's evaluation step): C# reads
        // their braces and keywords on one line as on several
        // a for loop whose variables no lambda captures (a cell-backed group's leaf-vector store, PlaceTree.WriteGroupLeaves): its header and its body's one line
        While w => $"while ({expressions.Print(w.Condition)}) " + OneLine(w.Body, expressions),
        For { Environment: null } f => $"for ({ForInit(f, expressions)}; {expressions.Print(f.Condition)}; {expressions.Print(f.Step)}) " + OneLine(f.Body, expressions),
        If s => $"if ({expressions.Print(s.Condition)}) " + OneLine(s.Then, expressions) + (s.Else is { } otherwise ? " else " + OneLine(otherwise, expressions) : ""),
        Try t => "try " + OneLine(t.Body, expressions)
            + string.Concat(t.Catches.Select(c => $" catch ({CSharpTypeText.Of(c.ExceptionType)}{(c.Variable is { } v ? " " + v.Name : "")})"
                + (c.Filter is { } f ? $" when ({expressions.Print(f)})" : "") + " " + OneLine(c.Body, expressions)))
            + (t.Finally is { } final ? " finally " + OneLine(final, expressions) : ""),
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

    /// <summary><c>for (T i = init, n = bound; condition; step)</c> and its body (kb/Work PB6912, PB6894): one declaration of the first variable's type (the checker holds every
    /// variable to it).</summary>
    bool IEmitStmtVisitor<bool>.Visit(For n)
    {
        Braced($"for ({ForInit(n, expressions)}; {expressions.Print(n.Condition)}; {expressions.Print(n.Step)})", n.Body);
        return true;
    }

    /// <summary>A for's declaration: one declaration of the first variable's type, each variable with its initial value.</summary>
    private static string ForInit(For n, CSharpExprPrinter expressions) => $"{CSharpTypeText.Of(n.Init[0].Local.Type)} "
        + string.Join(", ", n.Init.Select(d => d.Local.Name + (d.Init is { } value ? " = " + expressions.Target(value) : "")));

    /// <summary><c>do { … } while (condition);</c>: the body runs once before the first test (the PERFORM ... TEST AFTER loop, §2023:14.9.28.4 GR10b).</summary>
    bool IEmitStmtVisitor<bool>.Visit(DoWhile n)
    {
        writer.Line("do");
        Braces(n.Body);
        writer.Line($"while ({expressions.Print(n.Condition)});");
        return true;
    }

    /// <summary><c>while (true) { … }</c>: a loop that ends by a jump, a return or a throw.</summary>
    bool IEmitStmtVisitor<bool>.Visit(Loop n) { Braced("while (true)", n.Body); return true; }

    /// <summary><c>switch (value) { case v: { … } … default: { … } }</c> (kb/Work PB6906, the dispatcher's <c>switch (__pc)</c>): each section prints its case labels, then its body in
    /// braces (its own scope, so two sections may each declare a local of one name). A section leaves the switch when its body completes (the tree's rule, <see cref="SwitchSection"/>),
    /// and C# requires the jump to be written: a body whose end C# can reach (<see cref="Completes"/>) ends with <c>break;</c>, and one whose end it cannot reach has none, which
    /// C# would report as unreachable.</summary>
    bool IEmitStmtVisitor<bool>.Visit(Switch n)
    {
        writer.Line($"switch ({expressions.Print(n.Value)})");
        writer.Line("{");
        writer.Indent();
        foreach (var section in n.Sections)
        {
            foreach (int value in section.Values) writer.Line($"case {value}:");
            Section(section.Body);
        }
        if (n.Default is { } otherwise)
        {
            writer.Line("default:");
            Section(otherwise);
        }
        writer.Outdent();
        writer.Line("}");
        return true;
    }

    private void Section(Block body)
    {
        writer.Line("{");
        writer.Indent();
        foreach (var inner in body.Statements) Statement(inner);
        if (Completes(body)) writer.Line("break;");
        writer.Outdent();
        writer.Line("}");
    }

    /// <summary>Whether C# can reach the end of <paramref name="statement"/> (ECMA-334 clause 13.2, end points and reachability), as far as a switch section asks: a jump, a return, a
    /// throw and a rethrow end nowhere; a block ends where its last statement does (a label is reachable by its gotos); an if with an else ends where either branch does. A run of
    /// statements an unconverted emitter wrote (<see cref="UnconvertedStatements"/>) that ends a section writes its own exit, as that text always did (a paragraph body that ends by
    /// GO TO, STOP RUN or GOBACK); an empty run is no statement. A try ends where its body or a catch ends, and only if its finally does. Any other statement is taken to complete, which only ever adds a <c>break;</c> C# reports as unreachable.</summary>
    private static bool Completes(EmitStmt statement) => statement switch
    {
        Goto or Return or Throw or Rethrow => false,
        Block b => b.Statements.LastOrDefault(s => s is not UnconvertedStatements { Recording.IsEmpty: true }) is not { } last || Completes(last),
        StatementScope s => Completes(s.Body),
        DisplayClassDecl d => Completes(d.Scope),
        If { Else: { } otherwise } i => Completes(i.Then) || Completes(otherwise),
        // a try ends where its body or a catch does, and only if its finally does (ECMA-334 clause 13.11; kb/Work PB6908: a USE case's selection scope, `try { return …; } finally { … }`)
        Try t => (Completes(t.Body) || t.Catches.Any(c => Completes(c.Body))) && (t.Finally is null || Completes(t.Finally)),
        UnconvertedStatements text => text.Recording.IsEmpty,
        _ => true,
    };

    /// <summary><c>switch (value) { case "F": { … } case var _ when guard: { … } … }</c> (kb/Work PB6908, the USE file-name tier): each section prints its labels in order, a constant
    /// as <c>case "F":</c> and a guard as <c>case var _ when guard:</c>, then its body as an <c>int</c> switch's section does.</summary>
    bool IEmitStmtVisitor<bool>.Visit(StringSwitch n)
    {
        writer.Line($"switch ({expressions.Print(n.Value)})");
        writer.Line("{");
        writer.Indent();
        foreach (var section in n.Sections)
        {
            foreach (var label in section.Cases)
                writer.Line(label.Accept(this));
            Section(section.Body);
        }
        if (n.Default is { } otherwise)
        {
            writer.Line("default:");
            Section(otherwise);
        }
        writer.Outdent();
        writer.Line("}");
        return true;
    }

    /// <summary><c>case "F":</c>, a constant case label (by the generated <see cref="ISwitchCaseVisitor{T}"/>, so a case kind added to the tree fails to compile here until it has an arm).</summary>
    string ISwitchCaseVisitor<string>.Visit(ConstantCase n) => $"case {expressions.Print(n.Value)}:";

    /// <summary><c>case var _ when guard:</c>, a guard case label.</summary>
    string ISwitchCaseVisitor<string>.Visit(GuardCase n) => $"case var _ when {expressions.Print(n.Guard)}:";

    /// <summary><c>name: ;</c>, the label of an empty statement (kb/Work PB6906: the dispatcher's transfer label and a paragraph's sentence boundaries).</summary>
    bool IEmitStmtVisitor<bool>.Visit(Label n) { Simple(n); return true; }

    /// <summary><c>goto name;</c> (kb/Work PB6906): it does not complete, so a switch section it ends prints no <c>break;</c>.</summary>
    bool IEmitStmtVisitor<bool>.Visit(Goto n) { Simple(n); return true; }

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

    /// <summary>⛔ A CLOSURE ENVIRONMENT (kb/Work PB6912): C# makes the display class itself from the locals its lambdas capture, so the environment prints as those locals, each
    /// declared with no initializer (<c>T name;</c>, no IL: the tree stores each before it is read, which the checker holds, so Roslyn stores nothing the tree does not), then
    /// its scope's statements at the environment's own indentation (the environment is no C# block: the locals' scope is the enclosing block, where the emitters declared
    /// them). A <see cref="CapturedPlace"/> prints as the local's name.</summary>
    bool IEmitStmtVisitor<bool>.Visit(DisplayClassDecl n)
    {
        foreach (var field in n.Fields) writer.Line($"{CSharpTypeText.Of(field.Type)} {field.Name};");
        foreach (var inner in n.Scope.Statements) Statement(inner);
        return true;
    }

    /// <summary>A local function (kb/Work PB6907): <c>T Name(parameters)</c>, then its body as a block, where it stands among the enclosing block's statements.</summary>
    bool IEmitStmtVisitor<bool>.Visit(LocalFunctionDecl n)
    {
        Braced($"{CSharpTypeText.Of(n.Function.Return)} {n.Function.Name}({string.Join(", ", n.Parameters.Select(p => CSharpDeclPrinter.Parameter(p, expressions)))})", n.Body);
        return true;
    }

    bool IEmitStmtVisitor<bool>.Visit(UnconvertedStatements n)
    {
        CSharpPrinter.Replay(n.Recording, writer, expressions);
        return true;
    }

    private static NotSupportedException Unbuilt(EmitStmt node) =>
        new($"the C# printer prints no {node.GetType().Name} yet: the family package that first builds one adds its arm (kb/Work PB6838, PB6863)");
}
