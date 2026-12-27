// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Runtime.IO.Store;
using WiseOwl.Cobol.Tests.Shared;
using Xunit;
using static WiseOwl.Cobol.Tests.Shared.FileHarness;

namespace WiseOwl.Cobol.Tests.Unit.Store;

/// <summary>
/// ⛔ THE RUN UNIT'S COMMIT AND ROLLBACK OVER THE DATA ITEMS AND THE FILES TOGETHER (<see cref="TransactionControl"/>;
/// DESIGN-runtime-library.md 2.2.1.10, "The compiler half", in docs/rearchitecture), driven as the
/// emitted code drives it: a real <see cref="RunUnit"/>, real keyed connectors on real host files, and each store's pages
/// through a <see cref="RefusingPageMedium"/> (2.2.1.12's fault injection at the connector's level) whose seam logs and
/// refuses the operation a case names. The files' own regions are <see cref="TransactionFaultMatrixTests"/>';
/// these cases pin what the statements add over them: the data items' image, what the program is told of a
/// refusal, §2023:14.6.13.1.3 GR8, the EC-FLOW conditions and the retirement of a clause.
/// <para>Expected values are the standard's:
/// §2023:14.9.7.4 GR1 / §2023:14.9.36.4 GR1 (<i>"If this statement is executed when there is no active APPLY COMMIT clause, then it
/// has the same effect as a CONTINUE statement with no additional phrases."</i>);
/// §2023:14.9.7.4 GR5 (<i>"The contents of all data-items referenced in the remaining active APPLY COMMIT clauses are saved
/// for potential use in a subsequent rollback."</i>);
/// §2023:14.9.36.4 GR3 (<i>"All files and data-items referenced in active APPLY COMMIT clauses are restored to the state they
/// were in at the execution of the last COMMIT statement or the start of the run unit if no COMMIT statements had
/// previously been executed."</i>);
/// §2023:14.6.13.1.3 GR8 (<i>"if there is a fatal exception condition for a file subject to an active APPLY COMMIT clause,
/// then a ROLLBACK statement is executed unconditionally"</i>);
/// §2023:9.1.13.6 GR1 ('30': <i>"A permanent error exists and no further information is available concerning the
/// input-output operation."</i>); and §2023:9.1.18.7's EC-FLOW-COMMIT and EC-FLOW-ROLLBACK, raised for a statement executed
/// while a SORT or MERGE file statement is active (Table 13: fatal).</para>
/// </summary>
[Trait("Host", "ReFS")]
public sealed class TransactionControlTests
{
    public static TheoryData<FileOrg> Orgs() => [.. KeyedOrgs];

    private static readonly IOException Refusal = new("refused by the host");

    /// <summary>One activated APPLY COMMIT clause as the emitted program class holds it: its data item, the storage
    /// <c>__CommitItems</c> answers it is in, and the FILE STATUS item <c>__CommitStatus</c> stores a refused file's status into.</summary>
    private sealed class Clause(FileRegistry reg, bool hasStatusItem = true)
    {
        private readonly StorageCell _cell = new() { Ref = "INITIAL".PadRight(16) };
        public string Item { get => _cell.Ref.TrimEnd(); set => _cell.Ref = value.PadRight(16); }

        /// <summary>The times the run unit asked where the item is: once at each activation, and once at each COMMIT or ROLLBACK that left the clause active.</summary>
        public int Saves { get; private set; }
        public Dictionary<string, string> StatusItems { get; } = [];

        public CommitItem[] Items()
        {
            Saves++;
            return [CommitItem.Area(new CellPointer(_cell, 0), 0, 16, 0, 0, ofContainer: false, ofArgument: false)];
        }

        public bool StoreStatus(string file)
        {
            if (!hasStatusItem) return false;
            StatusItems[file] = reg.Status(file);
            return true;
        }
    }

    /// <summary>One run unit with its files, each a host file seeded with records 1 to 5 (<c>nnnn</c> + <c>Annn</c>), every
    /// page operation logged on its file's seam as <c>R&lt;page&gt;</c>, <c>W&lt;page&gt;</c> or <c>S</c>.</summary>
    private sealed class Run(FileOrg org) : IDisposable
    {
        public RunUnit Unit { get; } = new();
        public FileRegistry Reg => Unit.Files;
        public TransactionControl Txn => Unit.Transactions;
        public FileOrg Org => org;
        public Dictionary<string, string> Hosts { get; } = [];
        public Dictionary<string, List<string>> Log { get; } = [];

        /// <summary>The refusal the host answers on file f's n-th operation (an index into its log), or null.</summary>
        public Func<string, int, string, Exception?>? Refuse { get; set; }

        /// <summary>Declare connector <paramref name="name"/> over a new seeded host file (the per-file registration of
        /// <c>__Activate</c>), sharing ALL OTHER, LOCK MODE MANUAL.</summary>
        public void Declare(string name)
        {
            string host = Tmp($"pb3338-txn-{name}-{org}");
            Hosts[name] = host;
            Log[name] = [];
            Seed(host, org, ["A001", "A002", "A003", "A004", "A005"]);
            Register(Reg, name, host, org);
        }

        /// <summary>OPEN I-O <paramref name="name"/>, its store's pages through the refusing seam.</summary>
        public void OpenIO(string name)
        {
            var log = Log[name];
            PageMediumObserver.Value = m => new RefusingPageMedium(m,
                write: p => Seam(name, log, $"W{p}"), sync: () => Seam(name, log, "S"), read: p => Seam(name, log, $"R{p}"));
            try { FileHarness.Open(Reg, name, FileOpenMode.IO); }
            finally { PageMediumObserver.Value = null; }
            Assert.Equal("00", Reg.Status(name));
        }

        private Exception? Seam(string file, List<string> log, string op)
        {
            int n = log.Count;
            log.Add(op);
            return Refuse?.Invoke(file, n, op);
        }

