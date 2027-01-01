// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;

namespace WiseOwl.Cobol.Tests.KeyedFileText;

/// <summary><c>KeyedFileText FILE</c>: what the relative or indexed file holds, on the standard output.</summary>
internal static class KeyedFileTextCommand
{
    /// <summary>0: it is such a file, and the text says what of it cannot be read. 3: it is none, and nothing is written. 2: no file is named, or it is not there.</summary>
    private static int Main(string[] args)
    {
        if (args is not [var path] || !File.Exists(path))
        {
            Console.Error.WriteLine("usage: KeyedFileText FILE");
            return 2;
        }
        if (KeyedFile.TextOf(path) is not { } text) return 3;
        using var output = Console.OpenStandardOutput();
        output.Write(Encoding.ASCII.GetBytes(text));
        return 0;
    }
}
