// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Backend.CSharp.Printing;

/// <summary>
/// ⛔ THE C# PRINTER'S DECLARATIONS (kb/Work PB6838, PB6879; DESIGN-emit-tree.md sections 2 and 6): a <see cref="TypeDecl"/> as the C# type it states, member by member, each in the
/// order the declaration holds them (<see cref="TypeDecl.Members"/>: declaration order, which C# reads; a run of members still written as text replays in place). The tree states what a declaration IS (kind, access, interfaces, explicit implementation,
/// initializer); this class states how C# spells it: an access keyword, <c>static</c>, <c>readonly</c> and <c>sealed</c> by the member's own state, an explicit implementation as
/// <c>Interface.Member</c> with no access, a nullable annotation as <c>?</c>, a get-only property as <c>{ get { … } }</c>, a constructor by its type's simple name. A record struct prints as <c>record struct</c>, whose
/// <c>Equals</c>, <c>GetHashCode</c>, <c>ToString</c>, <c>PrintMembers</c> and equality operators the C# compiler synthesizes (rule D8). A body prints through
/// <see cref="CSharpStmtPrinter"/>, a field's initializer and an attribute's constants through <see cref="CSharpExprPrinter"/>.
/// </summary>
internal sealed class CSharpDeclPrinter(CSharpDirectiveWriter writer, CSharpExprPrinter expressions) : IEmitMemberVisitor<bool>
{
    bool IEmitMemberVisitor<bool>.Visit(ConstDecl n) { writer.Line(Trailing(n, $"{Access(n.Visibility)} const {CSharpTypeText.Of(n.Value.ConstantType)} {n.Name} = {expressions.Print(n.Value)};")); return true; }

    bool IEmitMemberVisitor<bool>.Visit(FieldDecl n) { Field(n); return true; }

    bool IEmitMemberVisitor<bool>.Visit(PropertyDecl n) { Property(n); return true; }

    /// <summary>An auto-implemented property, <c>{ get; set; }</c> (kb/Work PB6912): C# makes its backing field and its two accessors.</summary>
    bool IEmitMemberVisitor<bool>.Visit(AutoPropertyDecl n)
    {
        writer.Line($"{Access(n.Visibility)} {(n.IsStatic ? "static " : "")}{TypeText(n.Type, n.Nullability)} {n.Name} {{ get; set; }}");
        return true;
    }

    bool IEmitMemberVisitor<bool>.Visit(MethodDecl n) { Method(n); return true; }

    bool IEmitMemberVisitor<bool>.Visit(ConstructorDecl n) { Constructor(n); return true; }

    /// <summary>A type initializer (rule D24): <c>static C()</c> and its body.</summary>
    bool IEmitMemberVisitor<bool>.Visit(StaticConstructorDecl n)
    {
        writer.Line($"static {_typeNames.Peek()}()");
        CSharpStmtPrinter.Print(n.Body, writer, expressions);
        return true;
    }

    /// <summary>A nested type: its members print with it as the type being printed (<see cref="CSharpExprPrinter.Nested"/>).</summary>
    bool IEmitMemberVisitor<bool>.Visit(TypeDecl n) { new CSharpDeclPrinter(writer, expressions.Nested(n.Name)).Type(n); return true; }

    /// <summary>The class-body door (kb/Work PB6902): members still written as text, replayed where they stand.</summary>
    bool IEmitMemberVisitor<bool>.Visit(UnconvertedMembers n) { CSharpPrinter.Replay(n.Recording, writer, expressions); return true; }

    /// <summary>Write <paramref name="type"/> and the types nested in it into <paramref name="writer"/>.</summary>
    public static void Print(TypeDecl type, CSharpDirectiveWriter writer, CSharpExprPrinter expressions) => new CSharpDeclPrinter(writer, expressions).Type(type);

    /// <summary>Write <paramref name="member"/>, a member node a type's text holds (<see cref="Lowering.RecordedKind.Member"/>), with its trivia.</summary>
    public static void PrintMember(EmitMember member, CSharpDirectiveWriter writer, CSharpExprPrinter expressions) => new CSharpDeclPrinter(writer, expressions).Member(member);

