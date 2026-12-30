// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.IO.Store;

/// <summary>The page I/O a store performed: pages read, pages written, syncs. Cumulative; a witness takes
/// the difference across a statement.</summary>
internal readonly record struct IoCounters(long PagesRead, long PagesWritten, long Syncs);
