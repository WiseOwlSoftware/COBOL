// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The five statements whose FROM or INTO operand may not be the file's own record area: the column
/// of <c>FromPhraseRules</c> and <c>IntoPhraseRules</c> that <c>RecordAreaRule</c> (the rule's wording and edition scope, in
/// <c>Binding.StatementRules</c>) reads.</summary>
public enum RecordAreaVerb { Read, Return, Write, Rewrite, Release }