    /// <summary>One member: its blank lines and own-line comments (trivia), then the member.</summary>
    private void Member(EmitMember member)
    {
        for (int i = 0; i < member.BlankLinesBefore; i++) writer.Line();
        foreach (var comment in member.Comments.Where(c => c.Placement == CommentPlacement.OwnLine)) writer.Line("// " + comment.Text);
        if (member is not (FieldDecl or ConstDecl) && member.Comments.Any(c => c.Placement == CommentPlacement.EndOfLine))
            throw new NotSupportedException($"a {member.GetType().Name} is more than one line and carries no end-of-line comment");
        member.Accept(this);
    }

    /// <summary>A one-line member's text with its end-of-line comments after three spaces, as a statement's are (<see cref="CSharpStmtPrinter"/>).</summary>
    private static string Trailing(EmitMember member, string text)
    {
        var trailing = member.Comments.Where(c => c.Placement == CommentPlacement.EndOfLine).ToList();
        return trailing.Count == 0 ? text : text + "   // " + string.Join(" ", trailing.Select(c => c.Text));
    }

    private readonly Stack<TypeDeclKind> _kinds = new();   // the kind of the type being printed, innermost on top: an instance property of a record struct is readonly
    private readonly Stack<string> _typeNames = new();   // the type being printed, innermost on top: a constructor is spelled by its type's simple name

    private void Type(TypeDecl type)
    {
        Attributes(type.Attributes);
        string kind = type.Kind switch
        {
            TypeDeclKind.SealedClass => "sealed class",
            TypeDeclKind.StaticClass => "static class",
            TypeDeclKind.RecordStruct => "record struct",
            TypeDeclKind.Interface => "interface",
            TypeDeclKind.Class => "class",
            _ => throw new InvalidOperationException($"the C# printer has no spelling for the type kind {type.Kind}"),
        };
        var listed = (type.BaseType is { } baseType ? [baseType] : (IEnumerable<EmitType>)[]).Concat(type.Interfaces).ToList();
        string bases = listed.Count == 0 ? "" : " : " + string.Join(", ", listed.Select(CSharpTypeText.Of));
        writer.Line($"{Access(type.Visibility)} {kind} {type.Name}{bases}");
        writer.Line("{");
        writer.Indent();
        // in declaration order, never by kind (kb/Work PB6902): C# numbers the members it synthesizes by their declaring member's position
        _typeNames.Push(type.Name);
        _kinds.Push(type.Kind);
        foreach (var member in type.Members) Member(member);
        _kinds.Pop();
        _typeNames.Pop();
        writer.Outdent();
        writer.Line("}");
    }

    private void Field(FieldDecl f)
    {
        Attributes(f.Attributes);
        string initializer = f.Initializer is { } value ? " = " + expressions.Target(value) : "";
        writer.Line(Trailing(f, $"{Access(f.Visibility)} {(f.IsStatic ? "static " : "")}{(f.IsReadOnly ? "readonly " : "")}{TypeText(f.Type, f.Nullability)} {f.Name}{initializer};"));
    }

    private void Property(PropertyDecl p)
    {
        // a by-reference return (kb/Work PB6902) writes its ref before the variable's type, which CSharpTypeText spells without one
        string type = (p.Type is ByRefType { Kind: EmitRefKind.Ref } ? "ref " : "") + TypeText(p.Type, p.Nullability);
        string head = p.ExplicitInterface is { } via
            ? $"{type} {expressions.InterfaceSpecifier(via)}.{p.Name}"
            : $"{Access(p.Visibility)} {(p.HidesInherited ? "new " : "")}{(p.IsStatic ? "static " : "")}{SlotModifier(p.Slot)}{(!p.IsStatic && _kinds.TryPeek(out var owner) && owner == TypeDeclKind.RecordStruct ? "readonly " : "")}{type} {p.Name}";
        writer.Line(head);
        writer.Line("{");
        writer.Indent();
        writer.Line("get");
        CSharpStmtPrinter.Print(p.Getter, writer, expressions);
        writer.Outdent();
        writer.Line("}");
    }

