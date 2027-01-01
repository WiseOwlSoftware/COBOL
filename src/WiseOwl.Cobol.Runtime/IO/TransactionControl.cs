// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.Exceptions;

namespace WiseOwl.Cobol.Runtime.IO;

/// <summary>
/// The run unit's COMMIT and ROLLBACK (ISO §2023:9.1.18):
/// the one place the COMMIT and ROLLBACK statements, the activation of an APPLY COMMIT clause and §2023:14.6.13.1.3
/// item 8's unconditional ROLLBACK meet. The files' half is the transaction coordinator's (keyed and sequential files
/// alike), reached through <see cref="TransactionCoordinator.Commit()"/> and <see cref="TransactionCoordinator.Rollback"/>; the data items' half is
/// here: every activated APPLY COMMIT clause is a <see cref="Participant"/> whose emitted <c>__CommitItems</c> says where the
/// clause's data items are (its identifier-1 operands and §2023:12.4.6.3.3 SR9's file status, LINAGE and RECORD items), and
/// <see cref="SavedDataItems{TClause}"/> keeps their one saved state.
/// <para><b>Active, and deactivated.</b> A clause becomes active when its runtime element is activated (§2023:12.4.6.3.4
/// GR5) and is a participant from then on. A CANCEL of the element, or the return of an INITIAL program (whose
/// implicit CANCEL ends the instance), retires it (<see cref="Retire"/>): its data items stop being restored
/// (§2023:14.9.36.4 GR4/GR5) and the next COMMIT or ROLLBACK deactivates it (§2023:14.9.7.4 GR3, §2023:14.9.36.4 GR6). An EXTERNAL item
/// still described by another active clause is restored through that clause, which is GR4/GR5's exception.</para>
/// <para><b>Run-unit scope.</b> A COMMIT or ROLLBACK acts on every active clause of the run unit whichever element
/// executes it (§2023:14.9.7.1, §2023:14.9.36.1), so the statement emits a call here and nothing of its own element's clause.</para>
/// </summary>
internal sealed class TransactionControl(FileRegistry files, ModuleStack modules, SortFileTable sorts, ExceptionEngine exceptions)
{
    /// <summary>One activated APPLY COMMIT clause: the element instance that activated it, the file connectors it put
    /// under commit control, where its data items are, and the FILE STATUS store of the element's own files
    /// (<see cref="StoreStatus"/>).</summary>
    private sealed class Participant(object owner, string[] files, Func<CommitItem[]> items, Func<string, bool> storeStatus)
    {
        public object Owner { get; } = owner;
        public string[] Files { get; } = files;
        public Func<CommitItem[]> Items { get; } = items;
        public Func<string, bool> StoreStatus { get; } = storeStatus;
        public bool Retired { get; set; }
    }

    private readonly List<Participant> _participants = [];

    private readonly SavedDataItems<Participant> _saved = new(static p => p.Retired);

    /// <summary>Per refused file, whether its last refusal reached a FILE STATUS item (<see cref="HasStatusItem"/>).</summary>
    private readonly Dictionary<string, bool> _toldByStatusItem = [];

    /// <summary>Whether a clause is active in the run unit: §2023:14.9.7.4 GR1 / §2023:14.9.36.4 GR1's "no active APPLY COMMIT
    /// clause" is its negation.</summary>
    public bool AnyActive => _participants.Count > 0;

    /// <summary>§2023:9.1.18.7's "under the control of a recursive runtime element, or … the MERGE or SORT file statements".
    /// A recursive runtime element (§2023:8.6.6) is a RECURSIVE program, a function or a method, and the run unit's module
    /// stack holds the frame of each kind while it runs (<see cref="ModuleStack.AnyRecursive"/>: the stack is asked, not
    /// <see cref="ProgramTable"/>, because a method is no node of the table). A file SORT or MERGE controls everything executed while it is "active",
    /// not its input and output procedures alone: the USE procedure its implicit transfer of a USING or GIVING file invokes, and what that calls, too.</summary>
    private bool FlowForbidden(out string why)
    {
        if (modules.AnyRecursive) { why = "under the control of a recursive runtime element"; return true; }
        if (sorts.AnyActive)
        {
            why = "under the control of a file SORT or MERGE statement";
            return true;
        }
        why = "";
        return false;
    }