        /// <summary>The emitted activation: <c>__CommitItems</c> and <c>__CommitStatus</c> of
        /// <paramref name="clause"/>, for the keyed files the clause names.</summary>
        public void Activate(object owner, Clause clause, params string[] files) =>
            Txn.Activate(owner, files, clause.Items, clause.StoreStatus);

        public string Write(int n, string tail, string name = "F") => FileHarness.Write(Reg, name, org, n, tail);
        public string Rewrite(int n, string tail, string name = "F") => FileHarness.Rewrite(Reg, name, org, n, tail);
        public string Delete(int n, string name = "F") => FileHarness.Delete(Reg, name, org, n);

        /// <summary>Records 1 to 9 as a fresh run unit's OPEN INPUT reads them (absent: null).</summary>
        public string?[] Contents(string name = "F")
        {
            var reader = new FileRegistry();
            Register(reader, "R", Hosts[name], org);
            FileHarness.Open(reader, "R", FileOpenMode.Input);
            var records = new string?[10];
            for (int n = 1; n <= 9; n++)
                records[n] = Read(reader, "R", org, n, out var image) == "00" ? image : null;
            reader.CloseAll();
            return records;
        }

        public void Dispose()
        {
            try { Reg.CloseAll(); }
            finally
            {
                foreach (var host in Hosts.Values) TryDelete(host);
            }
        }
    }

    private static string?[] Seeded()
    {
        var expected = new string?[10];
        for (int n = 1; n <= 5; n++) expected[n] = Rec(n, $"A{n:000}");
        return expected;
    }

    private static string?[] With(string?[] records, int n, string? tail)
    {
        var copy = (string?[])records.Clone();
        copy[n] = tail is null ? null : Rec(n, tail);
        return copy;
    }

    /// <summary>The run unit's transaction on <paramref name="name"/>: it DELETEs record 5, REWRITEs record 1 and WRITEs
    /// record 7.</summary>
    private static void Change(Run r, string name = "F")
    {
        Assert.Equal("00", r.Delete(5, name));
        Assert.Equal("00", r.Rewrite(1, "X001", name));
        Assert.Equal("00", r.Write(7, "A007", name));
    }

    private static string?[] Changed() => With(With(With(Seeded(), 5, null), 1, "X001"), 7, "A007");

    /// <summary>§2023:14.6.13.1.3 GR8 as the emitted hook drives it (<c>SequentialIoEmitter.Item8Applies</c>): the question
    /// asked at the raise, under the statement's checking for the raised condition, and the ROLLBACK when it is due.</summary>
    private static void Item8(Run r, string name, bool checkingEnabled = false)
    {
        if (r.Txn.RollbackDueOnFatal(name, checkingEnabled) is { } status) r.Txn.RollbackOnFatal(name, status);
    }

    // ── The data items' image (§2023:14.9.7.4 GR5, §2023:14.9.36.4 GR3) ─────────────────────────────────────────────────────

    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_rollback_before_any_commit_restores_the_items_as_at_activation_and_the_files_as_at_the_start(FileOrg org)
    {
        using var r = new Run(org);
        r.Declare("F");
        var clause = new Clause(r.Reg);
        r.Activate(this, clause, "F");
        Assert.Equal(1, clause.Saves);              // saved at activation: the state "at the start of the run unit"
        r.OpenIO("F");
        Change(r);
        clause.Item = "CHANGED";
        Assert.Null(r.Txn.Rollback());
        Assert.Equal("INITIAL", clause.Item);
        Assert.Equal(Seeded(), r.Contents());
    }

    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_commit_saves_the_items_and_a_later_rollback_restores_them_with_the_files(FileOrg org)
    {
        using var r = new Run(org);
        r.Declare("F");
        var clause = new Clause(r.Reg);
        r.Activate(this, clause, "F");
        r.OpenIO("F");
        Change(r);
        clause.Item = "ONE";
        Assert.Null(r.Txn.Commit());
        clause.Item = "TWO";
        Assert.Equal("00", r.Write(8, "A008"));
        Assert.Null(r.Txn.Rollback());
        Assert.Equal("ONE", clause.Item);
        Assert.Equal(Changed(), r.Contents());
    }

    /// <summary>GR1 of both statements: with no active clause each is CONTINUE — even where §2023:9.1.18.7 would forbid it,
    /// because GR1 is asked before GR2 (EC-FLOW-COMMIT is not raised with checking on).</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void With_no_active_clause_commit_and_rollback_are_continue(FileOrg org)
    {
        using var r = new Run(org);
        r.Declare("F");
        r.OpenIO("F");
        Assert.Equal("00", r.Write(7, "A007"));
        r.Unit.SortFiles.Get("SD1").Phase = ProcedurePhase.Input;
        r.Unit.Exceptions.SetChecking(CheckedCondition.FlowCommit, true);
        r.Unit.Exceptions.SetChecking(CheckedCondition.FlowRollback, true);
        Assert.False(r.Txn.AnyActive);
        Assert.Null(r.Txn.Rollback());
        Assert.Null(r.Txn.Commit());
        Assert.Equal(With(Seeded(), 7, "A007"), r.Contents());   // the WRITE stands: there was nothing to roll back
    }

    // ── A refused COMMIT at every operation: 2.2.1.10's three regions, as the program sees them ────────────────────

