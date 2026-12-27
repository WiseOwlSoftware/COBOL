// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System;
using System.Runtime.InteropServices;

namespace WiseOwl.Cobol.Sdk;

/// <summary>Whether two full paths are one file's: without regard to case on Windows alone.</summary>
internal static class PathComparer
{
    internal static readonly StringComparer Instance =
        RuntimeInformation.IsOSPlatform(OSPlatform.Windows) ? StringComparer.OrdinalIgnoreCase : StringComparer.Ordinal;
}
