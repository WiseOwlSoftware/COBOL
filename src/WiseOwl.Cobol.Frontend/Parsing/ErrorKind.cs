// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>Which report a fault draws (ANTLR's four report kinds), the generic sentence of <see cref="ParseErrorReport.BuildMessage"/>.</summary>
internal enum ErrorKind { NoViableAlternative, InputMismatch, MissingToken, UnwantedToken }