    /// <summary>The COMMIT refused at every page operation it makes. Before the slot write's sync (2.2.1.10's first two
    /// regions) it answers the refused file, '30' in its I-O status and in the FILE STATUS item, and saves NOTHING, so
    /// item 8's ROLLBACK restores the items as at the activation and the file as at its start; refused after it, the
    /// COMMIT stands and answers success. The case is run with a FILE STATUS item and without one
    /// (<see cref="TransactionControl.HasStatusItem"/> false: DOC-A.1-103's "nothing covers this status").</summary>
    [Theory]
    [MemberData(nameof(OrgsWithAndWithoutStatus))]
    public void A_commit_refused_at_every_operation_is_told_and_rolled_back_by_item_8(FileOrg org, bool statusItem)
    {
        List<string> ops;
        using (var m = new Run(org))
        {
            m.Declare("F");
            m.Activate(this, new Clause(m.Reg), "F");
            m.OpenIO("F");
            Change(m);
            int before = m.Log["F"].Count;
            Assert.Null(m.Txn.Commit());
            ops = m.Log["F"].Skip(before).ToList();
        }
        int slot = ops.FindIndex(op => op is "W0" or "W1"), sync2 = ops.FindIndex(Math.Max(slot, 0), op => op == "S");
        Assert.True(slot >= 0 && sync2 > slot, string.Join(' ', ops));
        for (int k = 0; k < ops.Count; k++)
        {
            using var r = new Run(org);
            r.Declare("F");
            var clause = new Clause(r.Reg, statusItem);
            r.Activate(this, clause, "F");
            r.OpenIO("F");
            Change(r);
            clause.Item = "AT-COMMIT";
            int at = r.Log["F"].Count + k;
            r.Refuse = (_, n, _) => n == at ? Refusal : null;
            string? refused = r.Txn.Commit();
            r.Refuse = null;
            if (k > sync2)
            {
                Assert.Null(refused);
                clause.Item = "LATER";
                Assert.Null(r.Txn.Rollback());
                Assert.Equal("AT-COMMIT", clause.Item);     // GR5: the COMMIT saved the items
                Assert.Equal(Changed(), r.Contents());
                continue;
            }
            Assert.Equal("F", refused);
            Assert.Equal("30", r.Reg.Status("F"));
            Assert.Equal(statusItem, r.Txn.HasStatusItem("F"));
            Assert.Equal(statusItem ? "30" : null, clause.StatusItems.GetValueOrDefault("F"));
            Item8(r, "F");                                   // §2023:14.6.13.1.3 GR8
            Assert.Equal("INITIAL", clause.Item);            // the refused COMMIT saved nothing
            Assert.Equal(Seeded(), r.Contents());
        }
    }

    public static TheoryData<FileOrg, bool> OrgsWithAndWithoutStatus()
    {
        var data = new TheoryData<FileOrg, bool>();
        foreach (var org in KeyedOrgs)
        {
            data.Add(org, true);
            data.Add(org, false);
        }
        return data;
    }

    /// <summary>The controls §2023:14.9.36.4 GR2 forbids a ROLLBACK under, as the run unit records each one.</summary>
    public enum Item8Control { InputProcedure, OutputProcedure, RecursiveElement, Method }

    public static TheoryData<FileOrg, Item8Control, bool> Item8ControlsWithAndWithoutChecking()
    {
        var data = new TheoryData<FileOrg, Item8Control, bool>();
        foreach (var org in KeyedOrgs)
            foreach (var control in Enum.GetValues<Item8Control>())
            {
                data.Add(org, control, true);
                data.Add(org, control, false);
            }
        return data;
    }

    /// <summary>A registered runtime element whose activation runs <paramref name="body"/>.</summary>
    private sealed class Body(Action body) : ICobolProgram
    {
        public void Call(CobolArg[] args, CobolArg? returning) => body();
        public void Activate() { }
        public void CloseFiles() { }
    }

    /// <summary>A COMMIT over two files is refused at the SECOND (files commit one at a time, in the order of the run
    /// unit's open stores: the per-file decision of kb/Work PB3454, docs/CONFORMANCE.md A.4.3): the
    /// first file stays committed, the second is at the previous COMMIT once item 8's ROLLBACK has run, and the items,
    /// which the refused COMMIT never saved, are restored.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_two_file_commit_refused_at_the_second_file_leaves_the_first_committed(FileOrg org)
    {
        using var r = new Run(org);
        r.Declare("F");
        r.Declare("G");
        var clause = new Clause(r.Reg);
        r.Activate(this, clause, "F", "G");
        r.OpenIO("F");
        r.OpenIO("G");
        Change(r, "F");
        Change(r, "G");
        clause.Item = "AT-COMMIT";
        r.Refuse = (file, _, op) => file == "G" && op[0] == 'W' ? Refusal : null;
        Assert.Equal("G", r.Txn.Commit());
        r.Refuse = null;
        Assert.Equal("00", r.Reg.Status("F"));
        Assert.Equal("30", r.Reg.Status("G"));
        Assert.Equal("30", clause.StatusItems["G"]);
        Item8(r, "G");
        Assert.Equal("INITIAL", clause.Item);
        Assert.Equal(Changed(), r.Contents("F"));
        Assert.Equal(Seeded(), r.Contents("G"));
    }

    /// <summary>A ROLLBACK the medium refuses answers the refused file with '30', and the items are restored anyway: every
    /// other file was rolled back, and the program is told of the one that was not by its status. A ROLLBACK that is not
    /// refused then finishes the file's.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_refused_rollback_is_told_and_still_restores_the_items(FileOrg org)
    {
        using var r = new Run(org);
        r.Declare("F");
        var clause = new Clause(r.Reg);
        r.Activate(this, clause, "F");
        r.OpenIO("F");
        Change(r);
        clause.Item = "CHANGED";
        r.Refuse = (_, _, op) => op[0] == 'W' ? Refusal : null;
        Assert.Equal("F", r.Txn.Rollback());
        r.Refuse = null;
        Assert.Equal("30", r.Reg.Status("F"));
        Assert.Equal("30", clause.StatusItems["F"]);
        Assert.Equal("INITIAL", clause.Item);
        Assert.Null(r.Txn.Rollback());
        Assert.Equal(Seeded(), r.Contents());
    }

    // ── §2023:14.6.13.1.3 GR8 after an input-output statement ──────────────────────────────────────────────────────