    /// <summary>Activate an APPLY COMMIT clause (§2023:12.4.6.3.4 GR5): emitted at the activation of a runtime element that
    /// contains one, at every activation. <paramref name="fileNames"/> are the file connectors the clause names (every
    /// organization §2023:9.1.18.2 admits: the keyed ones and the sequential ones),
    /// put under commit control (<see cref="TransactionCoordinator.RegisterCommitControl"/>) at the first one. The data items' state is
    /// saved at once, because a ROLLBACK before the first COMMIT restores the state "at the start of the run unit" (§2023:14.9.36.4 GR3),
    /// which for an element activated later is its state at activation. A later activation of the same instance adds what it binds anew,
    /// its local-storage and the arguments its linkage items stand for (<see cref="SavedDataItems{TClause}"/>). An activation
    /// §2023:12.4.6.3.4 GR3/GR4 forbids does none of it: EC-FLOW-APPLY-COMMIT is raised when checking is enabled
    /// (Table 13's row for "Invocation of a runtime element with an APPLY COMMIT clause in effect by a runtime element for
    /// which commit and rollback is not permitted"), the ACTIVATING element's checking, which the activation boundary
    /// latched (<see cref="ExceptionEngine.ActivatorFlowApplyCommit"/>), and with checking off the clause stays as it was.</summary>
    public void Activate(object owner, string[] fileNames, Func<CommitItem[]> items, Func<string, bool> storeStatus)
    {
        if (FlowForbidden(out string why))
        {
            // The activated element's own checking scope is open here (all off but what its statements enable), so the
            // activator's latched answer is put in force for this one raise and the scope's value handed back.
            bool scoped = exceptions.IsChecked(CheckedCondition.FlowApplyCommit);
            exceptions.SetChecking(CheckedCondition.FlowApplyCommit, exceptions.ActivatorFlowApplyCommit);
            try { exceptions.RaiseIfEnabled(CheckedCondition.FlowApplyCommit, $"an APPLY COMMIT clause activated {why} (ISO §2023:12.4.6.3.4 GR3/GR4)"); }
            finally { exceptions.SetChecking(CheckedCondition.FlowApplyCommit, scoped); }
            return;
        }
        var participant = _participants.Find(p => ReferenceEquals(p.Owner, owner) && !p.Retired);
        if (participant is null)
        {
            foreach (var name in fileNames) files.Transactions.RegisterCommitControl(name);
            _participants.Add(participant = new Participant(owner, fileNames, items, storeStatus));
        }
        _saved.Save(participant, participant.Items());
    }

    /// <summary>A statement is about to change the address of a BASED item of <paramref name="width"/> positions (§2023:12.4.6.3.4 GR6): <i>"If an
    /// attempt is made to change the address of a data item containing a data-item subject to an APPLY COMMIT clause, the EC-FLOW-APPLY-COMMIT
    /// exception condition is set to exist."</i> The subject item is a linkage item of an active clause, whose address is its argument's: the based item
    /// has been that argument, or contained it, since the last COMMIT or ROLLBACK (<see cref="SavedDataItems{TClause}.HoldsArgument"/>). An item the clause
    /// names in another section has an address no statement changes, and a based item that only views it moves alone. Returns
    /// <paramref name="to"/>, the address to store; the raise precedes the store, so a program that recovers has the item where it was. Asked only where
    /// checking is enabled.</summary>
    public ManagedPointer ChangeAddress(ManagedPointer? from, int width, ManagedPointer to)
    {
        if (from is CellPointer at && !at.IsNull && at.Generation == at.Cell.Generation && !ManagedPointer.SameTarget(at, to) && _saved.HoldsArgument(at, width))
            exceptions.RaiseIfEnabled(CheckedCondition.FlowApplyCommit, "the address of a data item is changed that holds the argument of a linkage item subject to an active APPLY COMMIT "
                + "clause (ISO §2023:12.4.6.3.4 GR6)");
        return to;
    }

    /// <summary>The element instance <paramref name="owner"/> has been canceled or, an INITIAL program, has returned
    /// (§2023:14.9.7.4 GR3, §2023:14.9.36.4 GR4-GR6): its data items stop being restored, and the next COMMIT or ROLLBACK
    /// deactivates its clause. Its files stay under commit control until then (a CLOSE under commit control keeps the
    /// transaction), but no ROLLBACK opens one again: its internal file connectors ended with the instance
    /// (<see cref="TransactionCoordinator.EndWithItsElement"/>).</summary>
    public void Retire(object owner)
    {
        foreach (var p in _participants)
            if (ReferenceEquals(p.Owner, owner))
            {
                p.Retired = true;
                foreach (var name in p.Files) files.Transactions.EndWithItsElement(name);
                _saved.Ended(p);
            }
    }

