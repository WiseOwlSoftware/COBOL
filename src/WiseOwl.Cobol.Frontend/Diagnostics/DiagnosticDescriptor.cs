// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Diagnostics;

/// <summary>
/// A descriptor for a frontend diagnostic: its code and its message template.
/// <para>No severity. Every frontend descriptor names an error, and that is decided by its emit path,
/// not declared beside it: a parser hint is the gloss <c>CobolErrorStrategy</c> puts on a syntax error, which
/// <c>CobolErrorListener.SyntaxError</c> reports as an error whatever the hint says, and the COPY failures (COBOL3620-3622)
/// leave the library text unincluded. A severity column that no path reads could state a falsehood, so there is
/// none.</para>
/// </summary>
public sealed record DiagnosticDescriptor(
    string Code,
    string MessageTemplate)
{
    /// <summary>The one composition of this descriptor's message: <see cref="MessageTemplate"/> with
    /// <paramref name="args"/> substituted, or the template itself when there are none. A site that reports the descriptor
    /// passes its arguments here and never types the sentence again.</summary>
    public string Format(params object?[] args)
        => args.Length > 0 ? string.Format(System.Globalization.CultureInfo.InvariantCulture, MessageTemplate, args) : MessageTemplate;
}