    /// <summary>A WRITE refused by the medium ('30', a fatal I-O status) on a file under commit control: item 8's
    /// unconditional ROLLBACK undoes the transaction's earlier changes and restores the items. On a file no active clause
    /// names, the same refusal rolls nothing back.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void Item_8_rolls_back_after_a_refused_write_only_on_a_file_under_commit_control(FileOrg org)
    {
        using var r = new Run(org);
        r.Declare("F");
        r.Declare("H");
        var clause = new Clause(r.Reg);
        r.Activate(this, clause, "F");
        r.OpenIO("F");
        r.OpenIO("H");
        Change(r);
        clause.Item = "CHANGED";
        r.Refuse = (_, _, op) => op[0] == 'W' ? Refusal : null;
        Assert.Equal("30", r.Write(9, "A009", "H"));
        r.Refuse = null;
        Item8(r, "H");                                       // H is not under commit control: nothing happens
        Assert.Equal("CHANGED", clause.Item);
        r.Refuse = (_, _, op) => op[0] == 'W' ? Refusal : null;
        Assert.Equal("30", r.Write(9, "A009"));
        r.Refuse = null;
        Item8(r, "F");
        Assert.Equal("INITIAL", clause.Item);
        Assert.Equal(Seeded(), r.Contents());
    }

    /// <summary>A non-fatal status ('23' on a READ of an absent record, '22' on a duplicate WRITE) runs no ROLLBACK.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void Item_8_does_nothing_after_a_status_that_is_not_fatal(FileOrg org)
    {
        using var r = new Run(org);
        r.Declare("F");
        var clause = new Clause(r.Reg);
        r.Activate(this, clause, "F");
        r.OpenIO("F");
        Change(r);
        clause.Item = "CHANGED";
        Assert.Equal("22", r.Write(2, "A002"));
        Item8(r, "F");
        Assert.Equal("CHANGED", clause.Item);
        Assert.Null(r.Txn.Commit());
        Assert.Equal(Changed(), r.Contents());
    }

    /// <summary>Item 8 opens <i>"If checking for the exception condition is not enabled"</i>; with checking
    /// enabled items 4-7 decide (a RESUME continues, item 5 NOTE 2, with no ROLLBACK). A refused WRITE ('30', fatal) under
    /// enabled checking is therefore not due, and the transaction stands for the program's own ROLLBACK.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void Item_8_is_not_due_when_checking_for_the_condition_is_enabled(FileOrg org)
    {
        using var r = new Run(org);
        r.Declare("F");
        var clause = new Clause(r.Reg);
        r.Activate(this, clause, "F");
        r.OpenIO("F");
        Change(r);
        clause.Item = "CHANGED";
        r.Refuse = (_, _, op) => op[0] == 'W' ? Refusal : null;
        Assert.Equal("30", r.Write(9, "A009"));
        r.Refuse = null;
        Assert.Null(r.Txn.RollbackDueOnFatal("F", checkingEnabled: true));
        Assert.NotNull(r.Txn.RollbackDueOnFatal("F", checkingEnabled: false));   // the same status, checking off: due
        Item8(r, "F", checkingEnabled: true);
        Assert.Equal("CHANGED", clause.Item);
        Assert.Null(r.Txn.Rollback());
        Assert.Equal("INITIAL", clause.Item);
        Assert.Equal(Seeded(), r.Contents());
    }

    /// <summary>Item 8's ROLLBACK is <i>"a ROLLBACK statement"</i>, so §2023:14.9.36.4 GR2 holds for it: <i>"If
    /// this statement is attempted to be executed under the control of a recursive runtime element or a file SORT or MERGE
    /// statement, then the exception condition EC-FLOW-ROLLBACK is set to exist."</i> A fatal status on a file under commit
    /// control under each control GR2 names raises EC-FLOW-ROLLBACK with checking on and, with it off, rolls nothing
    /// back; the transaction stands for the program's ROLLBACK once the control has ended. The controls are a SORT's input
    /// procedure, an output procedure (the run unit records the procedure's phase, which a SORT's and a MERGE's output
    /// procedure share; the MERGE end to end is the golden <c>pb3544_item8_rollback_in_merge_output_procedure_ec_flow</c>)
    /// and a recursive runtime element in the call chain (end to end:
    /// <c>pb3544_item8_rollback_under_recursive_element_unchecked</c>), or a running method, which is a frame on the
    /// module stack and no program of the table. Checking is set inside the control, because an
    /// activation starts its element's checking from all off.</summary>
    [Theory]
    [MemberData(nameof(Item8ControlsWithAndWithoutChecking))]
    public void Item_8_under_a_forbidding_control_raises_ec_flow_rollback_or_rolls_nothing_back(
        FileOrg org, Item8Control control, bool checking)
    {
        using var r = new Run(org);
        r.Declare("F");
        var clause = new Clause(r.Reg);
        r.Activate(this, clause, "F");
        r.OpenIO("F");
        Change(r);
        clause.Item = "CHANGED";
        r.Refuse = (_, _, op) => op[0] == 'W' ? Refusal : null;
        Assert.Equal("30", r.Write(9, "A009"));
        r.Refuse = null;
        Exception? raised = null;
        bool ran = false;
        void Item8UnderTheControl()
        {
            r.Unit.Exceptions.SetChecking(CheckedCondition.FlowRollback, checking);
            Assert.NotNull(r.Txn.RollbackDueOnFatal("F", checkingEnabled: false));
            raised = Record.Exception(() => r.Txn.RollbackOnFatal("F", r.Txn.RollbackDueOnFatal("F", checkingEnabled: false)!));
            Assert.Equal("CHANGED", clause.Item);            // nothing was rolled back under the control
            ran = true;
        }
        switch (control)
        {
            case Item8Control.InputProcedure:
            case Item8Control.OutputProcedure:
                r.Unit.SortFiles.Get("SD1").Phase =
                    control == Item8Control.InputProcedure ? ProcedurePhase.Input : ProcedurePhase.Output;
                Item8UnderTheControl();
                r.Unit.SortFiles.Remove("SD1");
                break;
            case Item8Control.RecursiveElement:
                r.Unit.Programs.RegisterModule("Cobol.R.__CobolModule", RuntimeAbi.Version.ToString(), RuntimeAbi.CallAbi,
                    () => r.Unit.Programs.Register("R", "R", null, initial: false, common: false, recursive: true,
                        _ => new Body(Item8UnderTheControl)));
                r.Unit.Programs.CallProgram("R", "", [], null, "EC-PROGRAM-NOT-FOUND");
                break;
            case Item8Control.Method:   // a method is no ProgramTable node: its body's prologue pushes the frame
                r.Unit.Modules.Push("M", "C", isNested: false, recursive: true);
                try { Item8UnderTheControl(); }
                finally { r.Unit.Modules.Pop(); }
                break;
        }
        Assert.True(ran);
        if (checking)
            Assert.Equal("EC-FLOW-ROLLBACK", Assert.IsType<CobolFatalException>(raised).EcName);
        else
            Assert.Null(raised);
        Assert.Equal("CHANGED", clause.Item);
        Assert.Null(r.Txn.Rollback());
        Assert.Equal("INITIAL", clause.Item);
        Assert.Equal(Seeded(), r.Contents());
    }

