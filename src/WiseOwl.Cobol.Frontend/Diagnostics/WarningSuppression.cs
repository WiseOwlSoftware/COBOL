// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;

namespace WiseOwl.Cobol.Frontend.Diagnostics;

/// <summary>
/// The one rule of <c>--suppress</c>: which warnings a compilation does not report. A name
/// is a diagnostic's code (<c>COBOL2187</c>), a catalog descriptor's stable <see cref="Editions.Diagnostics.DiagnosticDescriptor.Id"/>
/// (<c>directive-in-exception-checking-perform</c>) or its family key (<see cref="Editions.Diagnostics.DiagnosticDescriptor.ResolvedSuppressKey"/>,
/// <c>recognized-not-implemented</c>); a warning whose code, or whose descriptor's id or key, is named is not recorded at all, so it
/// is in neither the printed lines nor the listing's records. ISO §2023:4.2.2 makes the warning mechanism one "that optionally
/// may be invoked by the user at compile time", and this is the user's choice of which of its warnings to see.
/// <para>An error is never muted: an error refuses the program, and a compilation that fails with
/// its reason muted fails with no reason. A name that also names an error is accepted, and mutes only the warnings it names (a removed
/// construct's code is an error strictly and a warning under <c>--permissive</c>).</para>
/// <para>Both sinks ask it, each before it records a warning: the front end's <see cref="DiagnosticBag"/> and the binder's
/// <c>EditionContext</c>; an expansion's own compilation is given the same suppression.</para>
/// </summary>
public sealed class WarningSuppression
{
    /// <summary>No name: every warning is reported (the default).</summary>
    public static WarningSuppression None { get; } = new([]);

    private readonly HashSet<string> _names;

    private WarningSuppression(IEnumerable<string> names) => _names = new(names, StringComparer.OrdinalIgnoreCase);   // not a COBOL word: a diagnostic code, id or suppress key

    /// <summary>The suppression of <paramref name="names"/>, each of which <see cref="Problem"/> accepts; a name it refuses is a fault
    /// of the caller (the command line refuses it first, with the problem's words).</summary>
    public static WarningSuppression Of(IEnumerable<string> names)
    {
        var list = names.ToList();
        if (list.Count == 0) return None;
        foreach (string name in list)
            if (Problem(name) is { } problem) throw new ArgumentException(problem, nameof(names));
        return new WarningSuppression(list.Select(Bare));
    }

    /// <summary>Is <paramref name="diagnostic"/> a warning (or information) this suppression names?</summary>
    public bool Mutes(Diagnostic diagnostic) =>
        _names.Count != 0 && !diagnostic.IsError
        && (_names.Contains(diagnostic.Code)
            || diagnostic.Descriptor is { } descriptor
               && (_names.Contains(descriptor.Id) || _names.Contains(descriptor.ResolvedSuppressKey)));

    /// <summary>Why <paramref name="name"/> names no diagnostic of this compiler, or null when it names one. An unknown name is refused
    /// rather than ignored: a misspelled name that muted nothing would look like a warning the compiler failed to mute.</summary>
    public static string? Problem(string name) =>
        name.StartsWith(Perhaps) || KnownNames.Set.Contains(name) ? null
            : $"'{name}' is not a diagnostic code, id or suppress key of this compiler (the diagnostics reference lists them)";

    /// <summary>What stands before a name that need not be one of this compiler's: a build's settings can serve several versions of the
    /// compiler, or C# projects too. Such a name that is none is a warning (<see cref="Unknown"/>).</summary>
    private const char Perhaps = '?';

    /// <summary><paramref name="name"/> without the mark.</summary>
    private static string Bare(string name) => name.TrimStart(Perhaps);

    /// <summary>The names among <paramref name="names"/> that need not be this compiler's and are not.</summary>
    public static IEnumerable<string> Unknown(IEnumerable<string> names) =>
        names.Where(n => n.StartsWith(Perhaps)).Select(Bare).Where(n => !KnownNames.Set.Contains(n));

    /// <summary>Every name a diagnostic of this compiler answers to: the catalog's codes, ids and family keys, the construct
    /// register's codes (the edition flags), and the front end's own descriptors' codes. Held in its own class so it is built on
    /// first use: every compile asks for <see cref="None"/>, and only a real <c>--suppress</c> name reads this set,
    /// so the walk over the whole descriptor catalog is paid by that command line alone.</summary>
    private static class KnownNames
    {
        public static readonly HashSet<string> Set = BuildKnown();

        private static HashSet<string> BuildKnown()
        {
            var known = new HashSet<string>(StringComparer.OrdinalIgnoreCase);   // not a COBOL word: a diagnostic code, id or suppress key
            foreach (var d in DiagnosticCatalog.All)
            {
                known.Add(d.Code);
                known.Add(d.Id);
                known.Add(d.ResolvedSuppressKey);
            }
            foreach (var row in ConstructRegistry.Entries) known.Add(row.DiagnosticCode);
            foreach (var frontEnd in DiagnosticDescriptors.All) known.Add(frontEnd.Code);
            return known;
        }
    }
}
