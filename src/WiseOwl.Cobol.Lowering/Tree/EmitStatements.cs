// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>Where a <see cref="Comment"/> prints relative to its statement.</summary>
public enum CommentPlacement
{
    /// <summary>At the end of the statement's line.</summary>
    EndOfLine,
    /// <summary>On a line of its own, before the statement.</summary>
    OwnLine,
}

/// <summary>Trivia: documentation attached to a statement (most are spec citations). The C# printer prints it, the IL emitter ignores it, and it never changes a node's meaning.</summary>
public sealed record Comment(string Text, CommentPlacement Placement) : EmitNode;

/// <summary>A statement. Control is structured: the IL emitter lowers it privately.</summary>
[EmitNode]
public abstract record EmitStmt : EmitNode
{
    /// <summary>The comments printed with the statement.</summary>
    public ImmutableArray<Comment> Comments { get; init; } = [];

    /// <summary>This statement with <paramref name="comment"/> added (a copy of the same kind).</summary>
    public EmitStmt WithComment(Comment comment) => this with { Comments = Comments.Add(comment) };
}

/// <summary>A sequence of statements; a scope for locals and labels.</summary>
public sealed record Block(ImmutableArray<EmitStmt> Statements) : EmitStmt;

/// <summary>A local's declaration, with its initial value when it has one.</summary>
public sealed record LocalDecl(Local Local, EmitExpr? Init) : EmitStmt
{
    /// <summary>The value is set before a run of COBOL statements and read after it, so a back end holds it in the local and never on the evaluation stack: the
    /// CLR's compiler records the place of a statement only where the evaluation stack is empty, and the stack trace of an exception would
    /// name another statement.</summary>
    public bool HeldAcrossStatements { get; init; }
}

/// <summary>An expression evaluated for its effect.</summary>
public sealed record ExprStmt(EmitExpr Expr) : EmitStmt;

/// <summary><c>if</c>.</summary>
public sealed record If(EmitExpr Condition, Block Then, Block? Else) : EmitStmt;

/// <summary><c>while</c>.</summary>
public sealed record While(EmitExpr Condition, Block Body) : EmitStmt;

/// <summary><c>for (T a = x, b = y; condition; step) body</c> (the published record's walk over a table's occurrences; the §2023:14.6.9.2
/// element moves, whose bound is a second variable): <paramref name="Init"/> declares the loop's variables in order, one declaration of one type as C# states it, each in scope
/// in the declarators after it, <paramref name="Condition"/>, <paramref name="Step"/> and <paramref name="Body"/> only; <paramref name="Step"/> runs after each pass of the body.
/// An IL emitter lowers it as C# does: the inits in order, a branch to the condition, the body, the step, and the condition's branch back to the body.</summary>
public sealed record For(ImmutableArray<LocalDecl> Init, EmitExpr Condition, EmitExpr Step, Block Body) : EmitStmt
{
    /// <summary>The closure environment the loop's variables are captured in, when a lambda inside the loop reads one (ECMA-334 §12.21.6.2): a for's variables are one variable for
    /// the whole loop (§13.9.4), so the environment is opened at the for's entry, its fields <see cref="Init"/>'s variables, read and stored through <see cref="CapturedPlace"/>
    /// (<see cref="Closures"/>). Null when no lambda captures them.</summary>
    public int? Environment { get; init; }
}

/// <summary><c>do … while</c>.</summary>
public sealed record DoWhile(Block Body, EmitExpr Condition) : EmitStmt;

/// <summary>A loop with no condition: it ends by <see cref="Goto"/>, <see cref="Return"/> or <see cref="Throw"/>.</summary>
public sealed record Loop(Block Body) : EmitStmt;

/// <summary>One arm of a <see cref="Switch"/>. When its body completes control leaves the switch: no section falls through into the next.</summary>
public sealed record SwitchSection(ImmutableArray<int> Values, Block Body) : EmitNode;

/// <summary>A jump on an <c>int</c>; <paramref name="Default"/> runs when no section matches.</summary>
public sealed record Switch(EmitExpr Value, ImmutableArray<SwitchSection> Sections, Block? Default) : EmitStmt;

