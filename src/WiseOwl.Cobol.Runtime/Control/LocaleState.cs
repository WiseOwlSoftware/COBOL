// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Globalization;
using WiseOwl.Cobol.Runtime.Intrinsics;

namespace WiseOwl.Cobol.Runtime.Control;

/// <summary>
/// A LOCALE as COBOL sees it: a value per category (ISO §2023:8.2.1, "a locale specifies a set of cultural elements"
/// grouped into categories). A locale identified by one external identification has the same tag in every slot
/// (<see cref="Of"/>); a saved locale (SET format 12, §2023:14.9.39.4 GR26) is the per-category snapshot of the state it
/// was taken from, which may name different locales per category (after a SET of LC_TIME alone). Immutable.
/// Tags are BCP-47 / CLDR ("es-ES", "fr", ""); "" is the root.
/// </summary>
/// <param name="Collate">The locale of LC_COLLATE, the order of characters.</param>
/// <param name="Ctype">The locale of LC_CTYPE, character classification and case.</param>
/// <param name="Messages">The locale of LC_MESSAGES.</param>
/// <param name="Monetary">The locale of LC_MONETARY, currency amounts.</param>
/// <param name="Numeric">The locale of LC_NUMERIC, the decimal and grouping separators.</param>
/// <param name="Time">The locale of LC_TIME, dates and times.</param>
public sealed record LocaleValue(string Collate, string Ctype, string Messages, string Monetary, string Numeric, string Time)
{
    /// <summary>The locale identified by one tag: every category the same.</summary>
    /// <param name="tag">A normalized tag; null or "" is the root.</param>
    public static LocaleValue Of(string tag)
    {
        tag ??= "";
        return new(tag, tag, tag, tag, tag, tag);
    }

    /// <summary>The tag of one category (LC_ALL → the LC_COLLATE tag).</summary>
    /// <param name="category">The category to read.</param>
    public string this[LocaleCategory category] => category switch
    {
        LocaleCategory.Ctype => Ctype,
        LocaleCategory.Messages => Messages,
        LocaleCategory.Monetary => Monetary,
        LocaleCategory.Numeric => Numeric,
        LocaleCategory.Time => Time,
        _ => Collate,
    };

    /// <summary>This value with the categories in <paramref name="categories"/> taken from <paramref name="from"/>
    /// (§2023:14.6.6 GR3: "the current locale remains unchanged for categories that are not switched").</summary>
    /// <param name="categories">The categories to replace.</param>
    /// <param name="from">The value they are taken from.</param>
    public LocaleValue With(LocaleCategorySet categories, LocaleValue from) => new(
        categories.HasFlag(LocaleCategorySet.Collate) ? from.Collate : Collate,
        categories.HasFlag(LocaleCategorySet.Ctype) ? from.Ctype : Ctype,
        categories.HasFlag(LocaleCategorySet.Messages) ? from.Messages : Messages,
        categories.HasFlag(LocaleCategorySet.Monetary) ? from.Monetary : Monetary,
        categories.HasFlag(LocaleCategorySet.Numeric) ? from.Numeric : Numeric,
        categories.HasFlag(LocaleCategorySet.Time) ? from.Time : Time);

    /// <summary>True when every category names the same locale.</summary>
    public bool IsUniform => Collate == Ctype && Collate == Messages && Collate == Monetary && Collate == Numeric && Collate == Time;

    public override string ToString() => IsUniform ? (Collate.Length == 0 ? "root" : Collate)
        : $"collate={Collate} ctype={Ctype} messages={Messages} monetary={Monetary} numeric={Numeric} time={Time}";
}

