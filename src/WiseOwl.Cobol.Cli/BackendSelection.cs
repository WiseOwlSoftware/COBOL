// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Backend;

namespace WiseOwl.Cobol.Cli;

/// <summary>
/// Which back end a compilation uses: the <c>--backend</c> option, else the environment variable <see cref="EnvironmentVariable"/>, else <see cref="BackendNames.Default"/>,
/// which <c>auto</c> also selects. The option wins over the variable; a variable that names no back end is an error that names the variable, never a silent default. The one reading of the variable, so
/// the command line, the test host and a script agree.
/// </summary>
internal static class BackendSelection
{
    /// <summary>The environment variable that selects the back end when <c>--backend</c> is absent.</summary>
    public const string EnvironmentVariable = "WISEOWL_COBOL_BACKEND";

    /// <summary>The back end selected by <paramref name="option"/> (the value of <c>--backend</c>, null when absent) and <paramref name="environment"/> (the variable's value, null or empty when
    /// unset); null with <paramref name="error"/> set when the one that applies names no back end.</summary>
    public static BackendId? Resolve(string? option, string? environment, out string? error)
    {
        error = null;
        if (option is not null)
        {
            if (BackendNames.TryParse(option, out var named)) return named;
            error = $"--backend must be one of {string.Join(", ", BackendNames.All)} (got {option}).";
            return null;
        }
        if (string.IsNullOrEmpty(environment)) return BackendNames.Default;
        if (BackendNames.TryParse(environment, out var fromEnvironment)) return fromEnvironment;
        error = $"{EnvironmentVariable} must be one of {string.Join(", ", BackendNames.All)} (got {environment}).";
        return null;
    }

    /// <summary>The selection with the process environment as the variable.</summary>
    public static BackendId? Resolve(string? option, out string? error) =>
        Resolve(option, Environment.GetEnvironmentVariable(EnvironmentVariable), out error);
}
