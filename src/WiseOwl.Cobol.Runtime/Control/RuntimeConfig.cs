// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Text;
using WiseOwl.Cobol.Runtime.Collation.Cache;
using WiseOwl.Cobol.Runtime.Collation.Cldr;
using WiseOwl.Cobol.Runtime.Collation.Locale;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// One environment variable the runtime reads: its name (or, for a family, its pattern), what it configures, the
/// values it accepts, and the source that declares the constant and reads it. Immutable; produced by
/// <see cref="RuntimeConfig"/>. <see cref="CurrentValue"/> is the only thing here that touches the process, and it
/// only reads.
/// </summary>
/// <param name="Name">The variable name (<c>WISEOWL_COBOL_USER_LOCALE</c>), or the family pattern (<c>WISEOWL_COBOL_&lt;SWITCH-NAME&gt;</c>) when <see cref="IsPattern"/>.</param>
/// <param name="Subsystem">Which subsystem reads it ("locale", "collation", "clock", "debug", "communication", "messaging", "terminal",
/// "files" or "switches").</param>
/// <param name="Purpose">What it configures, in one sentence.</param>
/// <param name="Values">The values it accepts, and what an unset variable means.</param>
/// <param name="DeclaringType">The type that declares the name constant (and reads the variable).</param>
/// <param name="DeclaredIn">The declaring source file, relative to <c>src/WiseOwl.Cobol.Runtime/</c>: the drift test looks there for the constant and the read.</param>
/// <param name="IsPattern">True for a family of variables whose names are computed at run time; the entry then names the
/// family's members through <see cref="FamilyMember"/>.</param>
public sealed record ConfigEntry(string Name, string Subsystem, string Purpose, string Values, Type DeclaringType, string DeclaredIn, bool IsPattern = false)
{
    /// <summary>For a family entry (<see cref="IsPattern"/>), the test that says whether a variable name is one the runtime
    /// reads (<c>SwitchStore.IsVariableName</c>); a family that declares none matches no name. Null for an exact entry.</summary>
    public Func<string, bool>? FamilyMember { get; init; }

    /// <summary>The variable's current value in this process (null when unset, or for a pattern entry).</summary>
    public string? CurrentValue => IsPattern ? null : Environment.GetEnvironmentVariable(Name);

    /// <summary>True when the variable is set to a non-blank value.</summary>
    public bool IsSet => !string.IsNullOrWhiteSpace(CurrentValue);

    /// <summary>Does <paramref name="variableName"/> belong to this entry: the exact name, or (for a pattern) a
    /// name the family can produce?</summary>
    /// <param name="variableName">The name of an environment variable.</param>
    public bool Matches(string variableName) => IsPattern
        ? FamilyMember?.Invoke(variableName) ?? false
        : string.Equals(Name, variableName, StringComparison.Ordinal);

    public override string ToString() => $"{Name} ({Subsystem}): {Purpose}";
}

