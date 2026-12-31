// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Antlr4.Runtime;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// One violation a token screen found: the token that carries it, the catalogue descriptor of the rule it
/// breaks, and the message. Every screen of the token stream and of the parse tree that runs beside the parse (the
/// unterminated-literal, PICTURE separator-period, separator and operator screens, and the embedded-block reading) yields
/// this one shape, and <see cref="CobolErrorListener.Report(ScreenViolation)"/> reports it, located exactly as a syntax
/// error is, with the severity <see cref="EditionSeverityPolicy"/> gives <paramref name="Relaxed"/>, the register row that describes the refusal, if one does. The code travels as data: no screen spells it into its message for a listener to slice back out.
/// </summary>
public readonly record struct ScreenViolation(IToken Token, DiagnosticDescriptor Descriptor, string Message, RelaxedRule? Relaxed = null);
