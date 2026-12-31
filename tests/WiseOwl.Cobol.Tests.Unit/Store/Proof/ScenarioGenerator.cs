// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using System.Globalization;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Tests.Unit.Store.Proof;

/// <summary>What a run of scenarios is about.</summary>
internal enum ScenarioKind
{
    /// <summary>One connector, SHARING WITH NO OTHER.</summary>
    Alone,

    /// <summary>Two connectors of one run unit on the file.</summary>
    TwoConnectors,

    /// <summary>Two run units, with one connector each.</summary>
    TwoRunUnits,

    /// <summary>One connector under commit control, with COMMIT and ROLLBACK.</summary>
    Transactions,

    /// <summary>One run unit under commit control and another that is not, which works between the transactions of the first.</summary>
    TransactionsShared,
}

/// <summary>One of several run units that write to one file at the same time, each to the records of its own, so that what each is answered and what the file holds
/// of its records does not depend on the others: the first character of every key value that has to be unique, or the relative record number, says whose a record
/// is.</summary>
/// <param name="Number">Which, from 0.</param>
/// <param name="Of">How many there are.</param>
internal sealed record Owner(int Number, int Of)
{
    /// <summary>No two of these are one position of a sequence that holds a letter and its capital equal.</summary>
    private const string OwnersLetters = "aB09";

    public char Letter => OwnersLetters[Number];

    /// <summary>The owner's relative record number nearest to <paramref name="number"/>.</summary>
    public long Nearest(long number)
    {
        long own = (number - 1) / Of * Of + Number + 1;
        return own > int.MaxValue ? own - Of : own;
    }

    /// <summary>Whether a record as <see cref="ReferenceFile.InOrder(int)"/> shows it is the owner's.</summary>
    public bool Has(string shown, ReferenceShape shape) =>
        shape.Indexed ? shown[1] == Letter : (long.Parse(shown.AsSpan(0, shown.IndexOf(':')), CultureInfo.InvariantCulture) - 1) % Of == Number;
}

/// <summary>
/// A scenario from a seed: the file, its connectors and a sequence of statements. The same seed gives the same scenario on every host. The statements
/// are chosen with the reference's state in view, so that most of them name records that are there, and a part of them does what a program should
/// not: a statement the open mode does not permit, a key that is not there, a record of the wrong size, a second READ after the end.
/// </summary>
internal sealed class ScenarioGenerator
{
    /// <summary>The characters keys are made of. They are few, so that values meet; two cases, so that a sequence that holds 'a' and 'A' equal has something to do.</summary>
    private const string Letters = "aAbBc09 ";

    private readonly Random _random;
    private readonly Owner? _owner;
    private readonly ScenarioKind _kind;
    private readonly ReferenceShape _shape;
    private readonly Declaration[] _connectors;
    private readonly int[] _runUnits;
    private readonly ReferenceSide _reference;
    private readonly int _numbers;
    private int _ascending;

    /// <summary>A generator that <see cref="Next"/> is asked step by step, by a proof that executes each on <see cref="Reference"/> before it asks for the next and
    /// can change the reference's state in between.</summary>
    /// <param name="seed">What the scenario is made from.</param>
    /// <param name="kind">What it is about.</param>
    /// <param name="owner">One of the run units that write to the same file at once, each to its own records; null of a file whose statements have an order.</param>
    /// <param name="strict">Whether the statements that the present engine answers otherwise are left in (<see cref="ReferenceSide.Judges"/>).</param>
    public ScenarioGenerator(int seed, ScenarioKind kind, Owner? owner = null, bool strict = false)
    {
        _random = new Random(seed);
        _owner = owner;
        _kind = kind;
        _shape = OneIn(3) ? Relative() : Indexed();
        _numbers = OneIn(4) ? 300 : 40;
        if (owner is not null) _random = new Random(seed * 64 + owner.Number);   // the owners of a file have its shape in common
        (_connectors, _runUnits) = Declare();
        Scenario = KeyedComparison.WithAudit(new Scenario(seed, _shape, _connectors, _runUnits, []));
        _reference = new ReferenceSide(Scenario, strict);
    }

    /// <summary>The scenario without its steps, with the audit's connector (<see cref="KeyedComparison.WithAudit"/>).</summary>
    public Scenario Scenario { get; }

    public ReferenceSide Reference => _reference;

