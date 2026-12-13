// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Repository;

/// <summary>The kinds of unit one question of the external repository asks for (DESIGN-external-repository §5.1): a program (a
/// definition, else a prototype), a function (likewise), a class or an interface — an expansion is one of the last two, told by its
/// record — or the skeleton of a parameterized class or interface (§2023:10.5).</summary>
internal enum RepositoryFamily { Program, Function, Class, Interface, ParameterizedClass, ParameterizedInterface }
