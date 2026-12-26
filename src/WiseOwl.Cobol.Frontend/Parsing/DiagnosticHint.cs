// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>
/// Structured diagnostic hint with a COBOL-level code and its rank (<see cref="HintRank"/>); a lower rank sorts first.
/// <para>A hint is structural (<see cref="HintRank.Structural"/> or above it) when it names the cause from the parser
/// state or the ATN, and a guess when it infers one from a token's kind or its neighbours. A guess that a structural
/// diagnosis would contradict or restate is an arm that yields to a structural hint (<c>ParseErrorDiagnoses</c>, <c>YieldsToAStructuralHint</c>:
/// <c>GO TO DEPENDING ON X.</c> read "at least one procedure-name is required. A period may be missing");
/// one that adds to it does not (the OCCURS KEY phrase after INDEXED BY, hint 8, completes the closed-format refusal of 0g).</para>
/// <para><paramref name="Subject"/>: the token the refusal is about where that is not the offending token, because the
/// fault was written earlier and the offending token only ended it (the opening word of a foreign word run a reserved
/// word ended); the report stands there and names it.</para>
/// <para><paramref name="LeavesNoTail"/>: the refusal says an element is incomplete and the offending token opens the
/// next one (a reserved word where an operand is due), so the recovery has no operand's tail to discard
/// (<c>CobolErrorStrategy.OrphansItsTail</c>).</para>
/// <para><paramref name="Args"/>: the arguments of the descriptor's message template. The hint's sentence is the
/// descriptor's own, composed once by <see cref="Diagnostics.DiagnosticDescriptor.Format"/>; no site types it again (a
/// copy of the template kept equal to it only by hand). A twin whose template is <c>{0}</c> passes the
/// sentence it composed.</para>
/// <para><paramref name="StandsAlone"/>: the sentence is the whole report. The generic sentence would say that the subject
/// is unexpected, and it is not: what is missing is written nowhere.</para>
/// <para><paramref name="Unclosed"/>: the statement the refusal says is not closed, and the terminator it lacks; one written after
/// the period that ended the statement is that fault's own (<see cref="RecoveryLedger.NoteUnclosed"/>).</para>
/// </summary>
internal readonly record struct DiagnosticHint(Diagnostics.DiagnosticDescriptor Descriptor, HintRank Rank, object?[]? Args = null,
    IToken? Subject = null, bool LeavesNoTail = false, bool StandsAlone = false, (ParserRuleContext Statement, string Terminator)? Unclosed = null)
{
    public string Code => Descriptor.Code;

    public string Message => Descriptor.Format(Args ?? []);

    public bool IsStructural => Rank <= HintRank.Structural;
}
