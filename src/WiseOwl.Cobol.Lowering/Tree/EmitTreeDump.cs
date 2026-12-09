// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ THE CANONICAL TEXT OF AN EMIT TREE (kb/Work PB6838, PB6848; DESIGN-emit-tree.md §6): one line per node, scalar or list item, indented by depth, every node's state read
/// from the generated <see cref="EmitShape"/> (so a property added to a node appears here by existing). It is the text the tree hash is taken of (the PB2116 oracle's
/// <c>TreeHash</c>, W1-10), and what the hidden <c>--emit-tree</c> option writes. It is deterministic: no machine path (documents are named relative to the document
/// root), no culture (numbers print invariant), no reference identity.
/// <para>Types and the references that identify a member (<see cref="EmitValue"/>) print on ONE line, the types by <see cref="EmitTypeText"/> and the rest by the same shape
/// walk, inline; a node (<see cref="EmitNode"/>) prints a block of its own.</para>
/// </summary>
public static class EmitTreeDump
{
    /// <summary>The canonical text of <paramref name="module"/>; <paramref name="documentRoot"/> (<c>BackendOptions.DocumentRoot</c>) makes every file name relative to it.</summary>
    public static string Dump(EmitModule module, string? documentRoot = null)
    {
        var sink = new BlockSink(documentRoot);
        sink.Line("EmitModule");
        sink.Depth++;
        sink.Child("Declaration", module.Declaration);
        sink.BeginList("Units", module.Units.Count);
        foreach (var unit in module.Units)
        {
            sink.Line($"- unit {Quote(unit.Name)}" + (unit.SelfType is null ? "" : $" in {Quote(unit.SelfType)}"));
            sink.Depth++;
            sink.Child("Body", unit.Body);
            sink.Depth--;
        }
        sink.EndList();
        return sink.ToString();
    }

    /// <summary>The canonical text of one node (and what it holds).</summary>
    public static string Dump(EmitNode node, string? documentRoot = null)
    {
        var sink = new BlockSink(documentRoot);
        EmitShape.Describe(node, sink);
        return sink.ToString();
    }

    /// <summary>The tree hash: SHA-256 of <see cref="Dump(EmitModule, string?)"/> as UTF-8, in lowercase hex. Equal trees have equal hashes; a changed node, kind, origin or
    /// recorded line changes it.</summary>
    public static string Hash(EmitModule module, string? documentRoot = null) =>
        Convert.ToHexStringLower(SHA256.HashData(Encoding.UTF8.GetBytes(Dump(module, documentRoot))));

    /// <summary>A string as a quoted, escaped literal (the dump's one spelling of text): every control character and every UTF-16 surrogate is a <c>\uXXXX</c> escape,
    /// so distinct strings stay distinct after the UTF-8 encoding <see cref="Hash"/> takes.</summary>
    internal static string Quote(string text)
    {
        var sb = new StringBuilder(text.Length + 2).Append('"');
        foreach (char c in text)
            switch (c)
            {
                case '"': sb.Append("\\\""); break;
                case '\\': sb.Append("\\\\"); break;
                case '\n': sb.Append("\\n"); break;
                case '\r': sb.Append("\\r"); break;
                case '\t': sb.Append("\\t"); break;
                // A surrogate is escaped too, paired or not: Hash encodes the text as UTF-8, whose replacement fallback maps every lone surrogate to U+FFFD,
                // so a raw one would make two different trees hash alike.
                case < ' ' or '\u007f' or (>= '\ud800' and <= '\udfff'): sb.Append("\\u").Append(((int)c).ToString("x4", CultureInfo.InvariantCulture)); break;
                default: sb.Append(c); break;
            }
        return sb.Append('"').ToString();
    }

    /// <summary>The canonical spelling of a scalar; one this does not know is refused rather than printed by <c>ToString</c>.</summary>
    internal static string Scalar(object? value, string? documentRoot)
    {
        if (value is null) return "null";
        if (value is string s) return Quote(s);
        if (value is bool b) return b ? "true" : "false";
        if (value is char c) return Quote(c.ToString());
        if (value is Enum e) return e.ToString();
        if (value is double d) return d.ToString("R", CultureInfo.InvariantCulture);
        if (value is float f) return f.ToString("R", CultureInfo.InvariantCulture);
        if (value is sbyte or byte or short or ushort or int or uint or long or ulong or Int128 or UInt128 or decimal)
            return ((IFormattable)value).ToString(null, CultureInfo.InvariantCulture);
        if (value is StatementSpan span)
            return $"{Quote(span.File.Length > 0 ? SourceDocuments.NameOf(span.File, documentRoot) : "")}:{span.Line}:{span.Column}-{span.EndLine}:{span.EndColumn}/{span.VerbEndColumn}";
        if (value is RecordedOperation op) return Operation(op, documentRoot);
        throw new InvalidOperationException($"the dump has no canonical text for a {value.GetType().Name}");
    }