/// <summary>
/// The run unit's LOCALE state (ISO §2023:8.2.1 "the current locale", §2023:14.6.6): the two
/// implementor defaults, the locale currently in effect per category, and the saved-locale handles of SET format 12.
/// Owned by <see cref="RunUnit"/>, one per run unit, established at activation, never per activation frame:
/// §2023:14.6.6 GR9, "Upon return of control from another COBOL runtime element, the locale in effect for each locale
/// category at the time of exit from the returning runtime element becomes the current locale for that category",
/// so a callee's SET is not unwound (the callee restores, per the NOTE). Nothing else may hold current-locale state
/// (<c>LocaleManager</c> and the <c>IS LOCALE</c> collating sequence read this).
/// <para><b>Determination L2:</b> the user default locale is the environment variable
/// <c>WISEOWL_COBOL_USER_LOCALE</c>, else the process's <see cref="CultureInfo.CurrentCulture"/>, else the root; the SYSTEM
/// default is <c>WISEOWL_COBOL_SYSTEM_LOCALE</c>,else <see cref="CultureInfo.InstalledUICulture"/>, else the root. Both are
/// read once, when the state is created (L3, a foreign <c>CurrentCulture</c> switch is never observed; §2023:8.2.1:
/// a default switched by a non-COBOL module "is not utilized by COBOL unless a SET statement is executed"). §2023:8.2.1:
/// "The capability of setting the system default locale from COBOL is not provided", <see cref="SystemDefault"/>
/// has no setter; the user default is set by SET LOCALE USER-DEFAULT TO … (§2023:14.9.39.4 GR22).</para>
/// <para><b>The state model</b> (§2023:14.6.6): r1, at activation the user default becomes current for every category
/// (a copy: a later change of the user default does not move categories already current); r3, a SET switches only
/// the named categories; §2023:14.9.39.4 GR25, each stays until another SET names it. Values are per-category
/// (<see cref="LocaleValue"/>) because a saved locale (GR26) snapshots a state whose categories may differ.</para>
/// <para><b>Determination L4, the saved-locale pointer is a managed handle:</b> SET format 12 allocates a
/// <see cref="SavedLocalePointer"/> (an immutable snapshot, owned by this state, one for each distinct content saved) and stores it
/// in the data-pointer; format 11 through a pointer accepts only a live handle of this run unit's state: NULL, an
/// <c>ADDRESS OF</c> pointer or another run unit's handle is EC-LOCALE-INVALID-PTR and the statement is unsuccessful
/// (GR21). The handle is never an address into a byte image.</para>
/// </summary>
[GeneratedCodeCallable]
public sealed class LocaleState
{
    /// <summary>The environment variable naming the user default locale.</summary>
    public const string UserDefaultVariable = "WISEOWL_COBOL_USER_LOCALE";

    /// <summary>The environment variable naming the system default locale.</summary>
    public const string SystemDefaultVariable = "WISEOWL_COBOL_SYSTEM_LOCALE";

    private LocaleValue _current;

    /// <summary>The saved locales of this run unit, one for each distinct content. A reference to a saved locale stays good for the run unit (a data-pointer or a
    /// file record can hold it), so a program that saves its locale at every iteration of a loop keeps one snapshot and not one for each iteration.</summary>
    private readonly Dictionary<LocaleValue, SavedLocalePointer> _saved = [];

    /// <summary>The L2 user default as a run unit created now would determine it: <c>WISEOWL_COBOL_USER_LOCALE</c> when set
    /// (L1-normalized; blank = root), else <see cref="CultureInfo.CurrentCulture"/>'s name, else the root. Read afresh on
    /// each call, so a host that changes the variable before creating a run unit sees the change; a run unit reads it
    /// once, at its creation (determination L3).</summary>
    public static string UserDefaultNow => Determine(UserDefaultVariable, () => CultureInfo.CurrentCulture);

    public LocaleState()
    {
        UserDefault = LocaleValue.Of(UserDefaultNow);
        SystemDefault = LocaleValue.Of(Determine(SystemDefaultVariable, () => CultureInfo.InstalledUICulture));
        _current = UserDefault;   // §2023:14.6.6 GR1: the user default becomes the current locale for all categories
    }

