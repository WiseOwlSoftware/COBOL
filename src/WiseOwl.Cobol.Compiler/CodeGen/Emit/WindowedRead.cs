// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.CodeGen.Emit;

/// <summary>What a read of a windowed numeric leaf is FOR, the one intent <see cref="NumericRenderer.WindowedNum"/> takes
/// (kb/Work PB6287): it decides only the carrier a FLOAT window decodes onto. <see cref="Arithmetic"/> widens to binary64,
/// because arithmetic evaluates there (D16). <see cref="Content"/> keeps the item's own carrier, <c>float</c> for binary32,
/// for a copy of the content or its text (kb/Work PB961): an ISO/IEC 60559 widening quiets a signaling NaN, and a transfer
/// §2023:14.9.25.4 GR6c makes "without change" must not take it. A fixed-point window decodes the same way for both.</summary>
internal enum WindowedRead { Arithmetic, Content }

/// <summary>The carrier rule of <see cref="WindowedRead"/>, stated once.</summary>
internal static class WindowedReadRules
{
    /// <summary>Whether a float window decodes onto the binary32 carrier: a <see cref="WindowedRead.Content"/> read of a
    /// binary32 item.</summary>
    public static bool OwnFloatCarrier(this WindowedRead read, PicInfo pic) => read is WindowedRead.Content && pic.IsSingle;
}