/// <summary>One case label of a <see cref="StringSwitchSection"/>. The labels of a switch are tried in the order they are written, so a
/// guard sees only a value no earlier label took.</summary>
[EmitNode]
public abstract record SwitchCase : EmitNode;

/// <summary><c>case "F":</c>: the switch's value equals <paramref name="Value"/> (a non-null string, by ordinal equality).</summary>
public sealed record ConstantCase(Constant Value) : SwitchCase;

/// <summary><c>case var _ when guard:</c>: <paramref name="Guard"/>, a <c>bool</c> the case evaluates, holds; the value itself is tested by nothing (the USE file-name tier's
/// key of an object's file, a field and not a constant). An IL emitter may lower it as a test in an if-chain.</summary>
public sealed record GuardCase(EmitExpr Guard) : SwitchCase;

/// <summary>One arm of a <see cref="StringSwitch"/>: its case labels, in order, and the body they reach. When its body completes control leaves the switch.</summary>
public sealed record StringSwitchSection(ImmutableArray<SwitchCase> Cases, Block Body) : EmitNode;

/// <summary>A jump on a string by ordinal equality and guards, tried in the order the cases are written, which the IL emitter emits as an equality chain.</summary>
public sealed record StringSwitch(EmitExpr Value, ImmutableArray<StringSwitchSection> Sections, Block? Default) : EmitStmt;

/// <summary>A label.</summary>
public sealed record Label(LabelRef Target) : EmitStmt;

/// <summary>A jump to a label of an enclosing block of the same method body. One that leaves a <see cref="Try"/> is a <c>leave</c> to the IL emitter.</summary>
public sealed record Goto(LabelRef Target) : EmitStmt;

/// <summary><c>return</c>, with the value a non-void method returns.</summary>
public sealed record Return(EmitExpr? Value) : EmitStmt;

/// <summary><c>throw</c>.</summary>
public sealed record Throw(EmitExpr Exception) : EmitStmt;

/// <summary><c>throw;</c>, inside a catch.</summary>
public sealed record Rethrow : EmitStmt;

/// <summary>A <c>catch</c> clause: the exception type, the local that receives it, a filter (<c>catch … when</c>) and the handler.</summary>
public sealed record CatchClause(EmitType ExceptionType, Local? Variable, EmitExpr? Filter, Block Body) : EmitNode;

/// <summary>An exception region.</summary>
public sealed record Try(Block Body, ImmutableArray<CatchClause> Catches, Block? Finally) : EmitStmt;

/// <summary>
/// A local function (C# <c>int __MDispatch(int __startPc, int __exitPc, bool __direct = false) { … }</c>): a function declared inside a body, in scope in the
/// whole block that declares it (a call may precede the declaration) and in no other. Its body reads and writes the enclosing body's locals declared before it (it captures
/// them: an OO method's dispatcher and USE machinery reach the method's data so, and a local of the method's name shadows a member of the class, §2023:14.9.49.4 GR4a); a
/// <see cref="ParamPlace"/> in it names one of <paramref name="Parameters"/>, never the enclosing method's. It is an instance function where the enclosing body has an instance.
/// A call of it is a <see cref="LocalFunctionCall"/>. The C# printer prints it where it stands; the IL emitter writes it as a method of the containing type, the
/// locals it captures the fields of the body's frame, which it takes by reference (<see cref="LocalFunctionFrames"/>).
/// </summary>
public sealed record LocalFunctionDecl(LocalFunction Function, ImmutableArray<ParameterDecl> Parameters, Block Body) : EmitStmt;

/// <summary>
/// The COBOL statement boundary: code inside it belongs to the statement whose <paramref name="Span"/> it carries (the span holds the verb's
/// end column). Both printers derive their sequence points from this one structure. Code outside every scope is the dispatcher scaffolding and the prologues.
/// </summary>
public sealed record StatementScope(StatementSpan Span, Block Body) : EmitStmt
{
    /// <summary>Does the statement begin elsewhere, and this scope hold code moved out of it (<see cref="DividedBody"/>)? Its points are those of a statement gone on with after a statement nested in it.</summary>
    public bool Resumed { get; init; }
}

