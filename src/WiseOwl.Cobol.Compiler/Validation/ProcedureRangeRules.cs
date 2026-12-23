// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Procedure;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Runtime;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// ⛔ THE PROCEDURE-REGION RULES OF THE BOUND PROGRAM (DESIGN-architecture-review §8.3 (6)): the
/// statement-placement rules whose region is a SORT or MERGE procedure (§2023:14.9.40.3 SR3, §2023:14.9.24.3 SR1, §2023:14.9.7.3 SR2,
/// §2023:14.9.36.3 SR2), the range of a SORT or MERGE procedure at COBOL-85 (§1985:XI.4.2.3 SR2, §1985:XI.4.3.3 SR3, with the CALL
/// reach of §1985:XI.4.4.4 GR7, GR10), the RELEASE of a merge file from COBOL-2002 (§2023:9.1.20), and the PERFORM range of a USE BEFORE REPORTING procedure (§1985:XIII.4.9.3 SR3). They read a
/// whole-program procedure analysis, not a construct's edition, so they are their own type beside the edition gate that calls them
/// (<see cref="VersionConformancePass"/>, at the point of its walk it always called them, so the diagnostic order is the walk's).
/// The MERGE removal keeps reporting through <see cref="ConstructRegistry.VerdictAt"/>. The binder legs of the same rule family
/// (<c>ExceptionPerformBinder.CheckCrossStatementBans</c>, <c>SortMergePhraseBinder.ScreenDeclarativePlacement</c>,
/// <c>ReportWriterBinder.RejectInBeforeReporting</c>) ask the lexical region where a statement is bound.
/// </summary>
internal sealed class ProcedureRangeRules
{
    private readonly EditionInfo _edition;
    private readonly IDiagnosticSink _sink;

    /// <summary>The group's programs a CALL reaches from an input or output procedure's range (<see cref="CalledFromRange"/>), read by
    /// <see cref="GateReleaseReturnRange"/>; empty from COBOL-2002, where that gate is not asked.</summary>
    private readonly Dictionary<BoundProgram, HashSet<(FileModel File, bool Release)>> _calledFromRange;

    /// <summary>The merge files of the group: the sort-merge files a MERGE statement and no SORT statement names (<see cref="MergeOnlyFiles"/>).</summary>
    private readonly HashSet<FileModel> _mergeOnlyFiles;

    /// <summary>Each program's one <see cref="SortMergeProcedures"/> (<see cref="ProceduresOf"/>).</summary>
    private readonly Dictionary<BoundProgram, SortMergeProcedures> _procedures = new(ReferenceEqualityComparer.Instance);

    /// <param name="units">The group's units, whose CALL graph extends a RELEASE / RETURN range at COBOL-85 (§1985:XI.4.4.4 GR7, GR10).</param>
    /// <param name="programs">Every bound program of the group, a class's OBJECT and FACTORY halves included: their SORT and MERGE statements
    /// say which sort-merge files are merge files from COBOL-2002.</param>
    public ProcedureRangeRules(EditionInfo edition, IDiagnosticSink sink, IReadOnlyList<BoundUnit> units, IEnumerable<BoundProgram> programs)
    {
        _edition = edition;
        _sink = sink;
        _calledFromRange = edition.ProcedureRangesAreCheckedAtCompileTime ? CalledFromRange(units) : [];
        _mergeOnlyFiles = edition.ReleaseIsBarredFromMergeFile ? MergeOnlyFiles(programs) : [];
    }

    /// <summary>⛔ §2023:9.1.20 p2 — A RELEASE STATEMENT DOES NOT REFERENCE A MERGE FILE (COBOL7681, from COBOL-2002): "The only statements that
    /// may reference a merge file are the RETURN and MERGE statements." The specific prohibition narrows §2023:14.9.32.3 SR1, which
    /// admits the record of any sort-merge file description entry; the run-time EC-FLOW-RELEASE of §2023:14.9.32.4 GR1 stays for
    /// a sort file's RELEASE executed outside its input procedure.</summary>
    public void GateReleaseOfMergeFile(BoundProgram prog)
    {
        if (_mergeOnlyFiles.Count == 0) return;
        foreach (var (node, file, release, _) in ProceduresOf(prog).Uses)
        {
            if (!release || !_mergeOnlyFiles.Contains(file)) continue;
            using var at = _sink.At(node.At);
            string rule = _edition.CiteRuleFrom2002("§2002:9.1.17", "§2023:9.1.20", y2014: "§2014:9.1.17");
            _sink.Report(new EditionDiagnostic(DiagnosticCatalog.ReleaseOfMergeFile.Code, DiagnosticSeverity.Error,
                DiagnosticCatalog.ReleaseOfMergeFile.Id,
                $"a RELEASE statement names the record of '{file.DisplayName}', a merge file: a MERGE statement names '{file.DisplayName}' and no SORT "
                    + $"statement does ({rule}: \"The only statements that may reference a merge file are the RETURN and MERGE statements.\")",
                "RELEASE", rule));
        }
    }