    private void Method(MethodDecl m)
    {
        Attributes(m.Attributes);
        Attributes(m.ReturnAttributes, "return: ");
        string parameters = string.Join(", ", m.Parameters.Select(Parameter));
        string result = TypeText(m.Return, m.ReturnNullability);
        if (m.Slot == MethodSlot.Abstract)
        {
            // an interface's contract: a signature with no access and no body (a hiding one states `new`)
            writer.Line(Trailing(m, $"{(m.HidesInherited ? "new " : "")}{result} {m.Name}({parameters});"));
            return;
        }
        writer.Line(m.ExplicitInterface is { } via
            ? $"{result} {expressions.InterfaceSpecifier(via)}.{m.Name}({parameters})"
            : $"{Access(m.Visibility)} {(m.HidesInherited ? "new " : "")}{(m.IsStatic ? "static " : "")}{SlotModifier(m.Slot)}{(m.IsReadOnly ? "readonly " : "")}{result} {m.Name}({parameters})");
        CSharpStmtPrinter.Print(m.Body, writer, expressions);
    }

    private void Constructor(ConstructorDecl c)
    {
        // a base call (rule D23) follows the parameter list, its arguments each at its parameter's typed target
        string chained = c.Base is { } call ? $" : base({string.Join(", ", call.Args.Select(expressions.Target))})" : "";
        writer.Line($"{Access(c.Visibility)} {_typeNames.Peek()}({string.Join(", ", c.Parameters.Select(Parameter))}){chained}");
        CSharpStmtPrinter.Print(c.Body, writer, expressions);
    }

    /// <summary>The C# modifier of a class member's virtual slot (rule D23), with its trailing space, or none for a direct member.</summary>
    private static string SlotModifier(MethodSlot slot) => slot switch
    {
        MethodSlot.Direct => "",
        MethodSlot.Virtual => "virtual ",
        MethodSlot.Override => "override ",
        MethodSlot.SealedOverride => "sealed override ",
        _ => throw new InvalidOperationException($"the C# printer prints the slot {slot} only as an interface's contract"),
    };

    /// <summary>A parameter: its attributes (<c>[A]</c> before it, kb/Work PB6912), <c>params</c>, <c>ref</c> or <c>out</c>, its type and name, and its default.</summary>
    private string Parameter(ParameterDecl p) => Parameter(p, expressions);

    /// <summary>A parameter as <see cref="Parameter(ParameterDecl)"/> prints it, for a declaration printed outside a type (a local function, kb/Work PB6907).</summary>
    internal static string Parameter(ParameterDecl p, CSharpExprPrinter expressions) =>
        string.Concat(p.Attributes.Select(a => Attribute(a, expressions, ""))) + (p.Attributes.IsEmpty ? "" : " ")
        + (p.IsParams ? "params " : "") + p.RefKind switch { EmitRefKind.Ref => "ref ", EmitRefKind.Out => "out ", _ => "" } + $"{TypeText(p.Type, p.Nullability)} {p.Name}" + (p.DefaultValue is { } d ? " = " + expressions.Print(d) : "");

    /// <summary>Each attribute on its own line, with its target (<c>return: </c>) when it is no declaration's own.</summary>
    private void Attributes(ImmutableArray<AttributeUse> attributes, string target = "")
    {
        foreach (var a in attributes) writer.Line(Attribute(a, target));
    }

    /// <summary><c>[target Type(positional, Name = value)]</c>: each argument a constant or a one-dimensional array of them, as <see cref="CSharpExprPrinter"/> prints it.</summary>
    private string Attribute(AttributeUse a, string target = "") => Attribute(a, expressions, target);

    /// <summary><paramref name="a"/> as C#, with its <paramref name="target"/> (<c>assembly: </c> for a module's own).</summary>
    internal static string Attribute(AttributeUse a, CSharpExprPrinter expressions, string target)
    {
        var args = a.PositionalArgs.Select(expressions.Print).Concat(a.NamedArgs.Select(n => $"{n.Name} = {expressions.Print(n.Value)}")).ToList();
        return $"[{target}{CSharpTypeText.Of(a.Ctor.DeclaringType)}{(args.Count == 0 ? "" : "(" + string.Join(", ", args) + ")")}]";
    }

    private static string TypeText(EmitType type, Nullability nullability) => CSharpTypeText.Of(type) + (nullability == Nullability.Nullable ? "?" : "");

    private static string Access(Visibility visibility) => visibility switch
    {
        Visibility.Private => "private",
        Visibility.Internal => "internal",
        Visibility.Public => "public",
        Visibility.Protected => "protected",
        _ => throw new InvalidOperationException($"the C# printer has no spelling for the visibility {visibility}"),
    };
}