    // ── §2023:9.1.18.7: EC-FLOW-COMMIT, EC-FLOW-ROLLBACK and EC-FLOW-APPLY-COMMIT under an active SORT or MERGE ──────────

    /// <summary>With checking enabled the statement raises its fatal condition and changes nothing; with checking off it
    /// is not executed (docs/CONFORMANCE.md A.4.3): the transaction and the items stay as they were.</summary>
    [Theory]
    [MemberData(nameof(OrgsWithAndWithoutStatus))]
    public void Commit_and_rollback_under_an_active_sort_raise_ec_flow_or_change_nothing(FileOrg org, bool checking)
    {
        using var r = new Run(org);
        r.Declare("F");
        var clause = new Clause(r.Reg);
        r.Activate(this, clause, "F");
        r.OpenIO("F");
        Change(r);
        clause.Item = "CHANGED";
        r.Unit.Exceptions.SetChecking(CheckedCondition.FlowCommit, checking);
        r.Unit.Exceptions.SetChecking(CheckedCondition.FlowRollback, checking);
        // in either procedure, and in neither: the USE procedure of a USING or GIVING file's implicit transfer
        foreach (var phase in new[] { ProcedurePhase.Input, ProcedurePhase.Output, ProcedurePhase.None })
        {
            r.Unit.SortFiles.Get("SD1").Phase = phase;
            if (checking)
            {
                Assert.Equal("EC-FLOW-COMMIT", Assert.Throws<CobolFatalException>(() => r.Txn.Commit()).EcName);
                Assert.Equal("EC-FLOW-ROLLBACK", Assert.Throws<CobolFatalException>(() => r.Txn.Rollback()).EcName);
            }
            else
            {
                Assert.Null(r.Txn.Commit());
                Assert.Null(r.Txn.Rollback());
            }
        }
        Assert.Equal(1, clause.Saves);                       // neither statement ran
        Assert.Equal("CHANGED", clause.Item);
        r.Unit.SortFiles.Remove("SD1");
        Assert.Null(r.Txn.Rollback());                       // the transaction was still there to roll back
        Assert.Equal("INITIAL", clause.Item);
        Assert.Equal(Seeded(), r.Contents());
    }

    /// <summary>§2023:12.4.6.3.4 GR3/GR4: a clause activated under an active SORT or MERGE raises EC-FLOW-APPLY-COMMIT with
    /// the ACTIVATING element's checking on; with it off the clause stays inactive and its file is not put under commit
    /// control. The activated element's own scope is handed back either way.</summary>
    [Theory]
    [MemberData(nameof(OrgsWithAndWithoutStatus))]
    public void An_activation_under_an_active_sort_raises_ec_flow_apply_commit_or_stays_inactive(FileOrg org, bool checking)
    {
        using var r = new Run(org);
        r.Declare("F");
        var clause = new Clause(r.Reg);
        r.Unit.SortFiles.Get("SD1").Phase = ProcedurePhase.Input;
        r.Unit.Modules.Running = r.Unit.Modules.Running with { ActivatorApplyCommit = checking };   // the activating CALL's checking, latched
        if (checking)
            Assert.Equal("EC-FLOW-APPLY-COMMIT",
                Assert.Throws<CobolFatalException>(() => r.Activate(this, clause, "F")).EcName);
        else
            r.Activate(this, clause, "F");
        Assert.False(r.Txn.AnyActive);
        Assert.False(r.Reg.Transactions.IsCommitControlled("F"));
        Assert.Equal(0, clause.Saves);
        Assert.False(r.Unit.Exceptions.IsChecked(CheckedCondition.FlowApplyCommit));
    }

    /// <summary>§2023:12.4.6.3.4 GR6: "If an attempt is made to change the address of a data item containing a data-item subject to an APPLY COMMIT
    /// clause, the EC-FLOW-APPLY-COMMIT exception condition is set to exist." The item at positions 4 to 7 is subject. The condition exists for a based
    /// item that holds all of it and gets another address, when the subject is a linkage item, whose address is its argument's. It does not exist for an
    /// item that holds a part of it or none, for the address the item has already, for a subject item of another section, and after the clause
    /// was deactivated by the COMMIT that follows a CANCEL (GR5). With checking off the address is changed.</summary>
    [Theory]
    [InlineData(4, 4, true, true)]     // the argument itself
    [InlineData(0, 16, true, true)]    // an item that contains it
    [InlineData(5, 4, true, false)]    // an item that holds a part of it
    [InlineData(8, 4, true, false)]    // an item beside it
    [InlineData(0, 16, false, false)]  // the item the clause names is no linkage item
    public void A_changed_address_of_an_item_that_holds_an_argument_raises_ec_flow_apply_commit(int start, int width, bool argument, bool raises)
    {
        var unit = new RunUnit();
        var cell = new StorageCell { Ref = new string('X', 16) };
        var elsewhere = new CellPointer(new StorageCell { Ref = new string('Y', 16) }, 0);
        var at = new CellPointer(cell, start);
        unit.Transactions.Activate(this, [], () => [CommitItem.Area(new CellPointer(cell, 0), 4, 4, 0, 0, ofContainer: false, ofArgument: argument)], _ => false);
        unit.Exceptions.SetChecking(CheckedCondition.FlowApplyCommit, true);
        if (raises)
            Assert.Equal("EC-FLOW-APPLY-COMMIT",
                Assert.Throws<CobolFatalException>(() => unit.Transactions.ChangeAddress(at, width, elsewhere)).EcName);
        else
            Assert.Same(elsewhere, unit.Transactions.ChangeAddress(at, width, elsewhere));
        Assert.NotNull(unit.Transactions.ChangeAddress(at, width, new CellPointer(cell, start)));   // the same address

        unit.Exceptions.SetChecking(CheckedCondition.FlowApplyCommit, false);
        Assert.Same(elsewhere, unit.Transactions.ChangeAddress(at, width, elsewhere));

        unit.Exceptions.SetChecking(CheckedCondition.FlowApplyCommit, true);
        unit.Transactions.Retire(this);
        unit.Transactions.Commit();
        Assert.Same(elsewhere, unit.Transactions.ChangeAddress(at, width, elsewhere));
    }