/// <summary>
/// The registry of every environment variable the Wise Owl COBOL runtime reads, a diagnostic
/// enumeration, not a configuration system: it introduces no knob, loads nothing, overrides nothing, and mutates no
/// runtime state. Each subsystem reads its own variable through its own constant; this
/// class lists those constants in one place so that "which environment variables does a Wise Owl COBOL program honor"
/// has one answer (<see cref="All"/>, <see cref="Describe"/>), and so that a new variable cannot appear in the
/// runtime unregistered: <c>RuntimeConfigTests</c> scans the runtime sources and asserts that every
/// <c>Environment.GetEnvironmentVariable(</c> call is in a file that declares an entry and that every <c>COBOL…_</c>
/// name literal is registered here, and, in the other direction, that every entry's declaring file spells its name
/// and reads the environment (no stale entry).
/// <para>Every entry references the declaring constant (<see cref="LocaleState.UserDefaultVariable"/>,
/// <see cref="CacheConfig.SizeVariable"/>, …), so renaming a variable without updating the registry does not
/// compile. The one family whose names are computed, the external switches' <c>WISEOWL_COBOL_&lt;SWITCH-NAME&gt;</c>
/// (<see cref="SwitchStore.VariableNameFor"/>), is a pattern entry.</para>
/// <para>The runtime is dependency-free and stays so: there is no appsettings file, no configuration framework
/// and no second source of these values; the environment is the facility ISO/IEC 1989:2023 leaves to the
/// implementor for external switches (§2023:12.3.7, implementor-defined item 191) and the locale defaults,
/// and the other variables are settings and diagnostics of the individual subsystems.</para>
/// </summary>
public static class RuntimeConfig
{
    /// <summary>Every variable the runtime reads, in subsystem order.</summary>
    public static IReadOnlyList<ConfigEntry> All { get; } =
    [
        // ── locale (Control/LocaleState.cs, the default locales a run unit determines once at activation) ──
        new(LocaleState.UserDefaultVariable, "locale",
            "the run unit's USER-DEFAULT locale (LC_ALL USER-DEFAULT; the ambient locale of every locale-based collation, the IS LOCALE phrase)",
            "a BCP 47 / CLDR locale tag (\"es-ES\", \"de_AT\", \"zh-Hant\"; a -u- extension such as \"de-u-co-phonebk\" is honored); blank = the root order; unset = the process culture; a locale that is not available stops the run",
            typeof(LocaleState), "Control/LocaleState.cs"),
        new(LocaleState.SystemDefaultVariable, "locale",
            "the run unit's SYSTEM-DEFAULT locale (LC_ALL SYSTEM-DEFAULT)",
            "as WISEOWL_COBOL_USER_LOCALE; unset = the installed UI culture",
            typeof(LocaleState), "Control/LocaleState.cs"),

        // ── collation (Collation/, site data directories, the key cache, the eager warm-up) ──
        new(TailoringSearch.EnvDirectory, "collation",
            "a directory of site collation tailoring files (<tag>.tailor), searched before Collation/ and Collation/Locales/ beside the application and the embedded tailorings",
            "a directory path; unset = no site directory",
            typeof(TailoringSearch), "Collation/Locale/TailoringSearch.cs"),
        new(CldrLocaleLoader.EnvDirectory, "collation",
            "a directory of site CLDR collation files (<locale>.xml LDML or the documented <locale>.json mirror), searched before Collation/CLDR/ beside the application and the embedded CLDR pack",
            "a directory path; unset = no site directory",
            typeof(CldrLocaleLoader), "Collation/Cldr/CldrLocaleLoader.cs"),
        new(CacheConfig.SizeVariable, "collation",
            "the collation key cache per collator: disabled, or its maximum number of keys",
            "off | 0 | false = disabled; a positive integer = max entries; unset or blank = the default (8192); any other value stops the run",
            typeof(CacheConfig), "Collation/Cache/CacheConfig.cs"),
        new(CacheConfig.EvictionVariable, "collation",
            "the key cache's eviction strategy",
            "lru (default) = least recently used; fifo = oldest first; unset or blank = the default; any other value stops the run",
            typeof(CacheConfig), "Collation/Cache/CacheConfig.cs"),
        new(CollationRuntime.WarmupVariable, "collation",
            "decode the collation, grapheme and CLDR tables and resolve the default locale EAGERLY at the first run-unit activation boundary (CollationRuntime.Warmup) instead of lazily on first use",
            "ON | 1 | TRUE | YES (case-insensitive) = warm up; OFF | 0 | FALSE | NO, unset or blank = lazy; any other value stops the run",
            typeof(CollationRuntime), "Control/CollationRuntime.cs"),

        // ── clock (IO/Clock.cs, the run unit's clock seam) ──
        new(SystemClock.PinVariable, "clock",
            "pin the run unit's clock (every ACCEPT temporal source and now-intrinsic) for a deterministic run across processes — the temporal conformance goldens' path",
            "an invariant-culture date-time, optionally with a UTC offset (\"2026-06-10T14:30:45.67\", \"…+02:30\"); unset or empty = the system clock; any other value that does not parse stops the run",
            typeof(SystemClock), "IO/Clock.cs"),

        // ── the COBOL-85 debug facility (Control/RunUnit.cs, the object-time switch, §1985:XV.1.3.4) ──
        new(RunUnit.DebugSwitchVariable, "debug",
            "the object-time debug switch of a program compiled WITH DEBUGGING MODE at --std 85 (Wise Owl COBOL's conformance statement, D-DEBUG-SWITCH-85): off inhibits every effect of its USE FOR DEBUGGING sections with no recompilation",
            "ON | OFF (case-insensitive); unset or empty = on; any other value stops the run; read at the switch's first use in the run unit, unless a host has set RunUnit.DebugMode",
            typeof(RunUnit), "Control/RunUnit.cs"),

        // ── the communication facility (Mcs/ and Communication/MessageStore.cs, ISO/IEC 1989:2002 Annex A) ──
        new(Mcs.McsDirectory.Variable, "communication",
            "the message control system's directory, which holds the user's definitions (mcs.json) and the MCS's state (Wise Owl COBOL's conformance statement, section 3.3)",
            "a directory path; unset = the current directory",
            typeof(Mcs.McsDirectory), "Mcs/McsDirectory.cs"),
        new(Communication.MessageStore.ScheduledVariable, "communication",
            "what the MCS scheduled the run unit for: the names a CD with the INITIAL clause holds before the first procedure division statement",
            "a queue's levels separated by '/', or a terminal's name; unset = the run unit was not scheduled by the MCS, and the names are spaces",
            typeof(Communication.MessageStore), "Communication/MessageStore.cs"),
        new(Communication.MessageBackstop.Variable, "communication",
            "how long a RECEIVE that waits for data lets pass without a wake-up from the run unit that sends before it asks the message control system again; no result depends on it",
            "a number of seconds from 1 to 86400, or infinite (case-insensitive); unset or blank = 30; any other value stops the run",
            typeof(Communication.MessageBackstop), "Communication/MessageBell.cs"),
        new(Mcs.McsSocketDirectory.RuntimeDirectoryVariable, "communication",
            "the base of the messaging facilities' socket directory on Unix; an operating-system variable, read and never set by the runtime",
            "an absolute directory that exists and leaves room for the longest socket entry; unset, relative, missing or too long = /tmp",
            typeof(Mcs.McsSocketDirectory), "Mcs/McsSocketDirectory.cs"),

        // ── the 2023 asynchronous messaging facility (Messaging/MessagingSettings.cs) ──
        new(Messaging.MessagingSettings.ServerVariable, "messaging",
            "the server name this run unit serves (ISO/IEC 1989:2023 SEND and RECEIVE, the message control system): the run unit publishes a listener under that name when it begins, and RECEIVE FROM NULL takes the requests sent to it",
            "a server name, compared without regard to case and with trailing spaces removed; unset or blank = this run unit serves no name",
            typeof(Messaging.MessagingSettings), "Messaging/MessagingSettings.cs"),
        new(Messaging.MessagingSettings.NotifyVariable, "messaging",
            "the notify socket of the requestor that started this server: the server connects to it once its listener is published, which tells the requestor its SEND can go on; set by the runtime that starts the server, not by a user",
            "the path of a Unix domain socket the starter listens on; unset or blank = this server was not started by a requestor",
            typeof(Messaging.MessagingSettings), "Messaging/MessagingSettings.cs"),

        new(Messaging.ServerActivation.LogVariable, "messaging",
            "the log of a message server a requestor started: the process entry sends standard output and standard error there, appended; set by the runtime that starts the server, not by a user",
            "the path of a file the server may create and append to; unset or empty = standard output and error are the process's own",
            typeof(Messaging.ServerActivation), "Messaging/ServerActivation.cs"),

        // ── the terminal of the screen facility (Screens/TerminalSettings.cs) ──
        new(Screens.TerminalSettings.TerminalVariable, "terminal",
            "which terminal the screens of a program that is the process use: the console when standard output is one, control sequences to standard output whatever it is, or no screen and no keyboard",
            "auto | vt | none (case-insensitive); unset or blank = auto; any other value stops the run; read at the run unit's first screen statement",
            typeof(Screens.TerminalSettings), "Screens/TerminalSettings.cs"),
        new(Screens.TerminalSettings.SizeVariable, "terminal",
            "the lines and columns of the screen when no device reports a size (standard output is not a console)",
            "<lines>x<columns>, each from 1 to 999 (\"24x80\"); unset or blank = 24x80; any other value stops the run",
            typeof(Screens.TerminalSettings), "Screens/TerminalSettings.cs"),
        new(Screens.TerminalSettings.DumpVariable, "terminal",
            "the SCREEN DUMP: the file the run unit appends its screen to, as text, after every ACCEPT and DISPLAY of a screen: what a test of a screen reads",
            "the path of a file the run may create and append to; unset or blank = no dump",
            typeof(Screens.TerminalSettings), "Screens/TerminalSettings.cs"),

        new(Screens.TerminalSettings.NoColorVariable, "terminal",
            "the convention of terminal programs for a user who wants no color: a screen's colors are left out and its other attributes stay; read and never set by the runtime",
            "any value but an empty one = no color; unset or empty = color",
            typeof(Screens.TerminalSettings), "Screens/TerminalSettings.cs"),
        new(Screens.TerminalSettings.TermVariable, "terminal",
            "the operating system's name of the terminal's type; read and never set by the runtime",
            "dumb = a terminal without color: a screen's colors are left out; any other value or unset = color",
            typeof(Screens.TerminalSettings), "Screens/TerminalSettings.cs"),

        // ── file I-O (IO/FileRegistration.cs, the §2023:14.9.27.4 GR10 / A.1 item 129 key-check opt-out) ──
        new(FileRegistration.KeyCheckVariable, "files",
            "whether an INDEXED file's KEY TABLE is part of the §2023:14.9.27.4 GR10 fixed-file-attribute set the OPEN statement validates (Wise Owl COBOL's conformance statement, DOC-A.1-129; GnuCOBOL's COB_KEYCHECK) — off means an OPEN whose declared keys disagree with the store header's succeeds instead of answering '39', and the organization, record type and record sizes are still validated",
            "OFF | 0 | FALSE | NO (case-insensitive) = the key table is not validated; ON | 1 | TRUE | YES, unset or blank = it is; any other value stops the run; read once per run unit, at the first keyed file's registration",
            typeof(FileRegistration), "IO/FileRegistration.cs"),

        // ── the I-O status trace (IO/IoStatusTrace.cs, what a run unit does after a critical I-O status) ──
        new(IoStatusTrace.Variable, "files",
            "the I-O STATUS TRACE: the file the run unit appends one tab-separated line to for each I-O status a file connector is told (the status the program is told, whether it is critical, the USE-procedure depth) and for each USE procedure's end, STOP RUN's start and the run unit's end — the conformance suite's reading of whether a program goes on past a critical status, which §1985:IX.1.3.4 (Annex C item 43) leaves to the implementor",
            "a file path (created or appended to); unset or empty = no trace; a path that cannot be written stops the run",
            typeof(IoStatusTrace), "IO/IoStatusTrace.cs"),

        // ── the store of relative and indexed files (IO/Store) ──
        new(StoreMemory.Variable, "files",
            "the most memory that the open relative and indexed files of the process keep their pages in, all of them together; a cache grows only as far as that saves reads, and the setting changes a program's speed, never its results",
            "a byte count with an optional K | M | G suffix (powers of 1024, case-insensitive), at least 1M; unset or blank = an eighth of the memory the process may have, at most 256M; any other value stops the run; read once per process, at the first OPEN of such a file",
            typeof(StoreMemory), "IO/Store/StoreMemory.cs"),
        new(HandlePageMedium.LogFormVariable, "files",
            "how the statements that change a relative or indexed file are recorded in it: through a shared mapping of its log, or with a write for each statement",
            "WRITTEN (case-insensitive) = with writes; any other value or unset = through a mapping where the file system allows one; read once per file",
            typeof(HandlePageMedium), "IO/Store/HandlePageMedium.cs"),

        // ── sort-merge store (IO/SortMemory.cs, the bounded memory and temporary runs) ──
        new(SortMemory.MemoryVariable, "files",
            "the most memory one SORT or MERGE statement keeps its records in (Wise Owl COBOL's conformance statement, D-SWK; GnuCOBOL's COB_SORT_MEMORY) — what exceeds it is written as sorted runs to temporary files and merged",
            "a byte count with an optional K | M | G suffix (powers of 1024, case-insensitive), at least 64K; unset or blank = 128M; any other value stops the run; read once per run unit, at its first SORT or MERGE",
            typeof(SortMemory), "IO/SortMemory.cs"),
        new(SortMemory.DirectoryVariable, "files",
            "the directory a SORT or MERGE statement creates its temporary run files in (Wise Owl COBOL's conformance statement, D-SWK); each file deletes itself when its handle closes",
            "a directory path; unset or blank = the host's temporary directory (TMPDIR on Linux and macOS, TMP / TEMP on Windows); read once per run unit",
            typeof(SortMemory), "IO/SortMemory.cs"),

        // ── external switches (Control/SwitchStore.cs, the one computed family) ──
        new(SwitchStore.Prefix + "<SWITCH-NAME>", "switches",
            "the initial status of an implementor-defined external switch named in SPECIAL-NAMES (ISO/IEC 1989:2023 §2023:12.3.7.4 GR4, implementor-defined item 191): SWITCH-1 reads WISEOWL_COBOL_SWITCH_1 (hyphens become underscores, upper-cased; SwitchStore.VariableNameFor)",
            "ON | 1 | TRUE (case-insensitive) = on; anything else, empty or unset = off; read once, at the switch's first interrogation in the run unit, then SET governs; the switch-names are SWITCH-0 … SWITCH-36 and UPSI-0 … UPSI-7 (SwitchStore.Names)",
            typeof(SwitchStore), "Control/SwitchStore.cs", IsPattern: true) { FamilyMember = SwitchStore.IsVariableName },
    ];

