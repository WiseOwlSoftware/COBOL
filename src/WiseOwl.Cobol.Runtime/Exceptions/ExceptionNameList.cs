// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
namespace WiseOwl.Cobol.Runtime.Exceptions;

/// <summary>The exception-names a statement of a compiled program processes, as one text constant: the names in upper case with a space between them. The generated code states a
/// statement's names once in this form, and asks <see cref="Contains"/>, or the condition itself (<see cref="CobolFatalException.IsProcessedBy"/>), only when a condition exists.</summary>
[GeneratedCodeCallable]
public static class ExceptionNameList
{
    private const char Separator = ' ';

    /// <summary>The list of <paramref name="names"/>, which are in upper case.</summary>
    /// <param name="names">The exception-names.</param>
    public static string Of(IEnumerable<string> names)
    {
        ArgumentNullException.ThrowIfNull(names);
        return string.Join(Separator, names);
    }

    /// <summary>Is <paramref name="name"/> one of <paramref name="names"/>? The empty name, a condition not latched, is in no list.</summary>
    /// <param name="names">The list (<see cref="Of"/>).</param>
    /// <param name="name">One exception-name in upper case.</param>
    [GeneratedCodeCallable]
    public static bool Contains(string names, string name)
    {
        ArgumentNullException.ThrowIfNull(names);
        ArgumentNullException.ThrowIfNull(name);
        if (name.Length == 0) return false;
        for (int at = 0; (at = names.IndexOf(name, at, StringComparison.Ordinal)) >= 0; at += name.Length)
        {
            int end = at + name.Length;
            if ((at == 0 || names[at - 1] == Separator) && (end == names.Length || names[end] == Separator)) return true;
        }
        return false;
    }
}