    /// <summary>The scenario of a seed with its first <paramref name="count"/> steps.</summary>
    public static Scenario Make(int seed, ScenarioKind kind, int count, bool strict = false)
    {
        var generator = new ScenarioGenerator(seed, kind, strict: strict);
        var steps = new List<Step>();
        while (steps.Count < count)
        {
            var step = generator.Next();
            if (!generator._reference.Judges(step)) continue;
            steps.Add(step);
            generator._reference.Run(step);
        }
        return generator.Scenario with { Steps = steps };
    }

    private bool OneIn(int n) => _random.Next(n) == 0;

    private T Any<T>(params T[] of) => of[_random.Next(of.Length)];

    // ── The file ────────────────────────────────────────────────────────────────────────────────────────────────

    private ReferenceShape Relative()
    {
        int maximum = Any(1, 8, 80, 80, 9000);
        return new ReferenceShape(maximum > 1 && OneIn(2) ? _random.Next(1, maximum) : maximum, maximum, []);
    }

    /// <summary>A record begins with a byte that is in no key, the prime key, and room for three alternate keys.</summary>
    private ReferenceShape Indexed()
    {
        int prime = _random.Next(1, 5);
        List<ReferenceKey> keys = [new([(1, prime)], Order: Sequence())];
        int alternates = _random.Next(4);
        for (int k = 0; k < alternates; k++)
        {
            int length = _random.Next(1, 4);
            (int, int)[] parts = OneIn(4) ? [(6 + 3 * k, length), (1, 1)] : [(6 + 3 * k, length)];   // SOURCE IS data-name-2 …
            string? suppress = OneIn(4) ? new string(Letters[_random.Next(Letters.Length)], parts.Sum(p => p.Item2)) : null;
            keys.Add(new ReferenceKey(parts, Duplicates: !OneIn(3), suppress, Sequence()));
        }
        int maximum = Any(15, 40, 100, 9000);
        return new ReferenceShape(maximum > 15 && OneIn(2) ? 15 : maximum, maximum, [.. keys]);
    }

    /// <summary>The ordinal positions of a collating sequence: the native one, the reverse of it, or one that gives a letter and its capital one position.</summary>
    private int[]? Sequence()
    {
        if (!OneIn(3)) return null;
        var order = new int[256];
        if (OneIn(2))
        {
            for (int c = 0; c < 256; c++) order[c] = c < 128 ? 127 - c : c;
            return order;
        }
        int next = 0;
        for (int c = 0; c < 256; c++) order[c] = c is >= 'a' and <= 'z' ? order[c - 32] : next++;
        return order;
    }

    // ── The connectors ──────────────────────────────────────────────────────────────────────────────────────────

    private (Declaration[], int[]) Declare()
    {
        if (_owner is not null) return ([Connector(FileSharing.AllOther, commit: _kind is ScenarioKind.Transactions && !OneIn(3))], [0]);
        switch (_kind)
        {
            case ScenarioKind.Alone: return ([Connector(FileSharing.NoOther)], [0]);
            case ScenarioKind.TwoConnectors: return ([Connector(Share()), Connector(Share())], [0, 0]);
            case ScenarioKind.TwoRunUnits: return ([Connector(Share()), Connector(Share())], [0, 1]);
            case ScenarioKind.Transactions: return ([Connector(OneIn(2) ? FileSharing.NoOther : FileSharing.AllOther, commit: true)], [0]);
            default: return ([Connector(FileSharing.AllOther, commit: true), Connector(FileSharing.AllOther)], [0, 1]);
        }
    }

    private FileSharing Share() => OneIn(5) ? FileSharing.ReadOnly : FileSharing.AllOther;

    private Declaration Connector(FileSharing sharing, bool commit = false) => new(
        _owner is not null ? FileAccessMode.Random : Any(FileAccessMode.Dynamic, FileAccessMode.Dynamic, FileAccessMode.Sequential, FileAccessMode.Random), sharing,
        commit ? FileLockMode.Automatic : Any(FileLockMode.Manual, FileLockMode.Manual, FileLockMode.Automatic), commit || OneIn(2), Optional: OneIn(3),
        RelativeKeyDigits: _shape.Indexed ? 0 : Any(4, 4, 2, 9), commit);

    // ── The statements ──────────────────────────────────────────────────────────────────────────────────────────