    /// <summary>The COMMIT statement (§2023:14.9.7.4). Returns the connector name of the file whose COMMIT the medium
    /// refused, with '30' already in its I-O status and in its FILE STATUS item (<see cref="Refused"/>), or null.
    /// A COMMIT §2023:9.1.18.7 forbids raises EC-FLOW-COMMIT (GR2) or, with checking off, does nothing.
    /// GR1: with no active clause the statement is CONTINUE, the registry has no transaction and there is nothing to
    /// save. GR3: the files' changes are made permanent and their record locks released (the registry's half), and the
    /// clauses of exited initial programs and canceled elements are deactivated; GR5: the remaining clauses' data items
    /// are saved. A refused COMMIT saves nothing and deactivates nothing: §2023:14.6.13.1.3 GR8's ROLLBACK follows it.
    /// One that is decided and not yet in every file is refused for its file and committed all the same, so the ROLLBACK that follows has nothing to take back.</summary>
    public string? Commit()
    {
        if (!AnyActive) return null;   // GR1: CONTINUE, before GR2 is asked
        if (FlowForbidden(out string why))
        {
            exceptions.RaiseIfEnabled(CheckedCondition.FlowCommit, $"COMMIT executed {why} (ISO §2023:14.9.7.4 GR2)");
            return null;
        }
        string? refused = files.Transactions.Commit(out bool isDecided);
        if (isDecided) SaveData();
        return refused is null ? null : Refused(refused);
    }

    /// <summary>The ROLLBACK statement (§2023:14.9.36.4). The files first (the registry's half, GR3: every change of the run
    /// unit since the last COMMIT reversed, its record locks released), then the data items of every clause that is not
    /// retired (GR3's second sentence; GR4/GR5 exclude the canceled and exited ones), then the retired clauses are
    /// deactivated (GR6). A file it cannot restore is one whose changes the medium will not roll back ('30') or one it cannot open again
    /// (that OPEN's I-O status); its connector name is returned as <see cref="Commit"/> does, or null. A ROLLBACK
    /// §2023:9.1.18.7 forbids raises EC-FLOW-ROLLBACK (GR2) or, with checking off, does nothing. The data items are restored
    /// even when a file's ROLLBACK is refused: every other file was rolled back, and the program is told of the one that
    /// was not by its I-O status.</summary>
    public string? Rollback() => Execute() is { } refused ? Refused(refused) : null;

    /// <summary>The ROLLBACK statement's general rules (§2023:14.9.36.4 GR1-GR6), shared by the program's ROLLBACK
    /// (<see cref="Rollback"/>) and §2023:14.6.13.1.3 GR8's (<see cref="RollbackOnFatal"/>): returns the connector name of
    /// the first file that was not restored, not yet told to the program, or null.</summary>
    private string? Execute()
    {
        if (!AnyActive) return null;   // GR1: CONTINUE, before GR2 is asked
        if (FlowForbidden(out string why))
        {
            exceptions.RaiseIfEnabled(CheckedCondition.FlowRollback, $"ROLLBACK executed {why} (ISO §2023:14.9.36.4 GR2)");
            return null;
        }
        string? refused = files.Transactions.Rollback();
        RestoreData();
        return refused;
    }

    /// <summary>§2023:14.6.13.1.3 item 8's question: <i>"If checking for the exception condition is not enabled, … However,
    /// if there is a fatal exception condition for a file subject to an active APPLY COMMIT clause, then a ROLLBACK
    /// statement is executed unconditionally."</i> The fatal I-O status the ROLLBACK is due for, or null: it is due when <paramref name="checkingEnabled"/> is false (the emitter's
    /// fact: the raised condition's bit in the statement's checking, with checking enabled items 4-7 decide, and a
    /// RESUME continues with no ROLLBACK), <paramref name="name"/>'s I-O status is fatal and the file is under commit
    /// control. Asked at the raise, before any declarative runs, so a declarative that replaces the file's status (its
    /// own CLOSE of the file) does not change the answer; the emitter runs <see cref="RollbackOnFatal"/> after the
    /// declarative when it is due (<c>SequentialIoEmitter.Item8Applies</c>, the one rule).</summary>
    public string? RollbackDueOnFatal(string name, bool checkingEnabled) =>
        !checkingEnabled && files.Transactions.IsCommitControlled(name) && files.Status(name) is var status && ExceptionCatalog.IsFatalIoStatus(status) ? status : null;

