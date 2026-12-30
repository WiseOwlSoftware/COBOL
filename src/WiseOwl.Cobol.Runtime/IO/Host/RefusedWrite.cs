// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using Microsoft.Win32.SafeHandles;

namespace WiseOwl.Cobol.Runtime.IO.Host;

/// <summary>A write the host refused: the file and the offset its last byte would have ended at.</summary>
/// <param name="File">The open file.</param>
/// <param name="End">The offset past the last byte.</param>
internal readonly record struct RefusedWrite(SafeFileHandle File, long End);
