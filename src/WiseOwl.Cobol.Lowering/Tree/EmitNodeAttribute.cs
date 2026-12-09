// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// Marks an abstract root of the emit tree (kb/Work PB6848). <c>WiseOwl.Cobol.Compiler.SourceGen.EmitNodeGenerator</c> emits, per marked root, a
/// typed <c>I{Root}Visitor&lt;T&gt;</c> with one <c>Visit</c> per sealed kind under it and the <c>Accept</c> dispatch, and, over every kind, the
/// <c>EmitShape.Describe</c> walk of the kind's stored state. A kind added to the tree therefore fails to compile in every printer until it
/// has an arm, and appears in the canonical dump and the checker's walk by existing. Declared here, as ordinary source, so the generator
/// finds it in this assembly alone.
/// </summary>
[AttributeUsage(AttributeTargets.Class, Inherited = false, AllowMultiple = false)]
internal sealed class EmitNodeAttribute : Attribute;
