// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System;
using System.Globalization;
using System.Linq;
using System.Text;

namespace WiseOwl.Cobol.Sdk;

/// <summary>MSBuild's writing of the characters its own syntax uses: <c>%</c> and two hexadecimal digits. An item is made from text so written, and a real path that holds
/// <c>%20</c> would else name another file, with a space.</summary>
internal static class MSBuildText
{
    private const string Special = "%*?@$();'";

    /// <summary><paramref name="text"/> as MSBuild writes it.</summary>
    internal static string Escape(string text) =>
        text.IndexOfAny(Special.ToCharArray()) < 0 ? text
            : string.Concat(text.Select(c => Special.IndexOf(c) < 0 ? c.ToString() : "%" + ((int)c).ToString("x2", CultureInfo.InvariantCulture)));

    /// <summary>The text MSBuild writes as <paramref name="escaped"/>.</summary>
    internal static string Unescape(string escaped)
    {
        var text = new StringBuilder(escaped.Length);
        for (int i = 0; i < escaped.Length; i++)
            if (escaped[i] == '%' && i + 2 < escaped.Length && Uri.IsHexDigit(escaped[i + 1]) && Uri.IsHexDigit(escaped[i + 2]))
            {
                text.Append((char)(Uri.FromHex(escaped[i + 1]) * 16 + Uri.FromHex(escaped[i + 2])));
                i += 2;
            }
            else text.Append(escaped[i]);
        return text.ToString();
    }
}
