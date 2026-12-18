// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// A parameter of the enclosing body (a method's, or a lambda's own) that a <see cref="DisplayClassDecl"/> captures (rule B21): the environment holds it as
/// <paramref name="Variable"/>, a field named and typed as the parameter, which the environment's creation fills from the parameter, as C# copies a captured parameter into its
/// display class at the scope's entry. Inside the environment's scope the parameter is reached only through <see cref="CapturedPlace"/> of <paramref name="Variable"/>, so a lambda
/// made there reads the one variable the body writes. <paramref name="Index"/> is the parameter's position, as a <see cref="ParamPlace"/> numbers it.
/// </summary>
public sealed record CapturedParameter(int Index, Local Variable) : EmitDecl;
