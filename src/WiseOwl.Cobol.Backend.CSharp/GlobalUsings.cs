// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

// The back end reads the compiler's bound tree and implements its contract (kb/Work PB6832), so every file of this
// assembly sees the compiler's root namespace and the contract's.
global using WiseOwl.Cobol.Compiler;
global using WiseOwl.Cobol.Compiler.Backend;
// The moved files name the binder as they did inside the compiler, `Binding.Model.X`: the alias keeps that spelling.
global using Binding = WiseOwl.Cobol.Compiler.Binding;
