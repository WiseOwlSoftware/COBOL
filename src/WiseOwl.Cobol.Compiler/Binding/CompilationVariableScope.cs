// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Compiler.Binding.Repository;
using WiseOwl.Cobol.Frontend.Preprocessor;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>THE COMPILATION-VARIABLE TABLE A SOURCE ELEMENT'S TEXT READS, AND WHERE EACH OF ITS TOKENS READS IT (ISO §2023:7.3.11.4 GR1: a
/// definition is in force in the "text that follows" its DEFINE, and may be used there "in a constant entry where the FROM phrase is
/// specified"). The group's own text reads the group's timeline at a token's resultant line (<see cref="OfGroup"/>); the text of an
/// expansion of a skeleton read from the repository reads the table the skeleton recorded at the token's place in the recorded text
/// (<see cref="OfRecorded"/>), since that text is the defining group's and the reading group's directives do not reach it.</summary>
internal sealed class CompilationVariableScope
{
    private readonly DirectiveTimeline<CompilationVariableEvent> _timeline;
    private readonly Func<IToken, int> _siteOf;

    private CompilationVariableScope(DirectiveTimeline<CompilationVariableEvent> timeline, Func<IToken, int> siteOf) =>
        (_timeline, _siteOf) = (timeline, siteOf);

    /// <summary>No variable defined anywhere: a binder built for a test, or a group with no DEFINE.</summary>
    public static readonly CompilationVariableScope None = OfGroup(DirectiveTimeline<CompilationVariableEvent>.Empty);

    /// <summary>The group's own <paramref name="timeline"/>, read at a token's resultant line.</summary>
    public static CompilationVariableScope OfGroup(DirectiveTimeline<CompilationVariableEvent> timeline) => new(timeline, t => t.Line);

    /// <summary>The table <paramref name="recorded"/> a skeleton was published with (<see cref="RecordedVariables"/>), read under its
    /// recorded edition at a token's ordinal in the recorded text.</summary>
    public static CompilationVariableScope OfRecorded(string recorded, int dialectLevel, bool permissive) =>
        new(RecordedVariables.Timeline(recorded, dialectLevel, permissive), RecordedVariables.SiteOf);

    /// <summary>The definition of <paramref name="name"/> in force at <paramref name="at"/>, or null where the name is not defined.</summary>
    public CompilationVariableEvent? DefinitionAt(string name, IToken at) => _timeline.DefinitionAt(name, _siteOf(at));
}
