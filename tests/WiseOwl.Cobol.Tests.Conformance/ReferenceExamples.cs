// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text.Json;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Compiler;
using WiseOwl.Cobol.Frontend.Preprocessor;
using WiseOwl.Cobol.Tests.Shared;

namespace WiseOwl.Cobol.Tests.Conformance;

/// <summary>The examples the reference pages print (<c>tests/doc-facts/reference-examples.json</c>), read once, and the one compile of
/// an example: at the edition and in the reference format its page states.</summary>
internal static class ReferenceExamples
{
    /// <summary>The kind of an example that runs.</summary>
    internal const string Running = "examples";

    /// <summary>The kind of an example that draws a diagnostic.</summary>
    internal const string Drawing = "diagnostic_examples";

    private static readonly Lazy<JsonElement> Extract = new(() => DocFacts.Load("reference-examples.json"));

    private static readonly Lazy<Dictionary<(string Kind, string Name), JsonElement>> ByName = new(() =>
        new[] { Running, Drawing }.SelectMany(kind => Extract.Value.GetProperty(kind).EnumerateArray().Select(e => (Kind: kind, Example: e)))
            .ToDictionary(e => (e.Kind, e.Example.GetProperty("name").GetString()!), e => e.Example));

    /// <summary>The names of the examples of a kind, one theory row each, in the extract's order.</summary>
    internal static IEnumerable<object[]> Names(string kind) =>
        Extract.Value.GetProperty(kind).EnumerateArray().Select(e => new object[] { e.GetProperty("name").GetString()! });

    /// <summary>One example.</summary>
    internal static JsonElement Example(string kind, string name) => ByName.Value[(kind, name)];

    /// <summary>What an example's compile accepts: <c>--strict</c> where its page states <c>option=strict</c>.</summary>
    private static Acceptance AcceptanceOf(JsonElement example) =>
        example.TryGetProperty("strict", out _) ? Acceptance.Strict : Acceptance.Default;

    /// <summary>Compile an example as its page states it, and observe the result before its directory is removed.</summary>
    internal static T Compile<T>(JsonElement example, string name, Func<string, CompilerDriver.Result, T> observe) =>
        EditionHarness.CompileStaged(example.GetProperty("source").GetString()!, EditionInfo.Of(example.GetProperty("edition").GetInt32(), AcceptanceOf(example)),
            copybooks: null, flagExtensions: false, observe, example.GetProperty("format").GetString() switch
            {
                "fixed" => InitialReferenceFormat.Fixed,
                "free" => InitialReferenceFormat.Free,
                var other => throw new InvalidOperationException($"{name}: format '{other}' is neither fixed nor free"),
            });
}