    /// <summary>A default locale the environment names has to be one that is available (<see cref="LocaleIdentification.IsAvailable"/>, the rule of §2023:14.9.39.4 GR24): one that is not
    /// stops the run, as every setting the runtime cannot use does (<see cref="EnvironmentSetting"/>), and never becomes the root's order under another name. §2023:8.2.1 has the implementor specify how the
    /// defaults are defined, and no statement names the locale, so EC-LOCALE-MISSING is not the answer. Called at the activation boundary of a run unit, and not from the
    /// constructor, which no boundary encloses; the variable is judged as it was read there.
    /// <para>Only a name the user gave in one of the two variables is judged. One the operating system's environment gave (<c>LANG</c>, <c>LC_ALL</c>, the settings of Windows) is no
    /// setting of this runtime: a program runs under any, and one that uses the locale has the root's data where the system has none for the name.</para></summary>
    internal void RefuseAnUnavailableDefault()
    {
        if (_defaultsJudged) return;
        Judge(UserDefaultVariable, UserDefault, "the culture of the process");
        Judge(SystemDefaultVariable, SystemDefault, "the installed culture of the host");
        _defaultsJudged = true;   // after the work: every activation of the run unit is refused until then

        static void Judge(string variable, LocaleValue used, string unset)
        {
            if (Environment.GetEnvironmentVariable(variable) is not { } named || used.Collate.Length == 0) return;
            if (LocaleIdentification.Normalize(named) == used.Collate && !LocaleIdentification.IsAvailable(used.Collate))
                throw EnvironmentSetting.Unreadable(variable, named.Trim(), "the name of a locale that is available here (such as es-ES, or C for the root)", $"use {unset}");
        }
    }

    private bool _defaultsJudged;

    /// <summary>The user default locale (L2), fixed at run-unit activation unless a SET LOCALE USER-DEFAULT TO …
    /// changes it (§2023:14.9.39.4 GR22).</summary>
    public LocaleValue UserDefault { get; private set; }

    /// <summary>The system default locale (L2), fixed at run-unit activation; not settable from COBOL (§2023:8.2.1).</summary>
    public LocaleValue SystemDefault { get; }

    /// <summary>The locale currently in effect, per category.</summary>
    public LocaleValue CurrentLocale => _current;

    /// <summary>The locale currently in effect for <paramref name="category"/> (LC_ALL → the LC_COLLATE tag).</summary>
    /// <param name="category">The category to read.</param>
    public string Current(LocaleCategory category) => _current[category];

    // ── SET LOCALE format 11 (§2023:14.9.39.4 GR22-GR25) ─────────────────────────────────────────────────────────────

