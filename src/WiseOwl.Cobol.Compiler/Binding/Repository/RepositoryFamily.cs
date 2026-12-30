// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Repository;

/// <summary>The kinds of unit one question of the external repository asks for: a program (a
/// definition, else a prototype), a function (likewise), a class or an interface. An expansion is one of the last two, told by its
/// record, and so is a parameterized class or interface, whose record is a skeleton.</summary>
internal enum RepositoryFamily { Program, Function, Class, Interface }
