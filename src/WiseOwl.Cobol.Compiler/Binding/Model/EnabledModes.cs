// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.


namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The open modes, as a bit mask of <c>FileOpenMode</c> ordinals, for whose files checking for a name is enabled at a statement, and those of them for which
/// the location information of a source statement is available too (<see cref="TurnState.EnabledInModes"/>).</summary>
public readonly record struct EnabledModes(int Modes, int WithLocation);