    // ── §2023:9.1.18.7 / §2023:8.6.6: a METHOD is a recursive runtime element, though it is no ProgramTable node ──

    /// <summary>§2023:14.9.7.4 GR2 and §2023:14.9.36.4 GR2: <i>"under the control of a recursive runtime element"</i>, and §2023:8.6.6:
    /// <i>"Functions and methods are always recursive."</i> A method's frame on the run unit's module stack (pushed by the
    /// emitted method body, <c>MethodEmitter.EmitMethod</c>) is such a control, and so is a plain program the method CALLs:
    /// with checking on COMMIT and ROLLBACK raise their fatal conditions and change nothing, with it off they are not
    /// executed.</summary>
    [Theory]
    [MemberData(nameof(OrgsWithAndWithoutStatus))]
    public void Commit_and_rollback_under_an_active_method_raise_ec_flow_or_change_nothing(FileOrg org, bool checking)
    {
        using var r = new Run(org);
        r.Declare("F");
        var clause = new Clause(r.Reg);
        r.Activate(this, clause, "F");
        r.OpenIO("F");
        Change(r);
        clause.Item = "CHANGED";
        r.Unit.Exceptions.SetChecking(CheckedCondition.FlowCommit, checking);
        r.Unit.Exceptions.SetChecking(CheckedCondition.FlowRollback, checking);
        r.Unit.Modules.Push("M", "C", isNested: false, recursive: true);
        try
        {
            if (checking)
            {
                Assert.Equal("EC-FLOW-COMMIT", Assert.Throws<CobolFatalException>(() => r.Txn.Commit()).EcName);
                Assert.Equal("EC-FLOW-ROLLBACK", Assert.Throws<CobolFatalException>(() => r.Txn.Rollback()).EcName);
            }
            else
            {
                Assert.Null(r.Txn.Commit());
                Assert.Null(r.Txn.Rollback());
            }
            // A plain program the method CALLs is under the method's control all the same.
            r.Unit.Modules.Push("P", "P", isNested: false, recursive: false);
            try
            {
                if (checking)
                    Assert.Equal("EC-FLOW-COMMIT", Assert.Throws<CobolFatalException>(() => r.Txn.Commit()).EcName);
                else
                    Assert.Null(r.Txn.Commit());
            }
            finally { r.Unit.Modules.Pop(); }
        }
        finally { r.Unit.Modules.Pop(); }
        Assert.Equal(1, clause.Saves);                       // no statement ran
        Assert.Equal("CHANGED", clause.Item);
        Assert.Null(r.Txn.Rollback());                       // the method has returned: the transaction was still there
        Assert.Equal("INITIAL", clause.Item);
        Assert.Equal(Seeded(), r.Contents());
    }

    /// <summary>The negative control of the test above: with only programs that carry no RECURSIVE attribute on the module
    /// stack, a COMMIT runs (§2023:14.9.7.4 GR3) — the frame's flag, never its presence, is the control.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void Commit_under_programs_that_are_not_recursive_runs(FileOrg org)
    {
        using var r = new Run(org);
        r.Declare("F");
        var clause = new Clause(r.Reg);
        r.Activate(this, clause, "F");
        r.OpenIO("F");
        Change(r);
        clause.Item = "CHANGED";
        r.Unit.Exceptions.SetChecking(CheckedCondition.FlowCommit, true);
        r.Unit.Modules.PushMain("MAIN", recursive: false);
        r.Unit.Modules.Push("P", "P", isNested: false, recursive: false);
        Assert.Null(r.Txn.Commit());
        Assert.Equal(2, clause.Saves);
        Assert.Equal(Changed(), r.Contents());
    }

    /// <summary>§2023:12.4.6.3.4 GR3 and §2023:9.1.18.7: a clause activated while a method runs raises EC-FLOW-APPLY-COMMIT with
    /// the ACTIVATING element's checking on; with it off the clause stays inactive and its file is not put under commit
    /// control.</summary>
    [Theory]
    [MemberData(nameof(OrgsWithAndWithoutStatus))]
    public void An_activation_under_an_active_method_raises_ec_flow_apply_commit_or_stays_inactive(FileOrg org, bool checking)
    {
        using var r = new Run(org);
        r.Declare("F");
        var clause = new Clause(r.Reg);
        r.Unit.Modules.Push("M", "C", isNested: false, recursive: true);
        r.Unit.Modules.Running = r.Unit.Modules.Running with { ActivatorApplyCommit = checking };   // the activating CALL's checking, latched
        try
        {
            if (checking)
                Assert.Equal("EC-FLOW-APPLY-COMMIT",
                    Assert.Throws<CobolFatalException>(() => r.Activate(this, clause, "F")).EcName);
            else
                r.Activate(this, clause, "F");
        }
        finally { r.Unit.Modules.Pop(); }
        Assert.False(r.Txn.AnyActive);
        Assert.False(r.Reg.Transactions.IsCommitControlled("F"));
        Assert.Equal(0, clause.Saves);
        Assert.False(r.Unit.Exceptions.IsChecked(CheckedCondition.FlowApplyCommit));
    }

