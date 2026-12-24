// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>The names of the module types that declarations and their bodies state, wherever a node holds a type or a member's reference. Unlike <see cref="EmitWalk"/> it reads
/// every value under every node, so it is for a question a module asks once.</summary>
internal static class ModuleTypeNames
{
    /// <summary>Every <see cref="ModuleType.QualifiedName"/> under <paramref name="types"/>.</summary>
    public static HashSet<string> In(IEnumerable<TypeDecl> types)
    {
        var sink = new Sink();
        foreach (var type in types) EmitShape.Describe(type, sink);
        return sink.Names;
    }

    private sealed class Sink : IEmitShapeSink
    {
        private readonly Stack<string> _kinds = new();

        public HashSet<string> Names { get; } = new(StringComparer.Ordinal);
        public bool DescribesScalars => true;
        public void Begin(string kind) => _kinds.Push(kind);
        public void End() => _kinds.Pop();
        public void BeginList(string name, int count) { }
        public void EndList() { }
        public void ScalarItem(object? value) { }
        public void Item(object? node) => Child("", node);

        public void Scalar(string name, object? value)
        {
            if (value is string qualified && name == nameof(ModuleType.QualifiedName) && _kinds.Peek() == nameof(ModuleType)) Names.Add(qualified);
        }

        public void Child(string name, object? node)
        {
            if (node is not null) EmitShape.Describe(node, this);
        }
    }
}
