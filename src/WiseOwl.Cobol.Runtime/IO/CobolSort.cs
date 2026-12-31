// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Control.Signals;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.Values;
using WiseOwl.Cobol.Runtime.Values.Numeric;
using WiseOwl.Cobol.Runtime.Values.Text;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The sort/merge statement runtime (ISO/IEC 1989:2023 §2023:14.9.40 SORT / §2023:14.9.24 MERGE): one store per sort-merge (SD)
/// file, keyed by COBOL file-name, holding the statement's procedure phase (<see cref="SortStore"/>) and its records
/// (<see cref="SortWork"/>, an external merge sort in bounded memory, never the whole file in memory,
/// docs/conformance/3 D-SWK). Records cross this boundary as their character image (a <see cref="string"/> at the
/// record's released length): the typed record ↔ image conversion stays in the generated code, exactly like
/// <see cref="CobolFile"/> (the substrate stays typed; the sort store holds serialized images,
/// key windows are computed at compile time). The compiler emits
/// <c>Init(keys) → {Release… | NextInput+Release…} → Sort|Merge → {Return… (Rewind per GIVING file)} → Close</c>
/// around each SORT/MERGE statement: the three GR9 phases. The keys come with <c>Init</c> because the store orders
/// records while the release phase runs, whenever they outgrow the memory limit.
/// </summary>
[GeneratedCodeCallable]
public static class CobolSort
{
    /// <summary>The comparison class of one key, the one thing that selects a key's comparator (ISO
    /// §2023:14.9.40.4 GR5 / §2023:14.9.24.4 GR5: "The alphanumeric collating sequence that applies to the comparison of key
    /// data items of class alphabetic and class alphanumeric, and the national collating sequence that applies to
    /// the comparison of key data items of class national, are each separately determined …", two sequences,
    /// chosen by the KEY's class, and neither of them names class numeric or class boolean). GR8/GR19 defer the
    /// comparison itself to the relation-condition rules, so each arm is one of those clauses:
    /// §2023:8.8.4.2.7 alphanumeric, §2023:8.8.4.2.9 national, §2023:8.8.4.2.8 boolean (by VALUE, never collated),
    /// §2023:8.8.4.2.4 numeric (algebraic, never collated).</summary>
    [GeneratedCodeCallable]
    public enum KeyClass
    {
        /// <summary>Class alphabetic / alphanumeric, and every GROUP key (§2023:8.8.4.2.1 makes a group operand
        /// class alphanumeric): the byte window compared under the GR5 alphanumeric sequence.</summary>
        Alphanumeric,

        /// <summary>Class national (§2023:8.8.4.2.9): the window's UTF-16BE byte pairs decode back to national
        /// character positions (§2023:13.18.60.4 GR8, D-N1) and compare under the GR5 NATIONAL sequence.</summary>
        National,

        /// <summary>Class boolean (§2023:8.8.4.2.8, "a comparison of their boolean value, regardless of their usage"):
        /// the packed window compares position-wise with no collating sequence.</summary>
        Boolean,

        /// <summary>Class numeric (§2023:8.8.4.2.4): the window decodes through the key's own <see cref="NumProfile"/>
        /// and compares algebraically, a collating sequence never applies.</summary>
        Numeric,
    }

    /// <summary>One compile-time key descriptor (ISO §2023:14.9.40.3 SR6a/SR6e, keys are fixed byte windows of
    /// the SD record; the same positions are the key in every record): the window (<paramref name="Offset"/>,
    /// <paramref name="Length"/>, both in bytes, a national position is two of them), the direction (GR8a/b),
    /// and the <see cref="KeyClass"/> that selects the comparator.
    /// <para>A KEY that follows a variable-length member (docs/conformance/3 D-KWV) carries
    /// its record type's <paramref name="Layout"/>, and <paramref name="Offset"/> is then its offset in the record's
    /// fixed run: the record image the store holds is contiguous (§2023:8.5.1.11.2), so the key's byte positions in this
    /// record are found by the same take step that decomposes it (<see cref="CobolContiguousLayout.Position"/>).
    /// Null for every key no variable-length member precedes, its window is the same in every record.</para>
    /// <para><paramref name="StandardFloat"/>: the key's usage is a standard floating-point one, whose NaN or infinite
    /// content sets EC-DATA-NOT-FINITE to exist when it is compared (§2023:14.6.13.2 GR3); the profile states the item's
    /// bytes, which FLOAT-BINARY-64 and COMP-2 share.</para></summary>
    /// <param name="Offset">The first byte of the window, 0-based.</param>
    /// <param name="Length">The size of the window, in bytes.</param>
    /// <param name="Descending">Whether the phrase is DESCENDING KEY.</param>
    /// <param name="Class">How the key is compared.</param>
    /// <param name="Profile">The description of a numeric key; not read for another class.</param>
    /// <param name="Layout">The layout of the record type when a variable-length member precedes the key, or null.</param>
    /// <param name="StandardFloat">Whether the key is an item of a standard floating-point usage.</param>
    [method: GeneratedCodeCallable]
    [GeneratedCodeCallable]
    public readonly record struct Key(int Offset, int Length, bool Descending, KeyClass Class, NumProfile Profile,
        CobolContiguousLayout? Layout = null, bool StandardFloat = false)
    {
        /// <summary>The bytes one character position of the key's USAGE occupies, two for usage national (§2023:13.18.60.4 GR8,
        /// D-N1) and one for every other. It is a fact of the usage and not of the class: a numeric key may be of usage
        /// national.</summary>
        [GeneratedCodeCallable]
        public int Unit { get; init; } = 1;

        /// <summary>The key's window holds an ISO/IEC 60559 interchange form (a floating-point usage, standard or not).</summary>
        internal bool IsFloat => Profile.ByteForm is NumericByteForm.Ieee32 or NumericByteForm.Ieee64;

        /// <summary>The key's first byte position in <paramref name="image"/>: located through the record's own
        /// extent table when it was released with one that describes it (D-FRA (v)), exactly where a
        /// RETURN of the record decomposes it.</summary>
        /// <param name="image">The record's characters.</param>
        /// <param name="extents">The extent table of the record when it is a variable-length group's, or null.</param>
        public int At(string image, RecordExtents? extents = null) =>
            Layout is { } l ? l.Position(image, Offset, extents) : Offset;
    }