    // ── Retirement: a canceled element or a returned INITIAL program (§2023:14.9.7.4 GR3, §2023:14.9.36.4 GR4-GR6) ──────────

    /// <summary>A retired clause's items are not restored, and the next COMMIT or ROLLBACK deactivates it, while
    /// another element's active clause is restored and saved as before.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_retired_clause_is_not_restored_and_the_next_statement_deactivates_it(FileOrg org)
    {
        using var r = new Run(org);
        r.Declare("F");
        object canceled = new(), live = new();
        var gone = new Clause(r.Reg);
        var kept = new Clause(r.Reg);
        r.Activate(canceled, gone, "F");
        r.Activate(live, kept, "F");
        r.OpenIO("F");
        gone.Item = "GONE-CHANGED";
        kept.Item = "KEPT-CHANGED";
        r.Txn.Retire(canceled);
        Assert.Null(r.Txn.Rollback());
        Assert.Equal("GONE-CHANGED", gone.Item);             // GR4/GR5: the canceled element's items are not restored
        Assert.Equal("INITIAL", kept.Item);
        Assert.True(r.Reg.Transactions.IsCommitControlled("F"));          // the live clause still names F
        Assert.Null(r.Txn.Commit());
        Assert.Equal(1, gone.Saves);                         // GR6: deactivated by the ROLLBACK, never saved again
        Assert.Equal(3, kept.Saves);                         // the activation, the ROLLBACK and the COMMIT
        Assert.True(r.Txn.AnyActive);
        r.Txn.Retire(live);
        Assert.Null(r.Txn.Commit());                         // §2023:14.9.7.4 GR3: the COMMIT deactivates the last clause
        Assert.False(r.Txn.AnyActive);
        Assert.Equal(3, kept.Saves);
        Assert.False(r.Reg.Transactions.IsCommitControlled("F"));         // no active clause names F
    }

    /// <summary>⛔ A FILE WHOSE LAST CLAUSE IS DEACTIVATED LEAVES COMMIT CONTROL. §2023:14.9.7.4 GR3 (<i>"The COMMIT
    /// statement also deactivates any APPLY COMMIT clauses in exited initial programs and canceled runtime elements"</i>) and
    /// §2023:14.9.36.4 GR6 for the ROLLBACK end the clause, and §2023:12.4.6.3.4 GR5 makes it active only until then; so F's changes
    /// after the deactivating statement are no ROLLBACK's (§2023:14.9.36.4 GR3 restores <i>"All files and data-items referenced
    /// in active APPLY COMMIT clauses"</i>) and a fatal status on F runs no §2023:14.6.13.1.3 GR8 ROLLBACK, while another
    /// element's active clause, on file G, keeps the run unit's commit control alive. Both deactivating statements are
    /// cases: the COMMIT (<paramref name="byCommit"/>) and the ROLLBACK.</summary>
    [Theory]
    [MemberData(nameof(OrgsByStatement))]
    public void A_file_whose_last_clause_is_deactivated_is_no_rollbacks_and_no_item_8s(FileOrg org, bool byCommit)
    {
        using var r = new Run(org);
        r.Declare("F");
        r.Declare("G");
        object canceled = new(), live = new();
        var gone = new Clause(r.Reg);
        var kept = new Clause(r.Reg);
        r.Activate(canceled, gone, "F");
        r.Activate(live, kept, "G");
        r.OpenIO("F");
        r.OpenIO("G");
        r.Txn.Retire(canceled);
        Assert.Null(byCommit ? r.Txn.Commit() : r.Txn.Rollback());
        Assert.False(r.Reg.Transactions.IsCommitControlled("F"));
        Assert.True(r.Reg.Transactions.IsCommitControlled("G"));
        Assert.True(r.Txn.AnyActive);
        if (!byCommit)                                       // GR3: opened since the start of the run unit, so the ROLLBACK closed both
        {
            r.OpenIO("F");
            r.OpenIO("G");
        }
        Change(r);                                           // F's changes, made after the deactivation
        Assert.Equal("00", r.Write(8, "A008", "G"));         // G's change, under its active clause
        kept.Item = "CHANGED";
        r.Refuse = (file, _, op) => file == "F" && op[0] == 'W' ? Refusal : null;
        Assert.Equal("30", r.Write(9, "A009"));              // a fatal status on F
        r.Refuse = null;
        Item8(r, "F");                                       // F is subject to no active clause: no ROLLBACK
        Assert.Equal("CHANGED", kept.Item);
        Assert.Null(r.Txn.Rollback());
        Assert.Equal(Changed(), r.Contents("F"));            // F is no ROLLBACK's: every change of it survives
        Assert.Equal(Seeded(), r.Contents("G"));             // G is rolled back
        Assert.Equal("INITIAL", kept.Item);
    }

    /// <summary>⛔ THE DEACTIVATION PUTS THE FILE CONTROL ENTRY'S OWN LOCK POSTURE BACK. Under commit control
    /// §2023:9.1.16 applies <i>"an implicit LOCK MODE IS AUTOMATIC WITH LOCK ON MULTIPLE RECORDS"</i>, so a READ locks its record
    /// (§2023:12.4.5.9.4 GR4) and another connector's READ of it answers '51'. Once the clause naming F is deactivated F is no
    /// longer a file subject to commit and rollback, and its entry's LOCK MODE IS MANUAL holds again: a READ without the
    /// WITH LOCK phrase locks nothing, and the other connector reads the record '00'.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_deactivated_clause_gives_the_file_its_declared_lock_posture_back(FileOrg org)
    {
        using var r = new Run(org);
        r.Declare("F");
        Register(r.Reg, "F2", r.Hosts["F"], org);
        object canceled = new();
        var gone = new Clause(r.Reg);
        r.Activate(canceled, gone, "F");
        r.OpenIO("F");
        FileHarness.Open(r.Reg, "F2", FileOpenMode.IO);
        Assert.Equal("00", Read(r.Reg, "F", org, 2, out _));
        Assert.Equal("51", Read(r.Reg, "F2", org, 2, out _));   // AUTOMATIC under commit control: F's READ locked record 2
        r.Txn.Retire(canceled);
        r.Reg.Close("F");
        Assert.Null(r.Txn.Commit());                            // deactivates the clause; F's kept locks released
        r.OpenIO("F");
        Assert.Equal("00", Read(r.Reg, "F", org, 2, out _));
        Assert.Equal("00", Read(r.Reg, "F2", org, 2, out _));   // MANUAL again: a READ without WITH LOCK locks nothing
    }

