// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

// The back end reads the compiler's bound tree and implements its contract, so every file of this
// assembly sees the compiler's root namespace and the contract's.
global using WiseOwl.Cobol.Compiler.Backend;
// Files of this assembly name the binder as `Binding.Model.X`: the alias makes that spelling resolve.
global using Binding = WiseOwl.Cobol.Compiler.Binding;