    /// <summary><c>SET LOCALE categories TO locale-name</c> (GR23a with locale-name-1): the named locale becomes
    /// current for the categories. GR24: an unavailable locale sets EC-LOCALE-MISSING (fatal when checking is on;
    /// the state is unchanged either way). <paramref name="external"/> is the SPECIAL-NAMES locale-name's external
    /// identification (any spelling L1 accepts).</summary>
    /// <param name="categories">The categories the statement names.</param>
    /// <param name="external">The locale's external identification, as the LOCALE clause gives it.</param>
    [GeneratedCodeCallable]
    public void SetFromLocale(LocaleCategorySet categories, string external)
    {
        string tag = LocaleIdentification.Normalize(external);
        if (!LocaleIdentification.IsAvailable(tag))
        {
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.LocaleMissing, $"SET LOCALE: the locale '{external}' is not available in this operating environment (ISO §2023:14.9.39.4 GR24)");
            return;
        }
        _current = _current.With(categories, LocaleValue.Of(tag));
    }

    /// <summary><c>SET LOCALE categories TO identifier</c> (GR23a with identifier-10, a saved locale): the categories
    /// are taken from the saved snapshot. GR21: a pointer that does not reference saved locale information of this
    /// run unit is EC-LOCALE-INVALID-PTR and the statement is unsuccessful.</summary>
    /// <param name="categories">The categories the statement names.</param>
    /// <param name="pointer">The pointer item's content.</param>
    [GeneratedCodeCallable]
    public void SetFromSaved(LocaleCategorySet categories, ManagedPointer? pointer)
    {
        if (!TryResolveSaved(pointer, "SET LOCALE", out var saved)) return;
        _current = _current.With(categories, saved.Value);
    }

    /// <summary><c>SET LOCALE categories TO USER-DEFAULT</c> (GR23b): the categories are taken from the user default.</summary>
    /// <param name="categories">The categories the statement names.</param>
    [GeneratedCodeCallable]
    public void SetFromUserDefault(LocaleCategorySet categories) => _current = _current.With(categories, UserDefault);

    /// <summary><c>SET LOCALE categories TO SYSTEM-DEFAULT</c> (GR23c): the categories are taken from the system default.</summary>
    /// <param name="categories">The categories the statement names.</param>
    [GeneratedCodeCallable]
    public void SetFromSystemDefault(LocaleCategorySet categories) => _current = _current.With(categories, SystemDefault);

    /// <summary><c>SET LOCALE USER-DEFAULT TO locale-name</c> (GR22): the user default becomes the named locale.
    /// GR24 applies (EC-LOCALE-MISSING; unchanged).</summary>
    /// <param name="external">The locale's external identification, as the LOCALE clause gives it.</param>
    [GeneratedCodeCallable]
    public void SetUserDefaultFromLocale(string external)
    {
        string tag = LocaleIdentification.Normalize(external);
        if (!LocaleIdentification.IsAvailable(tag))
        {
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.LocaleMissing, $"SET LOCALE USER-DEFAULT: the locale '{external}' is not available in this operating environment (ISO §2023:14.9.39.4 GR24)");
            return;
        }
        UserDefault = LocaleValue.Of(tag);
    }

    /// <summary><c>SET LOCALE USER-DEFAULT TO identifier</c> (GR22 with a saved locale): the user default becomes the
    /// saved snapshot. GR21 applies.</summary>
    /// <param name="pointer">The pointer item's content.</param>
    [GeneratedCodeCallable]
    public void SetUserDefaultFromSaved(ManagedPointer? pointer)
    {
        if (!TryResolveSaved(pointer, "SET LOCALE USER-DEFAULT", out var saved)) return;
        UserDefault = saved.Value;
    }

    // ── SET format 12 (§2023:14.9.39.4 GR26 / GR27) ────────────────────────────────────────────────────────────────────

    /// <summary><c>SET identifier TO LOCALE LC_ALL</c> (GR26, "the current locale is saved and a reference to the
    /// saved locale is placed into the pointer data item") / <c>… TO LOCALE USER-DEFAULT</c> (GR27, the user
    /// default is saved): the handle of an immutable snapshot, owned by this state. A locale of the same content as one saved before is that
    /// saved locale: a snapshot never changes, so no SET through either reference can tell them apart.</summary>
    /// <param name="userDefault">Whether the user default is saved and not the current locale.</param>
    [GeneratedCodeCallable]
    public SavedLocalePointer Save(bool userDefault)
    {
        var value = userDefault ? UserDefault : _current;
        if (!_saved.TryGetValue(value, out var saved)) _saved[value] = saved = new(this, _saved.Count + 1, value);
        return saved;
    }

    /// <summary>Is <paramref name="pointer"/> a live saved-locale handle of this run unit (GR21's "saved locale
    /// information")?</summary>
    /// <param name="pointer">The pointer item's content.</param>
    public bool IsSavedLocale(ManagedPointer? pointer) => pointer is SavedLocalePointer sp && ReferenceEquals(sp.Owner, this);

    private bool TryResolveSaved(ManagedPointer? pointer, string statement, out SavedLocalePointer saved)
    {
        if (pointer is SavedLocalePointer sp && ReferenceEquals(sp.Owner, this))
        {
            saved = sp;
            return true;
        }
        saved = null!;
        string what = pointer is null || pointer.IsNull ? "NULL"
            : pointer is SavedLocalePointer ? "a saved locale of another run unit"
            : "a data address, not saved locale information";
        RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.LocaleInvalidPtr, $"{statement}: the pointer does not reference saved locale information of this run unit ({what}) — ISO §2023:14.9.39.4 GR21");
        return false;
    }

    // ── host conveniences (LocaleManager; tests): the same state, no second store ───────────────────────────

    /// <summary>Make <paramref name="localeTag"/> current for <paramref name="category"/> (LC_ALL: every category);
    /// null restores the user default for it. The host-side twin of SET LOCALE (no availability check, the host
    /// validated; <see cref="SetFromLocale"/> is the COBOL statement's path).</summary>
    /// <param name="category">The category to set.</param>
    /// <param name="localeTag">The locale in any spelling <see cref="LocaleIdentification.Normalize"/> reads.</param>
    public void Set(LocaleCategory category, string? localeTag)
    {
        var cats = ToSet(category);
        _current = _current.With(cats, localeTag is null ? UserDefault : LocaleValue.Of(LocaleIdentification.Normalize(localeTag)));
    }

    /// <summary>The category set one <see cref="LocaleCategory"/> names (LC_ALL → every category).</summary>
    /// <param name="category">The category to read.</param>
    public static LocaleCategorySet ToSet(LocaleCategory category) => category switch
    {
        LocaleCategory.Collate => LocaleCategorySet.Collate,
        LocaleCategory.Ctype => LocaleCategorySet.Ctype,
        LocaleCategory.Messages => LocaleCategorySet.Messages,
        LocaleCategory.Monetary => LocaleCategorySet.Monetary,
        LocaleCategory.Numeric => LocaleCategorySet.Numeric,
        LocaleCategory.Time => LocaleCategorySet.Time,
        _ => LocaleCategorySet.All,
    };

    /// <summary>The L2 determination: the variable when set (trimmed, L1-normalized; "" means root), else the
    /// culture's name in canonical form.</summary>
    internal static string Determine(string variable, Func<CultureInfo> fallback)
    {
        string? env = Environment.GetEnvironmentVariable(variable);
        if (env is not null) return LocaleIdentification.Normalize(env);
        try { return LocaleIdentification.Normalize(fallback().Name); }   // which has a modifier of LANG or LC_ALL as its last subtag
        catch (Exception) { return ""; }   // a host without culture data (invariant globalization): the root
    }
}