    /// <summary>The sort-merge files of the group that a MERGE statement names and no SORT statement does. The question is the group's, not one
    /// program's: every method of an object shares the SDs of its OBJECT paragraph, and a contained program names an SD's record through the
    /// record's own GLOBAL clause, so a SORT in either is as good as one beside the MERGE. A refused SORT or MERGE counts as a SORT: it has its own diagnostic, and a RELEASE of its file is no cascade.</summary>
    private static HashSet<FileModel> MergeOnlyFiles(IEnumerable<BoundProgram> programs)
    {
        var merged = new HashSet<FileModel>(ReferenceEqualityComparer.Instance);
        var sorted = new HashSet<FileModel>(ReferenceEqualityComparer.Instance);
        void Collect(BoundStatement s)
        {
            switch (s)
            {
                case BoundMerge mg: merged.Add(mg.File); break;
                case BoundSort so: sorted.Add(so.File); break;
                case BoundRejected { RefusedSortMerge: { } rf }: sorted.Add(rf.File); break;
            }
            foreach (var c in s.StatementChildren()) Collect(c);
        }
        foreach (var program in programs)
            foreach (var paragraph in program.Paragraphs)
                foreach (var stmt in paragraph.Statements) Collect(stmt);
        merged.ExceptWith(sorted);
        return merged;
    }

    /// <summary>⛔ §1985:XI.4.2.3 SR2 AND §1985:XI.4.3.3 SR3 — A RELEASE STATEMENT IS WITHIN THE RANGE OF AN INPUT PROCEDURE OF A SORT NAMING
    /// ITS SORT FILE, A RETURN WITHIN THE RANGE OF AN OUTPUT PROCEDURE OF A SORT OR MERGE NAMING ITS FILE (COBOL7081, COBOL-85).
    /// The RANGE is the procedure's paragraphs and every statement executed as the result of a transfer of control in it
    /// (§1985:XI.4.4.4 GR7, GR10), so it is the execution model <see cref="ProcedureReach.Closure{TOrigin}"/> with a GO TO followed, seeded from the
    /// procedures of the statements that name this file — not the lexical span the "shall not appear in" rules of
    /// <see cref="GateSortMergeProcedures"/> ask. ⚖ A STATEMENT OF THE DECLARATIVES is in the range when it is one of "all statements in
    /// declarative procedures that are executed as a result of" the range's statements (§1985:XI.4.4.4 GR7 for an input procedure,
    /// GR10 for an output one). WHETHER a statement of the range executes the declarative is a run-time fact, but whether one CAN is
    /// decidable (<see cref="DeclarativeExecutableFromRange"/>): where the program has no input (output) procedure for
    /// the file the range is empty, and where no statement of the range could cause the declarative's USE to apply,
    /// no declarative can run inside it either; in both the statement is outside every range at compile time, so it is refused like
    /// any other. At COBOL-2002 and later the same misuse is the run-time exception EC-SORT-MERGE-RELEASE / EC-SORT-MERGE-RETURN.
    ///
    /// <para>⛔ THE RANGE CROSSES A CALL: "The range includes all statements that are executed as the result of a transfer of
    /// control by CALL" (§1985:XI.4.4.4 GR7, GR10), so a RELEASE in a contained program a CALL in an input procedure's range activates is in that
    /// range (the program names the SD's record through the record's own GLOBAL clause, §1985:X.4.6.3 SR1). That reach is a property of the
    /// whole compilation group, not of one program: <see cref="CalledFromRange"/> computes it once per group before any program is walked.</para></summary>
    public void GateReleaseReturnRange(BoundProgram prog)
    {
        var procedures = ProceduresOf(prog);
        if (procedures.Uses.Count == 0) return;

        var ranges = new Dictionary<(FileModel File, bool Release), Dictionary<int, FileModel>>();
        foreach (var (node, file, release, pc) in procedures.Uses)
        {
            if (!ranges.TryGetValue((file, release), out var range))
                ranges[(file, release)] = range = procedures.Range(file, release);
            if (range.ContainsKey(pc)) continue;
            if (procedures.Unresolved.Contains((file, release))) continue;   // a refused statement's phrase for this file names no procedure: the range the use stands in is unknown, so it is no cascade of ours
            if (pc < prog.EntryPc && DeclarativeExecutableFromRange(prog, range, pc)) continue;   // a declarative the range may execute: GR7/GR10
            if (_calledFromRange.TryGetValue(prog, out var reached) && reached.Contains((file, release))) continue;   // a CALLed program's statements
            using var _ = _sink.At(node.At);
            string verb = release ? "RELEASE" : "RETURN";
            _sink.Report(new EditionDiagnostic(DiagnosticCatalog.ReleaseReturnPlacement.Code, DiagnosticSeverity.Error,
                DiagnosticCatalog.ReleaseReturnPlacement.Id,
                release
                    ? $"a RELEASE statement of the record of '{file.DisplayName}' stands outside the range of every input procedure of a SORT "
                        + $"statement for '{file.DisplayName}' (§1985:XI.4.2.3 SR2: \"A RELEASE statement may be used only within the range of an input "
                        + "procedure associated with a SORT statement for the file-name whose sort-merge file description entry contains record-name-1.\")"
                    : $"a RETURN statement of '{file.DisplayName}' stands outside the range of every output procedure of a SORT or MERGE "
                        + $"statement for '{file.DisplayName}' (§1985:XI.4.3.3 SR3: \"A RETURN statement may only be used within the range of an output "
                        + "procedure associated with a SORT or MERGE statement for file-name-1.\")",
                verb, release ? "§1985:XI.4.2.3 SR2" : "§1985:XI.4.3.3 SR3"));
        }
    }