    /// <summary>The entry for a variable name: exact, or the family that can produce it; null when the runtime does
    /// not read it.</summary>
    /// <param name="variableName">The name of an environment variable.</param>
    public static ConfigEntry? Find(string variableName)
    {
        ArgumentNullException.ThrowIfNull(variableName);
        foreach (var e in All) if (!e.IsPattern && e.Matches(variableName)) return e;
        foreach (var e in All) if (e.IsPattern && e.Matches(variableName)) return e;
        return null;
    }

    /// <summary>A human-readable summary: one line per variable: name, its value in this process (or "(unset)";
    /// a pattern entry shows the family), what it configures, the accepted values, where it is declared.</summary>
    public static string Describe()
    {
        var sb = new StringBuilder();
        sb.AppendLine("Wise Owl COBOL runtime — environment variables read (RuntimeConfig; a diagnostic registry, not a configuration system):");
        string? subsystem = null;
        foreach (var e in All)
        {
            if (e.Subsystem != subsystem)
            {
                subsystem = e.Subsystem;
                sb.Append("  [").Append(subsystem).AppendLine("]");
            }
            string value = e.IsPattern ? "(a family — one variable per switch-name)" : e.IsSet ? $"= {e.CurrentValue}" : "(unset)";
            sb.Append("    ").Append(e.Name).Append(' ').AppendLine(value);
            sb.Append("        ").AppendLine(e.Purpose);
            sb.Append("        values: ").AppendLine(e.Values);
            sb.Append("        declared: ").Append(e.DeclaringType.Name).Append(" — ").AppendLine(e.DeclaredIn);
        }
        return sb.ToString();
    }
}