/// <summary>
/// A saved-locale handle (ISO §2023:14.9.39.4 GR26/GR27): the value SET format
/// 12 places into a data-pointer, an immutable per-category snapshot owned by one run unit's
/// <see cref="LocaleState"/> and numbered in the order first saved (a number is never reused, so a stale or foreign one is
/// detectable rather than aliasing). A data-pointer holding one is neither NULL nor an address: dereferencing it as
/// a data address is EC-BOUND-PTR (<see cref="CobolPtr.Deref"/>, "does not address data storage"). SET format 11 reads
/// it (GR21), and so does a locale-dependent function whose statement held the locale before the function's arguments ran
/// (<see cref="CobolLocale.HeldTag"/>; §2002:14.5.4).
/// </summary>
public sealed class SavedLocalePointer : ManagedPointer
{
    internal SavedLocalePointer(LocaleState owner, long handle, LocaleValue value)
    {
        Owner = owner;
        Handle = handle;
        Value = value;
    }

    /// <summary>The run unit's locale state the handle belongs to.</summary>
    public LocaleState Owner { get; }

    /// <summary>The handle number (per run unit, monotonic).</summary>
    public long Handle { get; }

    /// <summary>The saved locale: every category as it was when saved.</summary>
    public LocaleValue Value { get; }

    public override string ToString() => $"saved-locale #{Handle} ({Value})";
}