    /// <summary>⛔ CAN A STATEMENT OF THE RANGE EXECUTE THE DECLARATIVE THAT HOLDS <paramref name="pc"/>? §1985:XI.4.4.4
    /// GR7 (GR10 for an output procedure) puts in the range "all statements in declarative procedures that are executed as a result of
    /// the execution of statements in the range", so a declarative RELEASE or RETURN is in the range only if some statement there can
    /// cause its USE procedure to run. For a USE AFTER STANDARD ERROR/EXCEPTION procedure that is an input-output statement on a file
    /// the USE names (any file, for an open-mode USE, whose mode is the run time's), or a CALL (the called program's statements are in
    /// the range, §1985:XI.4.4.4 GR7, and what it does is not this program's to know). A range that holds neither cannot execute it.
    /// Any other declarative (USE BEFORE REPORTING, USE FOR DEBUGGING) keeps the run-time latitude: the range may execute it whenever
    /// the range is not empty.</summary>
    private static bool DeclarativeExecutableFromRange(BoundProgram prog, Dictionary<int, FileModel> range, int pc)
    {
        if (range.Count == 0) return false;
        if (prog.Declaratives?.FirstOrDefault(d => d.Contains(pc)) is not { ReportGroup: null } use
            || (use.Files.Count == 0 && use.ModeIndex is null))
            return true;
        bool Triggers(BoundStatement s) =>
            s is BoundCallProgram
            || UseTriggeringFiles(s).Any(f => use.ModeIndex is not null || use.Files.Contains(f, ReferenceEqualityComparer.Instance))
            || s.StatementChildren().Any(Triggers);
        return range.Keys.Any(rangePc => prog.Paragraphs[rangePc].Statements.Any(Triggers));
    }

    /// <summary>The files an input-output statement references whose unsuccessful execution can apply a USE AFTER STANDARD
    /// ERROR/EXCEPTION procedure: OPEN, CLOSE, READ, WRITE, REWRITE, DELETE and START, in every organization. RELEASE and RETURN
    /// reference a sort-merge file, which no USE AFTER STANDARD ERROR procedure names.</summary>
    private static IEnumerable<FileModel> UseTriggeringFiles(BoundStatement s) => s switch
    {
        BoundOpen o => o.Files.Select(f => f.File),
        BoundClose c => c.Files.Select(f => f.File),
        BoundRead r => [r.File],
        BoundWrite w => [w.File],
        BoundRewrite rw => [rw.File],
        BoundKeyedRead kr => [kr.File],
        BoundKeyedWrite kw => [kw.File],
        BoundKeyedRewrite krw => [krw.File],
        BoundKeyedDelete kd => [kd.File],
        BoundKeyedStart ks => [ks.File],
        _ => [],
    };