    /// <summary>The SORT/MERGE statement's own raises are marked here. The six entries the
    /// statement itself executes, <see cref="Init(string, Key[], CobolCollation?, CobolCollation?)"/>, <see cref="FileNotOpen"/>,
    /// the implicit <see cref="Release"/>, <see cref="Sort"/>,
    /// <see cref="Merge"/> and the implicit <see cref="Return"/>, run their bodies under this exception filter, which
    /// sets <see cref="CobolFatalException.RaisedBySortMerge"/> and declines the catch, so the condition unwinds with its
    /// stack intact. ISO §2023:14.6.13.1.3 GR2) ("If the executed statement is a MERGE or SORT statement, then the rules for
    /// those statements apply") keys on the statement that executed, and only this code knows it: an EC-SORT-MERGE-*
    /// condition, but equally an EC-LOCALE-* condition a locale-collated key raises while the sequence phase compares
    /// records. The RELEASE and RETURN statements' own tests are deliberately not marked (the executed statement there
    /// is the RELEASE or the RETURN) and neither is anything raised by a statement of an input or output procedure.
    /// But the sequencing those statements trigger is marked: a RELEASE that fills the memory limit
    /// makes the store sort a run, and a RETURN reads the merge of runs, and both are the SORT's or MERGE's own sequence
    /// operation done incrementally (<see cref="SortWork"/>), not the RELEASE's or the RETURN's.
    /// <para>The mark is set at every edition; whether it decides is the emitter's: item 2) exists only from
    /// 2023, so <c>EcCheckingEmitter.VerbDisposes</c> consults it only where
    /// <see cref="DialectBehavior.SortMergeStatementDisposesItsFatalConditions"/> is active, and at 2002 and 2014 a marked
    /// condition takes the general fatal procedure (§2014:14.6.12.1.2, §2002:14.5.12.1.2) like every other statement's.</para></summary>
    private static bool RaisedByTheStatement(CobolFatalException e)
    {
        e.RaisedBySortMerge = true;
        return false;
    }

    /// <summary>The ambient run unit's sort-merge stores: run-unit state, never process state.</summary>
    private static SortFileTable Stores => RunUnit.Current.SortFiles;

    private static SortStore Get(string name) => Stores.Get(name);

    /// <summary>Begin a SORT/MERGE statement on <paramref name="name"/>: a fresh, empty store (ISO §2023:14.9.40.4 GR9a, the
    /// release phase starts; re-executing a SORT on the same SD reuses the connector with a clean store), ordered by
    /// <paramref name="keys"/>, the compile-time key descriptors (§2023:14.9.40.3 SR6e), given here rather than to the
    /// sequence phase because the store orders a run whenever the release phase fills its memory limit, and by the statement's two GR5-resolved collating sequences (the statement's own
    /// alphabet-name-1 / alphabet-name-2, else the program collating sequences, else null = native): each is
    /// snapshotted here, at statement start (ISO §2023:14.6.6 GR5, "A locale switch during execution of a SORT or MERGE
    /// statement has no effect on the processing of that SORT or MERGE statement", a SET LOCALE in an INPUT
    /// PROCEDURE must not move the sequence the sort phase uses), and <see cref="Sort"/> / <see cref="Merge"/> use
    /// the snapshots. §2023:14.9.40.4 GR5 determines the two separately: <paramref name="collation"/> applies to key
    /// data items of class alphabetic and alphanumeric, <paramref name="national"/> to those of class national.
    /// <para>EC-SORT-MERGE-ACTIVE is tested here, before the store is touched: §2023:14.9.40.4 GR10
    /// ("If the range of the input procedure causes the execution of any MERGE, RETURN, or format 1 SORT
    /// statements, the EC-SORT-MERGE-ACTIVE exception condition is set to exist"), GR13 and §2023:14.9.24.4 GR8 (the
    /// output procedure's MERGE, RELEASE or format 1 SORT) all forbid a SORT/MERGE while any procedure of an
    /// executing SORT/MERGE runs, whatever file it names, in this run unit. A raise therefore leaves an enclosing statement on the
    /// same file intact. With checking off the results are undefined (GR10) and the statement runs.</para></summary>
    /// <param name="name">The key of the sort-merge file.</param>
    /// <param name="keys">The keys, the most significant first.</param>
    /// <param name="collation">The collating sequence of alphabetic and alphanumeric keys, or null for the native
    /// one.</param>
    /// <param name="national">The collating sequence of national keys, or null for the native one.</param>
    [GeneratedCodeCallable]
    public static void Init(string name, Key[] keys, CobolCollation? collation = null, CobolCollation? national = null)
    {
        try { InitCore(name, keys, collation, national); }
        catch (CobolFatalException e) when (RaisedByTheStatement(e)) { }
    }

    /// <summary>Register the statement that has just begun on <paramref name="name"/> as a format 1 SORT, with the
    /// declarative scope (<c>__useActive</c>) of the program instance or method invocation executing it: null when that
    /// scope has no EC-model declaratives. Emitted first in the body of every format 1 SORT: §2023:14.9.40.4 GR17 terminates
    /// the active SORT when any USE procedure invoked while it is active does not complete normally
    /// (<see cref="AfterUseProcedure"/>), and the procedure may be another element's (a CALLed program's
    /// or a containing program's GLOBAL one) whatever declaratives the SORT's own scope has. A MERGE registers none: its
    /// rules (§2023:14.9.24.4) carry no such sentence. <see cref="Init(string, Key[], CobolCollation?, CobolCollation?)"/> clears
    /// the registration, so a store reused by the next statement on the file starts with none.</summary>
    /// <param name="name">The key of the sort-merge file.</param>
    /// <param name="useScope">The guard array of the program instance or method invocation, or null.</param>
    [GeneratedCodeCallable]
    public static void RegisterFormat1Sort(string name, object? useScope) =>
        Get(name).Format1 = new Format1SortRegistration(useScope, Stores.NextOrdinal());

    /// <summary>What SORT-RETURN holds after a SORT or MERGE that was not successful, and what a program gives it to end one.</summary>
    internal const int Unsuccessful = 16;

    /// <summary>The statement on a sort-merge file did not do all its work.</summary>
    private static void Failed() => RunUnit.Current.SortReturn = Unsuccessful;

    /// <summary>An input or output procedure has given SORT-RETURN the value that ends the statement (a nonstandard extension, IBM's): the RELEASE or RETURN about to run on
    /// <paramref name="name"/> ends it, as a USE procedure that does not complete normally does.</summary>
    private static void EndIfAsked(string name)
    {
        if (RunUnit.Current.SortReturn == Unsuccessful && Stores.Find(name) is { Phase: not ProcedurePhase.None })
            throw new SortTerminationSignal(name, DispatchResult.NotNormal);
    }

