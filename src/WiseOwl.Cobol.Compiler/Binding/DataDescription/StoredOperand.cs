// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Symbols;

namespace WiseOwl.Cobol.Compiler.Binding.DataDescription;

/// <summary>What a clause says of an operand that the statements of its file or screen store into
/// (<see cref="DataNameOperands.ResolveClauseOperand"/>).</summary>
/// <param name="Use">How the statements use the item: <see cref="SymbolUse.Written"/> when they only store into it,
/// <see cref="SymbolUse.Modified"/> when they also read it. The cross-reference lists the clause's reference with it.</param>
/// <param name="Why">The sentence that says they store into it, with its rule, as a refusal prints it.</param>
internal readonly record struct StoredOperand(SymbolUse Use, string Why);