    /// <summary>A program's SORT and MERGE procedures and its RELEASE and RETURN statements, each with the pc of its paragraph: what
    /// <see cref="GateReleaseReturnRange"/> and <see cref="CalledFromRange"/> both read, collected by one walk. A refused SORT or MERGE contributes the ranges its phrases name
    /// to <see cref="Inputs"/> and <see cref="Outputs"/> like a bound one, so a RELEASE or RETURN written there is no cascade of ours and
    /// one written elsewhere is still judged; <see cref="Unresolved"/> holds the (file, RELEASE) direction of every refused phrase whose
    /// names resolve to no procedure, the one case where the range of a use is unknown.</summary>
    private sealed class SortMergeProcedures(BoundProgram prog)
    {
        public readonly List<(PcRange Range, FileModel File)> Inputs = [];
        public readonly List<(PcRange Range, FileModel File)> Outputs = [];
        public readonly List<(BoundStatement Node, FileModel File, bool Release, int Pc)> Uses = [];
        public readonly HashSet<(FileModel File, bool Release)> Unresolved = [];
        private readonly Dictionary<(FileModel File, bool Release), Dictionary<int, FileModel>> _ranges = [];

        public static SortMergeProcedures Of(BoundProgram prog)
        {
            var procedures = new SortMergeProcedures(prog);
            void Collect(BoundStatement s, int pc)
            {
                foreach (var p in SortMergeProcedureRanges.Of(s))
                    (p.Input ? procedures.Inputs : procedures.Outputs).Add((p.Range, p.File));
                switch (s)
                {
                    case BoundRejected { RefusedSortMerge: { } rf }:
                        if (rf.InputUnresolved) procedures.Unresolved.Add((rf.File, true));
                        if (rf.OutputUnresolved) procedures.Unresolved.Add((rf.File, false));
                        break;
                    case BoundRelease rl: procedures.Uses.Add((rl, rl.File, true, pc)); break;
                    case BoundReturn rt: procedures.Uses.Add((rt, rt.File, false, pc)); break;
                }
                foreach (var c in s.StatementChildren()) Collect(c, pc);
            }
            for (int i = 0; i < prog.Paragraphs.Count; i++)
                foreach (var stmt in prog.Paragraphs[i].Statements) Collect(stmt, i);
            return procedures;
        }

        /// <summary>The pcs of the range of every input procedure (<paramref name="release"/>) or output procedure of a statement for
        /// <paramref name="file"/>: the procedures and every paragraph they transfer to, a GO TO followed (§1985:XI.4.4.4 GR7, GR10).
        /// Computed once per (file, direction), whichever rule asks first.</summary>
        public Dictionary<int, FileModel> Range(FileModel file, bool release)
        {
            if (!_ranges.TryGetValue((file, release), out var range))
                _ranges[(file, release)] = range = ProcedureReach.Closure(prog.Paragraphs,
                    (release ? Inputs : Outputs).Where(p => ReferenceEquals(p.File, file)).Select(p => (p.Range, p.File)), followGoTo: true);
            return range;
        }
    }

    /// <summary>The one <see cref="SortMergeProcedures"/> of <paramref name="prog"/>, built on first asking and kept for every rule
    /// that reads it (the call-graph closure and the RELEASE / RETURN gate share it).</summary>
    private SortMergeProcedures ProceduresOf(BoundProgram prog)
    {
        if (!_procedures.TryGetValue(prog, out var procedures))
            _procedures[prog] = procedures = SortMergeProcedures.Of(prog);
        return procedures;
    }

