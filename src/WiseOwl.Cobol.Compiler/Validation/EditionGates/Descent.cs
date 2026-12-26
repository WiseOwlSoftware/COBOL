// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Compiler.Validation.EditionGates;

/// <summary>Whether the walk visits the children of the node a gate has checked.</summary>
internal enum Descent
{
    /// <summary>The walk visits every child.</summary>
    Children,

    /// <summary>The walk visits no child: the gate has visited what it wants, or nothing below the node is to be reported.</summary>
    None,
}