    private static string Operation(RecordedOperation op, string? documentRoot) => op.Kind switch
    {
        RecordedKind.Line => op.Holes.IsDefaultOrEmpty ? $"Line {Quote(op.Text!)}"
            : $"Line {Quote(op.Text!)} holes [{string.Join(", ", op.Holes.Select(h => Quote(Dump(h, documentRoot))))}]",
        RecordedKind.Statement => $"Statement {Quote(Dump(op.Node!, documentRoot))}",
        RecordedKind.HideUnmappedLines => $"HideUnmappedLines {(op.Text is null ? "null" : documentRoot is not null && op.Text == documentRoot ? "<document root>" : Quote(op.Text))}",
        RecordedKind.BeginStatement => $"BeginStatement {Scalar(op.Span, documentRoot)}",
        _ => op.Kind.ToString(),
    };

    /// <summary>The dump's block form: a node's state, one line each.</summary>
    private sealed class BlockSink(string? documentRoot) : IEmitShapeSink
    {
        private readonly StringBuilder _text = new();
        private string? _prefix;                         // "name: " or "- ": what the next node's first line begins with

        public int Depth { get; set; }

        public void Line(string text) => _text.Append(' ', Depth * 2).Append(text).Append('\n');

        public void Begin(string kind)
        {
            Line((_prefix ?? "") + kind);
            _prefix = null;
            Depth++;
        }

        public void End() => Depth--;

        public void Scalar(string name, object? value) => Line($"{name} = {EmitTreeDump.Scalar(value, documentRoot)}");

        public void Child(string name, object? node) => Place($"{name}: ", node);

        public void BeginList(string name, int count)
        {
            Line($"{name}[{count}]");
            Depth++;
        }

        public void EndList() => Depth--;

        public void Item(object? node) => Place("- ", node);

        public void ScalarItem(object? value) => Line("- " + EmitTreeDump.Scalar(value, documentRoot));

        private void Place(string prefix, object? node)
        {
            switch (node)
            {
                case null: Line(prefix + "null"); break;
                case EmitType type: Line(prefix + EmitTypeText.Format(type)); break;
                case EmitNode: _prefix = prefix; EmitShape.Describe(node, this); break;
                default: Line(prefix + Inline(node, documentRoot)); break;
            }
        }

        public override string ToString() => _text.ToString();
    }

    /// <summary>A value (a member reference, a local, a label) on one line: <c>Kind(property=value, …)</c>, read from the same shape.</summary>
    internal static string Inline(object value, string? documentRoot)
    {
        var sink = new InlineSink(documentRoot);
        EmitShape.Describe(value, sink);
        return sink.ToString();
    }

    private sealed class InlineSink(string? documentRoot) : IEmitShapeSink
    {
        private readonly StringBuilder _text = new();
        private readonly Stack<bool> _first = new();      // whether the next member at this nesting is the first

        public void Begin(string kind) { _text.Append(kind).Append('('); _first.Push(true); }
        public void End() { _first.Pop(); _text.Append(')'); }
        public void Scalar(string name, object? value) => Member(name).Append(EmitTreeDump.Scalar(value, documentRoot));
        public void Child(string name, object? node) { Member(name); Value(node); }
        public void BeginList(string name, int count) { Member(name).Append('['); _first.Push(true); }
        public void EndList() { _first.Pop(); _text.Append(']'); }
        public void Item(object? node) { Separate(); Value(node); }
        public void ScalarItem(object? value) { Separate(); _text.Append(EmitTreeDump.Scalar(value, documentRoot)); }

        private StringBuilder Member(string name)
        {
            Separate();
            return _text.Append(name).Append('=');
        }

        private void Separate()
        {
            if (!_first.Pop()) _text.Append(", ");
            _first.Push(false);
        }

        private void Value(object? node)
        {
            switch (node)
            {
                case null: _text.Append("null"); break;
                case EmitType type: _text.Append(EmitTypeText.Format(type)); break;
                case EmitNode: throw new InvalidOperationException("a node inside a value: the tree's values hold no nodes");
                default: EmitShape.Describe(node, this); break;
            }
        }

        public override string ToString() => _text.ToString();
    }
}
