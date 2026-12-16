// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>⛔ THE RANK OF A DIAGNOSIS HINT, the order <see cref="ParseErrorDiagnoses.BuildMessage"/> takes hints
/// in and the one test of what is STRUCTURAL (<see cref="ParseErrorDiagnoses.DiagnosticHint.IsStructural"/>: this rank or a
/// lower one), never a bare integer an arm chose by hand.</summary>
internal enum HintRank
{
    /// <summary>A structural cause that is the cause wherever the parse gives up, so it outranks every other structural
    /// diagnosis (0d's misspelled figurative keyword, 0f's empty inline argument list).</summary>
    Overriding = -1,

    /// <summary>A structural diagnosis: the cause named from the parser state or the ATN.</summary>
    Structural = 0,

    /// <summary>A guess that ADDS to a structural diagnosis rather than restating it (8's KEY phrase after INDEXED BY, 13's
    /// misplaced scope terminator).</summary>
    Adjunct = 5,

    /// <summary>A guess from the token's kind or its neighbours.</summary>
    Guess = 10,

    /// <summary>A guess weaker than the others (7's keyword in SPECIAL-NAMES).</summary>
    WeakGuess = 15,

    /// <summary>The last guess: a period may be missing (14).</summary>
    LastGuess = 25,
}