    public Step Next()
    {
        int at = _random.Next(_connectors.Length);
        var c = _reference.Connectors[at];
        if (_reference.Waits(at)) return new Step(OneIn(3) ? Verb.Rollback : Verb.Commit, 0);
        if (c.Declared.CommitControlled && OneIn(8)) return new Step(OneIn(2) ? Verb.Rollback : Verb.Commit, at);
        if (c.Mode is null) return OneIn(12) ? Statement(at, c) : new Step(Verb.Open, at, ModeToOpen(c));
        // a connector that can add no record to an empty file has nothing to do
        bool idle = _reference.File.Records.Count == 0 && (c.Mode is FileOpenMode.Input || c.Mode is FileOpenMode.IO && c.Declared.Access is FileAccessMode.Sequential);
        if (OneIn(idle ? 3 : 30)) return new Step(Verb.Close, at);
        if (OneIn(60)) return new Step(Verb.Open, at, ModeToOpen(c));   // '41'
        return Statement(at, c);
    }

    private FileOpenMode ModeToOpen(ReferenceConnector c)
    {
        if (_owner is not null) return OneIn(6) ? FileOpenMode.Input : FileOpenMode.IO;
        bool sequential = c.Declared.Access is FileAccessMode.Sequential;   // §2023:14.9.27.3 SR2: EXTEND is sequential access's
        if (_reference.File.Records.Count == 0) return sequential && OneIn(3) ? FileOpenMode.Extend : Any(FileOpenMode.Output, FileOpenMode.Output, FileOpenMode.IO, FileOpenMode.Input);
        if (OneIn(20)) return FileOpenMode.Output;
        return sequential && OneIn(3) ? FileOpenMode.Extend : Any(FileOpenMode.IO, FileOpenMode.IO, FileOpenMode.IO, FileOpenMode.Input);
    }

    private Step Statement(int at, ReferenceConnector c)
    {
        bool sequential = c.Declared.Access is FileAccessMode.Sequential, random = c.Declared.Access is FileAccessMode.Random;
        Verb[] verbs = c.Mode switch
        {
            FileOpenMode.Output or FileOpenMode.Extend => [Verb.Write],
            FileOpenMode.Input => sequential ? [Verb.ReadNext, Verb.ReadPrevious, Verb.Start] : random ? [Verb.ReadKey]
                : [Verb.ReadNext, Verb.ReadPrevious, Verb.ReadKey, Verb.Start, Verb.StartFirst],
            _ => sequential ? c.JustRead is null ? [Verb.ReadNext, Verb.ReadNext, Verb.ReadNext, Verb.ReadPrevious, Verb.Start, Verb.Rewrite, Verb.Delete] : [Verb.Rewrite, Verb.Rewrite, Verb.Rewrite, Verb.Delete, Verb.ReadNext]
                : random ? [Verb.ReadKey, Verb.Write, Verb.Write, Verb.Rewrite, Verb.Delete]
                : [Verb.Write, Verb.Write, Verb.Write, Verb.ReadNext, Verb.ReadNext, Verb.ReadPrevious, Verb.ReadKey, Verb.Start, Verb.Rewrite, Verb.Delete],
        };
        if (OneIn(25)) verbs = random ? [Verb.ReadKey, Verb.Write, Verb.Rewrite, Verb.Delete] : [Verb.ReadNext, Verb.Write, Verb.Rewrite, Verb.Delete, Verb.Start];
        var verb = Any(verbs);
        if (c.Mode is FileOpenMode.Input or FileOpenMode.IO && !random && LooksForAPlace(c) && !OneIn(4)) verb = Any(Verb.Start, Verb.StartFirst, Verb.StartLast);
        int key = _shape.Indexed ? _random.Next(_shape.Keys.Length) : 0;
        if (_owner is not null && _shape.Indexed && _shape.Keys[key].Duplicates) key = 0;   // the first record of a value can be another owner's
        // §2023:14.9.30.3 SR4 and SR5, §2023:14.9.35.3 SR4 and SR5, §2023:14.9.51.3 SR22: only manual locking has the phrases
        bool manual = c.Declared.LockMode is FileLockMode.Manual;
        var phrase = !manual ? FileRecordLock.None : Any(FileRecordLock.None, FileRecordLock.None, FileRecordLock.WithLock, FileRecordLock.WithNoLock);
        switch (verb)
        {
            case Verb.ReadNext or Verb.ReadPrevious:
                return new Step(verb, at, Phrase: phrase, IgnoringLock: manual && phrase is FileRecordLock.None && OneIn(6));
            case Verb.ReadKey:
                return new Step(verb, at, Key: key, Area: Area(), Number: Number(), Phrase: phrase, IgnoringLock: manual && phrase is FileRecordLock.None && OneIn(6));
            case Verb.Start:
                int length = !_shape.Indexed ? 0 : OneIn(15) ? Any(0, _shape.Keys[key].Length + 1) : _random.Next(1, _shape.Keys[key].Length + 1);
                return new Step(verb, at, Key: key, Op: Any("==", ">", ">=", "<", "<="), Area: Area(), Length: length, Number: Number());
            case Verb.StartFirst or Verb.StartLast:
                return new Step(OneIn(2) ? Verb.StartFirst : Verb.StartLast, at);
            case Verb.Write:
                return new Step(verb, at, Area: Sized(sequential ? InSequence() : Record()), Number: OneIn(200) ? Any(0L, 3_000_000_000L) : Fresh(), Phrase: phrase);
            case Verb.Rewrite:
                return new Step(verb, at, Area: Sized(Replacing(c)), Number: Number(), Phrase: phrase);
            default:
                return new Step(verb, at, Area: Area(), Number: Number());
        }
    }