    /// <summary>⛔ The refused arm: a ROLLBACK the medium refuses still deactivates the retired clause
    /// (§2023:14.9.36.4 GR6 is not conditioned on GR3's success) and takes F out of commit control, but F's transaction, made
    /// while the clause was active, stays OWED: the refusal is told ('30'), and the next ROLLBACK, which another element's
    /// active clause keeps from being a CONTINUE (GR1), finishes it, because the registry finds the transaction by its open
    /// id and not by the connector's commit-control flag.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_refused_rollback_that_deactivates_the_clause_leaves_the_files_transaction_owed(FileOrg org)
    {
        using var r = new Run(org);
        r.Declare("F");
        r.Declare("G");
        object canceled = new(), live = new();
        var gone = new Clause(r.Reg);
        var kept = new Clause(r.Reg);
        r.Activate(canceled, gone, "F");
        r.Activate(live, kept, "G");
        r.OpenIO("F");
        Change(r);                                           // F's changes, made while its clause is active
        r.Txn.Retire(canceled);
        r.Refuse = (file, _, op) => file == "F" && op[0] == 'W' ? Refusal : null;
        Assert.Equal("F", r.Txn.Rollback());
        r.Refuse = null;
        Assert.Equal("30", r.Reg.Status("F"));
        Assert.False(r.Reg.Transactions.IsCommitControlled("F"));         // GR6: the clause is deactivated all the same
        Assert.NotEqual(0UL, r.Reg.TransactionOf("F"));      // ... and F's transaction is owed
        Assert.Null(r.Txn.Rollback());                       // the next ROLLBACK finishes it
        Assert.Equal(0UL, r.Reg.TransactionOf("F"));
        Assert.Equal(Seeded(), r.Contents("F"));
    }

    /// <summary>⛔ The refused COMMIT: a COMMIT the medium refuses deactivates NOTHING (§2023:14.9.7.4 GR3's
    /// deactivation is the COMMIT's effect, and a refused COMMIT made no change permanent), so a retired clause naming F
    /// keeps F under commit control until §2023:14.6.13.1.3 GR8's ROLLBACK, which is due because F is <i>"a file subject to
    /// an active APPLY COMMIT clause"</i>, restores F with every other file and the live clause's data items
    /// (§2023:14.9.36.4 GR3), and only then deactivates the retired clause (§2023:14.9.36.4 GR6) and takes F out of commit control.
    /// A deactivation run before the refusal is told (or in a finally) would release F first: item 8 would find F under
    /// no clause and run no ROLLBACK, and F's changes would stay in its open transaction for the run unit's end to make
    /// permanent.</summary>
    [Theory]
    [MemberData(nameof(Orgs))]
    public void A_refused_commit_deactivates_nothing_and_item_8_restores_the_file_then_deactivates_the_clause(FileOrg org)
    {
        using var r = new Run(org);
        r.Declare("F");
        r.Declare("G");
        object canceled = new(), live = new();
        var gone = new Clause(r.Reg);
        var kept = new Clause(r.Reg);
        r.Activate(canceled, gone, "F");
        r.Activate(live, kept, "G");
        r.OpenIO("F");
        r.OpenIO("G");
        Change(r);                                           // F's changes, made while its clause is active
        Assert.Equal("00", r.Write(8, "A008", "G"));         // G's change, under the live clause
        kept.Item = "CHANGED";
        r.Txn.Retire(canceled);
        int at = r.Log["F"].Count;
        r.Refuse = (file, n, op) => file == "F" && n >= at && op[0] == 'W' ? Refusal : null;
        Assert.Equal("F", r.Txn.Commit());                   // refused at F's first page write: before its slot sync
        r.Refuse = null;
        Assert.Equal("30", r.Reg.Status("F"));
        Assert.Equal("30", kept.StatusItems.GetValueOrDefault("F"));
        Assert.True(r.Reg.Transactions.IsCommitControlled("F"));          // the refused COMMIT deactivated nothing
        Assert.Equal(1, kept.Saves);                         // ... and saved nothing (GR5 is the COMMIT's)
        Item8(r, "F");                                       // §2023:14.6.13.1.3 GR8: due, F is still subject to a clause
        Assert.Equal(Seeded(), r.Contents("F"));             // GR3: F restored
        Assert.Equal(Seeded(), r.Contents("G"));             // ... with every other file under commit control
        Assert.Equal("INITIAL", kept.Item);                  // ... and the live clause's items
        Assert.False(r.Reg.Transactions.IsCommitControlled("F"));         // GR6: item 8's ROLLBACK deactivated the retired clause
        Assert.True(r.Reg.Transactions.IsCommitControlled("G"));
        Assert.True(r.Txn.AnyActive);
        Assert.Null(r.Txn.Commit());
        Assert.Equal(1, gone.Saves);                         // deactivated: never saved again
        Assert.Equal(3, kept.Saves);                         // the activation, item 8's ROLLBACK and the COMMIT
    }

    public static TheoryData<FileOrg, bool> OrgsByStatement()
    {
        var data = new TheoryData<FileOrg, bool>();
        foreach (var org in KeyedOrgs)
        {
            data.Add(org, true);
            data.Add(org, false);
        }
        return data;
    }
}
