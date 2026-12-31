// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Diagnostics.CodeAnalysis;
using System.Globalization;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

internal enum Verb { Open, Close, ReadNext, ReadPrevious, ReadKey, Start, StartFirst, StartLast, Write, Rewrite, Delete, Commit, Rollback }

/// <summary>One statement: everything it names, so that a list of steps is executed again as it is.</summary>
/// <param name="Verb">The statement.</param>
/// <param name="Connector">The file connector it references (of COMMIT and ROLLBACK, any connector of the run unit that executes it).</param>
/// <param name="Mode">OPEN's.</param>
/// <param name="Key">The key by its place in <see cref="ReferenceShape.Keys"/>: 0 the prime one.</param>
/// <param name="Op">START's relational operator.</param>
/// <param name="Area">The record area.</param>
/// <param name="Length">START's LENGTH.</param>
/// <param name="Number">The relative key data item.</param>
/// <param name="Phrase">The lock phrase.</param>
/// <param name="IgnoringLock">IGNORING LOCK.</param>
internal sealed record Step(Verb Verb, int Connector, FileOpenMode Mode = FileOpenMode.Input, int Key = 0, string Op = "", string Area = "", int Length = 0,
    long Number = 0, FileRecordLock Phrase = FileRecordLock.None, bool IgnoringLock = false)
{
    public bool Reads => Verb is Verb.ReadNext or Verb.ReadPrevious or Verb.ReadKey;

    public bool Changes => Verb is Verb.Write or Verb.Rewrite or Verb.Delete;

    public string Show(ReferenceShape shape)
    {
        string number = shape.Indexed ? "" : $" #{Number.ToString(CultureInfo.InvariantCulture)}";
        string key = shape.Indexed ? $" key {Key} '{(Key < shape.Keys.Length && Area.Length >= shape.Minimum && Area.Length > 0 ? shape.Keys[Key].Of(Area) : "")}'" : number;
        string image = Area.Length > 60 ? $"{Area[..60]}... {Area.Length}" : Area;
        string phrases = (Phrase is FileRecordLock.None ? "" : $" {Phrase}") + (IgnoringLock ? " IgnoringLock" : "");
        return $"C{Connector} {Verb}" + Verb switch
        {
            Verb.Open => $" {Mode}",
            Verb.ReadKey => key + phrases,
            Verb.Start => $" {Op}{key}" + (shape.Indexed ? $" length {Length}" : ""),
            Verb.Write or Verb.Rewrite => $"{number} [{image}]{phrases}",
            Verb.Delete => key,
            Verb.ReadNext or Verb.ReadPrevious => phrases,
            _ => "",
        };
    }
}

/// <summary>A file, the connectors that name it, the run unit each is in, and the statements in the order they are executed.</summary>
internal sealed record Scenario(int Seed, ReferenceShape Shape, Declaration[] Connectors, int[] RunUnits, IReadOnlyList<Step> Steps);

/// <summary>The reference's half of a scenario: the connectors on one <see cref="ReferenceFile"/>, and COMMIT and ROLLBACK over those of a run unit
/// that are under commit control (§2023:14.9.7.4 GR3, §2023:14.9.36.4 GR3).</summary>
internal sealed class ReferenceSide
{
    private readonly Scenario _scenario;
    private readonly Dictionary<ReferenceConnector, object> _atCommit = [];
    private readonly bool _strict;
    private (bool Present, List<ReferenceRecord> Records)? _before;

    public ReferenceSide(Scenario scenario, bool strict = false)
    {
        _strict = strict;
        _scenario = scenario;
        File = new ReferenceFile(scenario.Shape);
        Connect();
    }

    public ReferenceFile File { get; }

    public ReferenceConnector[] Connectors { get; private set; }

    /// <summary>Every run unit has ended and the file holds <paramref name="records"/>: new connectors, all closed.</summary>
    public void Restart(IEnumerable<ReferenceRecord> records)
    {
        File.Records = [.. records];
        File.Openers.Clear();
        _before = null;
        Connect();
    }

    [MemberNotNull(nameof(Connectors))]
    private void Connect()
    {
        Connectors = [.. _scenario.Connectors.Select((d, i) => new ReferenceConnector($"C{i}", File, d))];
        _atCommit.Clear();
        foreach (var c in Connectors) _atCommit[c] = c.Save();   // "or the start of the run unit if no COMMIT statements had previously been executed"
    }

    /// <summary>The records a run unit that dies now leaves: those of the last COMMIT where a connector under commit control has executed a statement since.</summary>
    public IReadOnlyList<ReferenceRecord> Committed => _before?.Records ?? File.Records;

