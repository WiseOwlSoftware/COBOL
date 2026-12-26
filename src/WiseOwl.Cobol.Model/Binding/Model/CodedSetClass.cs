// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Compiler.Binding.Model;

/// <summary>The two disjoint alphabet classes an ALPHABET clause declares (ISO §2023:12.3.7: FOR ALPHANUMERIC, the default,
/// and FOR NATIONAL).</summary>
public enum CodedSetClass
{
    /// <summary>An alphanumeric alphabet (code-name-1, STANDARD-1/2, NATIVE, a literal phrase, LOCALE).</summary>
    Alphanumeric,
    /// <summary>A national alphabet (code-name-2, NATIVE, UCS-4, UTF-8, UTF-16, a literal phrase, LOCALE).</summary>
    National,
}
