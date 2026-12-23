// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;
using WiseOwl.Cobol.Runtime;

/// <summary>
/// RELATIVE + INDEXED file-I/O emission (ISO/IEC 1989:2023 §2023:14.9.10/.30/.35/.41/.51; DESIGN §8.3; P7
/// Step 9e — a real collaborator over the per-unit <see cref="EmitContext"/>): every keyed verb renders the SSOT
/// <b>status-first</b> shape — perform the operation, capture the two-character I-O status, store the FILE STATUS
/// item, then branch: AT END on first character <c>'1'</c> (statuses 10/14, §2023:9.1.13.4), INVALID KEY on <c>'2'</c>
/// ONLY (§2023:9.1.13.5/§2023:9.1.14 — a 3x/4x failure routes to exception processing, never the INVALID KEY imperative;
/// the legacy's any-failure IsInvalidKey is a known deviation, pinned to spec), and the NOT-phrases on success
/// (<c>'0'</c>, §2023:9.1.14 final rule). OPEN/CLOSE flow through the existing <c>BoundOpen</c>/<c>BoundClose</c>
/// emission — the runtime file facade dispatches to the keyed connectors.
/// </summary>
internal sealed class KeyedIoEmitter(EmitContext ctx, NumericRenderer num, PlaceTable places,
    MoveEmitter move, SequentialIoEmitter seqIo, IStatementSink statements, DebugTriggerEmitter debug)
{
    private PlaceTree Places => (ctx.Tree ?? throw new InvalidOperationException("a keyed file is emitted where no unit tree is open")).Places;

    // ── Registration (Main start) ──────────────────────────────────────────────────────────────────────────────

    /// <summary>The registration of a relative/indexed connector (called from the core file registration, family <see cref="EmitFamily.FilesAndDeclaratives"/>): the host
    /// path, record width, access mode, and the key geometry — the RELATIVE KEY digit capacity (drives statuses 14/24, §2023:9.1.13.4/§2023:14.9.51.4 GR29a), or the prime +
    /// alternate key (offset, length) ranges of the record's character image (§2023:12.4.5.12 / §2023:12.4.5.6; offsets computed against the generated codec's deterministic
    /// layout).</summary>
    public ImmutableArray<EmitStmt> Registration(EmitBuilder b, FileModel file)
    {
        // ⛔ NO RECORD-LESS EARLY RETURN HERE. `if (file.Records.Count == 0) return;` would treat
        // an FD with no record description entries as "a SELECT with no FD", which the standard refutes twice: such an FD
        // is NOT "a SELECT with no FD", and §2023:13.4.5.3 SR3 makes it legal on this very format — SR7 takes
        // the permission back only for INDEXED. A legal RELATIVE file written without a level-01 would get no
        // connector at all and every verb on it would abort the run unit. The record-less decision belongs to the
        // ONE caller (FileRegistrationEmitter.FileRegistration), above the organization split, and every FD that
        // reaches emission carries a record area — §2023:14.9.30.4 GR6's implied description when none was written.
        var key = UseTierEmitter.FileKey(b, file, ctx.Tree?.Self);
        var assign = b.Constant(Str, file.AssignTarget);
        var access = b.Constant(Int, (int)file.AccessMode);   // FileAccessMode ordinals mirror the runtime KeyedAccess enum
        var optional = b.Constant(Flag, file.Optional);
        // A variable-length file registers its record-size bounds (ISO §2023:13.18.43.4 GR9/GR10) for the GR14/§2023:14.9.35
        // GR20 '44' boundary checks; the keyed frames already carry per-record lengths.
        bool vary = file.RecordSizeVaries;
        EmitExpr Bound(MethodTarget register, int position, int value) => FileRegistrationEmitter.Or(b, register, position, vary ? b.Constant(Int, value) : null);
        var list = ImmutableArray.CreateBuilder<EmitStmt>();
        if (file.Organization == FileOrganization.Relative)
        {
            var relative = RuntimeRefs.CobolFile.RegisterRelative;
            list.Add(b.Do(b.Call(relative, null, key, assign, b.Constant(Int, file.RecordWidth), optional, access, b.Constant(Int, file.RelativeKeyItem?.Pic?.Digits ?? 0),
                Bound(relative, 6, file.VaryMin), Bound(relative, 7, file.VaryMax), b.Constant(Str, file.SelectName), b.Constant(Int, ctx.Data.DialectLevel))));
            list.AddRange(seqIo.Registration.AreaRegistrations(b, file));   // §2023:14.9.30.4 GR15 + §2023:13.18.13.4 GR2
            return list.ToImmutable();
        }
        if (file.PrimeKey is not { } pk || KeyWindows(pk, file.FixedFormRecords) is not { } primeWindows)
        {
            list.Add(LoudStmt(b, $"indexed file '{file.CobolName}': RECORD KEY missing or not locatable in the record image (ISO §2023:12.4.5.12)"));
            return list.ToImmutable();
        }
        var indexed = RuntimeRefs.CobolFile.RegisterIndexed;
        list.Add(b.Do(b.Call(indexed, null, key, assign, b.Constant(Int, file.RecordWidth), optional, access, KeySegments(b, primeWindows),
            Bound(indexed, 6, file.VaryMin), Bound(indexed, 7, file.VaryMax), FileRegistrationEmitter.Or(b, indexed, 8, Collation(b, file.PrimeKeyCollation)),
            FileRegistrationEmitter.Or(b, indexed, 9, NationalSequence(b, file.PrimeKeyCollation)),
            b.Constant(Str, file.SelectName), b.Constant(Int, ctx.Data.DialectLevel))));
        // In the CONNECTOR'S order (ConnectorKeyIndex): the verbs below name a key by that index.
        var registrations = AlternateRegistrations(file);
        var add = RuntimeRefs.CobolFile.AddAlternateKey;
        foreach (int i in Enumerable.Range(0, registrations.Count).OrderBy(i => ConnectorKeyIndex(file, i)))
        {
            if (registrations[i] is not { } alternate)
            {
                list.Add(LoudStmt(b, $"indexed file '{file.CobolName}': ALTERNATE RECORD KEY '{file.AlternateKeys[i].Key.Face}' not locatable in the record image (ISO §2023:12.4.5.6)"));
                continue;
            }
            list.Add(b.Do(b.Call(add, null, UseTierEmitter.FileKey(b, file, ctx.Tree?.Self), KeySegments(b, alternate.Windows), b.Constant(Flag, alternate.Duplicates),
                FileRegistrationEmitter.Or(b, add, 3, Collation(b, alternate.Collation)), FileRegistrationEmitter.Or(b, add, 4, NationalSequence(b, alternate.Collation)),
                FileRegistrationEmitter.Or(b, add, 5, Suppression(b, alternate.Suppress)))));
        }
        list.AddRange(seqIo.Registration.AreaRegistrations(b, file));   // §2023:14.9.30.4 GR15 + §2023:13.18.13.4 GR2
        return list.ToImmutable();
    }

    /// <summary>One ALTERNATE RECORD KEY clause as the connector registers it: its byte windows, DUPLICATES, its §2023:12.4.5.7 collating sequence (null: native) and its
    /// §2023:12.4.5.6.4 GR6 SUPPRESS WHEN value (null: none).</summary>
    private sealed record AlternateRegistration(List<KeyWindowSpec> Windows, bool Duplicates, AlphabetDef? Collation, KeySuppression? Suppress);

    /// <summary>A record key's registration window: its byte offset and width, and the record whose layout locates it when a variable-length member of the record precedes
    /// it (<see cref="KeyWindow"/>).</summary>
    private sealed record KeyWindowSpec(int Offset, int Width, Place? LayoutOf);

    /// <summary>Each ALTERNATE RECORD KEY clause's registration, in declaration order; null for a key with no locatable window.</summary>
    private List<AlternateRegistration?> AlternateRegistrations(FileModel file)
    {
        var list = new List<AlternateRegistration?>(file.AlternateKeys.Count);
        for (int i = 0; i < file.AlternateKeys.Count; i++)
        {
            var (alt, dups, suppress, _) = file.AlternateKeys[i];
            if (KeyWindows(alt, file.FixedFormRecords) is not { } windows) { list.Add(null); continue; }
            list.Add(new AlternateRegistration(windows, dups, i < file.AlternateKeyCollations.Count ? file.AlternateKeyCollations[i] : null, suppress));
        }
        return list;
    }

    /// <summary>⛔ THE CONNECTOR'S KEY INDEX of the file's i-th ALTERNATE RECORD KEY clause; -1 (the prime key) and a
    /// non-indexed file's index pass through. The physical file's key table is the order the keys are registered in and
    /// <c>FixedFileAttributes.Conflicts</c> compares it positionally, so every description of one physical file must register the
    /// same keys in the same order whatever order its clauses were written in (§2023:12.4.5.3 GR1k) / §1985:IX.2.3.3 SR1 leave the
    /// clause order out of the specification) and whether or not its entry is EXTERNAL (one external connector is shared by every
    /// describer, and the verbs name a key by this index). The order is the keys' own physical descriptors: the byte windows
    /// numerically (so the usual entry, whose keys are written in record order, keeps its clause order), then DUPLICATES, collation
    /// and suppression value; never a data-name or a clause position. Equal descriptors keep declaration order and a key with no
    /// locatable window goes last.</summary>
    private int ConnectorKeyIndex(FileModel file, int clauseIndex)
    {
        if (clauseIndex < 0 || file.Organization != FileOrganization.Indexed) return clauseIndex;
        var registrations = AlternateRegistrations(file);
        var order = new KeyDescriptorOrder(ctx.Data.Configuration.Collating, ctx.Data.Configuration.NationalCollating);
        return Enumerable.Range(0, registrations.Count)
            .OrderBy(i => registrations[i], order)
            .ToList().IndexOf(clauseIndex);
    }

    /// <summary>The order of <see cref="ConnectorKeyIndex"/> over two keys' physical descriptors: each window's offset, width and whether a layout locates it (a window at a
    /// fixed position first), the number of windows, DUPLICATES (without first), the collating sequence (the program's, then an alphabet's by its name, then native; alphanumeric before national), and the
    /// suppression value (an alphanumeric value by its characters, then a national one, then none).</summary>
    private sealed class KeyDescriptorOrder(AlphabetDef? programCollation, AlphabetDef? nationalProgramCollation) : IComparer<AlternateRegistration?>
    {
        public int Compare(AlternateRegistration? x, AlternateRegistration? y)
        {
            if (x is not { } a || y is not { } b) return (x is null ? 1 : 0) - (y is null ? 1 : 0);
            for (int i = 0; i < Math.Min(a.Windows.Count, b.Windows.Count); i++)
            {
                int c = a.Windows[i].Offset.CompareTo(b.Windows[i].Offset);
                if (c == 0) c = a.Windows[i].Width.CompareTo(b.Windows[i].Width);
                if (c == 0) c = (a.Windows[i].LayoutOf is not null).CompareTo(b.Windows[i].LayoutOf is not null);
                if (c != 0) return c;
            }
            int n = a.Windows.Count.CompareTo(b.Windows.Count);
            if (n == 0) n = a.Duplicates.CompareTo(b.Duplicates);
            if (n == 0) n = CollationRank(a.Collation).CompareTo(CollationRank(b.Collation));
            if (n == 0) n = (a.Collation is { IsNational: true }).CompareTo(b.Collation is { IsNational: true });
            if (n == 0) n = string.CompareOrdinal(a.Collation?.Phrase, b.Collation?.Phrase);
            if (n == 0) n = SuppressionRank(a.Suppress).CompareTo(SuppressionRank(b.Suppress));
            return n != 0 ? n : string.CompareOrdinal(a.Suppress?.Value, b.Suppress?.Value);
        }

        private int CollationRank(AlphabetDef? def) => def is null ? 2
            : ReferenceEquals(def, def.IsNational ? nationalProgramCollation : programCollation) ? 0 : 1;

        private static int SuppressionRank(KeySuppression? s) => s is not { } v ? 2 : v.National ? 1 : 0;
    }

    /// <summary>A record key as the connector takes it — the array of its <c>KeySegment</c> byte windows in order (ISO §2023:12.4.5.12.4 GR2 / §2023:12.4.5.6.4 GR2: the
    /// SOURCE phrase's key is the concatenation of its data-name-2 operands; data-name-1's is one window), each with the record type's layout when a variable-length member
    /// precedes it.</summary>
    private ArrayInit KeySegments(EmitBuilder b, List<KeyWindowSpec> windows)
    {
        var ctor = RuntimeRefs.KeySegment.New;
        return b.ArrayInit(RuntimeRefs.Types.KeySegment, [.. windows.Select(w => (EmitExpr)b.New(ctor, b.Constant(Int, w.Offset), b.Constant(Int, w.Width),
            w.LayoutOf is { } record ? ContiguousLayout(b, Places, record) : b.Omitted(ctor, 2)))]);
    }

    /// <summary>⛔ THE LAYOUT OBJECT OF A VARIABLE-LENGTH RECORD (<c>CobolContiguousLayout</c>, the record struct's <c>__Contiguous</c>; DataDivision/GroupVarMembers), read through
    /// the record: the one layout that decomposes the record also locates a key a variable-length member precedes, so the two cannot disagree. The indexed key registrations
    /// and the SORT/MERGE key read it.</summary>
    internal static EmitExpr ContiguousLayout(EmitBuilder b, PlaceTree places, Place record)
    {
        var value = places.Read(record);
        if (value.Type is not ModuleType structType)
            throw new InvalidOperationException($"the record '{record.Item.CobolName}' a key's layout is read from is a {EmitTypeText.Format(value.Type)}, not a variable-length record struct");
        return b.Call(RecordStructMembers.ContiguousLayout(structType), value);
    }

    /// <summary>A record key's byte windows: one per segment of the key, in order — data-name-1's one, or each data-name-2 of the SOURCE phrase, whose
    /// concatenation IS the key (§2023:12.4.5.12.4 GR2 / §2023:12.4.5.6.4 GR2; kb/Work PB1099). Null when any segment has no locatable window.
    /// <para>⛔ EACH WINDOW IS IN BYTES: §2023:12.4.5.12.4 GR4 states key correspondence over "the
    /// identical BYTE POSITIONS", and <see cref="KeyWindow"/>'s offset is a byte offset — so the WIDTH is the item's
    /// byte extent too, which for a national item (PIC N(n)) is 2n, not n (§2023:13.18.60.4 GR8; D-N1).</para></summary>
    private List<KeyWindowSpec>? KeyWindows(Binding.Model.RecordKey key, bool fixedForm)
    {
        var windows = new List<KeyWindowSpec>(key.Segments.Count);
        for (int i = 0; i < key.Segments.Count; i++)
        {
            var segment = key.Segments[i];
            if (KeyWindow(segment, key.OccurrenceOf(i), fixedForm) is not var (off, layoutOf)) return null;
            windows.Add(new KeyWindowSpec(off, segment.ByteWidth, layoutOf));
        }
        return windows;
    }

    /// <summary>A record key's registration window (§2023:12.4.5.12 / §2023:12.4.5.6): its byte offset and, when a
    /// variable-length member of its record precedes it, the record whose layout locates it — the offset is then
    /// the key's FIXED-run offset and the connector locates the key per record (docs/CONFORMANCE.md
    /// §3 D-KWV). ONE reader, <see cref="Binding.Model.FileKeyMatching.KeyWindowOf"/>, the same one the SORT/MERGE
    /// key and the §2023:12.4.5.12.3 SR4 / §2023:12.4.5.6.3 SR5 screens read. Null when the key has no locatable window.</summary>
    private (int Offset, Place? LayoutOf)? KeyWindow(Binding.Model.DataItem key, IReadOnlyList<int> occurrence, bool fixedForm)
    {
        var root = key.Root;
        if (Binding.Model.FileKeyMatching.KeyWindowOf(root, key, key.ByteWidth, occurrence) is { FollowsVariable: true } win
            && places.Of(root) is { } place)
            // ⛔ In a file of FIXED-length records (D-FRA (vi)) every record has the one fixed form, so the key sits at
            // ONE position — the fixed-run offset plus the MAXIMUM extent of every member that precedes it
            // (KeyWindow.MaxEnd less the key's own width) — and registers as a plain window, exactly the window a
            // second program describing the same file with plain fields declares (§2023:9.1.6, §2023:14.9.27.4 GR10).
            return fixedForm ? ((int)(win.MaxEnd - key.ByteWidth), null) : (win.Offset, place);
        // Every other key keeps the area offset it has always registered (§2023:12.4.5.12.4 GR4's byte positions).
        return Binding.Model.RecordLayout.OffsetOf(key, occurrence) is { } off ? (off, null) : null;
    }

    /// <summary>The §2023:12.4.5.7 key collating sequence as a runtime <c>CobolCollation</c> (<see cref="ObjectComputerEmit.CollationOf"/> against the program
    /// collating sequence of the alphabet's class), or null for native order, which the registration leaves out.</summary>
    private EmitExpr? Collation(EmitBuilder b, AlphabetDef? def) =>
        ObjectComputerEmit.CollationOf(b, ctx.RequiredTree("a key's collating sequence"), ctx.Data.Configuration, def, national: def is { IsNational: true });

    /// <summary>True beside a national key's sequence, which orders the key's national character positions (§2023:12.4.5.7.4 GR3 and GR6); null, left out of
    /// the registration, for every other key.</summary>
    private static EmitExpr? NationalSequence(EmitBuilder b, AlphabetDef? def) => def is { IsNational: true } ? b.Constant(Flag, true) : null;

    /// <summary>§2023:12.4.5.6.4 GR6's key suppression value, already sized to the key (FileControlBinder.KeySuppressionOf), or null for none: the connector compares key
    /// IMAGES, so a national key's value rides the ONE national serializer (<c>NationalImage.Bytes</c>).</summary>
    private static EmitExpr? Suppression(EmitBuilder b, KeySuppression? suppress) =>
        suppress is not { } s ? null
            : s.National ? b.Call(RuntimeRefs.NationalImage.Bytes, null, b.Constant(Str, s.Value)) : b.Constant(Str, s.Value);

    // ── READ (ISO §2023:14.9.30) ────────────────────────────────────────────────────────────────────────────────────

    public ImmutableArray<EmitStmt> EmitRead(BoundKeyedRead rd)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var b = ctx.RequiredTree("an input-output statement").Builder;
        using var family = b.Family(EmitFamily.FileInputOutput);
        FileModel file = rd.File;
        var key = FileOperands.Key(ctx, b, file);
        int id = ctx.Names.Ordinal(NameSequence.Keyed);
        var st = b.NewLocal(NameStems.KeyedStatus.At(id), Str);
        var img = b.NewLocal(NameStems.KeyedImage.At(id), Str);
        // The RECORD AREA is the LARGEST record description (PlaceTable.RecordArea, §2023:13.18.33.4
        // GR3 — multi-01 FDs share one area; a READ makes the record available in the WHOLE area, so a shorter Records[0] must not
        // truncate the splice — RL106A's 56/102-char pair left a stale tail).
        Place? area = places.RecordArea(file);

        if (rd.Kind == ReadKind.Random && file.Organization == FileOrganization.Relative)
        {
            // §2023:14.9.30.4 GR29 — the random read positions to the RRN held by the RELATIVE KEY item. The slot number
            // travels through the TYPED field (PIC-aware by construction — the field IS a scaled long), never a
            // byte decode (the legacy proved byte-decoding COMP relative keys breaks; brief §2.1).
            if (Rrn(file) is not { } rrn)
            {
                body.Add(LoudStmt(b, $"relative READ on '{file.CobolName}' without a resolvable RELATIVE KEY item"));
                body.AddRange(debug.LandAfterAction());
                return body.ToImmutable();
            }
            body.Add(b.Do(b.Call(RuntimeRefs.CobolFile.SetRelativeKey, null, key, rrn)));
        }
        // §2023:9.1.16 record-lock governance (Phase 4d): EVERY read is governed — 51 when another connector holds
        // the record's lock (unless IGNORING LOCK), else the WITH LOCK / AUTOMATIC lock is acquired. It lands
        // BEFORE the success block so a 51 denial leaves the record area untouched (not made available).
        // ⛔ UNCONDITIONALLY. Governance is a RUN-TIME fact — §2023:9.1.15 lets an OPEN statement's
        // own SHARING phrase override the file control entry — so no property of the SELECT or of this
        // statement can decide it. And the runtime GOVERNS EVERY CONNECTOR, not only the ones that opted in:
        // a connector absent from the posture map is given §2023:12.4.5.9.4 GR1b 2.'s implementor default and the
        // same governed body runs — falling through to an ungoverned body would let a clause-less
        // connector read, rewrite and DELETE records another connector holds locked.
        // ⛔ THE GOVERNED SHAPE IS PER FORMAT, NOT PER ORGANIZATION. A Format-1 NEXT/PREVIOUS
        // walk routes through the ONE governed Format-1 read the sequential emitter also renders, because
        // §2023:14.9.30.4 GR22's ADVANCING ON LOCK skip-scan RE-EXECUTES the read and so has to own the read itself;
        // the loop exists on both arms, so `rd.Locks.AdvancingOnLock` is never dropped here.
        // A Format-2 random read has no next record to advance to and no ADVANCING phrase in its general
        // format (§2023:14.9.30.2), so it keeps the post-read adjustment.
        // `var st = Read(..., out var img)`: Roslyn lays the declared local out before the expression variable of its initializer.
        body.Add(b.LocalDecl(st));
        body.Add(b.LocalDecl(img));
        var (retryKind, retryAmount) = seqIo.Retry(b, rd.Locks.Retry);
        switch (rd.Kind)
        {
            case ReadKind.Next:
            case ReadKind.Previous:
            {
                var read = RuntimeRefs.CobolFile.ReadShared;
                var types = read.Definition.ParameterTypes;
                body.Add(b.Do(b.Store(b.LocalAt(st), b.Call(read, null, key, b.Constant(types[1], rd.Kind == ReadKind.Previous),
                    FileOperands.EnumArg(b, read, 2, FileOperands.Lock(rd.Locks.Lock)), b.Constant(types[3], rd.Locks.AdvancingOnLock), b.Constant(types[4], rd.Locks.IgnoringLock),
                    FileOperands.EnumArg(b, read, 5, retryKind), retryAmount, b.AddressOf(b.LocalAt(img), EmitRefKind.Out)))));
                break;
            }
            default:
            {
                // Indexed Format 2: the key VALUE is the key field's current content in the record area
                // (§2023:14.9.30.4 GR32) — pass the area image; the connector slices the key-of-reference range.
                // ⛔ ONE CALL, NOT A READ FOLLOWED BY A GOVERNANCE PATCH: §2023:14.9.30.4 GR10 a)/d)
                // require the file position indicator and the key of reference to be UNCHANGED when the record
                // operation conflict condition arises, so the governed entry has to own the retrieval and decide
                // BEFORE it, for EVERY connector — §2023:9.1.16's inaccessibility is not conditioned on the
                // reading connector's own LOCK MODE clause.
                var keyImage = seqIo.Released.RecordAreaSendImage(file) ?? b.Constant(Str, "");   // the WHOLE area
                var keyExtents = area is not null ? seqIo.Released.SentExtents(area) : null;
                var read = RuntimeRefs.CobolFile.ReadKeyedShared;
                var types = read.Definition.ParameterTypes;
                body.Add(b.Do(b.Store(b.LocalAt(st), b.Call(read, null, key, b.Constant(types[1], ConnectorKeyIndex(file, rd.KeyIndex)), keyImage,
                    FileOperands.EnumArg(b, read, 3, FileOperands.Lock(rd.Locks.Lock)), b.Constant(types[4], rd.Locks.IgnoringLock),
                    FileOperands.EnumArg(b, read, 5, retryKind), retryAmount, b.AddressOf(b.LocalAt(img), EmitRefKind.Out),
                    keyExtents ?? b.Constant(types[8], null)))));
                break;
            }
        }
        EmitExpr Status() => b.Load(b.LocalAt(st));
        body.Add(b.If(IoStatusClass.Successful(b, Status()), b.Block(Landing())));
        ImmutableArray<EmitStmt> Landing()
        {
            // THE ONE record-landing protocol (ReadEmitter.EmitRecordLanding): the area store, then §2023:9.1.13.6
            // item 4 b)'s verdict on the landed record, held in the statement's own status local, which every later
            // phrase test reads. The record area therefore HOLDS the landed record after that '34' — an unsuccessful
            // READ's area content is undefined (§2023:14.9.30.4 GR18), so it is within the standard; the area-untouched
            // posture is for the denials that come BEFORE the landing (a '51', above), and ReadEmitter.EmitRead states
            // the exception. The success-only steps (the DEPENDING length, GR25's RELATIVE KEY store for a READ that
            // retrieves sequentially) follow the verdict.
            var landing = seqIo.Read.EmitRecordLanding(file, b.Load(b.LocalAt(img)), new ReadEmitter.ReadVerdict.StatusLocal(st), out bool judged);
            bool sequentialRetrieval = rd.Kind != ReadKind.Random;
            if (!judged) return [.. landing, .. seqIo.Read.EmitSuccessfulLanding(file, sequentialRetrieval)];
            return [.. landing, b.If(IoStatusClass.Successful(b, Status()), b.Block(seqIo.Read.EmitSuccessfulLanding(file, sequentialRetrieval)))];
        }
        if (seqIo.EmitStoreFileStatus(file) is { } statusStore) body.Add(statusStore);
        body.AddRange(seqIo.EmitUseHook(file, "READ", out var hook, atEndHandled: rd.AtEnd is not null, invalidKeyHandled: rd.InvalidKey?.Invalid is not null));

        // The §2023:9.1.14 / §2023:14.9.30.4 GR24 transfer-of-control branches, uniform across the read kinds (a phrase
        // whose status family cannot arise for this kind — e.g. INVALID KEY on a sequential read — is simply
        // dead, the leniency-tolerant rendering of a CCVS-misplaced phrase): '2x' → INVALID KEY imperative;
        // '0x' (success) → INTO move + NOT AT END / NOT INVALID KEY; '1x' (10/14, the at-end family,
        // §2023:9.1.13.4) → AT END imperative; any other unsuccessful status takes NO branch — §2023:14.9.30.4 GR13
        // ignores both phrases when neither condition occurs and GR13 b) routes it through §2023:9.1.12's
        // exception processing. That includes GR21's '46', a LOGIC ERROR (§2023:9.1.13.7 GR6), not the at end
        // condition GR24 is conditioned on; the determination is on IoStatusClass (kb/Work PB810).
        bool into = rd.IntoMove is not null && area is not null;
        bool hasInv = rd.InvalidKey?.Invalid is not null;
        Block? invalid = hasInv ? b.Block(statements.EmitStatementList(rd.InvalidKey!.Invalid!).Statements) : null;
        bool fires = debug.HasAfterAction;
        EmitStmt? success = null;
        if (into || rd.NotAtEnd is not null || rd.InvalidKey?.NotInvalid is not null || fires)
            success = b.If(IoStatusClass.Successful(b, Status()), b.Block(Delivered()));
        ImmutableArray<EmitStmt> Delivered()
        {
            var arm = ImmutableArray.CreateBuilder<EmitStmt>();
            // GR4 b) — READ INTO is READ then MOVE THE CURRENT RECORD (the §2023:13.18.43.4 GR16 slice of the
            // record area, never the padded area): the BOUND move, built by the SAME binder call the
            // sequential arm makes.
            // X3.23-1985 USE FOR DEBUGGING general rules 5 d / 6 c: the INTO phrase ran, so its receiver's section runs; rule 2 b: a READ that
            // delivered a record runs its file-name section, with the record read in DEBUG-CONTENTS (D20).
            if (into) arm.AddRange(move.Emit(rd.IntoMove!));
            using (debug.OweAfterAction())
            {
                if (rd.NotAtEnd is { } nae) arm.AddRange(seqIo.EmitNotPhrase(nae));                  // §2023:14.9.30 — NOT AT END on success
                if (rd.InvalidKey?.NotInvalid is { } nik) arm.AddRange(seqIo.EmitNotPhrase(nik));    // §2023:9.1.14 — success only
            }
            arm.AddRange(debug.LandAfterActionKeeping());   // after the NOT phrases, which are inside the READ; kept for the arm below: a READ that delivered none runs the section too unless an AT END / INVALID KEY statement ran
            return arm.ToImmutable();
        }
        if (invalid is not null) body.Add(b.If(IoStatusClass.InvalidKey(b, Status()), invalid, success is null ? null : b.Block(success)));
        else if (success is not null) body.Add(success);
        if (rd.AtEnd is { } at)
            body.Add(b.If(IoStatusClass.AtEnd(b, Status()), b.Block(statements.EmitStatementList(at).Statements)));   // §2023:14.9.30.4 GR24c
        // X3.23-1985 USE FOR DEBUGGING general rule 2 b: an unsuccessful READ that ran neither its INVALID KEY nor its AT END statement still
        // runs the file-name section, after the USE procedure above (D20).
        if (debug.HasFileNameAfterAction)
        {
            var ran = IoStatusClass.Successful(b, Status());
            if (hasInv) ran = b.Logical(LogicalOp.OrElse, ran, IoStatusClass.InvalidKey(b, Status()));
            if (rd.AtEnd is not null) ran = b.Logical(LogicalOp.OrElse, ran, IoStatusClass.AtEnd(b, Status()));
            body.Add(b.If(b.Unary(UnaryOp.Not, ran), b.Block(debug.LandFileNameAfterFailure())));
        }
        debug.DiscardAfterAction();
        return body.ToImmutable();
    }

    // ── WRITE (ISO §2023:14.9.51) ───────────────────────────────────────────────────────────────────────────────────

    public ImmutableArray<EmitStmt> EmitWrite(BoundKeyedWrite wr)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var b = ctx.RequiredTree("an input-output statement").Builder;
        using var family = b.Family(EmitFamily.FileInputOutput);
        FileModel file = wr.File;
        var key = FileOperands.Key(ctx, b, file);
        if (wr.FromMove is { } fromMove) body.AddRange(seqIo.FromMove(b, file, move.Emit(fromMove)));   // §2023:14.9.51.4 GR5a — the BOUND implicit MOVE
        else body.AddRange(seqIo.Released.ImplicitRecordMove(file, wr.Record));   // §2023:14.9.51.4 GR8 a — the FILE phrase's
        body.AddRange(debug.LandBeforeIo());   // X3.23-1985 USE FOR DEBUGGING general rule 5 a / 6 a: after the FROM move, before the I-O (docs/CONTROL_FLOW_DESIGN.md D20)
        if (file.Organization == FileOrganization.Relative && file.AccessMode != FileAccessMode.Sequential)
        {
            // §2023:14.9.51.4 GR29b/GR32 — random/dynamic: the runtime element pre-set the RELATIVE KEY item with the
            // RRN to write; read it through the typed field.
            if (Rrn(file) is not { } rrn)
            {
                body.Add(LoudStmt(b, $"relative WRITE on '{file.CobolName}' without a resolvable RELATIVE KEY item"));
                return body.ToImmutable();
            }
            body.Add(b.Do(b.Call(RuntimeRefs.CobolFile.SetRelativeKey, null, key, rrn)));
        }
        int id = ctx.Names.Ordinal(NameSequence.Keyed);
        var st = b.NewLocal(NameStems.KeyedStatus.At(id), Str);
        var wimg = seqIo.Released.SentRecordImage(file, wr.Record);   // THE ONE record-area channel (D-WRT1, PB1907)
        // §2023:9.1.16/§2023:14.9.51.4 GR10-GR11 (P10 Step 8): EVERY keyed WRITE routes through the governed entry — single
        // locking releases the connector's prior lock, WITH LOCK locks the record written. Unconditional:
        // only the runtime can see an OPEN's own SHARING phrase (§2023:9.1.15), and it governs
        // every connector. §2023:13.18.43.4 GR13a rides in `lenArg`.
        var (retryKind, retryAmount) = seqIo.Retry(b, wr.Retry);
        var lenArg = LengthArg(b, file, wr.Record);   // an 85 format 3 record no shorter than its keys
        // The LINAGE page rides the governed entry through the SAME helper the sequential surface uses; for a
        // keyed FD it renders `null` because ISO §2023:13.4.5.2 Format 2 (relative-or-indexed) carries no
        // linage-clause — derived from the file model, never a hand-written null here.
        // §2023:14.9.51.4 GR4 — the released record is also available as a record of the other files of a SAME RECORD AREA
        // clause: held in a local so the statement and the store after it see the SAME record.
        body.AddRange(seqIo.Released.BeginReleasedRecord(file, wr.Record, ref wimg, out var released));
        var write = RuntimeRefs.CobolFile.WriteShared;
        var types = write.Definition.ParameterTypes;
        var extents = seqIo.Released.SentExtents(wr.Record);
        // A keyed WRITE has no ADVANCING phrase, so the call leaves `advance` out: a record with an extent table passes `areaExtents` after the omitted argument, by name
        // (OmittedArgument), and one without leaves both to their defaults.
        body.Add(b.LocalDecl(st, b.Call(write, null, key, wimg, lenArg,
            FileOperands.EnumArg(b, write, 3, FileOperands.Lock(wr.Lock)), FileOperands.EnumArg(b, write, 4, retryKind), retryAmount,
            seqIo.Registration.LinageArg(b, file), b.Omitted(write, 7), extents ?? b.Omitted(write, 8),
            b.Omitted(write, 9), b.Omitted(write, 10), ReleasedRecordEmitter.ImplicitRecordArg(b, write, 11, file, wr.Record))));
        body.AddRange(seqIo.Released.EndReleasedRecord(file, wr.Record, released, lenArg));
        // §2023:14.9.51.4 GR29a/GR30 — sequential access (incl. EXTEND): the released RRN is MOVEd into the RELATIVE KEY
        // item during execution of the WRITE.
        if (file.AccessMode == FileAccessMode.Sequential && seqIo.Read.StoresRelativeKey(file))
            body.Add(b.If(IoStatusClass.Successful(b, b.Load(b.LocalAt(st))), b.Block(seqIo.Read.EmitRelativeKeyStore(file))));
        if (seqIo.EmitStoreFileStatus(file) is { } statusStore) body.Add(statusStore);
        body.AddRange(seqIo.EmitUseHook(file, "WRITE", out var hook, invalidKeyHandled: wr.InvalidKey?.Invalid is not null));
        body.AddRange(seqIo.InvalidPhrase(b, st, wr.InvalidKey));
        return body.ToImmutable();
    }

    // ── REWRITE (ISO §2023:14.9.35) ─────────────────────────────────────────────────────────────────────────────────

    public ImmutableArray<EmitStmt> EmitRewrite(BoundKeyedRewrite rw)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var b = ctx.RequiredTree("an input-output statement").Builder;
        using var family = b.Family(EmitFamily.FileInputOutput);
        FileModel file = rw.File;
        var key = FileOperands.Key(ctx, b, file);
        if (rw.FromMove is { } fromMove) body.AddRange(seqIo.FromMove(b, file, move.Emit(fromMove)));   // §2023:14.9.35.4 GR7a — the BOUND implicit MOVE
        else body.AddRange(seqIo.Released.ImplicitRecordMove(file, rw.Record));   // §2023:14.9.35.4 GR9 — the FILE phrase's
        body.AddRange(debug.LandBeforeIo());   // X3.23-1985 USE FOR DEBUGGING general rule 5 a / 6 a: after the FROM move, before the I-O (docs/CONTROL_FLOW_DESIGN.md D20)
        if (file.Organization == FileOrganization.Relative && file.AccessMode != FileAccessMode.Sequential)
        {
            // §2023:14.9.35.4 GR21 — random/dynamic: the slot to replace is named by the RELATIVE KEY item.
            if (Rrn(file) is not { } rrn)
            {
                body.Add(LoudStmt(b, $"relative REWRITE on '{file.CobolName}' without a resolvable RELATIVE KEY item"));
                return body.ToImmutable();
            }
            body.Add(b.Do(b.Call(RuntimeRefs.CobolFile.SetRelativeKey, null, key, rrn)));
        }
        int id = ctx.Names.Ordinal(NameSequence.Keyed);
        var st = b.NewLocal(NameStems.KeyedStatus.At(id), Str);
        var rimg = seqIo.Released.SentRecordImage(file, rw.Record);   // THE ONE record-area channel (D-WRT1, PB1907)
        // §2023:9.1.16/§2023:14.9.35.4 GR11-GR12 (P10 Step 8): EVERY keyed REWRITE routes through the governed entry —
        // another connector's lock on the target blocks it (RETRY re-checks, else 51; the record is unrewritten).
        // Unconditional: the OPEN's own SHARING phrase (§2023:9.1.15) is invisible here, and the
        // runtime body (§2023:13.18.43.4 GR13a / §2023:14.9.35.4 GR20) governs every connector, opted in or not.
        var (retryKind, retryAmount) = seqIo.Retry(b, rw.Retry);
        var lenArg = LengthArg(b, file, rw.Record);   // an 85 format 3 record no shorter than its keys
        // §2023:14.9.35.4 GR6 — the released record is also available as a record of the other files of a SAME RECORD AREA
        // clause: held in a local so the statement and the store after it see the SAME record.
        body.AddRange(seqIo.Released.BeginReleasedRecord(file, rw.Record, ref rimg, out var released));
        var rewrite = RuntimeRefs.CobolFile.RewriteShared;
        var types = rewrite.Definition.ParameterTypes;
        var extents = seqIo.Released.SentExtents(rw.Record);
        body.Add(b.LocalDecl(st, b.Call(rewrite, null, key, rimg, lenArg,
            FileOperands.EnumArg(b, rewrite, 3, FileOperands.Lock(rw.Lock)), FileOperands.EnumArg(b, rewrite, 4, retryKind), retryAmount,
            extents ?? b.Constant(types[6], null), b.Constant(types[7], false), b.Constant(types[8], RecordFormat.BySelectWhen),
            ReleasedRecordEmitter.ImplicitRecordArg(b, rewrite, 9, file, rw.Record))));
        body.AddRange(seqIo.Released.EndReleasedRecord(file, rw.Record, released, lenArg));
        if (seqIo.EmitStoreFileStatus(file) is { } statusStore) body.Add(statusStore);
        body.AddRange(seqIo.EmitUseHook(file, "REWRITE", out var hook, invalidKeyHandled: rw.InvalidKey?.Invalid is not null));
        body.AddRange(seqIo.InvalidPhrase(b, st, rw.InvalidKey));
        return body.ToImmutable();
    }

    // ── DELETE RECORD / DELETE FILE (ISO §2023:14.9.10) ─────────────────────────────────────────────────────────────

    public ImmutableArray<EmitStmt> EmitDelete(BoundKeyedDelete del)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var b = ctx.RequiredTree("an input-output statement").Builder;
        using var family = b.Family(EmitFamily.FileInputOutput);
        FileModel file = del.File;
        var key = FileOperands.Key(ctx, b, file);
        if (file.Organization == FileOrganization.Relative && file.AccessMode != FileAccessMode.Sequential)
        {
            // §2023:14.9.10.4 GR4 — relative random/dynamic deletes the record named by the RELATIVE KEY item.
            if (Rrn(file) is not { } rrn)
            {
                body.Add(LoudStmt(b, $"relative DELETE on '{file.CobolName}' without a resolvable RELATIVE KEY item"));
                body.AddRange(debug.LandAfterAction());
                return body.ToImmutable();
            }
            body.Add(b.Do(b.Call(RuntimeRefs.CobolFile.SetRelativeKey, null, key, rrn)));
        }
        // §2023:14.9.10.4 GR3 — indexed random/dynamic deletes by the PRIME RECORD KEY's current content; DELETE carries
        // no record operand, so the key value is sliced from the record area image (GR8 — the area is unchanged).
        // The RECORD AREA is the LARGEST record description (PlaceTable.RecordArea, §2023:13.18.33.4
        // GR3 — multi-01 FDs share one area; a READ makes the record available in the WHOLE area, so a shorter Records[0] must not
        // truncate the splice — RL106A's 56/102-char pair left a stale tail).
        Place? area = places.RecordArea(file);
        var image = seqIo.Released.RecordAreaSendImage(file) ?? b.Constant(Str, "");   // the WHOLE area
        var areaExtents = area is not null ? seqIo.Released.SentExtents(area) : null;
        int id = ctx.Names.Ordinal(NameSequence.Keyed);
        var st = b.NewLocal(NameStems.KeyedStatus.At(id), Str);
        // §2023:9.1.16/§2023:14.9.10.4 GR6-GR7 (P10 Step 8): EVERY DELETE routes through the governed entry — a record
        // locked by another connector shall not be deleted (RETRY re-checks, else 51). Unconditional: the runtime governs the removal for EVERY connector, opted in or not — which
        // is what stops a clause-less connector DELETING a record another one holds locked.
        var (retryKind, retryAmount) = seqIo.Retry(b, del.Retry);
        var delete = RuntimeRefs.CobolFile.DeleteShared;
        var types = delete.Definition.ParameterTypes;
        body.Add(b.LocalDecl(st, b.Call(delete, null, key, image, FileOperands.EnumArg(b, delete, 2, retryKind), retryAmount,
            areaExtents ?? b.Constant(types[4], null))));
        if (seqIo.EmitStoreFileStatus(file) is { } statusStore) body.Add(statusStore);
        body.AddRange(seqIo.EmitUseHook(file, "DELETE", out var hook, invalidKeyHandled: del.InvalidKey?.Invalid is not null));
        using (debug.OweAfterAction()) body.AddRange(seqIo.InvalidPhrase(b, st, del.InvalidKey));
        body.AddRange(debug.LandAfterAction());   // §1985:XV.3.2.4 GR2 c: "after the execution of any DELETE or START statement" — the USE procedure and the INVALID KEY phrases are part of it
        return body.ToImmutable();
    }

    public ImmutableArray<EmitStmt> EmitDeleteFile(BoundKeyedDeleteFile df)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var b = ctx.RequiredTree("an input-output statement").Builder;
        using var family = b.Family(EmitFamily.FileInputOutput);
        var key = FileOperands.Key(ctx, b, df.File);
        // §2023:14.9.10 Format 2 applies to EVERY organization (GR13/GR14/GR16): the sequential connector now
        // exposes its host path, so the runtime DeleteFile handles it uniformly with relative/indexed (DEVLOG
        // 612, Phase-4 track d). After a successful delete, the same name's next OPEN INPUT reports '35'
        // (file not available) — the golden's round-trip. GR12's multiple file-names are bound as one
        // BoundKeyedDeleteFile per name, so this emitter always sees exactly one.
        int id = ctx.Names.Ordinal(NameSequence.Keyed);
        var st = b.NewLocal(NameStems.KeyedStatus.At(id), Str);
        // A RETRY phrase re-attempts the §2023:14.9.10.4 GR15 file-sharing-conflict check ('62' — the physical file
        // open by another connector); the plain form keeps the existing single-attempt entry. The OVERRIDE
        // phrase (GR18) travels to the runtime as the flag that suppresses the fixed-file-attribute match —
        // it must be CARRIED even while the validated set is empty, or a future non-empty set silently checks
        // a program that wrote OVERRIDE precisely to opt out.
        if (df.Retry is { } retry)
        {
            var (retryKind, retryAmount) = seqIo.Retry(b, retry);
            var delete = RuntimeRefs.CobolFile.DeleteFile_String_FileRetryKind_Int64_Boolean;
            body.Add(b.LocalDecl(st, b.Call(delete, null, key, FileOperands.EnumArg(b, delete, 1, retryKind), retryAmount, b.Constant(delete.Definition.ParameterTypes[3], df.Override))));
        }
        else
            body.Add(b.LocalDecl(st, b.Call(RuntimeRefs.CobolFile.DeleteFile_String_Boolean, null, key, b.Constant(RuntimeRefs.CobolFile.DeleteFile_String_Boolean.Definition.ParameterTypes[1], df.Override))));
        if (seqIo.EmitStoreFileStatus(df.File) is { } statusStore) body.Add(statusStore);
        // §2023:14.9.10.4 GR20b: the enabled level-3 EC-I-O for the status is set to exist EVEN when the ON
        // EXCEPTION phrase is written — the phrase suppresses only the selection of a WHEN phrase or USE declarative and the
        // fatal default (GR20c; §2023:9.1.13.1, which includes the '05' of an absent file), so EXCEPTION-STATUS is
        // current inside the statement's phrases.
        body.AddRange(seqIo.EmitUseHook(df.File, "DELETE FILE", out var hook, onExceptionHandled: df.OnException is not null));
        // §2023:9.1.13.1/§2023:14.9.10: ON EXCEPTION runs on an unsuccessful completion; '05' (absent file) is a SUCCESSFUL
        // completion (GR14) and takes the NOT ON EXCEPTION path (GR21 b). A statement with no ON EXCEPTION phrase leaves the
        // EC-I-O-WARNING that '05' raised to a WHEN phrase or a USE declarative, and one that ran it means "the
        // imperative-statement in that phrase is not executed" (§2023:14.6.13.1.4 2)/3)), which ConditionalPhrase asks for every
        // statement.
        using (debug.OweAfterAction())
            body.AddRange(ConditionalPhrase.Pair(b, statements, IoStatusClass.Unsuccessful(b, b.Load(b.LocalAt(st))), df.OnException, df.NotOnException,
                new NotPhraseNodes(IoStatusClass.Successful(b, b.Load(b.LocalAt(st))), ComplementsPhrase: false, Gate: null)));
        body.AddRange(debug.LandAfterAction());   // §1985:XV.3.2.4 GR2 c: a DELETE statement that references file-name-1, after its USE procedure and phrases
        return body.ToImmutable();
    }

    // ── START (ISO §2023:14.9.41) ───────────────────────────────────────────────────────────────────────────────────

    public ImmutableArray<EmitStmt> EmitStart(BoundKeyedStart sta)
    {
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        var b = ctx.RequiredTree("an input-output statement").Builder;
        using var family = b.Family(EmitFamily.FileInputOutput);
        FileModel file = sta.File;
        var key = FileOperands.Key(ctx, b, file);
        int id = ctx.Names.Ordinal(NameSequence.Keyed);
        var st = b.NewLocal(NameStems.KeyedStatus.At(id), Str);
        if (sta.Mode != KeyedStartMode.Key)
            body.Add(b.LocalDecl(st, b.Call(RuntimeRefs.CobolFile.StartFirstLast, null, key, b.Constant(Flag, sta.Mode == KeyedStartMode.Last))));
        else if (file.Organization == FileOrganization.Relative)
        {
            // §2023:14.9.41.4 GR9/GR10 — numeric comparison against the RELATIVE KEY item's value (typed read).
            var rrn = NumericRenderer.HostInt64Node(num.FieldNum(sta.Operand!));
            body.Add(b.LocalDecl(st, b.Call(RuntimeRefs.CobolFile.StartRelative, null, key, b.Constant(Str, Emit.CSharpOperators.Spell(sta.Op)), rrn)));
        }
        else
        {
            // ⛔ §2023:14.9.41.4 GR17a SOURCES THE SEARCH KEY FROM THE RECORD AREA, NOT FROM data-name-1:
            // "The specified key is set up by moving the relevant parts of the record area into
            // a temporary data area." The "specified key" is GR16's KEY OF REFERENCE — "The key specified in the
            // KEY phrase, or that shares a leftmost character with the data item specified in the KEY phrase,
            // becomes the key of reference" — so the relevant parts are THAT key's character positions in the
            // area, and data-name-1's role ends at naming the key and (GR17 b)) supplying a default length.
            // The area image therefore travels, and the connector slices the key of reference out of it with the
            // SAME `KeyOf` the random READ (§2023:14.9.30.4 GR32) and DELETE (§2023:14.9.10.4 GR3) use — one extraction,
            // three verbs, and a SOURCE-phrase key's several "parts" (§2023:12.4.5.12.4 GR2) fall out of it.
            // Sending `StorageImage.Of(sta.Operand)` instead would agree with the rule only while the
            // temporary area is at most as long as data-name-1: a LENGTH count that reaches PAST the operand into
            // the rest of the key would invent SPACES for the characters the record area actually holds.
            // GR17 b) fixes only the LENGTH of that area — "the length specified in the LENGTH clause, if
            // specified, or else the length of record-key-name-1, if specified, or else the length of
            // data-name-1" — which is what `len` below renders, and GR14 bounds it by the key's own length.
            // The key comparison collates NATIVE at COBOL-85 (§2023:12.4.5.7 file collating; the program collating
            // sequence does NOT silently apply to keys — brief risk note).
            // ⛔ §2023:14.9.41.4 GR13 COUNTS THE OPERAND'S OWN CHARACTER POSITIONS, AND THE CONNECTOR SLICES BYTES:
            // "If data-name-1 or record-key-name-1 is of class alphanumeric,
            // arithmetic-expression-1 is the number of alphanumeric character positions; if data-name-1 or
            // record-key-name-1 is of class national, arithmetic-expression-1 is the number of national character
            // positions." A national position is TWO bytes (§2023:13.18.60.4 GR8; D-N1), so the count is scaled here,
            // once, at the one place the two units meet — and the key VALUE goes through THE ONE storage channel,
            // never its carrier, or the connector would compare one byte per position against a two-byte window.
            // GR17e's comparison per §2023:8.8.4.2.9 is satisfied by the byte compare: UTF-16BE pair order IS code-unit
            // order over the BMP repertoire §2023:8.5.1.4 admits (CONFORMANCE.md items 33/188).
            // A record-key-name (sta.NamedKey) has the class of data-name-2 (§2023:12.4.5.12.3 SR5 / §2023:12.4.5.6.3 SR6) and
            // its length is the concatenation's (GR17 b) — kb/Work PB1099.
            int natBytes = NationalWindow.PositionsOf(sta.NamedKey?.CategorySource ?? sta.Operand!.Item) is not null
                ? NationalImage.BytesPerNational : 1;
            // ⛔ §2023:14.9.41.4 GR14 IS ASKED OF arithmetic-expression-1 ITSELF, SO THE VALUE TRAVELS UNNARROWED:
            // "If arithmetic-expression-1 does not evaluate to a positive nonzero integer that is
            // less than or equal to the length of the associated key, the I-O status value … is set to '23'". The
            // former int cast of `Align(expr, 0)` truncated 2.5 to 2 and wrapped 4294967297 to 1 before the connector's
            // bound test ran, so both positioned with '00'. The lanes are the SET landing's (SetNodes): the exact
            // scaled Int128 with its scale, the SDIDI value, or the native double — the fraction and the magnitude both survive.
            var len = sta.Length is { } le
                ? StartLength(b, num.LandedAmount(num.Render(le, ReceiverContext.None)), natBytes)
                : b.Call(RuntimeRefs.StartKeyLength.OfWidth, null, b.Constant(Int, sta.NamedKey?.ByteWidth ?? sta.Operand!.Item.ByteWidth));
            var areaImage = seqIo.Released.RecordAreaSendImage(file) ?? b.Constant(Str, "");   // THE ONE record-area channel, the WHOLE area
            var areaExtents = places.RecordArea(file) is { } extentArea
                ? seqIo.Released.SentExtents(extentArea) : null;   // its extent table (D-FRA (v))
            var start = RuntimeRefs.CobolFile.StartIndexed;
            var types = start.Definition.ParameterTypes;
            body.Add(b.LocalDecl(st, b.Call(start, null, key, b.Constant(Int, ConnectorKeyIndex(file, sta.KeyIndex)), b.Constant(Str, Emit.CSharpOperators.Spell(sta.Op)), areaImage,
                len, areaExtents ?? b.Constant(types[5], null))));
        }
        if (seqIo.EmitStoreFileStatus(file) is { } statusStore) body.Add(statusStore);
        body.AddRange(seqIo.EmitUseHook(file, "START", out var hook, invalidKeyHandled: sta.InvalidKey?.Invalid is not null));
        using (debug.OweAfterAction()) body.AddRange(seqIo.InvalidPhrase(b, st, sta.InvalidKey));   // §2023:14.9.41.4 GR6 — transfer per §2023:9.1.14
        body.AddRange(debug.LandAfterAction());   // §1985:XV.3.2.4 GR2 c: "after the execution of any DELETE or START statement" — the USE procedure and the INVALID KEY phrases are part of it
        return body.ToImmutable();
    }

    /// <summary>The <c>StartKeyLength</c> for a WITH LENGTH count already funnelled to its exact lane (<c>LandedAmount</c>): the native double
    /// (<c>StartKeyLength.OfReal</c>), the SDIDI value (<c>OfDec</c>), or the scaled <c>Int128</c> with its scale (<c>OfScaled</c>), each with the width of one character position
    /// <paramref name="unitWidth"/> in bytes.</summary>
    private static EmitExpr StartLength(EmitBuilder b, NumX x, int unitWidth)
    {
        var k = new NumNodes(b);
        return x.Real ? b.Call(RuntimeRefs.StartKeyLength.OfReal, null, k.AsDouble(x.Node), k.I(unitWidth))
            : x.Dec ? b.Call(RuntimeRefs.StartKeyLength.OfDec, null, x.Node, k.I(unitWidth))
            : b.Call(RuntimeRefs.StartKeyLength.OfScaled, null, k.W(x.Node), k.I(x.Scale), k.I(unitWidth));
    }

    // ── Shared keyed emission helpers ──────────────────────────────────────────────────────────────────────────

    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);

    /// <summary>The <c>long</c> the file's RELATIVE KEY item holds, through the saturating integer landing (the RRN travels through the typed field — §2023:12.4.5.13; the
    /// item is OUTSIDE the record, SR3), or null when the file has none.</summary>
    private EmitExpr? Rrn(FileModel file) => places.RelativeKeyOf(file) is { } place ? NumericRenderer.HostInt64Node(num.FieldNum(place)) : null;

    /// <summary>The record-length argument of a keyed WRITE or REWRITE of <paramref name="record"/>: the DEPENDING item's count for a RECORD VARYING … DEPENDING file
    /// (§2023:13.18.43.4 GR13a, <see cref="SequentialIoEmitter.VaryingLength"/>), the 1985 format 3 floor (<see cref="SequentialIoEmitter.FloorLength"/>), else -1, the
    /// image's own length. The FILE phrase's operand has a size of its own beside it (<see cref="ReleasedRecordEmitter.ImplicitRecordArg"/>).</summary>
    private EmitExpr LengthArg(EmitBuilder b, FileModel file, Place record) =>
        seqIo.VaryingLength(b, file)
        ?? SequentialIoEmitter.FloorLength(ctx.Tree!, file, record) ?? b.Constant(Int, -1);
}
