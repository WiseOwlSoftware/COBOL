// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime;

/// <summary>
/// ⛔ THE ONE ANSWER TO AN IMPLEMENTOR SETTING THE RUNTIME CANNOT READ (kb/Work PB5918, after PB5839's clock pin): an
/// environment variable a run unit reads (<see cref="RuntimeConfig"/> lists every one) that is SET to a value outside its
/// vocabulary STOPS THE RUN with <see cref="Unreadable"/>, naming the variable, its value and what it accepts. An input the
/// runtime cannot resolve is a fault, never a "safe" default: a mistyped setting that silently kept the default ran a test or
/// a production job under a configuration nobody asked for, with no message. An unset, empty or blank variable is the
/// setting's default. The stop is a <see cref="CobolImplementorFatalException"/> (it raises no exception condition), so a
/// reader must run INSIDE a run-unit activation boundary (<c>ProgramTable.RunOnThisThread</c>, <c>CallFromHost</c>), whose
/// abnormal-termination surface reports it: every reader is therefore lazy (at the setting's first use) or called by a
/// boundary, never by the <see cref="RunUnit"/> constructor, which runs before any boundary exists.
/// <para>Each reader reads its OWN variable in its own file (<c>RuntimeConfigTests</c>' drift rule) and hands the value here.
/// The collation key cache's two variables are the one exception in form: the collation layer names no type of the root
/// namespace (DESIGN-architecture-review §8.1), so <c>CacheConfig.FromEnvironment</c> reports a <see cref="FormatException"/>
/// in this message's shape and its one caller, <see cref="CollationRuntime.Initialize"/>, stops the run with it.</para>
/// </summary>
internal static class EnvironmentSetting
{
    /// <summary>The stop for <paramref name="variable"/> set to <paramref name="value"/>, which is not
    /// <paramref name="accepted"/>; <paramref name="unsetMeans"/> says what unsetting it gives.</summary>
    internal static CobolImplementorFatalException Unreadable(string variable, string value, string accepted, string unsetMeans) =>
        new($"{variable}='{value}' is not {accepted}; unset it to {unsetMeans}");

    /// <summary>An on/off setting: <c>ON</c>, <c>1</c>, <c>TRUE</c> or <c>YES</c> is on; <c>OFF</c>, <c>0</c>,
    /// <c>FALSE</c> or <c>NO</c> is off (case-insensitive, surrounding spaces ignored); unset, empty or blank is
    /// <paramref name="whenUnset"/>; any other value stops the run (<see cref="Unreadable"/>).</summary>
    internal static bool Switch(string variable, string? value, bool whenUnset)
    {
        string v = value?.Trim() ?? "";
        if (v.Length == 0) return whenUnset;
        if (IsAny(v, "ON", "1", "TRUE", "YES")) return true;   // not a COBOL word: an environment variable value
        if (IsAny(v, "OFF", "0", "FALSE", "NO")) return false;   // not a COBOL word: an environment variable value
        throw Unreadable(variable, v, "ON, 1, TRUE or YES (on) or OFF, 0, FALSE or NO (off)",
            whenUnset ? "leave it on" : "leave it off");
    }

    private static bool IsAny(string value, params ReadOnlySpan<string> words)
    {
        foreach (string w in words)
            if (value.Equals(w, StringComparison.OrdinalIgnoreCase)) return true;   // not a COBOL word: an environment variable value
        return false;
    }
}
