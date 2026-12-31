// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Bound;

/// <summary><c>DISPLAY</c> of a sequence of operands (each rendered as its display image). <paramref name="ToStdErr"/>
/// carries the UPON device routing (ISO §2023:14.9.11.3 SR2 / §2023:14.9.11.4 GR8): a mnemonic-name bound to the SYSERR
/// implementor device-name routes to the process standard-error stream; CONSOLE / SYSOUT and the no-UPON default use
/// the standard display device (standard output). The default, false, is the no-UPON routing.</summary>
public sealed record BoundDisplay(IReadOnlyList<BoundOperand> Operands, bool NoAdvancing, bool ToStdErr = false) : BoundStatement
{
    /// <summary>The environment or command-line device UPON names, which takes the operands' characters as one value; <see cref="HostValue.None"/> for a stream.</summary>
    public HostValue Host { get; init; }

    /// <summary>The name of the environment variable that takes the value, where the statement writes it (<c>SET ENVIRONMENT name TO value</c>); null for the variable the last
    /// DISPLAY UPON ENVIRONMENT-NAME named.</summary>
    public BoundOperand? Variable { get; init; }

    /// <summary>The ON EXCEPTION statements of an environment or command-line device, run when the value names no argument or no variable (null: no phrase).</summary>
    public IReadOnlyList<BoundStatement>? OnException { get; init; }

    /// <summary>The NOT ON EXCEPTION statements of an environment or command-line device (null: no phrase).</summary>
    public IReadOnlyList<BoundStatement>? NotOnException { get; init; }
}