    /// <summary>After an unsuccessful READ or START no READ NEXT can succeed (§2023:14.9.30.4 GR21), so most sequences should go on with a START.</summary>
    private static bool LooksForAPlace(ReferenceConnector c) => c.Status is "10" or "14" or "23" or "46";

    private ReferenceRecord? Existing() =>
        _reference.File.Records is { Count: > 0 } records ? records[_random.Next(records.Count)] : null;

    private long Number() => _shape.Indexed ? 0 : !OneIn(4) && Existing() is { } r ? r.Number : Fresh();

    private long Fresh()
    {
        if (_shape.Indexed) return 0;
        long number = OneIn(20) ? Any(1L, 99L, 100L, 9_999L, 123_456_789L, int.MaxValue) : _random.Next(1, _numbers);
        return _owner?.Nearest(number) ?? number;
    }

    /// <summary>A record area that names a record by its keys, most often one that is there.</summary>
    private string Area() => !OneIn(4) && Existing() is { } r ? r.Image : Record();

    private string Record()
    {
        int length = !_shape.Varying ? _shape.Maximum : OneIn(3) ? _shape.Minimum : _random.Next(_shape.Minimum, _shape.Maximum + 1);
        var image = new char[length];
        char fill = (char)('d' + _random.Next(20));
        for (int i = 0; i < length; i++) image[i] = _shape.Indexed && i is > 0 and < 15 ? Letters[_random.Next(Letters.Length)] : fill;
        if (length > 200) for (int i = 15; i < length; i += 97) image[i] = (char)('A' + _random.Next(26));
        if (_owner is not null && _shape.Indexed)
            foreach (var each in _shape.Keys.Where(k => !k.Duplicates)) image[each.Parts[0].Offset] = _owner.Letter;
        return new string(image);
    }

    /// <summary>The next record of a file that is written in the order of its prime key, where the key has the room.</summary>
    private string InSequence()
    {
        string image = Record();
        if (!_shape.Indexed || OneIn(10)) return image;
        var prime = _shape.Keys[0];
        var digits = Letters.OrderBy(c => prime.Order is null ? c : prime.Order[c]).DistinctBy(c => prime.Order is null ? c : prime.Order[c]).ToArray();
        int n = _reference.File.Records.Count == 0 ? _ascending = 0 : _ascending += _random.Next(1, 3);
        var key = new char[prime.Length];
        for (int i = key.Length - 1; i >= 0; i--) (key[i], n) = (digits[n % digits.Length], n / digits.Length);
        return image[..1] + new string(key) + image[(1 + key.Length)..];
    }

    /// <summary>The record a REWRITE releases: the one just read or one that is there, with most of its keys as they were.</summary>
    private string Replacing(ReferenceConnector c)
    {
        string image = Record();
        if ((c.JustRead ?? Existing()) is not { } r || !_shape.Indexed || OneIn(10)) return image;
        int same = OneIn(3) ? 15 : 6 + 3 * _random.Next(3);
        return r.Image[..same] + image[same..];
    }

    private string Sized(string image)
    {
        if (!_shape.Varying || !OneIn(30)) return image;
        return OneIn(2) ? image.PadRight(_shape.Maximum + 1, 'x') : _shape.Minimum > 1 ? image[..(_shape.Minimum - 1)] : image;
    }
}