    /// <summary>Whether the statement comes at a time the reference can judge: it does not model what a run unit under commit control holds against others while its
    /// transaction is open, so a connector that is not under commit control works between the transactions only. Five situations are left out unless the
    /// comparison is strict, because the present engine answers them otherwise:
    /// <list type="bullet">
    /// <item>an OPEN while another connector of the run unit is open on the same optional file that was not present: Table 19 of §2023:14.9.27.4 is about
    /// <i>"available shared files"</i>, so Table 18 applies and the file is created; the runtime answers '61';</item>
    /// <item>a sequential WRITE after OPEN OUTPUT of a relative file, when another connector has written the next number: by §2023:14.9.51.4 GR29 a) the numbers of a
    /// file that is not open in the extend mode are consecutive; the runtime skips the number;</item>
    /// <item>a WRITE or a REWRITE that gives a record the unique alternate key value at which a connector's last READ left it, after that record lost it: by
    /// §2023:14.9.30.4 GR21 e) the next record is one with a greater value; the runtime makes the new one available;</item>
    /// <item>an OPEN OUTPUT under commit control while another run unit is open on the file: it is refused with '61', and then the runtime refuses the COMMIT or the
    /// ROLLBACK as well;</item>
    /// <item>a sequential READ after a READ that the record lock limit refused with '54': §2023:9.1.13.8 names '54' a record operation conflict condition, so by
    /// §2023:14.9.30.4 GR10 a) the file position indicator is unchanged; the runtime answers '46'.</item>
    /// </list></summary>
    public bool Judges(Step step)
    {
        var c = Connectors[step.Connector];
        if (Waits(step.Connector)) return false;
        // the text does not say what a ROLLBACK opens again when the optional file has come into being since the COMMIT
        if (step.Verb is Verb.Rollback && Covered(step).Any(each => each.WouldFindItsFile(_atCommit[each]))) return false;
        // nor whether '51' or '54' is the answer for a record that another connector has locked when this one has no lock left to give
        if (step.Reads && c.AtLockLimit && Connectors.Any(each => each != c && each.HoldsLocks)) return false;
        if (_strict) return true;
        return step.Verb switch
        {
            Verb.Open => !Others(sameRunUnit: true).Any(o => o.WithoutFile)
                && !(c.Declared.CommitControlled && step.Mode is FileOpenMode.Output && Others(sameRunUnit: false).Any(o => o.Mode is not null)),
            Verb.ReadNext or Verb.ReadPrevious => !c.RefusedAtLockLimit,
            Verb.Write or Verb.Rewrite => !c.NextNumberIsTaken && !Connectors.Any(o => o.StandsAtUniqueValueOf(step.Area)),
            _ => true,
        };

        IEnumerable<ReferenceConnector> Others(bool sameRunUnit) => Connectors.Where((_, i) => i != step.Connector
            && _scenario.RunUnits[i] == _scenario.RunUnits[step.Connector] == sameRunUnit);
    }

    /// <summary>Whether the connector is to do nothing before the open transaction of another run unit has ended.</summary>
    public bool Waits(int connector) => _before is not null && !Connectors[connector].Declared.CommitControlled;

    public Answer Run(Step step)
    {
        var c = Connectors[step.Connector];
        switch (step.Verb)
        {
            case Verb.Commit:
                _before = null;
                foreach (var each in Covered(step)) (_atCommit[each], _) = (each.Save(), Release(each));
                return new Answer("");
            case Verb.Rollback:
                if (_before is { } before) (File.Present, File.Records) = before;
                _before = null;
                foreach (var each in Covered(step)) each.Restore(_atCommit[each]);
                return new Answer("");
        }
        if (c.Declared.CommitControlled) _before ??= (File.Present, [.. File.Records]);
        return step.Verb switch
        {
            Verb.Open => c.Open(step.Mode),
            Verb.Close => c.Close(),
            Verb.ReadNext or Verb.ReadPrevious => c.ReadNext(step.Verb is Verb.ReadPrevious, step.Phrase, step.IgnoringLock),
            Verb.ReadKey => c.ReadKey(step.Key, step.Area, step.Number, step.Phrase, step.IgnoringLock),
            Verb.Start => c.Start(step.Key, step.Op, step.Area, step.Length, step.Number),
            Verb.StartFirst or Verb.StartLast => c.StartFirstLast(step.Verb is Verb.StartLast),
            Verb.Write => c.Write(step.Area, step.Number, step.Phrase),
            Verb.Rewrite => c.Rewrite(step.Area, step.Number, step.Phrase),
            _ => c.Delete(step.Area, step.Number),
        };
    }

    private static int Release(ReferenceConnector c)
    {
        c.ReleaseLocks();
        return 0;
    }

    private IEnumerable<ReferenceConnector> Covered(Step step) =>
        Connectors.Where((c, i) => c.Declared.CommitControlled && _scenario.RunUnits[i] == _scenario.RunUnits[step.Connector]);
}