    /// <summary>The programs of the group a CALL activates from within the range of an input or output procedure, each with the (file, RELEASE)
    /// pairs whose range reaches it (§1985:XI.4.4.4 GR7, GR10: "all statements that are executed as the result of a transfer of control by
    /// CALL"). A called program runs whole, so every CALL in it extends the same ranges to its own callees. A CALL by literal
    /// reaches the programs whose externalized name it is; a CALL by identifier names no program the compiler can know, so it reaches every
    /// program of the group (a RELEASE it may activate is legal source and never refused here).</summary>
    private Dictionary<BoundProgram, HashSet<(FileModel File, bool Release)>> CalledFromRange(IReadOnlyList<BoundUnit> units)
    {
        var reached = new Dictionary<BoundProgram, HashSet<(FileModel File, bool Release)>>(ReferenceEqualityComparer.Instance);
        var work = new Queue<(BoundUnit Callee, (FileModel File, bool Release) Key)>();
        IEnumerable<BoundUnit> Targets(BoundCallProgram call) =>
            call.LiteralName is { } name ? units.Where(u => CobolNames.Same(u.ExternalizedName, name)) : units;
        static IEnumerable<BoundCallProgram> CallsIn(IEnumerable<BoundStatement> statements)
        {
            foreach (var s in statements)
            {
                if (s is BoundCallProgram call) yield return call;
                foreach (var c in CallsIn(s.StatementChildren())) yield return c;
            }
        }
        foreach (var unit in units)
        {
            var prog = unit.Bound;
            var procedures = ProceduresOf(prog);
            foreach (var key in procedures.Inputs.Select(p => (p.File, true)).Concat(procedures.Outputs.Select(p => (p.File, false))).Distinct())
                foreach (int pc in procedures.Range(key.Item1, key.Item2).Keys)
                    foreach (var call in CallsIn(prog.Paragraphs[pc].Statements))
                        foreach (var callee in Targets(call)) work.Enqueue((callee, key));
        }
        while (work.TryDequeue(out var item))
        {
            var callee = item.Callee.Bound;
            if (!reached.TryGetValue(callee, out var keys)) reached[callee] = keys = [];
            if (!keys.Add(item.Key)) continue;
            foreach (var call in CallsIn(callee.Paragraphs.SelectMany(p => p.Statements)))
                foreach (var next in Targets(call)) work.Enqueue((next, item.Key));
        }
        return reached;
    }

    /// <summary>⛔ §1985:XIII.4.9.3 SR3, SECOND SENTENCE — "A PERFORM statement in a USE BEFORE REPORTING procedure must not have GENERATE,
    /// INITIATE, or TERMINATE statements in its range." (COBOL7234, COBOL-85 only: §2002:14.8.45.2 and later keep the first
    /// sentence, which <c>ReportWriterBinder.RejectInBeforeReporting</c> asks lexically, and replace this one by the run-time EC-FLOW-REPORT of
    /// §2023:14.9.49.4 GR10). The range (§1985:VI.6.21.4 GR11) is the static range <see cref="ProcedureReach.Closure{TOrigin}"/> models — the performed
    /// paragraphs and every procedure they transfer to and return from — read once per PERFORM, so a statement is reported at the
    /// PERFORM that reaches it. A report statement written in a USE BEFORE REPORTING paragraph itself is the first sentence's and is not
    /// asked here; a GO TO is not followed (where it leads after leaving the range is a run-time fact, as
    /// <see cref="GateSortMergeProcedures"/> reasons).</summary>
    public void GateBeforeReportingPerformRange(BoundProgram prog)
    {
        if (prog.Declaratives is not { Count: > 0 } declaratives) return;
        var beforeReporting = declaratives.Where(d => d.ReportGroup is not null).ToList();
        if (beforeReporting.Count == 0) return;

        static BoundStatement? FirstReportStatement(IEnumerable<BoundStatement> statements)
        {
            foreach (var s in statements)
            {
                if (s is BoundGenerate or BoundInitiate or BoundTerminate) return s;
                if (FirstReportStatement(s.StatementChildren()) is { } nested) return nested;
            }
            return null;
        }
        var performs = new List<BoundOutOfLinePerform>();
        void Collect(BoundStatement s)
        {
            if (s is BoundOutOfLinePerform p) performs.Add(p);
            foreach (var c in s.StatementChildren()) Collect(c);
        }
        foreach (var d in beforeReporting)
        {
            performs.Clear();
            foreach (int pc in d.Range.SpannedPcs())
                foreach (var stmt in prog.Paragraphs[pc].Statements) Collect(stmt);
            foreach (var perform in performs)
            {
                var range = ProcedureReach.Closure(prog.Paragraphs, [(perform.Range, 0)]);
                foreach (int pc in range.Keys.Order())
                {
                    if (beforeReporting.Any(b => b.Contains(pc))) continue;   // the first sentence's, reported where it is written
                    if (FirstReportStatement(prog.Paragraphs[pc].Statements) is not { } reported) continue;
                    using var _ = _sink.At(perform.At);
                    string verb = reported switch { BoundGenerate => "GENERATE", BoundInitiate => "INITIATE", _ => "TERMINATE" };
                    _sink.Report(new EditionDiagnostic(DiagnosticCatalog.BeforeReportingPerformRange.Code, DiagnosticSeverity.Error,
                        DiagnosticCatalog.BeforeReportingPerformRange.Id,
                        $"a PERFORM in USE BEFORE REPORTING declarative section '{d.SectionName}' has a {verb} statement in its range "
                        + $"(paragraph '{prog.Paragraphs[pc].CobolName}'; §1985:XIII.4.9.3 SR3: \"A PERFORM statement in a USE BEFORE REPORTING "
                        + "procedure must not have GENERATE, INITIATE, or TERMINATE statements in its range.\")",
                        "PERFORM", "§1985:XIII.4.9.3 SR3"));
                    break;   // one report per PERFORM
                }
            }
        }
    }

