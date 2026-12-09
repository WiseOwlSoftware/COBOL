// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime;

namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>⛔ A SYNTAX ERROR THE ERROR STRATEGY DIAGNOSED, TYPED (kb/Work PB6461): its diagnostic code and its message, handed
/// to a listener as they are. The code was once written into the message as a <c>[COBOLnnnn]</c> prefix that the listener
/// parsed back out, so a report that forgot the prefix became COBOL0001 without a word and a message that began with
/// <c>[</c> lost its text: a typed fact is not encoded in text and decoded again.</summary>
/// <param name="Code">The diagnostic code the report is filed under (a hint's descriptor code, or the §2023:8.9 reserved-word
/// code <c>EditionCodes.ReservedWord</c>).</param>
/// <param name="Message">The report's sentence.</param>
public readonly record struct ParseError(string Code, string Message);

/// <summary>A listener that takes a diagnosed syntax error typed (<see cref="CobolErrorListener"/>), through
/// <see cref="CobolParserCoreBase.NotifyParseError"/>. A listener that does not (the reservation gate's offender witness, the
/// error flag of a reading that only asks whether its text parsed) is handed ANTLR's <c>SyntaxError</c> with the message, as
/// before.</summary>
public interface IParseErrorSink
{
    /// <summary>Report <paramref name="error"/> at <paramref name="offending"/>, a token of <paramref name="recognizer"/>'s
    /// stream.</summary>
    void ParseError(IRecognizer recognizer, IToken offending, ParseError error);
}
