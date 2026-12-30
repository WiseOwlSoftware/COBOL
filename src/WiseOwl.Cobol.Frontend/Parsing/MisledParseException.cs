// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>Ends a parse that stopped at a word another reading of the text takes: a guess of the prediction led it there, and the parse is made again without that guess
/// (<see cref="GuessingPrediction.WasMisled"/>).</summary>
internal sealed class MisledParseException : Exception;