    private static void InitCore(string name, Key[] keys, CobolCollation? collation, CobolCollation? national)
    {
        if (RunUnit.Current.Exceptions.IsChecked(CheckedCondition.SortMergeActive) && Stores.AnyInPhase([ProcedurePhase.Input, ProcedurePhase.Output]))
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.SortMergeActive, $"SORT/MERGE on {CobolFile.SelectNameOf(name)}: executed within the range of an input or "
                + "output procedure of an executing SORT/MERGE statement (ISO §2023:14.9.40.4 GR10 / GR13, §2023:14.9.24.4 GR8)");
        var f = Get(name);
        f.Begin(new SortWork(Stores.Memory, keys, collation?.Snapshot(), national?.Snapshot(), SortKeyCheck.ForStatement(keys)));
        f.OpenTransferFile = null;
        f.LastReturned = TransferRecord.Undivided("");
        f.LastReturnedSlots = null;
        f.Phase = ProcedurePhase.None;
        f.Format1 = null;
        f.AtEndReached = false;
        RunUnit.Current.SortReturn = 0;
    }

    /// <summary>Enter the SORT's INPUT PROCEDURE (<paramref name="output"/> false) or the SORT/MERGE's OUTPUT
    /// PROCEDURE (true): emitted immediately before the bounded dispatch of the procedure range. The input phase
    /// ends when <see cref="Sort"/> begins the sequence phase; the output phase ends at <see cref="Close"/>.</summary>
    /// <param name="name">The key of the sort-merge file.</param>
    /// <param name="output">Whether the procedure is the OUTPUT PROCEDURE.</param>
    [GeneratedCodeCallable]
    public static void EnterProcedure(string name, bool output)
    {
        var f = Get(name);
        f.Phase = output ? ProcedurePhase.Output : ProcedurePhase.Input;
        f.AtEndReached = false;
    }

    /// <summary>§2023:14.9.40.4 GR17, asked after every declarative: "If a USE procedure invoked while a
    /// format 1 SORT statement is active does not complete normally, the SORT statement is terminated." The generated
    /// <c>__RunUse</c> of every EC-model element hands every declarative's action here, with its own declarative scope
    /// (<paramref name="useScope"/>), once the declarative has finished. When the action is a completion that is not
    /// normal (<see cref="DispatchResult.CompletedNotNormally"/>: a RESUME, or a fall-off §2023:14.6.13.1.2 GR1 marks) and a
    /// format 1 SORT is active in the run unit (<see cref="RegisterFormat1Sort"/>), the SORT is terminated:
    /// <see cref="SortTerminationSignal"/> unwinds to the statement's landing, whatever invoked the procedure, an
    /// implicit USING/GIVING transfer, a statement of the input or output procedure, a statement of a program CALLed or a
    /// method INVOKEd from either, or another USE procedure running within any of them (GR10, GR13: the range includes
    /// "all statements that are executed as the result of a transfer of control in the range" and "all statements in
    /// declarative procedures that are executed as a result of the execution of statements in the range"). The whole
    /// range ends with the statement, so the activations it entered end too (their boundaries unwind:
    /// <c>ProgramTable.Activate</c>, the method activation's <c>finally</c>).
    /// <para>Determination (docs/conformance/3): the landing carries the action only for the
    /// SORT's own declaratives (the registered scope). Another element's RESUME AT procedure-name names a procedure of an
    /// activation the termination has ended, so it lands as <see cref="DispatchResult.NotNormal"/>, at the statement's
    /// end. Otherwise (no SORT active, or a normal completion) the action goes back to the raise site unchanged.</para></summary>
    /// <param name="useScope">The guard array of the element the declarative belongs to.</param>
    /// <param name="action">The <see cref="DispatchResult"/> the declarative ended with.</param>
    [GeneratedCodeCallable]
    public static int AfterUseProcedure(object useScope, int action)
    {
        if (!DispatchResult.CompletedNotNormally(action) || Stores.ActiveFormat1Sort() is not { } active)
            return action;
        var (name, sort) = active;
        Failed();
        throw new SortTerminationSignal(name, ReferenceEquals(sort.UseScope, useScope) ? action : DispatchResult.NotNormal);
    }

    /// <summary>§2023:14.9.40.4 GR17 for a USE procedure that ends in EXIT program or GOBACK: a
    /// completion that is not normal (§2023:14.6.13.1.2 GR1) that leaves the declarative by its own signal, so
    /// <see cref="AfterUseProcedure"/> never sees it. The generated <c>__RunUse</c> asks this as a declining exception
    /// filter on the element's return signal, with its declarative scope (<paramref name="useScope"/>); always false.
    /// When the active format 1 SORT is the element's own (its registered scope), the return leaves the SORT statement
    /// through its <c>finally</c>, which ends it, nothing to record. When it is another element's (one whose range
    /// CALLed or INVOKEd this one) the return goes back to the activator inside that range, so the SORT is terminated
    /// when the activation has returned (<c>SortFileTable.AfterActivationReturn</c>).</summary>
    /// <param name="useScope">The guard array of the element the declarative belongs to.</param>
    [GeneratedCodeCallable]
    public static bool UseProcedureExited(object useScope)
    {
        if (Stores.ActiveFormat1Sort() is { } active && !ReferenceEquals(active.Registration.UseScope, useScope))
            Stores.TerminateOnActivationReturn(active.Name);
        return false;
    }

    /// <summary>The activating site's §2023:14.9.40.4 GR17 question once the return has completed, §2023:14.9.23.4 GR8 has placed
    /// the result and the propagation pickup has run - see <c>SortFileTable.AfterActivationReturn</c>; a CALL, an INVOKE and the host boundary all ask it.</summary>
    [GeneratedCodeCallable]
    public static void AfterActivationReturn() => Stores.AfterActivationReturn();

    /// <summary>The split form of <see cref="AfterActivationReturn"/> for an activating site whose propagation pickup can run the
    /// activator's USE procedure: take this activation's §2023:14.9.40.4 GR17 request before the pickup
    /// (<c>SortFileTable.TakeActivationReturnTermination</c>), act on it after (<see cref="TerminateAfterActivation"/>).</summary>
    [GeneratedCodeCallable]
    public static string? TakeActivationReturnTermination() => Stores.TakeActivationReturnTermination();

    /// <summary>Terminate the SORT a <see cref="TakeActivationReturnTermination"/> request names; nothing for null.</summary>
    /// <param name="terminated">The key of the sort file, or null.</param>
    [GeneratedCodeCallable]
    public static void TerminateAfterActivation(string? terminated) => SortFileTable.TerminateAfterActivation(terminated);

    /// <summary>The RELEASE statement (ISO §2023:14.9.32.4). GR1: "A RELEASE statement may be executed only when it is
    /// within the range of an input procedure being executed by a SORT statement that references the file-name
    /// associated with record-name-1. If it is executed at any other time, the EC-FLOW-RELEASE exception condition
    /// is set to exist." The test precedes the release, so a raise leaves the record unreleased; with checking off
    /// nothing is raised (§2023:14.6.13.1.1) and the record is released as GR2 describes, a store with no executing
    /// SORT is discarded by the next <see cref="Init(string, Key[], CobolCollation?, CobolCollation?)"/>. The implicit
    /// USING transfer (§2023:14.9.40.4 GR12b) is not a RELEASE statement and uses <see cref="Release"/>.
    /// <para>Two more tests precede the release. <b>EC-SORT-MERGE-ACTIVE</b>: a RELEASE within
    /// the range of any executing output procedure (§2023:14.9.40.4 GR13, §2023:14.9.24.4 GR8). Determination: the same
    /// RELEASE also fails GR1, and §2023:14.6.13.1.1 leaves which one is set to exist undefined ("if more than one
    /// exception is detected during the execution of a statement, the one that is set to exist is undefined");
    /// -active, the rule written for exactly this range, is tested first, and GR1's general "any other time" only
    /// when -active is not raised (docs/conformance/3 D-SMA). <b>EC-SORT-MERGE-RELEASE</b>: the record's
    /// size, <paramref name="size"/>, the §2023:13.18.43.4 GR13a DEPENDING ON value, else the image's own length
    /// (GR13 b)/c)), outside <paramref name="min"/>..<paramref name="max"/>: "If a RELEASE statement is being
    /// executed, the EC-SORT-MERGE-RELEASE exception condition is set to exist and the execution of the RELEASE
    /// statement is unsuccessful" (§2023:13.18.43.4 GR14b / GR19 b)), so a raise releases nothing. The record is
    /// sliced to <paramref name="size"/> here, after the test, never by an emitted reference modification: a
    /// DEPENDING ON value past the record area would otherwise raise EC-BOUND-REF-MOD, a condition no rule of the
    /// RELEASE names. With checking off, <paramref name="rangeFailsStatement"/> decides: when it
    /// is set the statement is unsuccessful all the same and releases nothing, COBOL-85, which has no exception
    /// checking, says so outright: "If the number of character positions in the logical record to be written is less
    /// than integer-2 or greater than integer-3, the output statement is unsuccessful and, except during execution of
    /// a RELEASE statement, the associated I-O status is set" (§1985:VII.3.8.4 GR10, the Amendment 2 paragraph; the
    /// SD's RECORD clause is that clause). Otherwise (COBOL-2002 on, where the result with checking off is undefined,
    /// §2023:14.6.13.1.1, docs/conformance/3 D-SMA (c)) the record releases at <paramref name="size"/>, sliced as
    /// a lenient reference modification slices it (<see cref="Released"/>).</para></summary>
    /// <param name="rangeFailsStatement">True when a record outside <paramref name="min"/>..<paramref name="max"/>
    /// makes the statement unsuccessful with checking off as well, the compile edition's rule, decided by the binder
    /// (<c>BoundRelease.RangeFailsStatement</c>).</param>
    /// <param name="name">The key of the sort-merge file.</param>
    /// <param name="record">The record, with its extent table when it is a variable-length group's (determination D-FRA (v)): the table
    /// travels with the record through the sort, as a file frame carries it.</param>
    /// <param name="min">The fewest bytes a record of the sort file can have.</param>
    /// <param name="max">The most bytes a record of the sort file can have.</param>
    /// <param name="size">The record's length in bytes when a DEPENDING ON item gives it, or null for the image's
    /// own.</param>
    /// <param name="slots">The managed-slot values of a record that holds a message tag or a pointer
    /// (the group's leaf vector), they have no place in the record's characters, so
    /// they travel with the record beside them and <see cref="LastReturnedSlots"/> gives them back. Null for every other
    /// record.</param>
    /// <returns><see langword="true"/> when the record was released to the sort file: the condition this
    /// implementation gates the "also available as a record of other files referenced in the same SAME RECORD AREA
    /// clause" store on (§2023:14.9.32.4 GR3 states no success condition of its own; WRITE and REWRITE name one,
    /// §2023:14.9.51.4 GR4 and §2023:14.9.35.4 GR6); <see langword="false"/> when no SORT is executing and the
    /// record is discarded, or when the statement is unsuccessful because the record is outside the range.</returns>
    [GeneratedCodeCallable]
    public static bool ReleaseStatement(string name, TransferRecord record, int min, int max, int? size = null, object?[]? slots = null, bool rangeFailsStatement = false)
    {
        EndIfAsked(name);
        if (RunUnit.Current.Exceptions.IsChecked(CheckedCondition.SortMergeActive) && Stores.AnyInPhase([ProcedurePhase.Output]))
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.SortMergeActive, $"RELEASE for sort file {CobolFile.SelectNameOf(name)}: executed within the range of an "
                + "output procedure of an executing SORT/MERGE statement (ISO §2023:14.9.40.4 GR13, §2023:14.9.24.4 GR8)");
        var f = Stores.Find(name);
        if (f is null || f.Phase != ProcedurePhase.Input)
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.FlowRelease, $"RELEASE for sort file {CobolFile.SelectNameOf(name)}: not within the range of an input "
                + "procedure being executed by a SORT statement that references it (ISO §2023:14.9.32.4 GR1)");
        string image = record.Image;
        int bytes = size ?? image.Length;
        if (bytes < min || bytes > max)
        {
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.SortMergeRelease, $"RELEASE for sort file {CobolFile.SelectNameOf(name)}: a {bytes}-byte record is outside "
                + $"the record range {min} to {max} (ISO §2023:13.18.43.4 GR14b / GR19b)");
            if (rangeFailsStatement)   // §1985:VII.3.8.4 GR10: unsuccessful, nothing released
            {
                Stores.ReleaseLost(name, $"a {bytes}-byte record is outside the record range {min} to {max}", "§1985:VII.3.8.4 GR10");
                return false;
            }
        }
        if (f is null)   // no SORT executing: there is no sort file to release to, never a stranded store
        {
            ReleasedToNothing(name);
            return false;
        }
        var frame = RecordArea.Framed(size is { } s ? Released(image, s) : image, image, record.Extents) with { Carried = slots is null ? StoredFrame.NotCarried : f.Work.Carry(slots) };
        bool released = false;
        try { released = f.Work.Add(frame); }   // a full chunk is sorted into a run here: the SORT's sequencing, marked as its own
        catch (CobolFatalException e) when (RaisedByTheStatement(e)) { }
        if (!released) ReleasedToNothing(name);   // after the sequence phase: an output procedure's RELEASE
        return released;
    }

    /// <summary>A RELEASE outside the range of an input procedure of an executing SORT released its record to nothing, with checking for
    /// EC-FLOW-RELEASE not enabled: the record is lost, and the statement has no I-O status (<see cref="LostRecords"/>).</summary>
    private static void ReleasedToNothing(string name) => Stores.ReleaseLost(name, "it is not within the range of an input procedure being executed by a SORT of that file",
        RunUnit.Current.Exceptions.EditionRule("§1985:XI.4.2.3 SR2", "ISO §2023:14.9.32.4 GR1"));

    /// <summary>The record area image at the §2023:13.18.43.4 GR13a length <paramref name="size"/>, the lenient
    /// reference modification <c>(1:size)</c> used when checking is off: a
    /// negative size is the whole area, zero is the zero-length record, and a size past the area space-extends.</summary>
    private static string Released(string image, int size) =>
        size < 0 ? image
        : size == 0 ? ""
        : size <= image.Length ? image[..size]
        : image.PadRight(size);

    /// <summary>The RETURN statement (ISO §2023:14.9.34.4). GR1: a RETURN "may be executed only when it is within the
    /// range of an output procedure being executed by a MERGE or SORT statement that references file-name-1. If it
    /// is executed at any other time, the EC-FLOW-RETURN exception condition is set to exist." GR3: "After the
    /// execution of imperative-statement-1 in the AT END phrase, no RETURN statement may be executed as part of
    /// the current output procedure. If such a RETURN statement is executed, the EC-SORT-MERGE-RETURN exception
    /// condition is set to exist and the results of the execution of the RETURN statement are undefined." Both
    /// tests precede the retrieval; with checking off the store's deterministic answer stands (at end again, or
    /// at end for a file with no executing statement). The implicit GIVING transfer uses <see cref="Return"/>.
    /// <para>EC-SORT-MERGE-ACTIVE is tested first: a RETURN within the range of any executing
    /// input procedure (§2023:14.9.40.4 GR10), the same determination as <see cref="ReleaseStatement"/>'s, the rule
    /// written for that range wins over GR1's general "any other time" (docs/conformance/3 D-SMA).</para></summary>
    /// <param name="name">The key of the sort-merge file.</param>
    /// <param name="record">The record; empty when the answer is false.</param>
    [GeneratedCodeCallable]
    public static bool ReturnStatement(string name, out TransferRecord record)
    {
        EndIfAsked(name);
        if (RunUnit.Current.Exceptions.IsChecked(CheckedCondition.SortMergeActive) && Stores.AnyInPhase([ProcedurePhase.Input]))
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.SortMergeActive, $"RETURN for sort-merge file {CobolFile.SelectNameOf(name)}: executed within the range of "
                + "an input procedure of an executing SORT statement (ISO §2023:14.9.40.4 GR10)");
        var f = Stores.Find(name);
        if (f is null || f.Phase != ProcedurePhase.Output)
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.FlowReturn, $"RETURN for sort-merge file {CobolFile.SelectNameOf(name)}: not within the range of an output "
                + "procedure being executed by a MERGE or SORT statement that references it (ISO §2023:14.9.34.4 GR1)");
        else if (f.AtEndReached)
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.SortMergeReturn, $"RETURN for sort-merge file {CobolFile.SelectNameOf(name)}: executed after the at end "
                + "condition in the current output procedure (ISO §2023:14.9.34.4 GR3)");
        if (f is null)
        {
            record = TransferRecord.Undivided("");   // no statement executing: nothing to make available, the at end path
            return false;
        }
        bool got = Return(name, out record);
        if (!got && f.Phase == ProcedurePhase.Output) f.AtEndReached = true;
        return got;
    }

    /// <summary>Mark the start of the next USING stream (MERGE only): records released after this call belong to
    /// the next file-name-2/-3 in statement order, the tie-break order ISO §2023:14.9.24.4 GR4 prescribes.</summary>
    /// <param name="name">The key of the sort-merge file.</param>
    [GeneratedCodeCallable]
    public static void NextInput(string name) => Get(name).Work.NextStream();

    /// <summary>The short-record fill of a SORT/MERGE transfer (§2023:14.9.40.4 GR7 / GR16, §2023:14.9.24.4 GR2 / GR13): a record with fewer character positions than the fixed length of the file it moves to <i>"is space
    /// filled on the right to that fixed length"</i>, <paramref name="national"/> says which space
    /// (<c>FileModel.ShortRecordFillNational</c>, decided once at compile time from the file's own record
    /// descriptions). The fill begins "with the first character position after the last character in the record", so the
    /// record's extent table still divides it: the fill is past its last item. A record without a table takes one that says where the fill begins
    /// (<see cref="RecordExtents.End"/>), for the descriptions that divide it later.</summary>
    /// <param name="record">The record.</param>
    /// <param name="width">The fixed length of the receiving file's records, in bytes.</param>
    /// <param name="national">Whether the fill is the national space.</param>
    [GeneratedCodeCallable]
    public static TransferRecord FillTo(TransferRecord record, int width, bool national) =>
        new(RecordFill.Fit(record.Image, width, national),
            record.Extents is { } extents ? extents.Of(record.Image.Length > width ? width : int.MaxValue) : record.Image.Length < width ? RecordExtents.EndingAt(record.Image.Length) : null);

    /// <summary>The record the as-if READ of a USING phrase made available (§2023:14.9.40.4 GR12 b, §2023:14.9.24.4 GR7 b), from a file whose descriptions hold items of varying
    /// length, with the table that says where the READ found those items. A record that came with its table keeps it. A file of fixed-length records holds a record in the fixed
    /// form (determination D-FRA (vi)), which it keeps on its way ("the size of any record released to file-name-1 is the size of that record when it was read"), so its
    /// table also says that the spaces at the ends of the items are padding. Any other record without a table (a line of a LINE SEQUENTIAL file, a record written through a
    /// character record) is divided by the take step of the READ (D-FRA (ii)).</summary>
    /// <param name="file">The key of the USING file.</param>
    /// <param name="layouts">The layouts of the file's record descriptions that hold such items.</param>
    /// <param name="fixedForm">Whether the file has fixed-length records.</param>
    [GeneratedCodeCallable]
    public static TransferRecord UsingRecord(string file, CobolContiguousLayout[] layouts, bool fixedForm)
    {
        var record = CobolFile.CurrentRecord(file);
        if (record.Extents is not null || !fixedForm) return Divided(record, layouts);
        return record with { Extents = OneDivision(layouts) is { } layout ? layout.FixedFormExtents(record.Image) : RecordExtents.InFixedForm };
    }

    /// <summary>The layout that divides a record as each of <paramref name="layouts"/> does, or null when they differ (the record's description is then not known) or are none.</summary>
    private static CobolContiguousLayout? OneDivision(CobolContiguousLayout[] layouts) =>
        layouts.Length > 0 && Array.TrueForAll(layouts, l => l.DividesAs(layouts[0])) ? layouts[0] : null;

    /// <summary><paramref name="record"/> with the table the take step of <paramref name="layouts"/> gives it, when it has none and they divide it one way.</summary>
    private static TransferRecord Divided(TransferRecord record, CobolContiguousLayout[] layouts) =>
        record.Extents is null or { End: not null } && OneDivision(layouts)?.TakenExtents(Unfilled(record)) is { } taken ? record with { Extents = taken } : record;

    /// <summary>The characters of <paramref name="record"/> before the fill of a transfer (<see cref="RecordExtents.End"/>).</summary>
    private static string Unfilled(TransferRecord record) =>
        record.Extents is { End: { } end } && end < record.Image.Length ? record.Image[..end] : record.Image;

    /// <summary>A returned record in the form the GIVING file holds it (§2023:14.9.40.4 GR15 b, GR16; §2023:14.9.24.4 GR12 b, GR13). A record without an extent table is first divided as
    /// a RETURN divides it, by the descriptions of the sort-merge file (D-FRA (ii)), or by those of the GIVING file when the sort-merge file has none. A file of variable-length
    /// records then takes it as it was returned, with its table. A file of fixed-length records takes it in the fixed form (determination D-FRA (vi)), each item at the place the
    /// file's own record description gives it, and filled to the width of its records. A line of a LINE SEQUENTIAL file takes it as its contiguous image, without the padding a file of
    /// fixed-length records gave the items.</summary>
    /// <param name="record">The record returned.</param>
    /// <param name="givingLayouts">The layouts of the GIVING file's record descriptions that hold items of varying length.</param>
    /// <param name="sortLayouts">Those of the sort-merge file's record descriptions.</param>
    /// <param name="width">The fixed length of the receiving file's records, in bytes; -1 for a line sequential file, 0 for a file of variable-length records.</param>
    /// <param name="national">Whether the fill is the national space.</param>
    [GeneratedCodeCallable]
    public static TransferRecord GivingForm(TransferRecord record, CobolContiguousLayout[] givingLayouts, CobolContiguousLayout[] sortLayouts, int width, bool national)
    {
        if (width < 0 && record.Extents is { End: not null }) record = TransferRecord.Undivided(Unfilled(record));   // a line takes no fill
        record = Divided(Divided(record, sortLayouts), givingLayouts);
        if (width == 0) return record.Extents is { End: not null } ? TransferRecord.Undivided(record.Image) : record;
        var layout = Array.Find(givingLayouts, l => l.Divides(record.Image, record.Extents))
            ?? Array.Find(sortLayouts, l => l.Divides(record.Image, record.Extents)) ?? record.Extents?.Layout;
        if (width < 0) return TransferRecord.Undivided(layout?.ToContiguous(record.Image, record.Extents) ?? record.Image);
        return TransferRecord.Undivided(RecordFill.Fit(layout?.ToFixedForm(record.Image, record.Extents) ?? record.Image, width, national));
    }

    /// <summary>RELEASE one record image at its released length (ISO §2023:14.9.32.4 GR2; §2023:14.9.40.4 GR12b for the implicit
    /// USING release): the RELEASE statement's §2023:14.9.32.4 GR1 test lives in <see cref="ReleaseStatement"/>, and
    /// this implicit release is not a RELEASE statement. Its one test is the size rule of §2023:14.9.40.4 GR12b /
    /// §2023:14.9.24.4 GR7b: "If the size of the record read from the file referenced by file-name-2
    /// is larger than the largest record allowed in the file description entry for file-name-1, the
    /// EC-SORT-MERGE-RELEASE exception condition is set to exist and the execution of the SORT statement is
    /// terminated", and the smaller-than-smallest twin when file-name-1 has variable-length records, so the
    /// caller passes <paramref name="min"/> 0 for a fixed-length sort-merge file. <paramref name="readSize"/> is
    /// the size the record had when it was READ, not the image's length after the fixed-length fit. A raise
    /// releases nothing and the SORT/MERGE statement's guard terminates the statement (§2023:14.6.13.1.3 GR2); with
    /// checking off the store accepts the record as the transfer shaped it. <paramref name="slots"/> are the
    /// managed-slot values of a record that holds a pointer or message tag (<see cref="ReleaseStatement"/>): the
    /// transfer decoded them from the file record's tokens.</summary>
    /// <param name="name">The key of the sort-merge file.</param>
    /// <param name="record">The record, with its extent table when it is a variable-length group's (D-FRA (v)).</param>
    /// <param name="readSize">The size the record was read with, in bytes.</param>
    /// <param name="min">The fewest bytes a record of the sort file can have, 0 for fixed-length records.</param>
    /// <param name="max">The most bytes a record of the sort file can have.</param>
    /// <param name="slots">The values of the record's pointers and message tags, or null when it has none.</param>
    [GeneratedCodeCallable]
    public static void Release(string name, TransferRecord record, int readSize, int min, int max, object?[]? slots = null)
    {
        try { ReleaseCore(name, record, readSize, min, max, slots); }
        catch (CobolFatalException e) when (RaisedByTheStatement(e)) { }
    }

    private static void ReleaseCore(string name, TransferRecord record, int readSize, int min, int max, object?[]? slots)
    {
        if (readSize < min || readSize > max)
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.SortMergeRelease, $"implicit release to sort-merge file {CobolFile.SelectNameOf(name)}: a {readSize}-byte "
                + $"record is outside the record range {min} to {max} (ISO §2023:14.9.40.4 GR12 b), §2023:14.9.24.4 GR7 b))");
        var work = Get(name).Work;
        work.Add(new StoredFrame(record.Image, record.Extents, Carried: slots is null ? StoredFrame.NotCarried : work.Carry(slots)));
    }

    /// <summary>The SORT/MERGE statement's own association (§2023:12.4.5.3 GR3): <i>"The association
    /// occurs at the time of execution of an OPEN, SORT, or MERGE statement that referenced file-name-1"</i>, and
    /// when the content of data-name-1 is not consistent <i>"the OPEN, SORT, or MERGE statement is unsuccessful"</i>.
    /// A sort-merge file (§2023:13.4.6) is the statement's <see cref="SortWork"/> (memory, spilling to anonymous temporary
    /// run files: docs/conformance/3 D-SWK), never a host connector, so nothing else asks the question for it; the rule is <see cref="FileConnector.AssociationFailure"/>, the very one every OPEN
    /// applies (DOC-A.1-73). <see langword="false"/> = the association cannot be made: the statement is
    /// unsuccessful, which §2023:3.176 defines as an attempt that "does not result in the execution of all the
    /// operations specified by that statement", the emitted statement leaves before any phase runs. The sort-merge
    /// file entry has no FILE STATUS clause (§2023:12.4.5.1 Format 4), so there is no I-O status to set.</summary>
    /// <param name="assign">The executing element's specification: data-name-1's content.</param>
    [GeneratedCodeCallable]
    public static bool AssociationMade(string assign)
    {
        if (FileConnector.AssociationFailure(assign, dynamic: true, out _) is null) return true;
        Failed();
        return false;
    }

    /// <summary>The EC-SORT-MERGE-FILE-OPEN test for one USING or GIVING file, rendered where the
    /// rule places it: SORT at the start of the phase that processes the file, §2023:14.9.40.4 GR9a "If the file
    /// referenced by file-name-2 is in an open mode when this phase commences" and its GR9 c) twin for
    /// file-name-3, and MERGE for every USING and GIVING file "at the start of execution of the MERGE
    /// statement" (§2023:14.9.24.4 GR7 / GR12). The test precedes the implicit OPEN, so a raise leaves the program's
    /// own connector exactly as it was. With checking off the results are undefined (SORT GR9) and the transfer
    /// proceeds: its implicit OPEN answers '41', which the transfer rule disposes of.</summary>
    /// <param name="name">The key of the sort-merge file.</param>
    /// <param name="file">The key of the USING or GIVING file.</param>
    [GeneratedCodeCallable]
    public static void FileNotOpen(string name, string file)
    {
        try { FileNotOpenCore(name, file); }
        catch (CobolFatalException e) when (RaisedByTheStatement(e)) { }
    }

    private static void FileNotOpenCore(string name, string file)
    {
        if (CobolFile.OpenModeIfOpen(file) is { } mode)
            RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.SortMergeFileOpen, $"SORT/MERGE on {CobolFile.SelectNameOf(name)}: the USING/GIVING file {CobolFile.SelectNameOf(file)} is open "
                + $"({mode}) (ISO §2023:14.9.40.4 GR9, §2023:14.9.24.4 GR7 / GR12)");
    }

    /// <summary>The sequence phase (ISO §2023:14.9.40.4 GR9b): a stable key sort (<see cref="SortWork.Sequence"/>, in memory
    /// when the records fit, else the merge of the sorted runs the release phase wrote). Stability
    /// realizes GR3's DUPLICATES IN ORDER (equal keys keep USING-file / RELEASE order); without the phrase the relative
    /// order is undefined (GR4), so the stable result is conformant there too: <paramref name="duplicatesInOrder"/> is
    /// accepted for the call-site's traceability.</summary>
    /// <param name="name">The key of the sort-merge file.</param>
    /// <param name="duplicatesInOrder">Whether the statement has the DUPLICATES phrase; it changes nothing.</param>
    [GeneratedCodeCallable]
    public static void Sort(string name, bool duplicatesInOrder)
    {
        try { SortCore(name, duplicatesInOrder); }
        catch (CobolFatalException e) when (RaisedByTheStatement(e)) { }
    }

    private static void SortCore(string name, bool duplicatesInOrder)
    {
        _ = duplicatesInOrder;   // stability is unconditional: GR3 satisfied, GR4 (undefined) safely refined
        var f = Get(name);
        f.Phase = ProcedurePhase.None;   // the sequence phase ends the input procedure (§2023:14.9.40.4 GR9 a/b)
        f.OpenTransferFile = null;       // and every USING file is closed: one the output procedure opens is the program's
        f.Work.Sequence(name);
    }

    /// <summary>The merge operation (ISO §2023:14.9.24.4 GR1): a k-way merge of the pre-sorted USING streams. Equal keys
    /// take the record from the earliest stream first, and within one stream the records keep their file order,
    /// exactly GR4a/GR4b (<see cref="SortWork"/>: from memory when the streams fit, else from their runs).
    /// <para>EC-SORT-MERGE-SEQUENCE: §2023:14.9.24.4 GR6, "If the records in the file referenced by
    /// file-name-2 and file-name-3 are not ordered as described in the ASCENDING or DESCENDING KEY clauses and the
    /// collating sequence associated with the MERGE statement, the EC-SORT-MERGE-SEQUENCE exception condition is
    /// set to exist, all files associated with the MERGE statement are closed, and the results of the merge
    /// operation are undefined." Each stream is checked as its records arrive, against the same key comparison the
    /// merge uses, so "ordered" means exactly what the merge assumes; the raise is here, before the merge, for the
    /// first stream in statement order that is out of order. Without an output procedure every USING file was closed by its
    /// implicit CLOSE before this phase and no GIVING file is opened until after it, so "all files … are closed" already
    /// holds; with one, §2023:14.9.24.4 GR7c defers that CLOSE past the procedure and the emitted statement closes the
    /// still-open USING files as this raise unwinds (<c>SortEmitter.EmitMerge</c>). With checking
    /// off the check is skipped and the merge yields a deterministic stream-merge order, conformant within
    /// "undefined".</para></summary>
    /// <param name="name">The key of the sort-merge file.</param>
    [GeneratedCodeCallable]
    public static void Merge(string name)
    {
        try { MergeCore(name); }
        catch (CobolFatalException e) when (RaisedByTheStatement(e)) { }
    }

    private static void MergeCore(string name)
    {
        var f = Get(name);
        if (RunUnit.Current.Exceptions.IsChecked(CheckedCondition.SortMergeSequence))
            foreach (var (stream, record) in f.Work.OrderViolations())
                RunUnit.Current.Exceptions.RaiseIfEnabled(CheckedCondition.SortMergeSequence, $"MERGE on {CobolFile.SelectNameOf(name)}: record {record} of USING file {stream} is out "
                    + "of KEY order (ISO §2023:14.9.24.4 GR6)");
        f.Work.Sequence(name);
    }

    /// <summary>RETURN the next record in key order (ISO §2023:14.9.34.4 GR3): <see langword="true"/> with the record's
    /// image at its own length, or <see langword="false"/> at end, the unchecked primitive the implicit GIVING
    /// transfer uses; the RETURN statement's GR1 / GR3 tests live in <see cref="ReturnStatement"/>. A post-end
    /// call deterministically reports at-end again (a conformant refinement of GR3's "undefined"). Reading the merge of
    /// runs is the statement's own sequencing, so it runs under the statement's mark (<see cref="RaisedByTheStatement"/>).</summary>
    /// <param name="name">The key of the sort-merge file.</param>
    /// <param name="record">The record; empty when the answer is false.</param>
    [GeneratedCodeCallable]
    public static bool Return(string name, out TransferRecord record)
    {
        var f = Get(name);
        StoredFrame returned = default;
        bool got = false;
        try { got = f.Work.Next(out returned); }
        catch (CobolFatalException e) when (RaisedByTheStatement(e)) { }
        if (got) f.Returned++;
        else
        {
            record = TransferRecord.Undivided("");
            f.LastReturned = TransferRecord.Undivided("");
            f.LastReturnedSlots = null;
            return false;   // at end: the record area's content is undefined (GR3); the caller leaves it as-is
        }
        record = new TransferRecord(returned.Image, returned.Extents);
        f.LastReturned = record;
        f.LastReturnedSlots = f.Work.CarriedAt(returned.Carried);
        return true;
    }

    /// <summary>The length of the most recently RETURNed record, the value a varying SD's RECORD VARYING
    /// DEPENDING ON item receives (ISO §2023:13.18.43.4 GR15: each returned record restores its own length).</summary>
    /// <param name="name">The key of the sort-merge file.</param>
    [GeneratedCodeCallable]
    public static int LastReturnedLength(string name) => Get(name).LastReturned.Image.Length;

    /// <summary>The most recently RETURNed record at its own length: the current record a RETURN … INTO
    /// sends when the SD's RECORD clause sizes the record larger than every record description (§2023:13.18.43.4 GR6/GR7, GR16).</summary>
    /// <param name="name">The key of the sort-merge file.</param>
    [GeneratedCodeCallable]
    public static TransferRecord LastReturned(string name) => Get(name).LastReturned;

    /// <summary>The managed-slot values the most recently RETURNed record was released with: what the
    /// record area's slot leaves take, since a message tag or pointer has no character image to
    /// carry them. Null when the record held none.</summary>
    /// <param name="name">The key of the sort-merge file.</param>
    [GeneratedCodeCallable]
    public static object?[]? LastReturnedSlots(string name) => Get(name).LastReturnedSlots;

    /// <summary>Rewind the return phase to the first record: emitted before each GIVING file's write-out, so
    /// every file-name-3/-4 receives the full sorted/merged result (ISO §2023:14.9.40.4 GR15 / §2023:14.9.24.4 GR12).</summary>
    /// <param name="name">The key of the sort-merge file.</param>
    [GeneratedCodeCallable]
    public static void Rewind(string name)
    {
        var f = Get(name);
        ReportGivingLoss(name, f);   // the previous GIVING file's processing has ended
        f.Work.Rewind();
        f.Returned = 0;
    }

    /// <summary>An as-if WRITE of a GIVING transfer was unsuccessful and no USE procedure ran. §2023:9.1.14 GR4 ends that WRITE and nothing else, and the as-if CLOSE
    /// (§2023:14.9.40.4 GR15c, §2023:14.9.24.4 GR12c) then sets its own I-O status, normally '00': the FILE STATUS item says nothing of the record. The loss is kept
    /// here and reported when the file's processing ends (<see cref="ReportGivingLoss"/>).</summary>
    /// <param name="name">The key of the sort-merge file.</param>
    /// <param name="file">The key of the GIVING file.</param>
    /// <param name="status">The two characters of the I-O status the WRITE ended with.</param>
    /// <param name="hasStatusItem">The file has a FILE STATUS item, which tells the program while it holds an unsuccessful status.</param>
    [GeneratedCodeCallable]
    public static void GivingRefused(string name, string file, string status, bool hasStatusItem)
    {
        var f = Get(name);
        Failed();
        f.GivingLoss = f.GivingLoss is { } loss ? loss with { Refused = loss.Refused + 1 } : new GivingLoss(file, status, hasStatusItem, 1);
    }

    /// <summary>Report the records the GIVING file did not get: every record released to the statement less those the file took, so the ones no WRITE was attempted for,
    /// after a boundary violation or after a MERGE was terminated, are counted too. A FILE STATUS item that still holds an unsuccessful status has told the program.</summary>
    private static void ReportGivingLoss(string name, SortStore f)
    {
        if (f.GivingLoss is not { } loss) return;
        f.GivingLoss = null;
        if (loss.HasStatusItem && CobolFile.Status(loss.File) is not ['0', ..]) return;
        LostRecords.ReportGiving(CobolFile.SelectNameOf(name), CobolFile.SelectNameOf(loss.File), f.Work.Released - (f.Returned - loss.Refused), loss.Status);
    }

    /// <summary>The as-if READs of a relative USING file have ended. I-O status 14 is an at end condition before the end of the file (§2023:9.1.13.4 GR2): the as-if READ's AT END phrase
    /// takes it (§2023:14.9.40.4 GR12b, §2023:14.9.24.4 GR7b), so no USE procedure runs, and the as-if CLOSE replaces the status. The records that were not read are
    /// reported.</summary>
    /// <param name="name">The key of the sort-merge file.</param>
    /// <param name="file">The key of the USING file.</param>
    [GeneratedCodeCallable]
    public static void UsingEnded(string name, string file)
    {
        if (CobolFile.Status(file) == FileStatusCode.RelativeKeyOverflow)
            LostRecords.ReportUsing(CobolFile.SelectNameOf(name), CobolFile.SelectNameOf(file), FileStatusCode.RelativeKeyOverflow);
    }

    /// <summary>End the SORT/MERGE statement: drop the store, closing (and so deleting) every temporary run file it
    /// holds (the sort file has no persistent storage, ISO §9 sort-merge file model: only RELEASE/RETURN/SORT/MERGE
    /// ever reference it; docs/conformance/3 D-SWK (b)). A USING or GIVING file the SORT opened and a terminated transfer left open is closed
    /// first (<see cref="TransferOpened"/>), whichever way the statement ends.</summary>
    /// <param name="name">The key of the sort-merge file.</param>
    [GeneratedCodeCallable]
    public static void Close(string name)
    {
        try
        {
            var f = Get(name);
            ReportGivingLoss(name, f);
            if (f.OpenTransferFile is { } file && CobolFile.OpenModeIfOpen(file) is not null)
            {
                Failed();   // a transfer ended before its as-if CLOSE
                CobolFile.CloseLeftOpen(file);
            }
        }
        finally { Stores.Remove(name); }
    }

    /// <summary>The SORT's as-if OPEN of a USING or GIVING file has executed: when it was successful the statement owes the file its end.
    /// ISO §2023:14.9.40.4 GR9 a), c): "When this phase terminates, the file referenced by file-name-2 [file-name-3] is not in an open mode" - also
    /// when a fatal exception condition terminates the statement before the as-if CLOSE. The I-O status stays the one that terminated the statement
    /// (<see cref="FileRegistry.CloseLeftOpen"/>). A file the program itself had open is not the statement's to close: its as-if OPEN is unsuccessful.
    /// One file is kept: each transfer closes its file before the next one opens. The sequence phase forgets it (<see cref="Sort"/>), so a USING file
    /// that the output procedure opens stays the program's.</summary>
    /// <param name="name">The key of the sort-merge file.</param>
    /// <param name="file">The key of the USING or GIVING file.</param>
    [GeneratedCodeCallable]
    public static void TransferOpened(string name, string file)
    {
        bool opened = CobolFile.Status(file) is ['0', ..];
        Get(name).OpenTransferFile = opened ? file : null;
        if (!opened) Failed();
    }
}
