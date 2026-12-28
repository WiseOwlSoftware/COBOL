// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Frontend.Preprocessor;

/// <summary>The states of the REPLACE statements met so far (§2023:7.2.4.4 GR4): the active statement's operands (null
/// when none is active) and the last-in first-out queue of inactive ones; a canceled statement is simply gone.
/// A single flat operand list would be cleared by every REPLACE, and ALSO / LAST could not be
/// represented.</summary>
internal sealed class ReplaceStates
{
    private ImmutableStack<ReplacementSet> _inactive = [];
    private ReplacementSet? _active;

    /// <summary>These states, for a reader that goes on from them.</summary>
    public ReplaceStates Copy() => new() { _active = _active, _inactive = _inactive };

    /// <summary>The operands of the active REPLACE statement, in the order they are compared; empty when none is
    /// active.</summary>
    public ReplacementSet Active => _active ?? ReplacementSet.Empty;

    /// <summary>A format 1 REPLACE statement, <paramref name="also"/> when it has the ALSO phrase.</summary>
    public void Replacing(IReadOnlyList<Replacement> operands, bool also)
    {
        if (_active is not null && also)
        {
            // GR7 a): "1. the active REPLACE statement is made inactive and is pushed into the queue of inactive
            // REPLACE statements. 2. The current REPLACE statement is expanded into a single REPLACE statement …
            // having as its operands all the operands of the current statement followed by the operands of the most
            // recent statement pushed into the queue of inactive REPLACE statements."
            _inactive = _inactive.Push(_active);
            _active = _active.Before(operands);
            return;
        }
        // GR6 a): with none active it "is placed in the active state … The ALSO phrase, if specified, has no
        // effect"; GR7 b): without ALSO it "cancels the active REPLACE statement and cancels any REPLACE statements
        // in the queue of inactive REPLACE statements. Then the current REPLACE statement is placed in the active
        // state."
        _inactive = [];
        _active = ReplacementSet.Of(operands);
    }

    /// <summary>The end of the scope every statement met so far is in effect to (§1985:XII.3.4 GR3 "the end of the
    /// separately compiled program"; §2002:7.1.3.3 GR5 and §2023:7.2.4.4 GR5 "the end of the compilation group"): the
    /// active statement and the queue of inactive ones are all gone.</summary>
    public void EndScope()
    {
        _active = null;
        _inactive = [];
    }

    /// <summary>A format 2 REPLACE statement, <paramref name="last"/> when it has the LAST phrase.</summary>
    public void Off(bool last)
    {
        // GR6 b): with none active "A format 2 REPLACE statement has no effect." GR7 c): LAST "cancels the active
        // REPLACE statement and pops the last statement that was pushed into the queue of inactive REPLACE
        // statements, if any. The popped statement, if any, is placed in the active state." GR7 d): without LAST it
        // "cancels the active REPLACE statement and cancels all REPLACE statements in the queue".
        if (_active is null) return;
        if (last && !_inactive.IsEmpty) _inactive = _inactive.Pop(out _active);
        else (_active, _inactive) = (null, []);
    }
}