    /// <summary>§2023:14.6.13.1.3 item 8's ROLLBACK: <i>"a ROLLBACK statement is executed"</i>, so it is the ROLLBACK
    /// statement's general rules (<see cref="Execute"/>): with no active clause it is CONTINUE (§2023:14.9.36.4 GR1), and under
    /// the control of a recursive runtime element or a file SORT or MERGE statement it raises EC-FLOW-ROLLBACK and rolls
    /// nothing back (GR2), an input-output statement in a SORT input or output procedure reaches it. Files and data
    /// items are restored alike. Its own refusal is not told to the program (the connector's I-O status keeps the '30',
    /// the FILE STATUS item the restored value): it is left to the run unit's termination and the dead-owner step, never
    /// to a second exception processing, which would repeat this one without end.
    /// <para>The program did not write this ROLLBACK, and the FILE STATUS item it restores (§2023:14.9.36.4 GR3) no longer holds <paramref name="status"/>, the fatal
    /// status of <paramref name="name"/> it follows, so standard error says that it is executed (<see cref="LostRecords.ReportRollback"/>).</para></summary>
    public void RollbackOnFatal(string name, string status)
    {
        if (AnyActive && !FlowForbidden(out _))
        {
            if (files.Transactions.HasNothingButADecidedCommit) LostRecords.ReportRollbackOfNothing(CobolFile.SelectNameOf(name), status);
            else LostRecords.ReportRollback(CobolFile.SelectNameOf(name), status);
        }
        if (Execute() is { } refused) files.EndModeScope(refused);   // no exception processing follows, so nothing selects by its mode
    }

    /// <summary>The refused file of a COMMIT or ROLLBACK, told to the program (docs/conformance/5, A.4.3):
    /// the registry has set its I-O status, and the element that describes the
    /// file stores it into its FILE STATUS item. Returns the name for the statement's exception processing.</summary>
    private string Refused(string name)
    {
        bool told = false;
        foreach (var p in _participants) told |= p.StoreStatus(name);
        _toldByStatusItem[name] = told;
        return name;
    }

    /// <summary>Whether the refusal <see cref="Refused"/> last told of <paramref name="name"/> reached an element's FILE
    /// STATUS item: false when no element describing the file writes a FILE STATUS clause for it, which is DOC-A.1-103's
    /// "nothing covers this status". A question, so it stores nothing: asked after §2023:14.6.13.1.3 GR8's ROLLBACK has
    /// restored the FILE STATUS items, a second store would put the refusal's '30' back over the
    /// restored value, and a participant the ROLLBACK deactivated would not be asked again.</summary>
    public bool HasStatusItem(string name) => _toldByStatusItem.GetValueOrDefault(name);

    private void RestoreData()
    {
        _saved.Restore();
        SaveData();
    }

    /// <summary>The retired clauses are deactivated and the remaining ones' items saved as they are now (§2023:14.9.7.4 GR3, GR5). A ROLLBACK does it
    /// too: the items it restored are again as at the last COMMIT, and each linkage item stands for its last argument alone.</summary>
    private void SaveData()
    {
        DeactivateRetired();
        _saved.Clear();
        foreach (var p in _participants) _saved.Save(p, p.Items());
    }

    /// <summary>Deactivate the retired clauses (§2023:14.9.7.4 GR3, <i>"The COMMIT statement also deactivates any APPLY COMMIT
    /// clauses in exited initial programs and canceled runtime elements"</i>, and §2023:14.9.36.4 GR6 for the ROLLBACK) and take
    /// out of commit control every file connector a deactivated clause named that no remaining active clause names
    /// (<see cref="TransactionCoordinator.ReleaseCommitControl"/>): §2023:12.4.6.3.4 GR5 makes a clause active only
    /// until that deactivation, so the file's later changes are no ROLLBACK's and §2023:14.6.13.1.3 GR8 ceases to apply to
    /// it. An EXTERNAL file connector another active clause still names stays under commit control through that clause.</summary>
    private void DeactivateRetired()
    {
        List<string>? named = null;
        foreach (var p in _participants)
            if (p.Retired) (named ??= []).AddRange(p.Files);
        if (named is null) return;
        _participants.RemoveAll(p => p.Retired);
        foreach (var name in named)
            if (!NamedByAnActiveClause(name)) files.Transactions.ReleaseCommitControl(name);
    }

    /// <summary>Whether a remaining participant names the file connector <paramref name="name"/>.</summary>
    private bool NamedByAnActiveClause(string name)
    {
        foreach (var p in _participants)
            foreach (var file in p.Files)
                if (CobolNames.Same(file, name)) return true;
        return false;
    }
}
