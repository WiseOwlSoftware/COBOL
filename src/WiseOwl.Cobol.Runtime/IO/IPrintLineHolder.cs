// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>A report that prints to a file connector and holds back the printed lines a later line of its own can still change
/// (<see cref="PageAdvance"/>): a print stream cannot go back to a line it has written.</summary>
internal interface IPrintLineHolder
{
    /// <summary>Another report of the file is about to print: write the lines that no later line of this one can change.</summary>
    void Yield();

    /// <summary>The file is about to close: write every line still held.</summary>
    void Drain();
}
