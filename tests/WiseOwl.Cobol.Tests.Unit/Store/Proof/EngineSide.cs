// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

/// <summary>
/// The runtime's half of a scenario: one <see cref="FileRegistry"/> for each run unit, and each <see cref="Step"/> as the calls a compiled program
/// makes for the statement. This is the one place of the proof that names the runtime's statement interface; what is below the connectors
/// (the store and its page medium) it does not know.
/// </summary>
/// <param name="scenario">The file, the connectors and their run units; its steps are not read here.</param>
/// <param name="host">The path of the physical file.</param>
/// <param name="medium">What stands between the store of run unit <c>n</c> and its handles, or null for the handles themselves.</param>
/// <param name="cachePages">The pages of the store's cache, or null for as many as it takes.</param>
internal sealed class EngineSide(Scenario scenario, string host, Func<int, IPageMedium, IPageMedium>? medium = null, int? cachePages = null) : IDisposable
{
    private readonly Dictionary<int, FileRegistry> _units = [];

    public string Host => host;

    /// <summary>The run unit's registry, with every connector of it declared: made at its first statement, and again after <see cref="Forget"/>.</summary>
    public FileRegistry Unit(int unit)
    {
        if (_units.TryGetValue(unit, out var registry)) return registry;
        _units[unit] = registry = new FileRegistry();
        for (int i = 0; i < scenario.Connectors.Length; i++)
            if (scenario.RunUnits[i] == unit) Declare(registry, NameOf(i), scenario.Connectors[i]);
        return registry;
    }

    public static string NameOf(int connector) => $"C{connector}";

    private void Declare(FileRegistry registry, string name, Declaration d)
    {
        var shape = scenario.Shape;
        int varyMin = shape.Varying ? shape.Minimum : -1, varyMax = shape.Varying ? shape.Maximum : -1;
        if (shape.Indexed)
        {
            registry.Registration.RegisterIndexed(name, host, shape.Maximum, d.Optional, d.Access, Segments(shape.Keys[0]), varyMin, varyMax,
                primeCollation: Collation(shape.Keys[0].Order));
            foreach (var key in shape.Keys.Skip(1))
                registry.Registration.AddAlternateKey(name, Segments(key), key.Duplicates, Collation(key.Order), suppress: key.Suppress);
        }
        else registry.Registration.RegisterRelative(name, host, shape.Maximum, d.Optional, d.Access, d.RelativeKeyDigits, varyMin, varyMax);
        registry.Sharing.RegisterSharing(name, d.Sharing, d.LockMode, d.Multiple);
        if (d.CommitControlled) registry.Transactions.RegisterCommitControl(name);
    }

    private static KeySegment[] Segments(ReferenceKey key) => [.. key.Parts.Select(p => new KeySegment(p.Offset, p.Length))];

    /// <summary>The runtime's collating sequence with the ordinal positions of <paramref name="order"/> (§2023:12.3.7.4 GR7).</summary>
    private static AlphanumericCollation? Collation(int[]? order)
    {
        if (order is null) return null;
        var codes = Enumerable.Range(0, 128).Select(c => (ushort)c).ToArray();   // the characters beyond follow, in their native order
        int positions = order.Take(128).Max() + 1;
        var first = Enumerable.Range(0, positions).Select(p => (ushort)Array.IndexOf(order, p)).ToArray();
        return new AlphanumericCollation(codes, [.. order.Take(128).Select(p => (ushort)p)], first, positions, (char)first[^1], (char)first[0]);
    }

    public Answer Run(Step step)
    {
        int unit = scenario.RunUnits[step.Connector];
        string name = NameOf(step.Connector);
        if (medium is not null) PageMediumObserver.Value = inner => medium(unit, inner);
        PageMediumObserver.Memory = cachePages is { } pages ? new(pages) : null;
        try
        {
            var registry = Unit(unit);
            switch (step.Verb)
            {
                case Verb.Commit: return new Answer(registry.Transactions.Commit() ?? "");
                case Verb.Rollback: return new Answer(registry.Transactions.Rollback() ?? "");
                case Verb.Open:
                    registry.OpenStatic(name, step.Mode);
                    return new Answer(registry.Status(name));
                case Verb.Close:
                    registry.Close(name);
                    return new Answer(registry.Status(name));
            }
            if (!scenario.Shape.Indexed && (step.Changes || step.Verb is Verb.ReadKey)) registry.SetRelativeKey(name, step.Number);
            var area = TransferRecord.Undivided(step.Area);
            string image = "";
            string status = step.Verb switch
            {
                Verb.ReadNext or Verb.ReadPrevious => registry.ReadShared(name, step.Verb is Verb.ReadPrevious, step.Phrase, advancingOnLock: false,
                    step.IgnoringLock, FileRetryKind.None, 0, out image),
                Verb.ReadKey => registry.ReadKeyedShared(name, step.Key - 1, area, step.Phrase, step.IgnoringLock, FileRetryKind.None, 0, out image),
                Verb.Start when scenario.Shape.Indexed => registry.StartIndexed(name, step.Key - 1, step.Op, area, StartKeyLength.OfScaled(step.Length, 0, 1)),
                Verb.Start => registry.StartRelative(name, step.Op, step.Number),
                Verb.StartFirst or Verb.StartLast => registry.StartFirstLast(name, step.Verb is Verb.StartLast),
                Verb.Write => registry.WriteShared(name, area, LengthOf(step), step.Phrase, FileRetryKind.None, 0, page: null),
                Verb.Rewrite => registry.RewriteShared(name, area, LengthOf(step), step.Phrase, FileRetryKind.None, 0),
                _ => registry.DeleteShared(name, area, FileRetryKind.None, 0),
            };
            bool successful = status[0] == '0';
            bool numbered = successful && !scenario.Shape.Indexed
                && (step.Reads || step.Verb is Verb.Write && scenario.Connectors[step.Connector].Access is FileAccessMode.Sequential);
            return new Answer(status, step.Reads && successful ? image[..registry.LastReadLength(name)] : null, numbered ? registry.RelativeSlot(name) : 0);
        }
        finally { (PageMediumObserver.Value, PageMediumObserver.Memory) = (null, null); }
    }

    private int LengthOf(Step step) => scenario.Shape.Varying ? step.Area.Length : -1;

    /// <summary>The run units are gone without an end, over media that take nothing from them any more: what is left to do is what the host does for a dead
    /// process, to close its handles.</summary>
    public void Forget()
    {
        foreach (var registry in _units.Values) registry.CloseAll();
        _units.Clear();
    }

    /// <summary>Close what a scenario left open, so that the file can be deleted.</summary>
    public void Dispose()
    {
        foreach (var registry in _units.Values)
        {
            registry.Transactions.Rollback();
            registry.CloseAll();
        }
        _units.Clear();
    }
}
