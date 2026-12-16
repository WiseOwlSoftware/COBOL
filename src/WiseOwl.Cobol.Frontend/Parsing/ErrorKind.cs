// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Frontend.Parsing;

/// <summary>Which report a fault draws (ANTLR's four report kinds), the generic sentence of <see cref="ParseErrorDiagnoses.BuildMessage"/>.</summary>
internal enum ErrorKind { NoViableAlternative, InputMismatch, MissingToken, UnwantedToken }