    /// <summary>⛔ THE SORT/MERGE-PROCEDURE LEG OF THE PLACEMENT RULES — ONE region and ONE membership test for every
    /// statement that is barred from it. The region is the input and output procedures of every
    /// file-format SORT and the output procedure of every MERGE (a SORT/MERGE with only USING/GIVING files contributes
    /// none), and four arms ask whether a statement lies in it:
    /// <list type="bullet">
    ///   <item>a file-format SORT — "shall not appear … in an input or output procedure" (§2023:14.9.40.3 SR3), from
    ///     COBOL-2023 only — COBOL2700, an error. The earlier editions place a SORT "anywhere in the procedure division
    ///     except" the declarative portion (§2014:14.9.36.2 SR1, §2002:14.8.36.2 SR1, §1985:XI.4.4.3 SR1) and forbid only
    ///     that the procedure's range "cause the execution of" one (§1985:XI.4.4.4 GR7): a run-time rule with the MERGE
    ///     arm's dynamic net below, so a SORT written on a path that never runs is legal there;</item>
    ///   <item>a MERGE — "in an output procedure of another MERGE statement, or an input or output procedure of a file
    ///     format SORT statement" (§2023:14.9.24.3 SR1). VCR 27 (Annex E.2 item 20): the 2014 standard allowed it with
    ///     conflicting rules, so at COBOL-2023 it is a REMOVAL — COBOL1572, an Error under strict and a Warning under
    ///     --permissive (EditionSeverityPolicy), matching the version matrix's RemovedConstruct_CompilesPermissive
    ///     contract. Below 2023 the runtime EC-SORT-MERGE-ACTIVE raise (CobolSort.Init, when checking is enabled)
    ///     is the dynamic net;</item>
    ///   <item>COMMIT and ROLLBACK — §2023:14.9.7.3 SR2 / §2023:14.9.36.3 SR2, from 2023 on.</item>
    /// </list>
    /// A bind-time cross-pass over the paragraph-pc ranges — a paragraph's pc IS its index in
    /// <see cref="BoundProgram.Paragraphs"/>, the same pc space as the SORT/MERGE procedure ranges
    /// (<c>SortRange</c> → the ProcedureTable). The membership test is <see cref="PcRange.Spans"/>, the LEXICAL reading
    /// the SYNTAX rules ask ("shall not appear in", "shall not be specified in"), written once so the four arms cannot
    /// disagree. ⚖ The region is the procedure AS WRITTEN, never the set of paragraphs control can reach from it:
    /// §2023:14.9.40.4 GR10 and GR13 define the procedure's RANGE dynamically ("all statements that are
    /// executed as the result of a transfer of control in the range") and give a MERGE, RETURN/RELEASE or file SORT
    /// executed through that range its OWN consequence — the EC-SORT-MERGE-ACTIVE exception condition, raised by
    /// <c>CobolSort.Init</c> and the RELEASE/RETURN statements. A paragraph PERFORMed out of the
    /// procedure is not written in it, so a static reachability walk here would refuse a MERGE that the syntax rules
    /// permit wherever that paragraph is also reached from outside the procedure. Each diagnostic is positioned at its
    /// statement through the cursor the binder captured on the node. The other two regions of the same rules are the
    /// exception-checking PERFORM's (<c>ExceptionPerformBinder.CheckCrossStatementBans</c>) and the declarative procedure's
    /// (<c>SortMergePhraseBinder.ScreenDeclarativePlacement</c>).</summary>
    public void GateSortMergeProcedures(BoundProgram prog, bool placementRulesApply)
    {
        if (!placementRulesApply) return;
        // The prohibited paragraph-pc ranges: the one enumeration's inputs and outputs, a refused SORT's or MERGE's
        // resolved procedures included, since §2023:14.9.24.3 SR1 bars a MERGE there whatever else is wrong with the statement.
        var procedures = ProceduresOf(prog);
        var prohibited = procedures.Inputs.Concat(procedures.Outputs).Select(p => p.Range).ToList();
        if (prohibited.Count == 0) return;

        // Pass B — flag every barred statement whose ENCLOSING paragraph pc falls within a prohibited range (a statement
        // nested in an IF/inline-PERFORM is still in that paragraph). The owning SORT/MERGE's own paragraph is never in
        // its own procedure range (a distinct named procedure), so a statement never false-flags itself.
        bool InProcedure(int paraPc) => prohibited.Any(r => r.Spans(paraPc));
        void Flag(BoundStatement s, int paraPc)
        {
            using var _ = _sink.At(s.At);   // each diagnostic below is at its statement
            if (s is BoundSort so && InProcedure(paraPc))
            {
                _sink.Report(new EditionDiagnostic(DiagnosticCatalog.SortMergePlacement.Code, DiagnosticSeverity.Error,
                    "sort-merge-placement",
                    $"a file SORT of '{so.File.DisplayName}' shall not appear in an input or output procedure of a SORT "
                    + "or MERGE statement (ISO §2023:14.9.40.3 SR3)",
                    $"SORT '{so.File.DisplayName}'", "ISO §2023:14.9.40.3 SR3"));
            }
            // A removal the construct registry pins (its row's code, COBOL1572): the code, the severity and the edition flag are
            // the registry's one verdict (ConstructRegistry.VerdictAt), so the listing's table of flagged constructs lists it
            // (DESIGN-listing.md section 6.11).
            if (s is BoundMerge m && InProcedure(paraPc)
                && ConstructRegistry.VerdictAt(_edition, Constructs.MergeInSortMergeProcRemoved2023) is { } removed)
            {
                _sink.Report(new EditionDiagnostic(removed.Code, removed.Severity, Constructs.MergeInSortMergeProcRemoved2023,
                    $"MERGE '{m.File.DisplayName}' is prohibited in the output procedure of another MERGE or the input "
                    + "or output procedure of a file SORT (ISO §2023:14.9.24; COBOL-2023, Annex E.2 item 20)",
                    $"MERGE '{m.File.DisplayName}'", "ISO §2023:14.9.24; Annex E.2 item 20", removed.Flag));
            }
            // The SR2 ban is not MERGE-only:
            // COMMIT (§2023:14.9.7.3 SR2) and ROLLBACK (§2023:14.9.36.3 SR2) are its siblings,
            // reachable because the bind produces an identity-bearing node.
            if (s is BoundCommitRollback cr && InProcedure(paraPc))
            {
                _sink.Report(new EditionDiagnostic(DiagnosticCatalog.CommitRollbackContext.Code,
                    DiagnosticSeverity.Error, "commit-rollback-context",
                    $"{(cr.IsCommit ? "COMMIT" : "ROLLBACK")} shall not be specified in the input or output "
                    + $"procedure of a MERGE or file SORT statement ({EditionInfo.Designated((cr.IsCommit ? "§2023:14.9.7.3" : "§2023:14.9.36.3"))} SR2)",
                    cr.IsCommit ? "COMMIT" : "ROLLBACK", "ISO §2023:14.9.7.3 SR2 / §2023:14.9.36.3 SR2"));
            }
            foreach (var c in s.StatementChildren()) Flag(c, paraPc);
        }
        for (int i = 0; i < prog.Paragraphs.Count; i++)
            foreach (var stmt in prog.Paragraphs[i].Statements) Flag(stmt, i);
    }
}
