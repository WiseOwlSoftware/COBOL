// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Lowering;

/// <summary>What a statement's checking scope sets in the run time's <see cref="CheckingFlags"/> (<see cref="CheckingScopeEmitter.GateScope"/>).</summary>
/// <param name="Conditions">The conditions whose checking the statement's own line enables.</param>
/// <param name="EndsAtIdentification">The statement ends where a condition of its operands' identification was processed (<c>ExceptionEngine.IdentificationEndsStatement</c>).</param>
/// <param name="GoesOnAfterNonfatal">The statement's own rule goes on after a nonfatal condition (<c>ExceptionEngine.NonfatalGoesOnChecking</c>).</param>
/// <param name="Clauses">The checking the statement hands the activations its clauses make (<c>ExceptionEngine.ClauseChecking</c>), or null.</param>
internal readonly record struct StatementChecking(
    ImmutableArray<CheckedCondition> Conditions, bool EndsAtIdentification = false, bool GoesOnAfterNonfatal = false, EcCheckingProfile? Clauses = null)
{
    /// <summary>The statement sets nothing, so it needs no scope.</summary>
    public bool IsEmpty => Conditions.IsEmpty && !EndsAtIdentification && !GoesOnAfterNonfatal && Clauses is null;
}
