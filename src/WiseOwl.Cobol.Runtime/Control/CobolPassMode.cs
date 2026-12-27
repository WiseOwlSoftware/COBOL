// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>How a CALL argument is passed (ISO §2023:14.9.4 / §2023:14.2.3 GR8-10).</summary>
[GeneratedCodeCallable]
public enum CobolPassMode
{
    /// <summary>BY REFERENCE: the callee operates as if the formal occupies the caller's storage (§2023:14.2.3 GR8).</summary>
    Reference,
    /// <summary>BY CONTENT: a copy allocated at CALL initiation, then treated as if by reference (§2023:14.2.3 GR9).</summary>
    Content,
    /// <summary>BY VALUE: a converted value copy (§2023:14.2.3 GR10; COBOL-2002+).</summary>
    Value,
}
