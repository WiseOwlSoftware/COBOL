// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>
/// The ambient exception-checking state as one copyable value: the <see cref="CheckedCondition"/> bits the generated
/// statement guards set inside a saved-and-restored scope (ISO §2023:14.6.13.1.1: "if checking for an exception that occurs is not enabled,
/// no exception condition is raised"), and the facts of the executing statement that have the same scope.
///
/// <para><b>Why one value.</b> §2023:14.9.28.4 GR14 requires an exception-checking PERFORM to
/// take "an implicit PUSH ALL followed by TURN OFF ALL … at the end of imperative-statement-1" and an
/// "implicit POP ALL" immediately before END-PERFORM: a wholesale save/clear/restore of all of it at once.
/// PUSH ALL is a copy of this value and TURN OFF ALL its <c>default</c>, so every condition <see cref="CheckedCondition"/> names is
/// covered by construction.</para>
/// </summary>
public struct CheckingFlags
{
    /// <summary>The conditions checked, bit i for the <see cref="CheckedCondition"/> of value i.</summary>
    private UInt128 _conditions;

    /// <summary>Is checking for <paramref name="condition"/> enabled?</summary>
    internal readonly bool this[CheckedCondition condition] => (_conditions >> (int)condition & UInt128.One) != UInt128.Zero;

    /// <summary><paramref name="conditions"/> as the two operands of <see cref="ExceptionEngine.BeginChecking"/>. A compiled program holds them, which the append-only order of
    /// <see cref="CheckedCondition"/> permits.</summary>
    /// <param name="conditions">The conditions a statement's line enables.</param>
    public static (ulong Low, ulong High) Encode(IEnumerable<CheckedCondition> conditions)
    {
        ArgumentNullException.ThrowIfNull(conditions);
        var bits = UInt128.Zero;
        foreach (var condition in conditions) bits |= UInt128.One << (int)condition;
        return ((ulong)bits, (ulong)(bits >> 64));
    }

    /// <summary>Enable checking for the conditions of <paramref name="bits"/>.</summary>
    internal void Enable(UInt128 bits) => _conditions |= bits;

    /// <summary>Enable or disable checking for <paramref name="condition"/>.</summary>
    internal void Set(CheckedCondition condition, bool enabled)
    {
        var bit = UInt128.One << (int)condition;
        _conditions = enabled ? _conditions | bit : _conditions & ~bit;
    }

    /// <summary>No condition: the executing statement's own rule goes on after a nonfatal one
    /// (<see cref="ExceptionEngine.NonfatalGoesOnChecking"/>). It stands and falls with the statement's checking, which is why it is here.</summary>
    internal bool NonfatalGoesOn;

    /// <summary>The executing statement ends at a nonfatal condition raised while it identifies its operands (<see cref="ExceptionEngine.IdentificationEndsStatement"/>). No
    /// exception-name's checking: a fact of the statement, kept with its checking state because it has the same scope.</summary>
    internal bool IdentificationEndsStatement;

    /// <summary>How many functions and methods have arguments under evaluation where EC-DATA-CONVERSION is checked (<see cref="ExceptionEngine.BeginArguments"/>). Zero at the
    /// start of every statement, as every fact of this value is.</summary>
    internal int ArgumentDepth;

    /// <summary>The executing statement's checking state for the activations its clauses make (<see cref="ExceptionEngine.ClauseChecking"/>); null when it enables nothing. A string
    /// because the name such an activation propagates is chosen at run time.</summary>
    internal string? ClauseChecking;

    /// <summary>The ambient statement context (<see cref="ExceptionEngine.EnterStatement"/>): the executing statement's
    /// Table 12 name and location, and the exception-names whose enabling TURN carried WITH LOCATION there, what a raise
    /// with no explicit pair answers for §2023:15.32.3 RV2 / §2023:15.30.3 r2. It is part of this value, not a field beside it,
    /// because it is a property of the same source text as the flags (§2023:7.3.25.4 GR6) and so has the same scope: every
    /// boundary that opens a checking baseline (<see cref="ExceptionEngine.PushAllCheckingOff"/>, a CALL or function
    /// activation, a method body, a USE procedure, a PERFORMed range or a nested statement list) clears it, and its
    /// restore brings the activating statement's context back (kept beside the flags, it would leak across
    /// those boundaries, and a raise in a CALLed program whose own TURN had no LOCATION would answer the CALL statement's
    /// name and location where §2023:15.32.3 RV1 requires spaces). Internal: generated code reaches it only through
    /// <c>EnterStatement</c> / <c>ExitStatement</c>.</summary>
    internal (string? Name, string? Location, string[]? LocationNames) Statement;
}
