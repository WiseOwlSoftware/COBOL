// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.NameTables;        // Place subtypes (RefModPlace, …), PicCategory, Usage
using WiseOwl.Cobol.Frontend.Common;         // CobolLiteral — the ONE literal decoder / §2023:8.3.3 hex-grouping rule (R03); CobolWordRule — the ONE §2023:8.3.2.1 word-length ceiling (shared with the directive stages)
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;  // BoundUnit / OoClassUnit — the bound model (P6)
using WiseOwl.Cobol.Compiler.Binding.Passes; // GroupBindContext — this pass is the manifest's NAMED terminal pass (P6 Step 4)
using WiseOwl.Cobol.Compiler.Binding.Procedure;   // Segmentation, StatementPosition, ProcedureNameShape, ProcedureReach
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;   // DiagnosticCatalog / EditionDiagnostic / EditionCodes / EditionSeverity(Policy) — the §2023:8.9 funnel
using WiseOwl.Cobol.Frontend.Cst;            // SetToStatementCst — the one reading of SET Format 7's spelling (kb/Work PB4231)
using WiseOwl.Cobol.Frontend.Expressions;    // BooleanOperatorGate — the ONE boolean-operator introduction gate (both lanes)
using WiseOwl.Cobol.Frontend.Parsing;     // CobolParserCore / CobolLexer / CobolParserCoreBaseVisitor — the parse-tree arm; CobolKeywordTokens — the reverse vocab map (>>COBOL-WORDS SR3/SR4 category); WrittenSource
using WiseOwl.Cobol.Runtime;                // CobolNames — the ONE Annex C word fold (kb/Work PB1402)

using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

namespace WiseOwl.Cobol.Compiler.Validation;

/// <summary>
/// THE single post-bind edition-conformance pass (rearch PHASE-03 Step 14;
/// <c>docs/rearchitecture/DESIGN-version-conformance-pipeline.md</c> §2.4). It runs over the bound run unit AFTER
/// bind and BEFORE emit and is the sole owner of edition gating, routing every version-gated construct through the
/// ONE <see cref="ConstructRegistry.Check"/> funnel so the binder is edition-AGNOSTIC (zero <c>Check</c> calls of
/// its own).
/// </summary>
/// <remarks>
/// TWO-ARM by design (§1/§2.4 of the pipeline design):
/// <list type="bullet">
/// <item><b>Parse-tree arm</b> (<see cref="ParseArm"/>) — walks the raw <c>CompilationUnitContext</c> and fires
/// every SYNTACTIC introduction/removal/phrase gate + the §2023:8.9 reserved-word funnel on the construct's
/// RECOGNITION (it absorbs the former <c>EditionValidator</c>). Recognition-based because an introduction gate
/// must name its edition even when the below-edition construct ALSO has a semantic error: the bound node it would
/// have produced is dropped (<c>BoundUnsupported</c>/<c>BoundNop</c>) on that path, but its PARSE node is always
/// present (the load-bearing finding, DEVLOG 724 — a bound-arm intro gate silently dropped the 0900).</item>
/// <item><b>Bound-tree arm</b> (<see cref="GateStatement"/>/<see cref="GateMove"/>/<see cref="GateData"/>) — the
/// END-STATE home of only the genuinely-SEMANTIC gates whose identity is a RESOLVED bound fact, never mere
/// presence: MOVE figurative-category (source × each receiver's picture), the SET forms one grammar rule cannot
/// tell apart (object-reference vs pointer arithmetic vs dynamic-length SIZE, all spelled <c>SET x TO y</c>),
/// the PicInfo USAGE/PICTURE-category gates and the prototype gate. A parse-arm
/// home would over- or under-fire exactly these. No bound node carries a raw parse context — the
/// <c>BoundTree.cs</c> invariant stands.
/// <para>⛔ THE TEST FOR THIS ARM IS "WHICH RESOLVED FACT?", AND IT IS ENFORCED, NOT REMEMBERED.
/// <c>EditionGateArmDriftTests</c> derives both arms' construct ids from this file and requires every bound-arm
/// id to carry an adjudicated reason naming that fact — because for four gates the classification was simply
/// wrong (READ PREVIOUS / READ ADVANCING ON LOCK / START FIRST-LAST / START WITH LENGTH, each keyed on a bound
/// member assigned from a parse fact alone), and the cost was silent: every bail-out path that returned
/// <c>BoundUnsupported</c>/<c>BoundNop</c> before the node existed compiled a post-85 construct at
/// <c>--std 85</c> without naming the edition (kb/Work PB353, Step 14h.5).</para></item>
/// </list>
/// The two arms are disjoint: a <c>Check</c> for any one construct fires from EXACTLY one arm, the losing site
/// deleted as its twin lands. <b>Migration state:</b> Step 14h (DONE) moved every SYNTACTIC statement/expression/
/// literal gate + the §2023:8.9 funnel to the parse-arm (14h.1 foundation → 14h.4b), so the binder holds ZERO
/// statement-level edition Checks. Step 14g is relocating the DATA/PICTURE/OO gates: <b>14g.1 (DONE)</b> moved the 8
/// PicInfo USAGE / PICTURE-category gates to the bound-arm <see cref="GateData"/> enumerator over
/// <c>DataBinder.ConformanceForest()</c>; <b>14g.2 (DONE)</b> moved all four data-description-clause gates
/// (BASED/TYPE/PROPERTY/TYPEDEF) to the parse-arm on RECOGNITION — none needs a resolved fact, and a bound-arm home
/// drops the 0900 on a declaration-error path (the review correction, DEVLOG 734: even init-only <c>IsTypedef</c>
/// fails, because the typedef ITEM is discarded from the forest when RegisterTypeDecl rejects it or it binds into
/// method scope). <b>14g.3–14g.5 (DONE)</b> completed the DATA/PIC/OO migration: OO class/interface + OCCURS DYNAMIC
/// (14g.3, parse-arm); file SHARING/LOCK-MODE + SPECIAL-NAMES FOR + PD RETURNING/RAISING (14g.4, parse-arm — the recon's
/// bound-arm SHARING/LOCK-MODE reclassified for the same drop-proof reason); FUNCTION- and PROGRAM-PROTOTYPE (parse-arm
/// over the shared <c>prototypePhrase</c> since kb/Work PB894; 14g.5 had it bound-arm) + REPOSITORY CLASS/INTERFACE/PROPERTY (14g.5, parse-arm) + the external-float /
/// national-edited PICTURE forms (14g.5, bound-arm via <see cref="PicInfo.ConstructId"/> — each keyed on the
/// analyzed <c>PicInfo</c>'s own shape: <c>IsFloatEdited</c>, and a category-national picture's <c>EditMask</c>).
/// The one principled exception is the
/// UDF-invocation gate (an intrinsic FUNCTION and a user-function call are
/// syntactically identical — only the repository-resolved name set separates them), which stays BIND-TIME
/// (<c>StatementBinder.Udf.cs</c>) where it already fires on recognition before operand binding.
/// </remarks>
internal sealed class VersionConformancePass
{
    private readonly EditionInfo _edition;
    private readonly IDiagnosticSink _sink;

    /// <summary>The group's programs a CALL reaches from an input or output procedure's range (<see cref="CalledFromRange"/>), read by
    /// <see cref="GateReleaseReturnRange"/>; empty at COBOL-2002 and later, where that gate is not asked.</summary>
    private Dictionary<BoundProgram, HashSet<(FileModel File, bool Release)>> _calledFromRange = [];

    private VersionConformancePass(EditionInfo edition, IDiagnosticSink sink)
    {
        _edition = edition;
        _sink = sink;
    }

    /// <summary>Gate every version-gated construct in the bound <paramref name="group"/>, reporting to
    /// <paramref name="sink"/>. The manifest's NAMED TERMINAL pass (P6 Step 4 — <c>BindPipeline.GroupTail</c>,
    /// Requires <c>StorageComputed</c>, Produces <c>EditionConformanceChecked</c>): it runs INSIDE
    /// <c>BinderDriver.Bind</c> after every other pass, so the Bind result already carries every edition
    /// diagnostic and the driver HALTs before emit if the sink then carries errors (rearch exit criterion 9 — no
    /// codegen on an errored tree; a <c>CheckOnly</c> verdict is complete without emit).</summary>
    public static void Run(GroupBindContext group, EditionInfo edition, IDiagnosticSink sink)
    {
        var pass = new VersionConformancePass(edition, sink);
        // The per-compilation-group EFFECTIVE reserved-word set (ISO §2023:7.3.10 D9 seam): the generated §2023:8.9 table
        // composed with the >>COBOL-WORDS overlay (RESERVE adds, UNDEFINE/SUBSTITUTE remove). Empty map ⇒ Default.
        var reservedWords = ReservedWordSet.Compose(group.Session.CobolWords);
        // >>COBOL-WORDS SR3/SR4 (§2023:7.3.10.3) are judged by CobolWordsCategoryPass beside the parse (CompilerDriver.Compile),
        // not here: the verdict needs no tree and must not be lost behind a parse error (kb/Work PB4586).
        // ── PARSE-tree arm (Step 14h): ONE walk of the raw compilation unit, firing every SYNTACTIC
        //    introduction/removal/phrase gate + the §2023:8.9 reserved-word funnel on the construct's RECOGNITION
        //    (absorbs the former EditionValidator). Recognition-based so a below-edition construct that ALSO
        //    has a semantic error still names its edition — the bound node it would have produced may be
        //    dropped (BoundUnsupported/BoundNop), but its parse node is always present (DEVLOG 724). ──
        //    Every text the group compiles, the text of an expansion of a skeleton read from the repository included (kb/Work PB4483).
        //    ONE WALKER PER TEXT: the arm's once-per-word sets (COBOL0901, COBOL1567) belong to the text that answers for the report.
        //    A repository text's reports are withdrawn when its expansion is compiled apart or imported, so a set shared across texts
        //    let that withdrawn report suppress the same word in the written tree's or a group-placed expansion's text, and the report
        //    the group answers for was lost; per text, each text reports as its own compilation would. ──
        foreach (var text in group.Texts) new ParseArm(pass, reservedWords, group.Session.CobolWords, group.Session.Edition.ClientWritten).VisitPositioned(text);
        // ⛔ A COPY STATEMENT'S TEXT-NAME AND LIBRARY-NAME REACH NO TREE (the preprocessor consumes the statement), so the walk above never
        // asks the reserved-word rule of them (kb/Work PB5848): the preprocessor's own record of them is asked here, once.
        // The EDITION's own table, never the group's composed one: "A COBOL-WORDS directive does not affect any Compiler directing
        // statements or Compiler directives" (§2023:7.3.10.4 GR6), and a COPY statement is one.
        pass.FlagCopyNameReservedWords(group.Session.Edition, ReservedWordSet.Default);
        // ── BOUND-tree arm: the genuinely-SEMANTIC gates (MOVE figurative-category; the file-org / USAGE /
        //    pointer-category conditioned STATEMENT gates) + the DATA-attribute gates (Step 14g — every
        //    source-declared DataItem's resolved USAGE / PICTURE category), which need a resolved bound fact. ──
        if (edition.Year < 2002) pass._calledFromRange = CalledFromRange(group.Units);
        foreach (var unit in group.Units)
        {
            pass.WalkProgram(unit.Bound);
            pass.GateData(group.Session.Binders.Of(unit).Data);
        }
        foreach (var cls in group.Classes)
        {
            // A class body's OBJECT and FACTORY halves are two bound programs over one class; both carry statements
            // (each METHOD-ID is a pc slice of the ONE dispatch space, so walking Paragraphs covers every method).
            pass.WalkProgram(cls.Bound);
            pass.WalkProgram(cls.FactoryBound);
            pass.GateData(group.Session.Binders.ObjectOf(cls).Data);
            pass.GateData(group.Session.Binders.FactoryOf(cls).Data);
        }
        // ⛔ EVERY DATA FOREST THE GROUP BINDS IS GATED, not only the ones it emits code for (kb/Work PB2937). An
        // unexpanded parameterized class is a definition all the same (OO deep-dive D12 determination 6) — bound as
        // itself and never emitted, so its OBJECT and FACTORY data were never asked their USAGE / PICTURE gates and
        // `USAGE FLOAT-BINARY-64` in one compiled at --std 2002. An interface's method prototypes declare data too —
        // their formals and returning items — and no interface forest, written or parameterized, was ever gated.
        foreach (var data in group.SkeletonClasses.SelectMany(c => new[] { group.Session.Binders.ObjectOf(c).Data, group.Session.Binders.FactoryOf(c).Data })
                     .Concat(group.InterfaceData.Values).Concat(group.SkeletonInterfaceData.Values))
            pass.GateData(data);
        // … and every bound statement: an unexpanded skeleton's method bodies bind as themselves (kb/Work PB2937).
        foreach (var skeleton in group.SkeletonClasses)
        {
            pass.WalkProgram(skeleton.Bound);
            pass.WalkProgram(skeleton.FactoryBound);
        }
    }

    /// <summary>⛔ A TEXT-NAME OR LIBRARY-NAME THAT IS A RESERVED WORD IS REFUSED (kb/Work PB5848; COBOL0901, the code of every other reserved
    /// word written as a user-defined word). Below COBOL-2002 both are user-defined words (§1985:IV.4.2.2.1.1 GR9 and §1985:IV.4.2.2.1.1 GR19), and "Reserved
    /// words form disjoint sets with user-defined words" (§1985:IV.4.2.2.1 SR1); the COBOL words LENGTH, RANDOM and SUM "may not be used as
    /// a system-name or as a user-defined word regardless of context" (SR2). From 2002 both are system-names (§2023:8.3.2.3.1) and
    /// "Reserved words shall not be used as system-names or user-defined words" (§2023:8.3.2.4.1). The verdict is the ONE reserved-word
    /// table's, of the edition under compile (<see cref="ReservedWordSet.RejectsAt"/>), so a word reserved at 2023 and not at 85 is a legal
    /// text-name at 85. Only a name written as a COBOL word is recorded (<c>CopyNameUse</c>): a literal is no word and is never asked.
    /// Reported at the COPY statement, once per distinct word, like every §2023:8.9 report.</summary>
    private void FlagCopyNameReservedWords(EditionContext context, ReservedWordSet reserved)
    {
        HashSet<string>? flagged = null;
        foreach (var use in context.CopyNames)
        {
            string word = CobolNames.UpperFold(use.Name);
            if (!reserved.RejectsAt(word, _edition.Year) || !(flagged ??= []).Add(word)) continue;
            int line = context.LineMap?.ResultantLineOf(use.At) is > 0 and var found ? found : use.At.Line;
            using var _ = _sink.At(line, 0);
            string kind = use.IsLibraryName ? "library-name" : "text-name";
            ReportReservedWord(reserved, word,
                $"'{CobolKeywords.Spelling(use.Name)}' is a reserved word in COBOL-{_edition.Year} and cannot be the {kind} of a COPY statement: "
                + (_edition.CopyNamesAreUserDefinedWords
                    ? $"a {kind} is a user-defined word, and reserved words form disjoint sets with user-defined words "
                      + "(§1985:IV.4.2.2.1 SR1, SR2; §1985:IV.4.2.2.1.1)"
                    : $"a {kind} is a system-name, and reserved words shall not be used as system-names (ISO §2023:8.3.2.4.1)"));
        }
    }

    /// <summary>⛔ THE ONE REPORT OF A RESERVED WORD WRITTEN AS A USER-DEFINED WORD OR A SYSTEM-NAME (§2023:8.9; COBOL0901): the code, the severity (the
    /// word's own reservation interval through the one edition policy) and the clause, whichever stage found the word — a tree walk's word
    /// (<c>ParseArm.FlagReservedUserWord</c>) or a COPY statement's name (<see cref="FlagCopyNameReservedWords"/>). The caller has asked
    /// <see cref="ReservedWordSet.RejectsAt"/> and the once-per-word question, and owns the sentence; the Citation is the edition's one
    /// citation of the prohibition, <see cref="EditionInfo.ReservedWordProhibitionRule"/>, which the sentence prints too (kb/Work PB6423).</summary>
    private void ReportReservedWord(ReservedWordSet reserved, string word, string message) =>
        _sink.Report(new EditionDiagnostic(EditionCodes.ReservedWord,
            EditionSeverityPolicy.For(reserved.UserWordVerdictAt(word, _edition.Year), _edition),
            "edition-reserved-word", message, "", _edition.ReservedWordProhibitionRule));

    private void WalkProgram(BoundProgram? prog)
    {
        if (prog is null) return;
        foreach (var para in prog.Paragraphs)
            foreach (var stmt in para.Statements)
                WalkStatement(stmt);
        GateSortMergeProcedures(prog);
        if (_edition.Year < 2002) GateReleaseReturnRange(prog);
        if (_edition.Year < 2002) GateBeforeReportingPerformRange(prog);
    }

    /// <summary>⛔ §1985:XI.4.2.3 SR2 AND §1985:XI.4.3.3 SR3 — A RELEASE STATEMENT IS WITHIN THE RANGE OF AN INPUT PROCEDURE OF A SORT NAMING
    /// ITS SORT FILE, A RETURN WITHIN THE RANGE OF AN OUTPUT PROCEDURE OF A SORT OR MERGE NAMING ITS FILE (kb/Work PB5104; COBOL7081, COBOL-85).
    /// The RANGE is the procedure's paragraphs and every statement executed as the result of a transfer of control in it
    /// (§1985:XI.4.4.4 GR7, GR10), so it is the execution model <see cref="ProcedureReach.Closure{TOrigin}"/> with a GO TO followed, seeded from the
    /// procedures of the statements that name this file — not the lexical span the "shall not appear in" rules of
    /// <see cref="GateSortMergeProcedures"/> ask. ⚖ A STATEMENT OF THE DECLARATIVES is in the range when it is one of "all statements in
    /// declarative procedures that are executed as a result of" the range's statements (§1985:XI.4.4.4 GR7 for an input procedure,
    /// GR10 for an output one). WHETHER a statement of the range executes the declarative is a run-time fact, but whether one CAN is
    /// decidable (kb/Work PB5768, <see cref="DeclarativeExecutableFromRange"/>): where the program has no input (output) procedure for
    /// the file the range is empty (kb/Work PB5572), and where no statement of the range could cause the declarative's USE to apply,
    /// no declarative can run inside it either; in both the statement is outside every range at compile time, so it is refused like
    /// any other. At COBOL-2002 and later the same misuse is the run-time exception EC-SORT-MERGE-RELEASE / EC-SORT-MERGE-RETURN
    /// (kb/Work PB1036).
    /// <para>⛔ THE RANGE CROSSES A CALL (kb/Work PB5628): "The range includes all statements that are executed as the result of a transfer of
    /// control by CALL" (§1985:XI.4.4.4 GR7, GR10), so a RELEASE in a contained program a CALL in an input procedure's range activates is in that
    /// range (the program names the SD's record through the record's own GLOBAL clause, §1985:X.4.6.3 SR1). That reach is a property of the
    /// whole compilation group, not of one program: <see cref="CalledFromRange"/> computes it once per group before any program is walked.</para></summary>
    private void GateReleaseReturnRange(BoundProgram prog)
    {
        var procedures = SortMergeProcedures.Of(prog);
        if (procedures.Uses.Count == 0) return;

        var ranges = new Dictionary<(FileModel File, bool Release), Dictionary<int, FileModel>>();
        foreach (var (node, file, release, pc) in procedures.Uses)
        {
            if (!ranges.TryGetValue((file, release), out var range))
                ranges[(file, release)] = range = procedures.Range(prog, file, release);
            if (range.ContainsKey(pc)) continue;
            if (procedures.Unresolved.Contains((file, release))) continue;   // a refused statement's phrase for this file names no procedure: the range the use stands in is unknown, so it is no cascade of ours (kb/Work PB5496, PB6068)
            if (pc < prog.EntryPc && DeclarativeExecutableFromRange(prog, range, pc)) continue;   // a declarative the range may execute: GR7/GR10
            if (_calledFromRange.TryGetValue(prog, out var reached) && reached.Contains((file, release))) continue;   // a CALLed program's statements
            using var _ = _sink.At(node.At);
            string verb = release ? "RELEASE" : "RETURN";
            _sink.Report(new EditionDiagnostic(DiagnosticCatalog.ReleaseReturnPlacement.Code, EditionSeverity.Error,
                DiagnosticCatalog.ReleaseReturnPlacement.Id,
                release
                    ? $"a RELEASE statement of the record of '{file.CobolName}' stands outside the range of every input procedure of a SORT "
                        + $"statement for '{file.CobolName}' (§1985:XI.4.2.3 SR2: \"A RELEASE statement may be used only within the range of an input "
                        + "procedure associated with a SORT statement for the file-name whose sort-merge file description entry contains record-name-1.\")"
                    : $"a RETURN statement of '{file.CobolName}' stands outside the range of every output procedure of a SORT or MERGE "
                        + $"statement for '{file.CobolName}' (§1985:XI.4.3.3 SR3: \"A RETURN statement may only be used within the range of an output "
                        + "procedure associated with a SORT or MERGE statement for file-name-1.\")",
                verb, release ? "§1985:XI.4.2.3 SR2" : "§1985:XI.4.3.3 SR3"));
        }
    }

    /// <summary>⛔ CAN A STATEMENT OF THE RANGE EXECUTE THE DECLARATIVE THAT HOLDS <paramref name="pc"/> (kb/Work PB5768)? §1985:XI.4.4.4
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
    /// to <see cref="Inputs"/> and <see cref="Outputs"/> like a bound one (kb/Work PB5496), so a RELEASE or RETURN written there is no cascade of ours and
    /// one written elsewhere is still judged (kb/Work PB6068); <see cref="Unresolved"/> holds the (file, RELEASE) direction of every refused phrase whose
    /// names resolve to no procedure, the one case where the range of a use is unknown.</summary>
    private sealed record SortMergeProcedures(
        List<(PcRange Range, FileModel File)> Inputs,
        List<(PcRange Range, FileModel File)> Outputs,
        List<(BoundStatement Node, FileModel File, bool Release, int Pc)> Uses,
        HashSet<(FileModel File, bool Release)> Unresolved)
    {
        public static SortMergeProcedures Of(BoundProgram prog)
        {
            var procedures = new SortMergeProcedures([], [], [], []);
            void Collect(BoundStatement s, int pc)
            {
                switch (s)
                {
                    case BoundRejected { RefusedSortMerge: { } rf }:
                        if (rf.Input is { } rip) procedures.Inputs.Add((rip, rf.File));
                        if (rf.Output is { } rop) procedures.Outputs.Add((rop, rf.File));
                        if (rf.InputUnresolved) procedures.Unresolved.Add((rf.File, true));
                        if (rf.OutputUnresolved) procedures.Unresolved.Add((rf.File, false));
                        break;
                    case BoundSort so:
                        if (so.InputProcedure is { } ip) procedures.Inputs.Add((ip, so.File));
                        if (so.OutputProcedure is { } op) procedures.Outputs.Add((op, so.File));
                        break;
                    case BoundMerge mg:
                        if (mg.OutputProcedure is { } mop) procedures.Outputs.Add((mop, mg.File));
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
        /// <paramref name="file"/>: the procedures and every paragraph they transfer to, a GO TO followed (§1985:XI.4.4.4 GR7, GR10).</summary>
        public Dictionary<int, FileModel> Range(BoundProgram prog, FileModel file, bool release) =>
            ProcedureReach.Closure(prog.Paragraphs,
                (release ? Inputs : Outputs).Where(p => ReferenceEquals(p.File, file)).Select(p => (p.Range, p.File)), followGoTo: true);
    }

    /// <summary>The programs of the group a CALL activates from within the range of an input or output procedure, each with the (file, RELEASE)
    /// pairs whose range reaches it (§1985:XI.4.4.4 GR7, GR10: "all statements that are executed as the result of a transfer of control by
    /// CALL"; kb/Work PB5628). A called program runs whole, so every CALL in it extends the same ranges to its own callees. A CALL by literal
    /// reaches the programs whose externalized name it is; a CALL by identifier names no program the compiler can know, so it reaches every
    /// program of the group (a RELEASE it may activate is legal source and never refused here).</summary>
    private static Dictionary<BoundProgram, HashSet<(FileModel File, bool Release)>> CalledFromRange(IReadOnlyList<BoundUnit> units)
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
            var procedures = SortMergeProcedures.Of(prog);
            foreach (var key in procedures.Inputs.Select(p => (p.File, true)).Concat(procedures.Outputs.Select(p => (p.File, false))).Distinct())
                foreach (int pc in procedures.Range(prog, key.Item1, key.Item2).Keys)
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
    /// INITIATE, or TERMINATE statements in its range." (kb/Work PB5254; COBOL7234, COBOL-85 only: §2002:14.8.45.2 and later keep the first
    /// sentence, which <c>ReportWriterBinder.RejectInBeforeReporting</c> asks lexically, and replace this one by the run-time EC-FLOW-REPORT of
    /// §2023:14.9.49.4 GR10, kb/Work PB326). The range (§1985:VI.6.21.4 GR11) is the static range <see cref="ProcedureReach.Closure{TOrigin}"/> models — the performed
    /// paragraphs and every procedure they transfer to and return from — read once per PERFORM, so a statement is reported at the
    /// PERFORM that reaches it. A report statement written in a USE BEFORE REPORTING paragraph itself is the first sentence's and is not
    /// asked here; a GO TO is not followed (where it leads after leaving the range is a run-time fact, as
    /// <see cref="GateSortMergeProcedures"/> reasons).</summary>
    private void GateBeforeReportingPerformRange(BoundProgram prog)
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
                    _sink.Report(new EditionDiagnostic(DiagnosticCatalog.BeforeReportingPerformRange.Code, EditionSeverity.Error,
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
    /// statement that is barred from it (kb/Work PB1139). The region is the input and output procedures of every
    /// file-format SORT and the output procedure of every MERGE (a SORT/MERGE with only USING/GIVING files contributes
    /// none), and four arms ask whether a statement lies in it:
    /// <list type="bullet">
    ///   <item>a file-format SORT — "shall not appear … in an input or output procedure" (§2023:14.9.40.3 SR3), from
    ///     COBOL-2023 only — COBOL2700, an error. The earlier editions place a SORT "anywhere in the procedure division
    ///     except" the declarative portion (§2014:14.9.36.2 SR1, §2002:14.8.36.2 SR1, §1985:XI.4.4.3 SR1) and forbid only
    ///     that the procedure's range "cause the execution of" one (§1985:XI.4.4.4 GR7): a run-time rule with the MERGE
    ///     arm's dynamic net below, so a SORT written on a path that never runs is legal there (kb/Work PB5274);</item>
    ///   <item>a MERGE — "in an output procedure of another MERGE statement, or an input or output procedure of a file
    ///     format SORT statement" (§2023:14.9.24.3 SR1). VCR 27 (Annex E.2 item 20): the 2014 standard allowed it with
    ///     conflicting rules, so at COBOL-2023 it is a REMOVAL — COBOL1572, an Error under strict and a Warning under
    ///     --permissive (EditionSeverityPolicy), matching the version matrix's RemovedConstruct_CompilesPermissive
    ///     contract. Below 2023 the runtime EC-SORT-MERGE-ACTIVE raise (CobolSort.Init, when checking is enabled —
    ///     kb/Work PB1036) is the dynamic net;</item>
    ///   <item>COMMIT and ROLLBACK — §2023:14.9.7.3 SR2 / §2023:14.9.36.3 SR2 (kb/Work PB137), from 2023 as before.</item>
    /// </list>
    /// A bind-time cross-pass over the paragraph-pc ranges — a paragraph's pc IS its index in
    /// <see cref="BoundProgram.Paragraphs"/>, the same pc space as the SORT/MERGE procedure ranges
    /// (<c>SortRange</c> → the ProcedureTable). The membership test is <see cref="PcRange.Spans"/>, the LEXICAL reading
    /// the SYNTAX rules ask ("shall not appear in", "shall not be specified in"), written once so the four arms cannot
    /// disagree. ⚖ The region is the procedure AS WRITTEN, never the set of paragraphs control can reach from it
    /// (kb/Work PB812): §2023:14.9.40.4 GR10 and GR13 define the procedure's RANGE dynamically ("all statements that are
    /// executed as the result of a transfer of control in the range") and give a MERGE, RETURN/RELEASE or file SORT
    /// executed through that range its OWN consequence — the EC-SORT-MERGE-ACTIVE exception condition, raised by
    /// <c>CobolSort.Init</c> and the RELEASE/RETURN statements (kb/Work PB1036). A paragraph PERFORMed out of the
    /// procedure is not written in it, so a static reachability walk here would refuse a MERGE that the syntax rules
    /// permit wherever that paragraph is also reached from outside the procedure. Each diagnostic is positioned at its
    /// statement through the cursor the binder captured on the node. The other two regions of the same rules are the
    /// exception-checking PERFORM's (<c>EcBinder.CheckCrossStatementBans</c>) and the declarative procedure's
    /// (<c>SortMergePhraseBinder.ScreenDeclarativePlacement</c>).</summary>
    private void GateSortMergeProcedures(BoundProgram prog)
    {
        // Pass A — the prohibited paragraph-pc ranges.
        var prohibited = new List<PcRange>();
        void Collect(BoundStatement s)
        {
            if (s is BoundSort { InputProcedure: { } ip }) prohibited.Add(ip);
            if (s is BoundSort { OutputProcedure: { } op }) prohibited.Add(op);
            if (s is BoundMerge { OutputProcedure: { } mop }) prohibited.Add(mop);
            foreach (var c in s.StatementChildren()) Collect(c);
        }
        foreach (var para in prog.Paragraphs)
            foreach (var stmt in para.Statements) Collect(stmt);
        if (prohibited.Count == 0) return;

        // Pass B — flag every barred statement whose ENCLOSING paragraph pc falls within a prohibited range (a statement
        // nested in an IF/inline-PERFORM is still in that paragraph). The owning SORT/MERGE's own paragraph is never in
        // its own procedure range (a distinct named procedure), so a statement never false-flags itself.
        bool InProcedure(int paraPc) => prohibited.Any(r => r.Spans(paraPc));
        void Flag(BoundStatement s, int paraPc)
        {
            using var _ = _sink.At(s.At);   // each diagnostic below is at its statement (kb/Work PB812, PB1925)
            if (_edition.Year >= 2023)
            {
                if (s is BoundSort so && InProcedure(paraPc))
                {
                    _sink.Report(new EditionDiagnostic(DiagnosticCatalog.SortMergePlacement.Code, EditionSeverity.Error,
                        "sort-merge-placement",
                        $"a file SORT of '{so.File.CobolName}' shall not appear in an input or output procedure of a SORT "
                        + "or MERGE statement (ISO §2023:14.9.40.3 SR3)",
                        $"SORT '{so.File.CobolName}'", "ISO §2023:14.9.40.3 SR3"));
                }
                // A removal the construct registry pins (its row's code, COBOL1572): the code, the severity and the edition flag are
                // the registry's one verdict (ConstructRegistry.VerdictAt), so the listing's table of flagged constructs lists it
                // (DESIGN-listing.md section 6.11; listing step pb5947's review lead R1-2, fixed by kb/Work PB5951's lead sweep).
                if (s is BoundMerge m && InProcedure(paraPc)
                    && ConstructRegistry.VerdictAt(_edition, Constructs.MergeInSortMergeProcRemoved2023) is { } removed)
                {
                    _sink.Report(new EditionDiagnostic(removed.Code, removed.Severity, Constructs.MergeInSortMergeProcRemoved2023,
                        $"MERGE '{m.File.CobolName}' is prohibited in the output procedure of another MERGE or the input "
                        + "or output procedure of a file SORT (ISO §2023:14.9.24; COBOL-2023, Annex E.2 item 20)",
                        $"MERGE '{m.File.CobolName}'", "ISO §2023:14.9.24; Annex E.2 item 20", removed.Flag));
                }
                // kb/Work PB137 — the batch-8 finding verbatim: this pass implemented exactly the SR2 ban with a
                // MERGE-only predicate; COMMIT (§2023:14.9.7.3 SR2) and ROLLBACK (§2023:14.9.36.3 SR2) are its siblings,
                // reachable only now that the bind produces an identity-bearing node.
                if (s is BoundCommitRollback cr && InProcedure(paraPc))
                {
                    _sink.Report(new EditionDiagnostic(DiagnosticCatalog.CommitRollbackContext.Code,
                        EditionSeverity.Error, "commit-rollback-context",
                        $"{(cr.IsCommit ? "COMMIT" : "ROLLBACK")} shall not be specified in the input or output "
                        + $"procedure of a MERGE or file SORT statement ({EditionInfo.Designated((cr.IsCommit ? "§2023:14.9.7.3" : "§2023:14.9.36.3"))} SR2)",
                        cr.IsCommit ? "COMMIT" : "ROLLBACK", "ISO §2023:14.9.7.3 SR2 / §2023:14.9.36.3 SR2"));
                }
            }
            foreach (var c in s.StatementChildren()) Flag(c, paraPc);
        }
        for (int i = 0; i < prog.Paragraphs.Count; i++)
            foreach (var stmt in prog.Paragraphs[i].Statements) Flag(stmt, i);
    }

    /// <summary>⛔ EVERY BOUND-ARM GATE REPORTS AT ITS STATEMENT (kb/Work PB1925): the walk positions the sink's cursor at
    /// the statement's own <see cref="BoundStatement.At"/> — stamped by <c>StatementBinder.BindStatement</c> — so the
    /// edition gates of <see cref="GateStatement"/> (SET, MOVE, INITIALIZE) print <c>file(line,col)</c> like the
    /// parse-arm gates do, and a NEW gate over a bound statement cannot forget it. A nested statement positions itself and
    /// restores this one on exit; a node the binder synthesised (an unset <c>At</c>) reports at the statement
    /// enclosing it.</summary>
    private void WalkStatement(BoundStatement s)
    {
        using var _ = _sink.At(s.At);
        GateStatement(s);
        Recurse(s);
    }

    private void Check(string constructId, string where)
        => ConstructRegistry.Check(_edition, _sink, constructId, where);

    // ── The bound-tree arm — statement-level edition gates ──────────────────────────────────────────────────
    // The constructs whose IDENTITY is the bound-node TYPE or a resolved node ATTRIBUTE. Step 14h migrates the
    // SYNTACTIC introduction/removal/phrase gates from here to the ParseArm (fire-on-recognition, DEVLOG 724);
    // the genuinely-SEMANTIC gates (MOVE-category, file-org/USAGE/pointer-category conditioned) stay. During the
    // 14h.2–14h.4 migration a Check fires from EXACTLY one arm — the losing site is deleted as its parse-arm
    // twin lands. Each Check keeps the exact constructId + where-string of its former binder site (byte-identical).
    private void GateStatement(BoundStatement s)
    {
        switch (s)
        {
            // (UNLOCK / FREE / ALTER / DELETE FILE / SET ADDRESS / ALLOCATE — self-identifying statement gates —
            // migrated to the ParseArm in Step 14h.2: they fire on RECOGNITION, so a below-edition occurrence
            // names its edition even when the statement also fails to bind, DEVLOG 724.)
            case BoundSetObjectRef:
                Check(Constructs.SetObjectReference2002, "the SET … TO object-reference statement (Format 5)"); break;
            case BoundSetPointerUpDown:
                Check(Constructs.PointerArithmetic2002, "SET pointer UP/DOWN BY (ISO §2023:14.9.39 Format 10)"); break;
            // SET Format 8 (function-pointer-assignment, §2023:14.9.39.2) — a 2014 introduction (kb/Work PB452).
            // BOUND arm for the SetObjectReference2002 reason: the PLAIN form has no grammar rule of its own.
            // `SET fp1 TO fp2` and `SET fp TO NULL` parse as setToStatement, the shape every SET … TO format shares,
            // and only the operands' RESOLVED PicCategory.FunctionPointer re-routes either one here — so a
            // recognition gate would have to gate every SET of an index. The ADDRESS OF FUNCTION sender's own
            // rule binds to the second node, and both take the SAME id from this one arm.
            case BoundSetFunctionPointer or BoundSetFunctionAddress:
                Check(Constructs.SetFunctionPointer2014, "the SET … TO function-pointer statement (Format 8)"); break;
            // SET Format 9 (program-pointer-assignment, §2023:14.9.39.2) — a 2002 introduction (kb/Work PB549), the
            // Format-8 arm's twin and gated for the same reason: the PLAIN form has no grammar rule of its own
            // (`SET pp1 TO pp2` and `SET pp TO NULL` parse as setToStatement, the shape every SET … TO format shares)
            // and only the operands' resolved PicCategory.ProgramPointer re-routes either one here.
            // BoundSetEntry joins the arm because it IS the bound form of the sender phrase — both the ISO
            // §2023:8.4.3.13 ADDRESS OF PROGRAM rule and the Micro Focus / IBM TO ENTRY extension bind to it, and
            // the receiving operand is category program-pointer in both (§2023:14.9.39.3 SR21).
            case BoundSetProgramPointer or BoundSetEntry:
                Check(Constructs.SetProgramPointer2002, "the SET … TO program-pointer statement (Format 9)"); break;
            // ISO/IEC 1989:2002 Annex F.2 item 10: "CALL arguments may be elementary or groups with any level number.
            // Formerly, they had to be elementary or have a level number of 1 or 77" (call-using-group-any-level-2002;
            // kb/Work PB4305). Bound arm: a USING operand's level and group-ness are facts of the item it resolves to.
            case BoundCallProgram call:
                // The operand's kind and level are those of the item its REFERENCE denotes (Place.DenotesGroupItem,
                // Place.DenotedItem), not of the item underneath: a reference-modified operand is elementary and a
                // level-66 THROUGH alias is a group at level 66 (§1985:X.5.2.3 SR3; kb/Work PB5383).
                foreach (var arg in call.Args)
                    if (arg.Place is { DenotesGroupItem: true, DenotedItem: { Level: not (1 or 77) } item })
                        Check(Constructs.CallUsingGroupAnyLevel2002,
                            $"the CALL USING argument '{item.CobolName}', a group item at level {item.Level:00}");
                break;
            case BoundSetSize:
                // SET [SIZE OF] dynamic-length-item TO n (§2023:14.9.39 Format 16) — a 2023 introduction. Semantic (the
                // target must be dynamic-length), so it stays a bound-tree gate — one arm covers the explicit SIZE
                // OF form and the bare re-routed form (both bind to BoundSetSize).
                Check(Constructs.SetDynLengthSize2023, "the SET [SIZE OF] … TO length statement (dynamic-length item, Format 16)"); break;

            // (OPEN-SHARING / GOBACK-RETURNING / CALL-BY-VALUE / CALL-ON-OVERFLOW / STOP-RUN-STATUS / END-ACCEPT —
            // phrase gates whose presence is purely syntactic — migrated to the ParseArm in Step 14h.3.)
            // (INVOKE — migrated to the ParseArm in Step 14h.5 with the four I/O phrase gates below. `case
            // BoundInvoke` was BOTH under- and over-inclusive: under, because an INVOKE whose target does not
            // resolve returns before the node exists (measured — `INVOKE NOSUCHO "M1"` at --std 85 named
            // COBOL0823 and no edition); over, because BoundInvoke is ALSO the bound form of a PROPERTY
            // get/set re-write and of NEW / SELF-NEW (OoBinder), none of which is "the INVOKE statement".)
            case BoundMove mv:
                GateMove(mv); break;
            // INITIALIZE REPLACING's hypothetical MOVE (§2023:14.9.20.3 SR4 → §2023:14.9.25.3 SR5) — kb/Work PB879.
            case BoundInitialize ini:
                GateInitialize(ini); break;
            // (READ PREVIOUS / READ ADVANCING ON LOCK / START FIRST-LAST / START WITH LENGTH — four PHRASE gates
            // this arm used to own on the shape of BoundKeyedRead / BoundRead / BoundKeyedStart. They are
            // recognition gates, migrated to the ParseArm in Step 14h.5: kb/Work PB353 measured that each is
            // decided by the PRESENCE of a printed phrase and by nothing the bind resolves, so a bound-tree home
            // bought nothing and cost the diagnostic on every path that bails out before the node is built.)
        }
    }

    // ── MOVE figurative-constant category gates (ISO §2023:14.9.25.3 SR5) ─────────────────────────────────────────
    // Genuinely SEMANTIC: which of the three edition rows applies depends on the source figurative × each
    // receiver's RESOLVED picture — re-derived here from the bound MOVE (Group B). Mirrors the binder's former
    // MoveBinder classification EXACTLY (same figText, same per-target exemptions, same
    // integer/QUOTE/digit-only split, same where-string); the binder keeps only the SR1 class-index error (0809,
    // version-invariant) and the pre-removal StoreAsImage marking.
    // ⛔ SPACE IS NOT AN EDITION ROW (kb/Work PB3605). The move of SPACE to a numeric or numeric-edited item was
    // prohibited before 2023 as well ("The figurative constant SPACE shall not be moved to a numeric or numeric-edited
    // item", §2002:14.8.24.2 SR5 and §2014:14.9.24.2 SR5; §1985:VI.6.19.4 GR3a refuses it too, VCR row 7.41),
    // so it is a flat refusal at every edition, MoveValidity.FigurativeRefusal's SR5 arm, asked by the
    // binder's MOVE chain (MoveTable16.Validity → COBOL0819). Sr5FigurativeText therefore does not list it.
    // ⛔ IT READS m.Source — THE WRITTEN SENDING OPERAND — NEVER m.Stores[i].Sender. SR5 is a SYNTAX rule over a
    // closed list of figurative constants SPELLED IN THE SOURCE ("SPACE, QUOTE, HIGH-VALUE, LOW-VALUE, ALL
    // "literal", or ALL symbolic-character"); §2023:14.9.25.4 GR2/GR3 substitute the figurative SPACE / ZERO for a
    // zero-length literal as a VALUE, and a zero-length literal is not on SR5's list. Gating the substituted
    // sender would make `MOVE "" TO PIC 9(3)` — permitted at every edition — a COBOL0902 rejection, i.e. a
    // wrong answer traded for a false one (kb/Work PB425).
    private void GateMove(BoundMove m)
    {
        if (FigurativeAssociation.Sr5FigurativeText(m.Source) is not { } figText) return;   // not on SR5's list — SR5 does not reach it
        foreach (var t in m.Targets)
        {
            // Exemptions (§2023:14.9.25.3 SR5): a ref-mod receiver (unique elementary alphanumeric), then the receiver
            // exemptions FigurativeAssociation.Sr5ReceiverOf holds for every asker of the rows — a group receiver (a
            // conversion-free character copy), a non-numeric receiver, class index (SR1-errored in the binder).
            if (t is RefModPlace || FigurativeAssociation.Sr5ReceiverOf(t.Item) is not { } receiver) continue;
            // The IMPLICIT move of a FROM / INTO phrase reaches this gate too (kb/Work PB348 — it is now a
            // BOUND child of the I-O node, so the StatementChildren walk finds it), and the edition report has
            // to name the statement the programmer wrote: `RELEASE R FROM QUOTE` is the removal §2023:14.9.32.4 GR4
            // makes it, not a MOVE anywhere in their source.
            string where = m.ImplicitOf is { } phrase
                ? $"MOVE {figText} TO {t.Item.CobolName}, {phrase.Where(t.Item.CobolName)}"
                : $"MOVE {figText} TO {t.Item.CobolName}";
            // The rows are FigurativeAssociation.GateSr5's — ONE body for every asker of the MOVE rules (kb/Work PB3755).
            FigurativeAssociation.GateSr5(_edition, _sink, m.Source, receiver.Category, receiver.Integer, where);
        }
    }

    /// <summary>
    /// ISO §2023:14.9.20.3 SR4 — "For each of the other categories specified in the REPLACING phrase, a MOVE statement
    /// with identifier-2 or literal-1 as the sending item and an item of the specified category as the receiving
    /// operand shall be valid" — for the one MOVE rule SR4 reaches that is EDITION-dependent: §2023:14.9.25.3 SR5
    /// (kb/Work PB879). <c>INITIALIZE G REPLACING NUMERIC DATA BY HIGH-VALUE</c> is valid exactly when
    /// <c>MOVE HIGH-VALUE TO &lt;a numeric item&gt;</c> is, so it takes the same three rows at the same edition — before
    /// this arm it compiled clean at 2023 while the byte-identical explicit MOVE was COBOL0902. (SPACE takes no row:
    /// its prohibition holds at every edition, and the binder's MOVE chain refuses it, kb/Work PB3605.)
    /// <para>⛔ ASKED OF THE PHRASE, PER CATEGORY, NOT PER RECEIVER: SR4's receiving operand is "an item of the
    /// specified category", so the pair is valid or invalid before any receiver is walked (the INITIALIZE binder
    /// asks the edition-blind rules the same way). The implicit moves themselves are marked
    /// <see cref="ImplicitMovePhrase.ValidityAskedByStatement"/> and are not re-gated.</para>
    /// <para>⚠ DETERMINATION — the digit-only-ALL exception ("an ALL "literal" figurative constant (containing only
    /// digits) … to an integer numeric item") is applied to the NUMERIC category as if its item were an integer:
    /// the category names integer and non-integer items alike, and the reading that never rejects a program
    /// whose actual receivers are all integers is chosen over one that would. NUMERIC-EDITED is never an integer
    /// numeric item, so it takes the removal row.</para>
    /// </summary>
    private void GateInitialize(BoundInitialize ini)
    {
        GateCobol85VariableOccurrence(ini);
        foreach (var item in ini.Replacing)
        {
            if (FigurativeAssociation.Sr5FigurativeText(item.Sender) is not { } figText) continue;
            foreach (var cat in (ReadOnlySpan<InitializeCategory>)[InitializeCategory.Numeric, InitializeCategory.NumericEdited])
                if (item.Categories.Contains(cat))
                    FigurativeAssociation.GateSr5(_edition, _sink, item.Sender,
                        cat is InitializeCategory.Numeric ? PicCategory.Numeric : PicCategory.NumericEdited,
                        integerReceiver: cat is InitializeCategory.Numeric,
                        $"INITIALIZE REPLACING {InitializeCategories.Spelling(cat)} DATA BY {figText} (the MOVE "
                        + "ISO §2023:14.9.20.3 SR4 requires to be valid)");
        }
    }

    /// <summary>§1985:VI.6.17.3 SR4 (kb/Work PB5088): "The description of the data item referenced by identifier-1 or any
    /// items subordinate to identifier-1 may not contain the DEPENDING phrase of the OCCURS clause." The ISO/IEC 1989:2002
    /// syntax rules (14.8.19.2) drop it, so INITIALIZE of a variable-occurrence item is the 2002 form: row
    /// <c>initialize-variable-occurrence-2002</c>, asked once per implicit INITIALIZE (one per identifier-1, §2023:14.9.20.4
    /// GR3) of the item identifier-1 RESOLVED to (<see cref="BoundInitialize.Written"/>). The subject is identifier-1's own
    /// description and its subordinates' (so <c>INITIALIZE E (1)</c> of an ODO element E is asked too); a DEPENDING
    /// phrase on a group that CONTAINS identifier-1 is outside the rule's words and is not asked.</summary>
    private void GateCobol85VariableOccurrence(BoundInitialize ini)
    {
        if (ini.Written is not { } written || ConstructRegistry.IsAvailable(_edition, Constructs.InitializeVariableOccurrence2002)) return;
        foreach (var d in DataItem.SelfAndDescendantsOf(written.Item))
        {
            if (d.OccursSpec?.DependingOperand is null) continue;
            Check(Constructs.InitializeVariableOccurrence2002,
                $"INITIALIZE of '{written.Item.CobolName ?? "FILLER"}': '{d.CobolName ?? "FILLER"}' is described with OCCURS … DEPENDING ON {d.OccursSpec.DependingOperand?.Name}");
            return;
        }
    }

    // ── The complete nested-statement traversal (PHASE-07 Step 6h) ────────────────────────────────────────────
    // Descends EVERY container via the generated BoundStatementTree.StatementChildren — the ONE drift-proof source
    // of the statement-tree shape — so a gate nested inside IF/EVALUATE/PERFORM/SEARCH/an ON-phrase escapes nothing,
    // and a NEW container node is covered automatically (the former hand-listed switch was synced-by-prose against
    // the binder's own traversals). Leaves yield no children.
    private void Recurse(BoundStatement s)
    {
        foreach (var child in s.StatementChildren())
            WalkStatement(child);
    }

    // ── Step 14g: the DATA-attribute (USAGE / PICTURE-category) edition gates ────────────────────────────────
    // Genuinely SEMANTIC — identity is a RESOLVED DataItem attribute (its USAGE / PICTURE category), never parse
    // presence, so a bound-arm walk is the correct home. Fires ONCE per SOURCE declaration: DataBinder's
    // ConformanceForest excludes the post-bind TYPE-clones + compiler temps (which the binder never re-analyzed
    // and so never gated), reproducing the former per-entry PictureAnalyzer.ParseUsage/Analyze gates byte-for-byte.
    private void GateData(DataBinder data)
    {
        foreach (var item in data.ConformanceForest())
            GateDataItem(item, $"data item '{item.CobolName ?? "FILLER"}'");
        // Report printable items are SYNTHETIC DataItems in the RD model (off the forest) — their national/boolean
        // PICTURE gates fired in Analyze with the report where-string (ReportSectionBinder.cs); reproduce that here.
        foreach (var report in data.State.Reports.Declared)
        {
            foreach (var grp in report.Groups)
                foreach (var line in grp.Lines)
                    foreach (var field in line.Fields)
                        GateDataItem(field.PrintItem,
                            $"RD '{report.Name}' printable item '{field.PrintItem.CobolName ?? "FILLER"}'");
            // SUM counters (§2023:13.18.54) analyze their PICTURE for the counter scale (GR1) in a DISTINCT Analyze call off
            // both the forest AND the printable-item walk (ReportSectionBinder.cs:BindSumClause), so an external-float /
            // national-edited SUM-counter picture carries its 0900 here on ReportSumModel.SkeletonGate (DEVLOG 740 —
            // the 14g.5 review found the former inline gate was dropped). Fires once per SUM ENTRY (ReportSumFamily —
            // the PICTURE is the entry's, whatever its occurrences, kb/Work PB1271) — so a NON-printable SUM gets its
            // one 0900, and a PRINTABLE SUM (also a print item, gated above) gets both, exactly as the former two
            // Analyze sites did.
            foreach (var family in report.SumFamilies)
                if (family.SkeletonGate is { } sumSkeletonId)
                {
                    using var _ = _sink.At(family.Register);   // the SUM entry's own position (Register.DeclaredAt, kb/Work PB1925)
                    Check(sumSkeletonId, family.SkeletonWhere);
                }
            GateReportSourceFunctions(report);
        }
    }

    /// <summary>The SOURCE operand that is a function-identifier or method invocation written as identifier-1 (kb/Work PB5240),
    /// gated by its BOUND category: a numeric or integer function is the 2002 function operand ISO/IEC 1989:2002 Annex F.2
    /// item 115 names ("SOURCE allows arithmetic expressions and functions") — at 85 "A function-identifier which
    /// references an integer or numeric function may be used only in an arithmetic expression" (§1985:IV.4.3.8.3.3 SR4),
    /// and the 85 SOURCE operand is identifier-1 alone — while an alphanumeric one is the 85 identifier-1 SR3 admits. The
    /// parse arm (<c>VisitReportSourceClause</c>) leaves this operand to here because its category is not a fact of the
    /// parse tree (MAX takes its arguments' category, a user function its RETURNING item's). Each operand once: a printable
    /// entry's field and the occurrences of its entry share the source.</summary>
    private void GateReportSourceFunctions(ReportModel report)
    {
        var asked = new HashSet<ReportFieldSource>(ReferenceEqualityComparer.Instance);
        var sources = report.Groups.SelectMany(g => g.Lines).SelectMany(l => l.Fields).SelectMany(f => f.Sources)
            .Concat(report.ItemOccurrences.Select(o => o.Source).OfType<ReportFieldSource>());
        foreach (var source in sources)
            if (source is FieldReferenceSource { Ref: not CobolParserCore.DataReferenceContext, Value: { } value } rs && asked.Add(rs)
                && IntrinsicResultType.OperandCategory(value) is PicCategory.Numeric)
            {
                using var _ = _sink.At(rs.Ref);
                Check(Constructs.ReportSourceExpression2002, "an arithmetic expression or function as a SOURCE operand (report group description)");
            }
    }

    /// <summary>Gate one resolved DataItem's USAGE / PICTURE-category edition attribute. ⛔ At most ONE gate
    /// fires, and where both answer the PICTURE SHAPE wins because it is the FINER identity: a national-edited
    /// picture is construct <c>national-edited-2002</c> (§2023:8.5.2.11, its own registry row), and its item is ALSO
    /// class and category national (§2023:8.5.2.1 Table 2), so the usage arm would otherwise report a second,
    /// redundant COBOL0900 naming <c>national-data-2002</c> on the same entry (kb/Work PB492).</summary>
    private void GateDataItem(DataItem item, string where)
    {
        using var _ = _sink.At(item);   // the entry's own position, captured when it was bound (kb/Work PB82, PB1925)
        string? id = item.Pic?.ConstructId() ?? UsageConstructId(item);
        if (id is { } gate) Check(gate, where);
    }

    /// <summary>The 2002-introduction USAGE / PICTURE-category of a resolved item, or null when version-invariant.
    /// Keyed on the resolved <c>(OwnUsage, Pic.Category, Pic.Usage)</c>: <see cref="DataItem.OwnUsage"/> is mandatory
    /// because a group-header USAGE sheds <c>Pic</c> to null (<c>DataBinder.UsageInheritanceWalk</c>), leaving only the
    /// own keyword; the <c>Pic.Usage</c> member (never <c>IsFloat</c>/<c>Carrier</c>) carries the identity for the
    /// picture-less usages — <c>FloatLong</c>/<c>FloatExtended</c> share a <c>double</c> Carrier with COMP-2.</summary>
    private static string? UsageConstructId(DataItem item)
    {
        var cat = item.Pic?.Category;
        var pu = item.Pic?.Usage;
        var ou = item.OwnUsage;
        return
            // ⛔ The RESOLVED usage is read beside the written keyword, exactly as every arm below does: a
            // national-form numeric / numeric-edited / boolean item (§2023:13.18.60.3 SR12, LIVE since kb/Work
            // PB646) is category-neutral, so only Pic.Usage names it — and the §2023:13.18.60.4 GR1 INHERITED
            // spelling (`01 G USAGE NATIONAL. 05 L PIC 9(3).`) leaves the leaf no OwnUsage at all.
            cat is PicCategory.National || pu is Usage.National || ou is Usage.National ? Constructs.NationalData2002
            : cat is PicCategory.Boolean || ou is Usage.Bit ? Constructs.BooleanData2002
            : pu is Usage.Pointer || ou is Usage.Pointer ? Constructs.UsagePointer2002
            : cat is PicCategory.ProgramPointer || pu is Usage.ProgramPointer || ou is Usage.ProgramPointer
                ? Constructs.UsageProgramPointer2002
            : cat is PicCategory.FunctionPointer || pu is Usage.FunctionPointer || ou is Usage.FunctionPointer
                ? Constructs.UsageFunctionPointer2014   // LIVE (kb/Work PB452/PB817) — the 0900 introduction gate below 2014, the ProgramPointer2002 shape
            : cat is PicCategory.ObjectReference || pu is Usage.ObjectReference || ou is Usage.ObjectReference
                ? Constructs.UsageObjectReference2002
            // USAGE MESSAGE-TAG — a 2023 introduction (§2023:8.9; Annex E.2 item 25): below 2023 the word is a user-defined
            // word and THIS gate is the whole edition answer (kb/Work PB916). The WRITTEN keyword is read beside the
            // category, as every arm above does.
            : cat is PicCategory.MessageTag || pu is Usage.MessageTag || ou is Usage.MessageTag ? Constructs.UsageMessageTag2023
            : pu is { } fixedPu && UsageFamilies.IsFixedWidthBinary(fixedPu)
              || ou is { } fixedOu && UsageFamilies.IsFixedWidthBinary(fixedOu)
                ? Constructs.UsageBinaryCharFamily2002
            : pu is Usage.FloatShort || ou is Usage.FloatShort ? Constructs.UsageFloatShort2002
            : pu is Usage.FloatLong || ou is Usage.FloatLong ? Constructs.UsageFloatLong2002
            : pu is Usage.FloatExtended || ou is Usage.FloatExtended ? Constructs.UsageFloatExtended2002
            // The 2014 IEEE interchange floats binary32/64 (LIVE) — the 0900 introduction gate below 2014. The
            // FLOAT-BINARY-128 / FLOAT-DECIMAL-16/34 non-support forms have no construct row: their operative
            // diagnostic is COBOL1564 (processor-dependent non-support, Annex A.3), fired by ParseUsage at every
            // edition, so a redundant 0900 introduction gate below 2014 would only add noise.
            : pu is Usage.FloatBinary32 || ou is Usage.FloatBinary32 ? Constructs.UsageFloatBinary322014
            : pu is Usage.FloatBinary64 || ou is Usage.FloatBinary64 ? Constructs.UsageFloatBinary642014
            : null;
    }

    /// <summary>
    /// Whether this <c>cobolWord</c> occurrence sits in a grammar position that is UNAMBIGUOUSLY a
    /// user-defined-word use (ISO §2023:8.3.2.2), so a context-keyword token there is provably the program NAMING
    /// something with that word — the §2023:8.3.2.1 rule-1 violation ("reserved words shall not be used as
    /// user-defined words"; restated §2023:8.3.2.4.1) the 0901 band enforces. CONSERVATIVE by design (P2.8 W2 —
    /// the RW104A adversarial review): a slot qualifies only when NO clause/statement keyword admitted by
    /// <c>cobolWord</c> can legally occupy it, proven against the grammar rule by rule below. Mis-parse-prone
    /// OPTIONAL entry-name slots stay UNCHECKED — the report-group entry-name (<c>dataName?</c> under <c>reportGroupEntry</c>
    /// swallows the keyword of RW102A/103A/104A's report COLUMN clause, §2023:13.18.14) and the screen entry-name
    /// (<c>dataName?</c> under <c>screenDescriptionEntry</c> would swallow a screen attribute keyword) — as does every REFERENCE position
    /// (dataReference, qualification, procedure-name refs, DISPLAY UPON, SPECIAL-NAMES operands, …), keeping
    /// the funnel's no-false-reject guarantee (VCR scope-limit rule). Consumed by the <see cref="ParseArm"/>
    /// §2023:8.9 funnel and by <c>ReservedWordPositionTests</c> (kept <c>internal static</c> for that witness).
    /// </summary>
    internal static bool IsProvableUserWordPosition(CobolParserCore.CobolWordContext ctx) => ctx.Parent switch
    {
        // The data-description ENTRY-NAME slot (§2023:13.16 level-number data-name-1): the
        // slot is optional, and a cobolWord token that lands in it is always the entry's NAME.
        // ⚠ THE GROUND FOR THAT CHANGED and is re-derived here rather than inherited. It used to read "NO
        // dataDescriptionClause alternative begins with a cobolWord-admitted token", which the declined-A.4.14
        // validationClause arm (Grammar/Core/CobolDeclined.g4) made FALSE: DEFAULT, DESTINATION, PRESENT,
        // VAL-STATUS and VALIDATE-STATUS all lead an alternative AND all ride cobolWord (they must, so
        // `01 DESTINATION PIC X.` keeps drawing the named 0901 rather than a parse error). The CONCLUSION
        // survives on a stronger footing: ANTLR's prediction here is FULL-CONTEXT, so the token lands in a
        // DataNameContext only when the whole entry parses with it as the name — and a program whose entry
        // parses that way IS naming something with the word, which is the §2023:8.3.2.1 violation the 0901 band
        // reports. The mis-parse worry that keeps the report-group and screen entry-name slots UNCHECKED (a
        // greedy `dataName?` under `reportGroupEntry` swallowing a COLUMN keyword) does not arise: each validation-clause
        // alternative diverges from the name reading within one or two tokens. The witness that it stays true
        // is `conformance:cases/_unassigned/declined-validate-entry-name-still-0901`.
        CobolParserCore.DataNameContext
        {
            Parent: CobolParserCore.DataDescriptionEntryContext
                // A report-section constant entry (§2023:13.8.2): the only token that may follow the name slot is
                // CONSTANT, so a cobolWord there is always the constant's NAME (kb/Work PB1226).
                or CobolParserCore.ConstantEntryContext
        } => true,
        // A paragraph/section DEFINITION (§2023:14.4.2/§2023:14.4.3: section-name SECTION. / paragraph-name.): the name
        // stands at a procedure-unit boundary followed by [SECTION] DOT — no statement in cobolWord's token
        // set can begin a sentence there, so the word is the procedure's name. REFERENCES (GO TO / PERFORM /
        // RESUME AT targets) route through procedureName under OTHER parents and stay unchecked.
        CobolParserCore.ProcedureNameContext
        {
            Parent: CobolParserCore.ParagraphNameContext or CobolParserCore.SectionNameContext
        } => true,
        // The SELECT clause file-name (§2023:12.4.5.1 general formats: SELECT [OPTIONAL] file-name-1): the name is
        // mandatory and directly follows SELECT [OPTIONAL], before any file-control clause keyword — the slot
        // is always the file being DEFINED. FD/statement file-name REFERENCES stay unchecked.
        CobolParserCore.FileNameContext { Parent: CobolParserCore.FileControlClauseGroupContext } => true,
        // The CD entry's cd-name (ISO/IEC 1989:2002 A.1.2.1: CD cd-name-1): the name is mandatory and directly follows CD, so the slot is always the
        // description being DEFINED (kb/Work PB4677). A statement's cd-name is a REFERENCE and stays unchecked.
        CobolParserCore.CdNameContext => true,
        // The PROGRAM-ID / FUNCTION-ID / END-marker program-name (§2023:11.10.2 / §2023:11.5 / §2023:10.6.1): program-names
        // are user-defined words (§2023:8.3.2.2) and every programName site names the source unit itself, directly
        // after a dedicated header token — no keyword can occupy the slot.
        CobolParserCore.ProgramNameContext => true,
        _ => false,
    };

    /// <summary>True when <paramref name="ctx"/> is the SOLE word of a bare (unsuffixed, operator-free)
    /// function argument — the shape a §15 phrase word occupies. The walk ascends the sole-child
    /// expression spine (primary → unary → power → multiplicative → additive → arithmeticExpression);
    /// any operator, suffix, or extra operand makes the word a provable operand.
    /// <para>Shared with <c>FormatWordDriftTests</c> (kb/Work PB764): it is one of the two NON-positional reasons
    /// the §2023:8.9 funnel lets a reserved-word <c>cobolWord</c> pass, so the drift test asks the same question.</para></summary>
    internal static bool IsBareFunctionArgumentWord(CobolParserCore.CobolWordContext ctx)
    {
        if (ctx.Parent is not CobolParserCore.DataReferenceContext dref
            || dref.dataReferenceSuffix().Length != 0)
            return false;
        Antlr4.Runtime.RuleContext? n = dref.Parent;
        while (n is CobolParserCore.PrimaryExpressionContext or CobolParserCore.UnaryExpressionContext
            or CobolParserCore.PowerExpressionContext or CobolParserCore.MultiplicativeExpressionContext
            or CobolParserCore.AdditiveExpressionContext or CobolParserCore.ArithmeticExpressionContext)
        {
            if (n.ChildCount != 1) return false;   // an operator / second operand — provably an operand
            n = n.Parent;
        }
        return n is CobolParserCore.FunctionArgumentContext;
    }

    /// <summary>
    /// The parse-tree arm of the conformance pass (rearch PHASE-03 Step 14h): the ABSORBED
    /// <c>EditionValidator</c>. It walks the raw compilation unit (ANTLR <c>-no-listener -visitor</c>, so
    /// every override returns <c>base.VisitChildren</c>/<c>base.VisitXxx</c> to keep descending) and routes
    /// every SYNTACTIC edition gate through the enclosing pass's <see cref="Check"/> — one policy, several
    /// emit sites. Recognition-based (fires on the construct's OWN tokens being present), so it names an
    /// edition even for a below-edition construct that ALSO fails to bind. Runs AFTER bind (the driver
    /// dropped the pre-bind fail-fast), so a below-edition construct surfaces BOTH its edition diagnostic and
    /// its bind diagnostics — intended (both are true; the tests are contains-based).
    /// </summary>
    private sealed class ParseArm(VersionConformancePass p, ReservedWordSet reservedWords, CobolWordsMap cobolWords, ClientWrittenTokens clientWritten)
        : CursorFollowingVisitor(p._sink)   // the cursor follows the walk (kb/Work PB82)
    {
        private readonly VersionConformancePass _p = p;

        /// <summary>⛔ A FORMAT PHRASE WRITTEN TWICE IS ONE CONSTRUCT (kb/Work PB6883 item 5, review R1-4 and R2-2). A phrase or clause the
        /// general format allows once in a statement or entry, written twice there (GOBACK's <c>(raisingPhrase | statusPhrase)*</c>, a
        /// data description entry's clauses in any order), is one construct the edition lacks, whose repetition is the binder's own error
        /// (<c>ChoiceIndicators.AtMostOnce</c> counts the same parsed arrays); reporting it per copy drew one COBOL0879/COBOL0900 each.
        /// Every gate of this arm is asked through here, and the first refusal of a construct among the format phrases of one statement
        /// or entry (<see cref="PhraseOwnerOf"/>) is reported, a later one not. Any other occurrence is independent and refused where it
        /// stands: a subscript, a function call or a literal at another site, a gate fired from a statement or entry's own visitor.</summary>
        private readonly HashSet<(Antlr4.Runtime.RuleContext Owner, string Construct)> _refused = [];

        private void Check(string constructId, string where)
        {
            if (PhraseOwnerOf(Current) is { } owner && !_refused.Add((owner, constructId))) return;
            _p.Check(constructId, where);
        }

        /// <summary>The statement or entry whose format phrase <paramref name="node"/> is, or null. A format phrase is a node of a
        /// <c>…Phrase</c> or <c>…Clause</c> grammar rule that is one of the statement's or entry's own phrases: between it and the
        /// nearest <c>…Statement</c> or <c>…Entry</c> rule node above it there is at most one node with more than one child (the
        /// phrase list, as an entry's <c>dataDescriptionBody</c>; a single-child node is an alternatives wrapper such as
        /// <c>dataDescriptionClause</c>). A phrase nested inside an operand, an expression or another phrase is not one.</summary>
        internal static Antlr4.Runtime.RuleContext? PhraseOwnerOf(Antlr4.Runtime.RuleContext? node)
        {
            if (node is null) return null;
            string rule = node.GetType().Name;
            if (!rule.EndsWith("PhraseContext", StringComparison.Ordinal) && !rule.EndsWith("ClauseContext", StringComparison.Ordinal)) return null;
            bool list = false;
            for (var n = node.Parent; n is not null; n = n.Parent)
            {
                string name = n.GetType().Name;
                if (name.EndsWith("StatementContext", StringComparison.Ordinal) || name.EndsWith("EntryContext", StringComparison.Ordinal))
                    return n;
                if (n.ChildCount > 1)
                {
                    if (list) return null;
                    list = true;
                }
            }
            return null;
        }
        // The effective reserved-word set for THIS compilation group (P2.4/D9 seam): the generated §2023:8.9 table
        // composed with the 2023 >>COBOL-WORDS overlay (RESERVE/UNDEFINE/SUBSTITUTE); ReservedWordSet.Default when
        // the group has no directive (byte-identical).
        private readonly ReservedWordSet _reservedWords = reservedWords;
        // The group's >>COBOL-WORDS overrides. The reserved-word SET above answers "is this word reserved";
        // this answers "which keyword does this written word denote" - the question every TEXT-recognized
        // §2023:8.9/§2023:8.10 word below asks, and the one a raw string comparison gets wrong (kb/Work PB250).
        private readonly CobolWordsMap _cobolWords = cobolWords;
        // One COBOL0901 per distinct word per text (P2.4) — not one per occurrence; Run walks each text with its own arm (kb/Work PB4483).
        private HashSet<string>? _flaggedWords;
        // One COBOL1567 per distinct over-long word per text (the §2023:8.3.2.1 length ceiling).
        private HashSet<string>? _overlongWords;
        // Whether the CURRENT source unit declares SOURCE-COMPUTER … WITH DEBUGGING MODE (the X3.23-1985
        // compile-time debug switch): decides the USE FOR DEBUGGING posture (VCR Table 7 row 7.17) — without it
        // a debugging section is comment-treated (never walked); with it, DEBUG-* register references diagnose
        // 0899 (the deferred facility), not 0901. Reset per top-level program unit; nestedProgram subtrees are
        // walked within the outer unit, so contained programs INHERIT the switch (the '85 rule).
        private bool _debuggingModeDeclared;

        /// <summary>⛔ THIS WALK NEVER ENTERS A CONSTRUCT REFUSED WHOLE (kb/Work PB764, PB6819): a node that
        /// <see cref="DeclinedFacilityPass.IsDeclined"/> answers for is not descended, so no word inside one reaches the
        /// §2023:8.9 funnel in <see cref="VisitCobolWord"/> — the declining pass's one diagnostic is the whole posture there.
        /// Asked of the node being entered, once per node, rather than of every word's ancestors up to the root; and keyed by
        /// <see cref="DeclinedFacilityPass.DeclinedConstructRoots"/>, so a new declined grammar rule is skipped here with no
        /// edit (<c>DeclinedFacilityDriftTests.ParseArm_SkipsEveryDeclinedRoot</c>).</summary>
        public override object? VisitChildren(Antlr4.Runtime.Tree.IRuleNode node) =>
            DeclinedFacilityPass.IsDeclined(node) ? DefaultResult : base.VisitChildren(node);

        /// <summary>Reset the per-source-unit state at each TOP-LEVEL unit (nested programs keep the outer's).</summary>
        public override object? VisitProgramUnit(CobolParserCore.ProgramUnitContext ctx)
        {
            _debuggingModeDeclared = false;
            return base.VisitChildren(ctx);
        }

        // ── P2.6 removal gates: every override routes through the pass's ONE Check (one policy) ────────────

        /// <summary>LABEL RECORDS (FD) — obsolete '85 element DELETED by ISO/IEC 1989:2002; the 2023 FD clause
        /// set (§2023:13.18) has no LABEL clause.</summary>
        public override object? VisitLabelRecordsClause(CobolParserCore.LabelRecordsClauseContext ctx)
        {
            Check(Constructs.LabelRecordsRemoved2002, "the FD LABEL RECORDS clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>VALUE OF (FD) — obsolete '85 label-field clause, deleted 2002 (P2.6).</summary>
        public override object? VisitValueOfClause(CobolParserCore.ValueOfClauseContext ctx)
        {
            Check(Constructs.ValueOfRemoved2002, "the FD VALUE OF clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>DATA RECORDS (FD **and** SD — one grammar rule, so ONE enforcement site). Keeps its pinned
        /// 0873.</summary>
        public override object? VisitDataRecordsClause(CobolParserCore.DataRecordsClauseContext ctx)
        {
            Check(Constructs.DataRecordsRemoved2002, "the FD/SD DATA RECORDS clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The RECORD clause's BYTES spelling (ISO §2023:13.18.43.2, all three general formats; §2023:13.18.43.3
        /// SR2 <i>"The words BYTES and CHARACTERS are synonymous and may be used interchangeably"</i>) — a
        /// COBOL-2023 ADDITION, gated here so `--std 85/2002/2014` does not accept a construct the targeted
        /// standard does not contain.
        /// <para>⛔ THE EDITION FACT IS DERIVED, NOT ASSUMED (kb/Work PB721). Annex E.3.3 item 13 lists BYTES
        /// among the words that "have either been added to the list of context-sensitive words or the context in
        /// which they are reserved has been expanded", and that sentence is an OR — but §2023:8.10 gives BYTES exactly
        /// ONE construct, the RECORD clause, so there is no earlier context for 2023 to have EXPANDED and the
        /// first arm is the one that applies. CONTINUE AFTER … SECONDS is the precedent: SECONDS is in the same
        /// item-13 list and its phrase is gated the same way.</para>
        /// <para>⚖ ONLY THE WORD IS GATED, on BOTH counts. CHARACTERS is 1985-continuous and ungated, so a
        /// program that spells the clause the old way is untouched at every edition; and BYTES stays a
        /// <c>nameSlot</c> user word in <c>cobol-words.json</c>, so `01 BYTES PIC X.` remains legal COBOL-85
        /// source — the gate is on the CLAUSE, never on the word (§2023:8.10: a context-sensitive word used where the
        /// format does not permit it "is treated as a user-defined word").</para>
        /// <para>ONE ARM COVERS FD AND SD, because <c>recordClause</c> is one grammar rule shared by the file
        /// description entry and the sort-merge file description entry — the DATA RECORDS precedent directly
        /// above.</para></summary>
        public override object? VisitRecordClause(CobolParserCore.RecordClauseContext ctx)
        {
            if (ctx.BYTES() is not null)
                Check(Constructs.RecordClauseBytes2023, "the RECORD clause's BYTES phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>MULTIPLE FILE [TAPE] (I-O-CONTROL) — reel-sharing description, deleted 2002 (P2.6).</summary>
        public override object? VisitMultipleFileClause(CobolParserCore.MultipleFileClauseContext ctx)
        {
            Check(Constructs.MultipleFileTapeRemoved2002, "the I-O-CONTROL MULTIPLE FILE clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>APPLY COMMIT (I-O-CONTROL, ISO §2023:12.4.6.3) — the commit-and-rollback facility, a COBOL-2023
        /// introduction (§2023:E.3.2 item 2), gated on RECOGNITION (kb/Work PB5025). The arm is the union grammar, so at
        /// --std 2014 <c>APPLY COMMIT ON F.</c> reaches here and names the edition where the {is2023()}? construct gate
        /// made it the closed-format refusal (COBOL1970). The §2023:12.4.6.3.3 syntax rules stay in the binder
        /// (<c>FileControlBinder.BindApplyCommitClause</c>); this arm only names the edition.</summary>
        public override object? VisitApplyCommitClause(CobolParserCore.ApplyCommitClauseContext ctx)
        {
            Check(Constructs.ApplyCommitClause2023, "the I-O-CONTROL APPLY COMMIT clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>PADDING CHARACTER (file control entry) — the ANSI X3.23-1985 Sequential I-O block-fill
        /// character, DELETED from the standard: the 2023 file control entry's clauses are §2023:12.4.5.4–§2023:12.4.5.15
        /// and none is PADDING, and the word appears nowhere in the 2023 text (§2023:8.9's list runs PACKED-DECIMAL →
        /// PAGE). Parsed-and-ignored at 85/2002 (a compiler with no blocking model has nothing to pad — the
        /// MULTIPLE FILE / RERUN posture, and NIST SQ216A/SQ217A both write the clause), gated here: the registry row
        /// carries obsolete 2002 (COBOL0903; §2002:12.3.4.10, "an obsolete element in this International Standard") and
        /// removed 2014 (COBOL0902; §2014:E.2 item 19), both quoted from the edition texts (kb/Work PB656, PB3965; VCR row 7.20).
        /// <para>⛔ THE ABSENCE OF THIS ARM WAS THE DEFECT (kb/Work PB300): the clause parsed at EVERY edition
        /// with nothing reading the rule, so `--std 2023` accepted a clause the targeted standard does not
        /// contain and said nothing — the one leniency in the compiler that was on neither dialect axis.</para></summary>
        public override object? VisitPaddingCharacterClause(CobolParserCore.PaddingCharacterClauseContext ctx)
        {
            Check(Constructs.PaddingCharacterRemoved2014, "the SELECT PADDING CHARACTER clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The three X3.23-1985 SOURCE-/OBJECT-COMPUTER clauses ISO 2002 deleted — MEMORY SIZE, SEGMENT-LIMIT and
        /// WITH DEBUGGING MODE, each its own registry row / VCR item (7.7, 7.8, 7.9). ⛔ They are MODELLED clauses now
        /// (kb/Work PB830): the gate reads the parsed NODE. They used to be a token-TEXT scan over the
        /// <c>computerAttributes</c> sink, which ran to the period and so also admitted any other words at every
        /// edition in silence.</summary>
        public override object? VisitMemorySizeClause(CobolParserCore.MemorySizeClauseContext ctx)
        {
            Check(Constructs.MemorySizeRemoved2002, "the OBJECT-COMPUTER MEMORY SIZE clause");
            return base.VisitChildren(ctx);
        }

        public override object? VisitSegmentLimitClause(CobolParserCore.SegmentLimitClauseContext ctx)
        {
            Check(Constructs.SegmentLimitRemoved2002, "the OBJECT-COMPUTER SEGMENT-LIMIT clause");
            ScreenSegmentNumber(ctx.integerLiteral(), 1, 49, Constructs.SegmentLimitRemoved2002, "the SEGMENT-LIMIT clause",
                "§1985:XVI.2.3.3 SR1: \"Segment-number must be an integer ranging in value from 1 through 49.\"");
            return base.VisitChildren(ctx);
        }

        /// <summary>The longest spelling of a segment-number: one or two digits (§1985:III.2, kb/Work PB5379).</summary>
        private const int MaxSegmentNumberDigits = 2;

        /// <summary>⛔ THE SEGMENTATION MODULE'S RANGES (kb/Work PB5084): §1985:XVI.2.3.3 SR1 (SEGMENT-LIMIT, 1 through 49),
        /// §1985:XVI.3.2.3 SR1 (a section's segment-number, 0 through 99) and SR3 (a declarative section's, less than 50).
        /// Asked only where the construct row is available (COBOL-85), and for a section's number where --permissive keeps its
        /// meaning (<see cref="Segmentation.MeaningKept"/>): from 2002 the clause and the number are removed (COBOL0902), which
        /// is the whole answer there. The number is an <c>integerLiteral</c>, so it is unsigned and
        /// integral by the grammar; zero is §2023:5.5 SR1's question for SEGMENT-LIMIT (<c>IntegerOperandRules.Slots</c>),
        /// so only the upper bound can be broken there.</summary>
        private void ScreenSegmentNumber(CobolParserCore.IntegerLiteralContext? number, int min, int max, string construct,
            string where, string rule)
        {
            if (number is null) return;
            // A section's number is also screened where --permissive keeps its COBOL-85 meaning (Segmentation.MeaningKept, kb/Work
            // PB5223): the emitter's per-pc table holds the number itself, so a number the module has no meaning for must be refused.
            bool asked = construct == Constructs.SegmentNumbersRemoved2002
                ? Segmentation.MeaningKept(_p._edition) : ConstructRegistry.IsAvailable(_p._edition, construct);
            if (!asked) return;
            string text = number.Digits();
            // THE SPELLING IS PART OF THE RULE (kb/Work PB5379): §1985:III.2 "A segment-number may be expressed either as a one or
            // two digit number", so 010, 001 and 000000000000000010 are no segment-number though their VALUE is in range; the
            // level-number's form rule (LevelNumberPass.OnLevelNumber, COBOL1746) is the model. One place for the SEGMENT-LIMIT
            // clause and both section-header forms.
            if (text.Length > MaxSegmentNumberDigits)
            {
                using var _form = Sink.At(number);
                _p._sink.Report(new EditionDiagnostic(DiagnosticCatalog.SegmentNumberOutOfRange.Code, EditionSeverity.Error,
                    DiagnosticCatalog.SegmentNumberOutOfRange.Id,
                    $"{where}: the segment-number {text} is not a one or two digit number — §1985:III.2: \"A segment-number may be "
                    + "expressed either as a one or two digit number\"", where,
                    DiagnosticCatalog.SegmentNumberOutOfRange.IsoSection));
                return;
            }
            int value = Segmentation.ValueOf(number);
            if (value <= max && (value >= min || value == 0)) return;   // a zero below min is the SEGMENT-LIMIT slot's COBOL2386
            using var _ = Sink.At(number);
            _p._sink.Report(new EditionDiagnostic(DiagnosticCatalog.SegmentNumberOutOfRange.Code, EditionSeverity.Error,
                DiagnosticCatalog.SegmentNumberOutOfRange.Id,
                $"{where}: the segment-number {text} is not in the range {min} through {max} — {rule}", where,
                DiagnosticCatalog.SegmentNumberOutOfRange.IsoSection));
        }

        public override object? VisitDebuggingModeClause(CobolParserCore.DebuggingModeClauseContext ctx)
        {
            Check(Constructs.DebuggingModeRemoved2014, "the SOURCE-COMPUTER WITH DEBUGGING MODE clause");
            // The switch also drives the USE FOR DEBUGGING posture (row 7.17): the configuration section precedes
            // the procedure division in the walk, so the flag is set before any declarative section is visited.
            _debuggingModeDeclared = true;
            return base.VisitChildren(ctx);
        }

        /// <summary>The five identification comment paragraphs — obsolete '85 elements deleted 2002 (P2.6; one
        /// registry row, the paragraph named per site).</summary>
        public override object? VisitAuthorParagraph(CobolParserCore.AuthorParagraphContext ctx)
        { Check(Constructs.IdentificationCommentsRemoved2002, "the AUTHOR paragraph"); return base.VisitChildren(ctx); }
        public override object? VisitInstallationParagraph(CobolParserCore.InstallationParagraphContext ctx)
        { Check(Constructs.IdentificationCommentsRemoved2002, "the INSTALLATION paragraph"); return base.VisitChildren(ctx); }
        public override object? VisitDateWrittenParagraph(CobolParserCore.DateWrittenParagraphContext ctx)
        { Check(Constructs.IdentificationCommentsRemoved2002, "the DATE-WRITTEN paragraph"); return base.VisitChildren(ctx); }
        public override object? VisitDateCompiledParagraph(CobolParserCore.DateCompiledParagraphContext ctx)
        { Check(Constructs.IdentificationCommentsRemoved2002, "the DATE-COMPILED paragraph"); return base.VisitChildren(ctx); }
        public override object? VisitSecurityParagraph(CobolParserCore.SecurityParagraphContext ctx)
        { Check(Constructs.IdentificationCommentsRemoved2002, "the SECURITY paragraph"); return base.VisitChildren(ctx); }

        /// <summary>REMARKS — in no held edition: the X3.23-1985 Identification Division general format
        /// (§1985:VI.3.2.1.1) prints only PROGRAM-ID and the five comment paragraphs above, the CODASYL Journal of
        /// Development 1968 having deleted REMARKS (§1985:A.2.5). The grammar recognizes it only so every edition
        /// refuses it by name, and <c>--permissive</c> warns instead (kb/Work PB5026).</summary>
        public override object? VisitRemarksParagraph(CobolParserCore.RemarksParagraphContext ctx)
        { Check(Constructs.RemarksRemoved85, "the REMARKS paragraph"); return base.VisitChildren(ctx); }

        /// <summary>STOP literal (Format 2) — obsolete '85 element deleted 2002 (P2.6). The STOP RUN … WITH
        /// STATUS phrase (Format 1, a 2002 INTRODUCTION) is the disjoint alternative, gated in the same
        /// override (14h.3).</summary>
        public override object? VisitStopStatement(CobolParserCore.StopStatementContext ctx)
        {
            if (ctx.literal() is not null || ctx.cobolWord() is not null)   // literal-1 written as a word too (kb/Work PB5809)
                Check(Constructs.StopLiteralRemoved2002, "the STOP literal statement");
            // STOP RUN … WITH NORMAL/ERROR STATUS (Format 1) — a COBOL-2002 INTRODUCTION (14h.3), a disjoint
            // alternative from the STOP literal (Format 2) removal above; both fire from this one override.
            if (ctx.statusPhrase() is not null)
                Check(Constructs.StopRunStatus2002, "the STOP RUN … WITH NORMAL/ERROR STATUS phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>USAGE … WITH NO SIGN (ISO §2023:13.18.60.4 GR11) — a COBOL-2023 addition. Recognition-based on the
        /// parsed noSignPhrase (NO SIGN is a modifier on Usage.Packed, which exists at every edition, so it cannot
        /// be keyed on the resolved Usage enum). The binder separately rejects NO SIGN on a non-Packed usage (1565)
        /// and an 'S' picture (SR31, 1566); this arm owns only the below-2023 introduction gate.
        /// <para>The USAGE clause's float FORMAT phrases (endianness-phrase / encoding-phrase, ISO §2023:13.18.60.2
        /// general format) are a COBOL-2014 addition and gate from the SAME override — a disjoint alternative, the
        /// STOP-statement precedent. Recognition-based for the same reason: the phrase is a MODIFIER, and the
        /// grammar tolerates it after any usageKeyword (the binder narrows — COBOL1716/1717/1718), so the
        /// resolved Usage enum cannot key it. A below-2014 program that writes it on a standard float usage draws
        /// this gate AND the usage keyword's own (usage-float-binary32-2014 etc.): two distinct 2014 language
        /// elements were written, and Annex A.3 item 18 names the phrase separately from item 17's usages.</para></summary>
        public override object? VisitUsageClause(CobolParserCore.UsageClauseContext ctx)
        {
            if (ctx.noSignPhrase() is not null)
                Check(Constructs.UsagePackedNoSign2023, "USAGE PACKED-DECIMAL WITH NO SIGN");
            if (ctx.floatFormatPhrase().Length > 0)
                Check(Constructs.UsageFloatFormatPhrase2014,
                    "the USAGE clause's endianness-phrase / encoding-phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>CONTINUE AFTER arithmetic-expression SECONDS (ISO §2023:14.9.9) — the timed-pause phrase is a
        /// COBOL-2023 addition; plain CONTINUE is 1985-continuous. Recognition-based on the phrase's presence (the
        /// arithmeticExpression child ≡ the AFTER … SECONDS phrase); parse-arm so a below-edition occurrence names
        /// its edition even though the phrase would otherwise bind to a no-op (DEVLOG 724).</summary>
        public override object? VisitContinueStatement(CobolParserCore.ContinueStatementContext ctx)
        {
            if (ctx.arithmeticExpression() is not null)
                Check(Constructs.ContinueAfter2023, "the CONTINUE AFTER … SECONDS phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>WRITE … BEFORE AFTER ADVANCING … (ISO Annex §2023:E.3.3 item 2 — <i>"Both BEFORE and AFTER are
        /// allowed together in WRITE ADVANCING"</i>) — specifying BOTH words on one WRITE is a COBOL-2023 addition.
        /// Gate on the CO-OCCURRENCE OF THE TWO WORDS, not on ADVANCING itself — a single BEFORE or AFTER is
        /// edition-invariant. ⛔ This used to read <c>writeAdvancePhrase().Length == 2</c>, gating on a SECOND
        /// ADVANCING PHRASE that §2023:14.9.51.2 Format 1 never prints (kb/Work PB712): the phrase's choice indicators
        /// enclose the two WORDS and there is exactly one <c>ADVANCING</c> operand. Recognition-based (DEVLOG 724).</summary>
        public override object? VisitWriteBeforeAfter(CobolParserCore.WriteBeforeAfterContext ctx)
        {
            if (ctx.BEFORE() is not null && ctx.AFTER() is not null)
                Check(Constructs.WriteBeforeAndAfterAdvancing2023, "the combined WRITE BEFORE AFTER ADVANCING phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>PERFORM … UNTIL EXIT (ISO §2023:14.9.28.4 GR11) — the infinite-loop phrase is a COBOL-2023 addition
        /// (plain UNTIL condition is edition-invariant). Recognition-based on the EXIT alternative of the ONE
        /// <c>performUntilTarget</c> rule every UNTIL of a PERFORM shares (the until-phrase's, and the superset EXIT
        /// after a varying-phrase or AFTER level that §2023:14.9.28.3 SR8 refuses at bind — kb/Work PB434), so a
        /// below-2023 occurrence names its edition in every position. Parse-arm, so it reports even though the
        /// statement drops to a bound control node.</summary>
        public override object? VisitPerformUntilTarget(CobolParserCore.PerformUntilTargetContext ctx)
        {
            if (ctx.EXIT() is not null)
                Check(Constructs.PerformUntilExit2023, "the PERFORM UNTIL EXIT phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>A PERFORM varying-phrase whose BY phrase is OMITTED — ISO §2023:14.9.28.4 GR12, "For any BY phrase that is
        /// omitted, the augment value is 1" — is a post-1985 form (perform-varying-by-omitted-2002; VCR row 7.42, kb/Work
        /// PB2282): §2002:14.8.27.3 GR9 states the same rule, and COBOL-85's VARYING and AFTER phrases each write BY
        /// (§1985:VI.6.21.4 GR10d augments by "literal-2 or the value of the data item referenced by identifier-4"; the
        /// edge is quoted, kb/Work PB3965). The VARYING phrase and each AFTER phrase
        /// is its own BY site, so each is reported where it is written.</summary>
        public override object? VisitPerformVarying(CobolParserCore.PerformVaryingContext ctx)
        {
            if (ctx.BY() is null)
            {
                using var _ = Sink.At(ctx);
                Check(Constructs.PerformVaryingByOmitted2002, "a VARYING phrase with no BY phrase");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>An AFTER phrase of a PERFORM varying-phrase with its BY phrase omitted — the twin site of
        /// <see cref="VisitPerformVarying"/> (§2023:14.9.28.4 GR12; perform-varying-by-omitted-2002, kb/Work PB2282).</summary>
        public override object? VisitPerformVaryingAfter(CobolParserCore.PerformVaryingAfterContext ctx)
        {
            if (ctx.BY() is null)
            {
                using var _ = Sink.At(ctx);
                Check(Constructs.PerformVaryingByOmitted2002, "an AFTER phrase with no BY phrase");
            }
            // ISO/IEC 1989:2002 Annex F.2 item 91: "The AFTER phrase is allowed in an inline PERFORM" — a COBOL-85
            // inline PERFORM varied one identifier (inline-perform-after-2002; kb/Work PB4305). An inline PERFORM's
            // options hang under its performInlineHead; an out-of-line PERFORM's under the statement itself.
            for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null and not CobolParserCore.PerformStatementContext; a = a.Parent)
                if (a is CobolParserCore.PerformInlineHeadContext)
                {
                    using var _ = Sink.At(ctx);
                    Check(Constructs.InlinePerformAfter2002, "an AFTER phrase in an inline PERFORM");
                    break;
                }
            return base.VisitChildren(ctx);
        }

        // ── The ISO/IEC 1989:2002 Annex F.2 relaxations of COBOL-85 restrictions (kb/Work PB4305; VCR row 7.47) ─────
        // The owner's decision of 2026-10-31 makes each F.2 "formerly" statement the rule for the 85 edge. The four
        // whose identity is a resolved fact (a CALL operand's level, a class condition's alphabet-name, a qualified
        // index-name) gate in the binder; the rest are syntax, recognised here.

        /// <summary>F.2 item 90: "A paragraph-name is not required at the beginning of the procedure division or a
        /// section" — at COBOL-85 the first sentence of the procedure division follows a paragraph-name.</summary>
        public override object? VisitProcedureDivision(CobolParserCore.ProcedureDivisionContext ctx)
        {
            GateLeadingSentences(ctx.sentence(), "the procedure division");
            return base.VisitChildren(ctx);
        }

        /// <summary>F.2 item 90's one test, asked of the procedure division and of each section
        /// (<see cref="VisitSectionDefinition"/>) and of each declarative section (<see cref="VisitDeclarativeSection"/>),
        /// which asks it of the sentences AFTER its USE statement: the USE statement itself is the section's first
        /// sentence at every edition (ISO §2023:14.2.1 Format 1, "use-statement.").</summary>
        private void GateLeadingSentences(CobolParserCore.SentenceContext[] sentences, string where)
        {
            if (sentences.Length == 0) return;
            using var _ = Sink.At(sentences[0]);
            Check(Constructs.ProcedureWithoutLeadingParagraph2002, $"a sentence before the first paragraph-name of {where}");
        }

        /// <summary>F.2 item 33: "The conditional phrases in the ACCEPT, ADD, CALL, COMPUTE, DELETE, DISPLAY, DIVIDE,
        /// MULTIPLY, READ, RECEIVE, REWRITE, START, STRING, SUBTRACT, UNSTRING, and WRITE statements may be specified in
        /// any order" (§2002:F.2; RETURN's twin is §2023:14.9.34.3 SR4). COBOL-85 writes them "in the sequence given in the
        /// general formats" (§1985:IV.2.1), the positive phrase before its NOT twin. Every statement's phrases are the
        /// ONE <c>conditionalPhrases</c> rule (kb/Work PB3830), so this one visit covers every owner, and the printed
        /// order is the owner's row in <see cref="ConditionalPhraseAssociation.Owners"/> (kb/Work PB5158).</summary>
        public override object? VisitConditionalPhrases(CobolParserCore.ConditionalPhrasesContext ctx)
        {
            if (ConditionalPhraseAssociation.OutOfPrintedOrder(ctx) is { } breach)
            {
                using var _ = Sink.At(breach.Phrase);
                Check(Constructs.ConditionalPhrasesAnyOrder2002,
                    $"the {breach.Statement} statement writes {breach.Kind.Words} after {breach.PrintedAfter.Words}, and "
                    + $"its COBOL-85 general format prints {breach.Kind.Words} first");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>F.2 item 61: "The GLOBAL clause may be specified in level 1 data description entries in the linkage
        /// section." The item's subject is the DATA DESCRIPTION entry, so the gate asks the clause's host: the one
        /// <c>globalClause</c> is also a constant entry's (kb/Work PB2724), and a constant entry is not one.</summary>
        public override object? VisitGlobalClause(CobolParserCore.GlobalClauseContext ctx)
        {
            if (ctx.Parent is CobolParserCore.DataDescriptionClauseContext && HasAncestor<CobolParserCore.LinkageSectionContext>(ctx))
                Check(Constructs.LinkageGlobal2002, "the GLOBAL clause in the linkage section");
            return base.VisitChildren(ctx);
        }

        /// <summary>F.2 item 75: "A figurative constant beginning with ALL may be specified as the TO literal in the
        /// INSPECT CONVERTING statement."</summary>
        public override object? VisitInspectConvertingPhrase(CobolParserCore.InspectConvertingPhraseContext ctx)
        {
            if (ctx.sendingOperand() is [_, var to, ..] && to.Start.Type == CobolLexer.ALL)
            {
                using var _ = Sink.At(to);
                Check(Constructs.InspectConvertingToAll2002, $"the INSPECT CONVERTING operand TO {WrittenSource.Of(to)}");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>F.2 item 112: "A RELATIVE KEY clause may be specified by itself in a file control entry. Previously,
        /// RELATIVE KEY was required to be specified as a phrase of the ACCESS MODE clause" — so at COBOL-85 it follows
        /// the ACCESS MODE clause directly.</summary>
        public override object? VisitRelativeKeyClause(CobolParserCore.RelativeKeyClauseContext ctx)
        {
            if (ctx.Parent is CobolParserCore.FileControlClausesContext clause
                && clause.Parent is CobolParserCore.FileControlClauseGroupContext entry)
            {
                var clauses = entry.fileControlClauses();
                int at = Array.IndexOf(clauses, clause);
                if (at <= 0 || clauses[at - 1].accessModeClause() is null)
                    Check(Constructs.RelativeKeyClauseAlone2002, "a RELATIVE KEY clause that is not a phrase of the ACCESS MODE clause");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>F.2 item 133: "An arithmetic expression may now be used as a subscript, not just the forms
        /// data-name + integer and data-name - integer." A COBOL-85 subscript is an integer, or a data-name or
        /// index-name optionally followed by + or - and an integer; any other expression is the 2002 form. Only a
        /// data reference's own subscripts are asked: a function's argument list is the same rule's node.
        /// <para>⛔ THE 1985 FORMS ARE ASKED WHOLE (kb/Work PB5074), not by shape alone: integer-1 is an integer that
        /// "may be signed and, if signed, it must be positive" (§1985:IV.4.3.8.2.3 SR6), and integer-2 and integer-3
        /// take §1985:III.2's default, "neither signed nor zero". So <c>ELEM (1.5)</c>, <c>ELEM (-1)</c> and
        /// <c>ELEM (I + 0)</c> are no 1985 subscript: each is an arithmetic expression, the 2002 form. SR5's other
        /// half, a data-name-2 that is "a numeric elementary item representing an integer", needs the item's
        /// description and is asked by the binder (<c>SubscriptBinder.ScreenCobol85SubscriptDataNames</c>); both ask <see cref="Cobol85OperandForms"/>.</para>
        /// <para>A paren the declarations gave to the next item of its list (<c>SubscriptPartOwnership.GiveToNextItem</c>, kb/Work PB5781) is no
        /// subscript list of the reference it follows: in <c>FUNCTION MIN (A (- B))</c> with A no table it is the second
        /// argument, legal at COBOL-85 (§1985:VI.6.2.3 SR4), so it is not asked the subscript forms.</para></summary>
        public override object? VisitSubscriptPart(CobolParserCore.SubscriptPartContext ctx)
        {
            if (ctx.Parent is CobolParserCore.DataReferenceSuffixContext or CobolParserCore.QualificationContext
                && !ctx.IsGivenToNextItem() && ctx.subscriptList() is { } list)
                foreach (var item in list.subscriptItem())
                    if (!Cobol85OperandForms.IsSubscript(item))
                    {
                        using var _ = Sink.At(item);
                        Check(Constructs.SubscriptArithmeticExpression2002, $"the arithmetic-expression subscript {WrittenSource.Of(item)}");
                    }
            return base.VisitChildren(ctx);
        }

        /// <summary>F.2 item 139: "The sending operand [of UNSTRING] may be reference modified." §1985:VI.6.27.3 SR7,
        /// "Identifier-1 must not be reference modified", is a property of the OPERAND, so it is asked of every
        /// alternative of <c>strUnstrSender</c>: a data-name, and a function-identifier (§1985:IV.4.3.8.3.3 SR2 lets an
        /// alphanumeric function be reference-modified) or an inline method invocation whose result carries a
        /// reference modifier (kb/Work PB5194: the function form compiled at --std 85).</summary>
        public override object? VisitUnstringStatement(CobolParserCore.UnstringStatementContext ctx)
        {
            if (ctx.strUnstrSender() is { } sender && IsReferenceModified(sender))
            {
                using var _ = Sink.At(sender);
                Check(Constructs.UnstringSenderReferenceModified2002, "a reference-modified UNSTRING sending operand");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>An empty argument list after a function name (kb/Work PB5163): §1985:IV.4.3.8.3.2 writes the parentheses
        /// only around a braced <c>{ argument-1 } ...</c>, and §1985:IV.2.1.4 says "one of the options contained within the
        /// braces must be either explicitly specified or implicitly selected"; ISO/IEC 1989:2002 8.4.2.2.1 brackets the
        /// argument inside them (its 8.4.2.2.2 SR4 NOTE writes <c>FUNCTION RANDOM ()</c>). Recognition-based, so a function
        /// the bind refuses is gated too; the keyword-omitted forms need a REPOSITORY entry, itself a 2002 introduction.</summary>
        public override object? VisitFunctionCall(CobolParserCore.FunctionCallContext ctx)
        {
            if (ctx.FNARG_LPAREN() is { } open && ctx.functionArgList() is null)
            {
                using var _ = Sink.At(open.Symbol);
                Check(Constructs.FunctionEmptyArgumentList2002, "an empty function argument list '( )'");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>Whether an UNSTRING sending operand, whichever alternative it is, is written with a reference
        /// modifier. A <c>refModPart</c> of a function call or an inline invocation is always the result's reference
        /// modifier (an argument list is a <c>subscriptPart</c>; <c>IntrinsicBinder.FinishIntrinsic</c>).</summary>
        private static bool IsReferenceModified(CobolParserCore.StrUnstrSenderContext sender) =>
            sender.dataReference() is { } data ? ReferenceResolver.ReadWritten(data).IsReferenceModified
            : sender.functionCall() is { } call ? call.refModPart().Length > 0
            : sender.inlineMethodInvocation() is { } invocation && invocation.refModPart().Length > 0;

        /// <summary>SEARCH and SEARCH ALL identifier-1 written with a subscript (kb/Work PB4577, PB4609). ISO §2023:14.9.37.3 SR2 and SR3
        /// permit the enclosing tables' subscripts; the 2002 text, the 2009 committee draft and the 2014 FCD 1.0 say
        /// "Identifier-1 shall not be subscripted or reference modified", so a subscript on identifier-1 is a COBOL-2023 permission
        /// (<see cref="Constructs.SearchIdentifier1EnclosingSubscript2023"/>). Recognition-based: whether a subscript is an
        /// enclosing table's or the searched level's (which COBOL2075 refuses at every edition) is the table's resolved arity,
        /// but below 2023 neither is legal, and the gate must survive a table the bind cannot resolve (kb/Work PB353). Both
        /// formats print the same operand, so both visitors ask the one body.</summary>
        public override object? VisitSearchStatement(CobolParserCore.SearchStatementContext ctx)
        {
            GateSearchIdentifier1("SEARCH", ctx.dataReference());
            return base.VisitChildren(ctx);
        }

        public override object? VisitSearchAllStatement(CobolParserCore.SearchAllStatementContext ctx)
        {
            GateSearchIdentifier1("SEARCH ALL", ctx.dataReference());
            return base.VisitChildren(ctx);
        }

        private void GateSearchIdentifier1(string verb, CobolParserCore.DataReferenceContext identifier1)
        {
            if (!identifier1.dataReferenceSuffix().Any(s => s.subscriptPart() is not null || s.qualification()?.subscriptPart().Length > 0)) return;
            using var _ = Sink.At(identifier1);
            Check(Constructs.SearchIdentifier1EnclosingSubscript2023, $"{verb} {WrittenSource.Of(identifier1)}: identifier-1 is subscripted");
        }

        private static bool HasAncestor<T>(Antlr4.Runtime.RuleContext ctx) where T : Antlr4.Runtime.RuleContext
        {
            for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
                if (a is T) return true;
            return false;
        }

        /// <summary>The Format-3 (exception-checking) PERFORM (ISO §2023:14.9.28.2 Format 3) — a COBOL-2023 addition.
        /// Recognition-based on any WHEN / WHEN OTHER / WHEN COMMON / FINALLY phrase or a [WITH] LOCATION head (the
        /// same discriminator the binder uses); disjoint from the UNTIL EXIT gate above. Parse-arm so a below-2023
        /// occurrence names its edition even though it binds to a BoundExceptionPerform.</summary>
        public override object? VisitPerformStatement(CobolParserCore.PerformStatementContext ctx)
        {
            // The ONE Format-3 discriminator, shared with the binder (PerformFormat.IsFormat3), so the
            // COBOL0900 gate here and the COBOL0899 staged-reject there cannot drift apart.
            if (PerformFormat.IsFormat3(ctx))
                Check(Constructs.PerformExceptionChecking2023, "the Format-3 (exception-checking) PERFORM");
            return base.VisitChildren(ctx);
        }

        /// <summary>OPEN … REVERSED — obsolete '85 tape phrase deleted 2002 (P2.6; NO REWIND stays — it survives
        /// into 2023 §2023:14.9.26).</summary>
        public override object? VisitOpenFileSpec(CobolParserCore.OpenFileSpecContext ctx)
        {
            if (ctx.REVERSED() is not null)
                Check(Constructs.OpenReversedRemoved2002, "the OPEN REVERSED phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>CLOSE … WITH LOCK — REMOVED 2014→2023 (Annex E deletion; VCR row 7; P2.6).</summary>
        public override object? VisitCloseOption(CobolParserCore.CloseOptionContext ctx)
        {
            if (ctx.LOCK() is not null)
                Check(Constructs.CloseWithLockRemoved2023, "the CLOSE WITH LOCK phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>EXIT METHOD / EXIT FUNCTION — introduced 2002 (0900 below), REMOVED 2023 (Annex E; VCR rows
        /// 5/6) — the dual-obligation window rows; EXIT PROGRAM — ARCHAIC in 2023 (0903 warning; VCR 89).</summary>
        public override object? VisitExitStatement(CobolParserCore.ExitStatementContext ctx)
        {
            if (ctx.methodKeyword() is not null)
                Check(Constructs.ExitMethodWindow, "the EXIT METHOD statement");
            else if (ctx.FUNCTION() is not null)
                Check(Constructs.ExitFunctionWindow, "the EXIT FUNCTION statement");
            else if (ctx.PROGRAM() is not null)
            {
                Check(Constructs.ExitProgramArchaic2023, "the EXIT PROGRAM statement");
                // ISO/IEC 1989:2002 Annex F.2 item 50: "EXIT PROGRAM is allowed to appear as other than the last
                // statement in a consecutive sequence of imperative statements" (exit-program-not-last-2002; kb/Work
                // PB4305). §1985:X.5.4.3 SR1 asks that EXIT PROGRAM be the last statement of a consecutive sequence of
                // IMPERATIVE statements, so a conditional statement after it (an IF without END-IF, READ ... AT END)
                // ends the imperative run and is no violation: the one predicate the GO TO rule asks (kb/Work PB2610,
                // PB5272).
                if (ctx.Parent is CobolParserCore.StatementContext stmt && !StatementPosition.Of(stmt).EndsImperativeRun)
                    Check(Constructs.ExitProgramNotLast2002, "an EXIT PROGRAM statement that another statement of its sequence follows");
            }
            else if (ctx.SECTION() is not null)   // §2023:14.9.14 Format 4 — a COBOL-2002 structured-exit introduction
                Check(Constructs.ExitSection2002, "the EXIT SECTION statement");
            else if (ctx.PARAGRAPH() is not null)   // §2023:14.9.14.2 Format 4 — the COBOL-2002 EXIT PARAGRAPH twin of EXIT SECTION
                Check(Constructs.ExitParagraph2002, "the EXIT PARAGRAPH statement");
            else if (ctx.PERFORM() is not null)     // §2023:14.9.14.2 Format 3 — EXIT PERFORM [CYCLE], a COBOL-2002 structured exit
                Check(Constructs.ExitPerform2002, "the EXIT PERFORM statement");
            return base.VisitChildren(ctx);
        }

        /// <summary>⛔ §1985:VI.6.16.3 SR3 — "If the END-IF phrase is specified, the NEXT SENTENCE phrase must not be specified"
        /// (kb/Work PB5798; COBOL7486, COBOL-85 only: §2002:14.8.18, §2014:14.9.18 and §2023:14.9.19 print no such rule). The NEXT
        /// SENTENCE phrase of THIS IF is a statement of one of its two arms; a nested IF's phrase is that IF's own.</summary>
        public override object? VisitIfStatement(CobolParserCore.IfStatementContext ctx)
        {
            if (_p._edition.Year < 2002 && ctx.END_IF() is not null)
                foreach (var block in ctx.statementBlock())
                    foreach (var s in block.statement())
                        if (s.nextSentenceStatement() is { } next)
                        {
                            using var _ = Sink.At(next);
                            _p._sink.Report(new EditionDiagnostic(DiagnosticCatalog.NextSentenceWithEndIf.Code, EditionSeverity.Error,
                                DiagnosticCatalog.NextSentenceWithEndIf.Id,
                                "an IF statement with the END-IF phrase has the NEXT SENTENCE phrase — §1985:VI.6.16.3 SR3: \"If the "
                                + "END-IF phrase is specified, the NEXT SENTENCE phrase must not be specified.\"", "NEXT SENTENCE",
                                DiagnosticCatalog.NextSentenceWithEndIf.IsoSection));
                        }
            return base.VisitChildren(ctx);
        }

        /// <summary>NEXT SENTENCE — ARCHAIC from 2002 (§2002:G.1 item 3; 0903 warning; VCR 90; P2.6).</summary>
        public override object? VisitNextSentenceStatement(CobolParserCore.NextSentenceStatementContext ctx)
        {
            Check(Constructs.NextSentenceArchaic2002, "the NEXT SENTENCE phrase");
            return base.VisitChildren(ctx);
        }

        // ── The W3 notInGrammar 85-acceptance gates (VCR Table 7 rows 7.15–7.18; DEVLOG 599): four obsolete '85
        //    elements DELETED by ISO 2002 that formerly had no grammar at all. Each now parses unconditionally,
        //    binds inert at 85, and gates here. ──────────────────────────────────────────────────────────────

        /// <summary>RERUN (I-O-CONTROL) — the '85 checkpoint hint, deleted 2002. At 85 the integer-1 RECORDS form writes its
        /// rerun information (kb/Work PB5198) and the other forms have no effect.</summary>
        public override object? VisitRerunClause(CobolParserCore.RerunClauseContext ctx)
        {
            Check(Constructs.RerunRemoved2002, "the I-O-CONTROL RERUN clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>USE FOR DEBUGGING — the '85 debug facility's declarative, deleted 2002 with the whole
        /// facility. Sub-shape gate on the one useStatement rule (the STOP-literal pattern).</summary>
        public override object? VisitUseStatement(CobolParserCore.UseStatementContext ctx)
        {
            if (ctx.DEBUGGING() is not null)
                Check(Constructs.UseForDebuggingRemoved2002, "the USE FOR DEBUGGING declarative");
            // The EC-model declarative formats (Exec Step E — folded from the ProcedureTableBuilder inline
            // gates): F4 = USE AFTER {EXCEPTION OBJECT | EO} (§2023:14.9.49.2, the EC-OO selector); F3 = USE AFTER
            // {EXCEPTION CONDITION | EC} (§2023:14.9.49.2). Both are 2002 introductions, recognized from the
            // alternative's own tokens (DEVLOG 724 — recognition-based, never a bound-arm drop).
            if (ctx.OBJECT() is not null || ctx.EO() is not null)
                Check(Constructs.UseAfterExceptionObject2002, "USE AFTER EXCEPTION OBJECT (Format 4)");
            else if (ctx.CONDITION() is not null || ctx.EC() is not null)
                Check(Constructs.UseAfterExceptionCondition2002, "USE AFTER EXCEPTION CONDITION (Format 3)");
            // Format 1's two words that COBOL-85 underlines and ISO/IEC 1989:2002 does not (§1985:VII.4.6.2 prints
            // `USE AFTER STANDARD {EXCEPTION | ERROR} PROCEDURE ON`): PROCEDURE, which 2002 Annex F.2 item 141 names
            // ("The word PROCEDURE, previously required, is optional"; use-without-procedure-2002, kb/Work PB4305), and
            // AFTER, which F.2 does not name and the 2002 format prints optional (use-without-after-2002, kb/Work
            // PB4919). Both are asked of the one statement, so a USE that omits both names both.
            else if (ctx.useOnTarget() is not null)
            {
                if (ctx.AFTER() is null)
                    Check(Constructs.UseWithoutAfter2002, "a USE STANDARD EXCEPTION/ERROR statement without the word AFTER");
                if (ctx.PROCEDURE() is null)
                    Check(Constructs.UseWithoutProcedure2002, "a USE AFTER EXCEPTION/ERROR statement without the word PROCEDURE");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>A section-header segment-number — the '85 Segmentation module's priority number, deleted
        /// 2002. At 85, and under --permissive where the number keeps that meaning (<see cref="Segmentation.MeaningKept"/>), its
        /// range is checked here (<see cref="ScreenSegmentNumber"/>); the binder reads the number into the
        /// section (<see cref="Segmentation.ValueOf"/>) for the module's flow restrictions and the initial state of an
        /// independent segment (VCR row 7.18, kb/Work PB5084).</summary>
        public override object? VisitSectionDefinition(CobolParserCore.SectionDefinitionContext ctx)
        {
            if (ctx.integerLiteral() is not null)
                Check(Constructs.SegmentNumbersRemoved2002,
                    $"the segment-number on section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'");
            ScreenSegmentNumber(ctx.integerLiteral(), 0, 99, Constructs.SegmentNumbersRemoved2002,
                $"section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'",
                "§1985:XVI.3.2.3 SR1: \"The segment-number must be an integer ranging in value from 0 through 99.\"");
            GateLeadingSentences(ctx.sentence(), $"section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'");
            return base.VisitChildren(ctx);
        }

        /// <summary>The declarative-section twin of <see cref="VisitSectionDefinition"/> (one registry row, the
        /// site named per header). ALSO the '85 comment-treatment seam (row 7.17): without WITH DEBUGGING MODE,
        /// X3.23-1985 compiles a USE FOR DEBUGGING section as if it were comment lines — so the walk visits ONLY
        /// the USE statement (its ≥2002 0902 gate must still fire) and never the section body, keeping the §2023:8.9
        /// funnel off the unimplemented DEBUG-* register references inside (DB103M is the corpus witness).</summary>
        public override object? VisitDeclarativeSection(CobolParserCore.DeclarativeSectionContext ctx)
        {
            if (ctx.integerLiteral() is not null)
                Check(Constructs.SegmentNumbersRemoved2002,
                    $"the segment-number on declarative section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'");
            ScreenSegmentNumber(ctx.integerLiteral(), 0, 49, Constructs.SegmentNumbersRemoved2002,
                $"declarative section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'",
                "§1985:XVI.3.2.3 SR3: \"Sections in the declaratives must contain segment-numbers less than 50.\"");
            if (!_debuggingModeDeclared
                && ctx.sentence() is { Length: > 0 } sentences
                && sentences[0].statement() is { Length: 1 } first
                && first[0].useStatement() is { } use && use.DEBUGGING() is not null)
            {
                Visit(use);
                return null;
            }
            // The sentences after the USE statement are F.2 item 90's too (ISO §2023:14.2.1 Format 1 prints
            // "use-statement. [ sentence ] … [ paragraph-name-1. …]": branch review round 1, R1-2).
            if (ctx.sentence() is { Length: > 1 } declared)
                GateLeadingSentences(declared[1..], $"declarative section '{ProcedureNameShape.Head(ctx.sectionName().procedureName())}'");
            return base.VisitChildren(ctx);
        }

        // ── Step 14g.2: the data-description-clause introduction gates (BASED / TYPE / PROPERTY / TYPEDEF) ─────
        // COBOL-2002 introductions on a data-description entry, ALL parse-arm (recognition). None needs a resolved
        // fact — each is a single dataDescriptionClause alternative, so the parse node IS the identity — and a
        // bound-arm home would DROP the 0900 on a declaration-error path (the DEVLOG-724 flaw): DataItem.IsBased is
        // reset to false for a LINKAGE item (LinkageBinder.cs); DataItem.TypeRefName is nulled by ExpandTypes
        // the moment the clone is materialized; the PROPERTY identity is consumed entirely by the OO property binder;
        // and — the 14g.2-review correction (DEVLOG 734) — although DataItem.IsTypedef is init-only, the typedef
        // ITEM is discarded from ConformanceForest whenever RegisterTypeDecl rejects it (an unnamed/FILLER typedef, a
        // duplicate type-name) or it binds into a method's LocalRoots/LinkageRoots (off the forest), so a bound-arm
        // TYPEDEF gate silently dropped the 0900 on exactly those paths. Recognition fixes all four uniformly: the
        // parse node is always present, so each fires once per written clause with the former BindEntry site's exact
        // constructId + where-string (byte-identical). The InGatedDataEntry guard reproduces the binder's reach — it
        // fires only inside a non-66/88 dataDescriptionEntry (BindEntries intercepts level-66/88 BEFORE the clause
        // loop, and these four clauses never appear in a report/screen entry), so a clause mis-attached to a
        // condition/renames entry, where the 0900 would be spurious, is skipped.

        /// <summary>The BASED clause (ISO §2023:13.18.5) — a COBOL-2002 introduction (a storage template with an implicit
        /// data-address pointer). The level-01/77 placement SR stays in the binder; this arm only names the edition.</summary>
        public override object? VisitBasedClause(CobolParserCore.BasedClauseContext ctx)
        {
            if (InGatedDataEntry(ctx)) Check(Constructs.BasedClause2002, "the BASED clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The ALIGNED clause (ISO §2023:13.18.1) — a COBOL-2002 introduction (§2023:8.9 reserves ALIGNED from 2002;
        /// it aligns a bit group item or elementary bit data item on the first bit of the first available byte,
        /// §2023:13.18.1.4 GR1). Parse-arm (recognition) like the BASED / ANY LENGTH gates: <c>DataItem.IsAligned</c> is
        /// CLEARED by <c>CheckAlignedClauses</c> on a §2023:13.18.1.3 SR1 violation, so a bound-arm home would drop the
        /// 0900 on exactly the declaration-error paths. The SR1 subject rule stays bind-time (COBOL1942) and the
        /// GR1/GR2 layout effect lives at the ONE bit-layout site (kb/Work PB487).</summary>
        public override object? VisitAlignedClause(CobolParserCore.AlignedClauseContext ctx)
        {
            if (InGatedDataEntry(ctx)) Check(Constructs.AlignedClause2002, "the ALIGNED clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The GROUP-USAGE clause (ISO §2023:13.18.29) — a COBOL-2002 introduction (a bit group / national group,
        /// data-model design D20; kb/Work PB79). SR1–SR3 stay in the binder (COBOL1653 + the shared §2023:13.18.60.4 GR1
        /// leaf conformance); this arm only names the edition.</summary>
        public override object? VisitGroupUsageClause(CobolParserCore.GroupUsageClauseContext ctx)
        {
            if (InGatedDataEntry(ctx)) Check(Constructs.GroupUsageClause2002, "the GROUP-USAGE clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The ANY LENGTH clause (ISO §2023:13.18.2) — a COBOL-2002 introduction (a LINKAGE item whose length
        /// tracks the corresponding argument at runtime, GR1). Parse-arm (recognition) like the BASED gate:
        /// <c>DataItem.IsAnyLength</c> is cleared by the binder on every SR1/SR2/SR3/SR4 shape violation, so a
        /// bound-arm home would drop the 0900 on exactly the declaration-error paths. The §2023:13.18.2 placement SRs
        /// stay bind-time (DataBinder.BindEntry + the unit/method sweeps).</summary>
        public override object? VisitAnyLengthClause(CobolParserCore.AnyLengthClauseContext ctx)
        {
            if (InGatedDataEntry(ctx)) Check(Constructs.AnyLengthClause2002, "the ANY LENGTH clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The DYNAMIC LENGTH clause (ISO §2023:8.5.1.10 / §2023:13.18.19) — a COBOL-2014 introduction (a
        /// variable-length, minimum-length-zero PIC X/N elementary string). Parse-arm (recognition) like the ANY
        /// LENGTH gate: <c>DataItem.IsDynamicLength</c> is cleared by the binder on every SR1/SR18 shape violation,
        /// so a bound-arm home would drop the 0900 on exactly the declaration-error paths. The §2023:13.18.19.3 /
        /// §2023:13.16.3 SR18 shape SRs stay bind-time (DataBinder.BindEntry, COBOL1561/1563/2258).</summary>
        public override object? VisitDynamicLengthClause(CobolParserCore.DynamicLengthClauseContext ctx)
        {
            if (InGatedDataEntry(ctx)) Check(Constructs.DynamicLengthItem2014, "the DYNAMIC LENGTH clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The PICTURE EDITING phrase (ISO §2023:13.18.40.2 Format 1) — a COBOL-2023 introduction (user-defined
        /// picture editing via the new reserved word EDITING; Annex E.3.3 item 19). Recognition-based on the presence
        /// of an <c>editingPhrase</c> under the picture clause: the phrase is a purely syntactic 2023 marker wherever
        /// it appears, and <c>PictureAnalyzer</c> RECOVERS the item on the render-staged (sign-control / multi-char /
        /// floating) forms, so a bound-arm gate would drop the 0900 on those paths. NOT <c>InGatedDataEntry</c>-guarded —
        /// unlike BASED/ANY LENGTH, a PICTURE clause legally carries EDITING in the report section too. Fires once per
        /// editing-bearing PICTURE clause; the §2023:13.18.40.3 SR8–SR25 shape rules stay bind-time (PictureAnalyzer,
        /// COBOL1591–1602).</summary>
        public override object? VisitPictureClause(CobolParserCore.PictureClauseContext ctx)
        {
            if (ctx.editingPhrase().Length > 0) Check(Constructs.PictureEditing2023, "the PICTURE EDITING phrase");
            // PICTURE format 2 (the LOCALE phrase, §2023:13.18.40.2) — a COBOL-2002 introduction with the locale
            // facility (A.4.9 item 8; kb/Work PB64 T6). Recognition-based here in the PARSE arm because the
            // binder recovers/clears on every SR32–SR37 violation, so a bound-arm gate would drop the 0900 on
            // exactly those paths. NOT also in PicInfo.ConstructId — the two arms are disjoint by the class
            // contract and a double gate doubles the diagnostic.
            if (ctx.pictureLocalePhrase() is not null) Check(Constructs.PictureLocaleFormat22002, "the PICTURE LOCALE phrase (format 2)");
            return base.VisitChildren(ctx);
        }

        /// <summary>The Format 2 (table) VALUE clause (ISO §2023:13.18.40 → §2023:13.18.63.2) — a COBOL-2002 introduction
        /// (literals keyed to OCCURS occurrences by a mandatory FROM (subscript) phrase). Recognition-based on the
        /// presence of a <c>valueClauseTablePhrase</c>: the binder DROPS the table spec on every §2023:13.18.63.3 SR
        /// violation (no OCCURS, bad subscript, …), so a bound-arm gate would lose the 0900 on those paths — the
        /// TYPEDEF/ANY LENGTH drop-proof lesson. Fires once per written table VALUE; the SR16–SR23 shape rules stay
        /// bind-time (DataBinder, COBOL1585–1590).</summary>
        public override object? VisitValueClause(CobolParserCore.ValueClauseContext ctx)
        {
            if (ctx.valueClauseTablePhrase().Length > 0) Check(Constructs.ValueTableFormat2002, "the Format 2 (table) VALUE clause");
            // A report entry's VALUE clause is `VALUE IS literal-1` at COBOL-85 (§1985:XIII.3.22.2); ISO/IEC 1989:2002
            // 13.16.61.1 Format 4 adds the VALUES spelling (kb/Work PB5242, report-value-forms-2002). Its more-than-one
            // literal form needs a repeating entry (COBOL2012), each of which is already a 2002 form.
            if (ctx.VALUES() is { } values && InReportGroupEntry(ctx))
            {
                using var _ = Sink.At(values.Symbol);
                Check(Constructs.ReportValueForms2002, "the VALUES spelling of the VALUE clause (report group description)");
            }
            // ISO/IEC 1989:2002 Annex F.2 item 145: the data-item and table formats of the VALUE clause "may be specified
            // in data descriptions in the linkage section and in the file section and for items described with the
            // EXTERNAL clause" (value-clause-linkage-file-external-2002; kb/Work PB4305). A condition-name entry's
            // VALUE (level 88) is another format, outside InGatedDataEntry.
            if (InGatedDataEntry(ctx))
            {
                string? where = HasAncestor<CobolParserCore.LinkageSectionContext>(ctx) ? "the linkage section"
                    : HasAncestor<CobolParserCore.FileSectionContext>(ctx) ? "the file section"
                    : _inExternalRecord ? "an EXTERNAL data item" : null;
                if (where is not null)
                    Check(Constructs.ValueClauseLinkageFileExternal2002, $"a VALUE clause in {where}");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>The Format 3 <c>[ WHEN SET TO FALSE IS literal-4 ]</c> phrase (ISO §2023:13.18.63.2 format 3) — a
        /// COBOL-2002 introduction, with the <c>SET … TO FALSE</c> arm it exists to feed (§2023:14.9.39.4 GR7 /
        /// §2023:13.18.63.4 GR20). Recognition-based on the dedicated <c>valueClauseFalsePhrase</c> node for the same
        /// drop-proof reason as the table format above: the binder abandons literal-4 on a §2023:13.18.63.3 SR2/SR4/SR5
        /// category violation and on a non-literal operand, so a bound-arm gate would lose the 0900 on exactly
        /// the paths that already went wrong. kb/Work PB555.
        /// <para>The edge is QUOTED (kb/Work PB3965): COBOL-85's condition-name VALUE clause is Format 2 with no FALSE
        /// phrase (§1985:VI.5.15.5 GR2), §2002:13.16.61.3 GR17 places "the value of literal-4 from the FALSE phrase" in the
        /// conditional variable, and §2002:F.2 item 144 states the change ("The WHEN SET TO FALSE phrase allows
        /// specification of a FALSE condition value").</para></summary>
        public override object? VisitValueClauseFalsePhrase(CobolParserCore.ValueClauseFalsePhraseContext ctx)
        {
            Check(Constructs.ValueFalsePhrase2002, "the VALUE clause's WHEN SET TO FALSE phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary><c>SET condition-name+ TO FALSE</c> (ISO §2023:14.9.39 Format 4's FALSE arm) — a COBOL-2002
        /// introduction on the same derived authority as its VALUE-clause half; COBOL-85's Format 4 carries the
        /// TRUE arm only, which is why the gate keys on the FALSE_ token and not on the statement. Recognition-
        /// based so it survives the §2023:14.9.39.3 SR7 refusal (COBOL2049) the binder may raise on the same
        /// statement.</summary>
        public override object? VisitSetBooleanStatement(CobolParserCore.SetBooleanStatementContext ctx)
        {
            // ⛔ THE TOKEN IS ON THE PHRASE, AND A STATEMENT MAY CARRY SEVERAL (kb/Work PB450): §2023:14.9.39.2
            // Format 4's outer `…` repeats the whole `{ condition-name-1 } … TO { TRUE | FALSE }` unit, so
            // `SET A TO TRUE B TO FALSE` writes ONE FALSE arm inside the second group. Asking the statement
            // node for FALSE_ after the phrase rule landed would have found none and let the COBOL-2002
            // introduction through unmeasured at --std 85.
            var phrases = ctx.setConditionPhrase();
            if (phrases.Any(p => p.FALSE_() is not null))
                Check(Constructs.SetConditionFalse2002, "SET condition-name TO FALSE");
            // The outer `…` itself is the 2002 addition: COBOL-85's Format 4 is `SET {condition-name-1}… TO TRUE` with no
            // ellipsis on the unit (§1985:VI.6.23.2), so a second phrase is the repetition 2002 introduced (kb/Work
            // PB4919). Reported once per statement, however many phrases follow the first.
            if (phrases.Length > 1)
                Check(Constructs.SetConditionRepeated2002, "a second condition-name TO TRUE phrase in one SET statement");
            return base.VisitChildren(ctx);
        }

        /// <summary>The TYPE [TO] type-name clause (ISO §2023:13.18.57 Format 1; the TYPEDEF family, §2023:13.18.58; D17) — a
        /// COBOL-2002 introduction. Fires once per written <c>TYPE</c> occurrence: the ExpandTypes clones are DataItem objects, not parse
        /// nodes, so a TYPEDEF referenced N times yields exactly N typeClause nodes (matching the former per-entry
        /// binder Check). The §2023:13.18.57.3 placement SRs stay bind-time.</summary>
        public override object? VisitTypeClause(CobolParserCore.TypeClauseContext ctx)
        {
            if (InGatedDataEntry(ctx)) Check(Constructs.TypeClause2002, "the TYPE clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The PROPERTY clause (ISO §2023:13.18.42, OO) — a COBOL-2002 introduction. The OO property SEMANTICS
        /// are bound independently in <c>OoDataBinder.BindPropertyClauses</c> (which reads the propertyClause node
        /// directly), so the storage-clause loop no longer touches it; this arm only gates the edition.</summary>
        public override object? VisitPropertyClause(CobolParserCore.PropertyClauseContext ctx)
        {
            if (InGatedDataEntry(ctx)) Check(Constructs.PropertyClause2002, "the PROPERTY clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>A constant entry (ISO §2023:13.10 — <c>01 name CONSTANT …</c>) — a COBOL-2002 introduction.
        /// Recognition-based on the dedicated <c>constantEntryBody</c> alternative: the binder folds the entry
        /// into the compile-time constant table and produces NO DataItem (a bound-arm gate would have no node
        /// to key on), and a §2023:13.10 SR violation abandons the fold — so recognition is the drop-proof home
        /// (the TYPEDEF lesson). Fires once per written entry; the §2023:13.10 SRs stay bind-time
        /// (ConstantEntryBinder.cs, COBOL1547).</summary>
        public override object? VisitConstantEntryBody(CobolParserCore.ConstantEntryBodyContext ctx)
        {
            // The body has two hosts: a data description entry (through its body rule) and a report-section
            // constant entry (§2023:13.8.2, kb/Work PB1226) — the same entry, spelled under its own rule.
            CobolParserCore.DataNameContext? nameCtx = ctx.Parent switch
            {
                CobolParserCore.DataDescriptionBodyContext { Parent: CobolParserCore.DataDescriptionEntryContext e } => e.dataName(),
                CobolParserCore.ConstantEntryContext c => c.dataName(),
                _ => null,
            };
            string name = nameCtx?.GetText() ?? "?";
            Check(Constructs.ConstantEntry2002, $"the constant entry '{name}' (01 … CONSTANT)");
            return base.VisitChildren(ctx);
        }

        /// <summary>The CONSTANT RECORD clause (ISO §2023:13.18.15) — a COBOL-2014 introduction (a structured
        /// constant). Recognition-based like the BASED/ANY LENGTH gates: <c>DataItem.IsConstantRecord</c> is
        /// cleared by the binder on every §2023:13.16.3 SR3/SR6/SR13 shape violation, so a bound-arm home would drop
        /// the 0900 on exactly the declaration-error paths. The placement SRs stay bind-time (COBOL1549).</summary>
        public override object? VisitConstantRecordClause(CobolParserCore.ConstantRecordClauseContext ctx)
        {
            if (InGatedDataEntry(ctx)) Check(Constructs.ConstantRecord2014, "the CONSTANT RECORD clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The SAME AS clause (ISO §2023:13.18.49; P10 Step 16) — a COBOL-2002 introduction (the
        /// TYPEDEF-family data-description edge). Recognition-based (the typedefClause pattern): the subject's
        /// SameAs is nulled by ExpandSameAs during bind — and cleared entirely on a §2023:13.16.3 SR12
        /// composition violation — so a bound-arm gate would drop the 0900 on exactly those paths. One Check
        /// per written SAME AS clause.</summary>
        public override object? VisitSameAsClause(CobolParserCore.SameAsClauseContext ctx)
        {
            if (InGatedDataEntry(ctx)) Check(Constructs.SameAsClause2002, "the SAME AS clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The TYPEDEF [STRONG] clause (ISO §2023:13.18.58; D17) — a COBOL-2002 introduction (a type DECLARATION).
        /// Recognition-based (the 14g.2-review correction, DEVLOG 734), NOT bound-arm: the typedef ITEM is dropped
        /// from ConformanceForest whenever RegisterTypeDecl rejects it (unnamed/FILLER, duplicate type-name) or it
        /// binds into method LocalRoots/LinkageRoots, so a bound-arm gate lost the 0900 on those declaration-error
        /// paths. The parse node is always present — one Check per written TYPEDEF, matching the former binder site.</summary>
        public override object? VisitTypedefClause(CobolParserCore.TypedefClauseContext ctx)
        {
            if (InGatedDataEntry(ctx)) Check(Constructs.TypedefDef2002, "the TYPEDEF clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>An EXTERNAL type declaration (ISO §2023:13.18.22.3 SR1 "in level 1 type declarations"; §2023:13.18.58.3 SR3) —
        /// a COBOL-2023 introduction, strong or weak alike (kb/Work PB5710). §2002:13.14.2 SR5 and §2014:13.16.2 SR5 both read
        /// "The EXTERNAL clause shall not be specified in the same data description entry as the REDEFINES, TYPEDEF, or BASED
        /// clause", so EXTERNAL and TYPEDEF in one entry is refused below 2023, whether or not the TYPEDEF is STRONG; 2023's
        /// §2023:13.16.3 SR5 drops TYPEDEF from that list and §2023:13.18.22.3 SR1 admits the type declaration. The strong
        /// form is additionally a 2023 novelty by Annex E.3.3 item 20 (E.2 item 10: "previously external items could not be
        /// strongly typed"), but the weak form was never valid in 2002 (the former reading took the 2023 sentence of
        /// §2023:13.18.58.3 SR3 for a 2002 rule). Gate on the CO-OCCURRENCE of the EXTERNAL clause with a TYPEDEF clause on
        /// ONE dataDescriptionEntry. Recognition-based, keyed on the externalClause node (the TYPEDEF/DEVLOG-734 drop-proof
        /// lesson: a bound-arm gate would lose the 0900 whenever RegisterTypeDecl rejects the typedef). Fires once per
        /// written external type declaration.</summary>
        public override object? VisitExternalClause(CobolParserCore.ExternalClauseContext ctx)
        {
            if (InGatedDataEntry(ctx) && EntryHasTypedef(ctx))
                Check(Constructs.ExternalTypeDeclaration2023, "an EXTERNAL type declaration");
            return base.VisitChildren(ctx);
        }

        /// <summary>Whether the dataDescriptionEntry enclosing <paramref name="ctx"/> also carries a <c>TYPEDEF</c> clause
        /// (STRONG or not) — i.e. <paramref name="ctx"/> (an externalClause) sits on a type DECLARATION, not a plain
        /// external data item. externalClause and typedefClause are both <c>dataDescriptionClause</c> alternatives under the
        /// entry's <c>dataDescriptionClauses</c> list, so the sibling scan is over that list.</summary>
        private static bool EntryHasTypedef(Antlr4.Runtime.RuleContext ctx) =>
            EntryHasClause(ctx, c => c.typedefClause() is not null);

        /// <summary>Whether the data description entry being walked is part of the description or redefinition of an
        /// external data record (F.2 item 145's third subject). ⛔ THE RECORD, NOT THE ENTRY (kb/Work PB5072):
        /// §1985:VI.5.15.3 SR4 reads "The VALUE clause must not be specified in any entry which is part of the
        /// description or redefinition of an external data record", and §1985:X.4.5.3 SR3 "in any data description entry
        /// that includes, or is subordinate to an entry that includes, the EXTERNAL clause". EXTERNAL is written on a
        /// record description entry, the record's level-01 entry (§1985:X.4.5.3 SR1, SR2), so asking the VALUE clause's
        /// own entry let every subordinate entry through. The entries of a section are one flat list walked in order, so
        /// the record is the nearest level-01 or level-77 entry at or before this one: <see cref="VisitDataDescriptionEntry"/>
        /// decides it once per record and a VALUE clause reads the answer in O(1). (A backward scan of the section per
        /// VALUE clause made the gate quadratic in the section's size at every edition; review finding R1-4.)</summary>
        private bool _inExternalRecord;
        /// <summary>The section whose level-01 records <see cref="_level01External"/> describes.</summary>
        private Antlr4.Runtime.RuleContext? _recordSection;
        /// <summary>For each level-01 record name seen so far in <see cref="_recordSection"/>, whether its nearest
        /// description is external: a level-01 REDEFINES names a record of its own section, and that record decides
        /// (§1985:VI.5.15.3 SR4's "redefinition").</summary>
        private readonly Dictionary<CobolName, bool> _level01External = [];

        public override object? VisitDataDescriptionEntry(CobolParserCore.DataDescriptionEntryContext ctx)
        {
            if (!ReferenceEquals(ctx.Parent, _recordSection))
            {
                // A new section: no record of it is open yet, and its REDEFINES targets are its own records.
                _recordSection = ctx.Parent;
                _level01External.Clear();
                _inExternalRecord = false;
            }
            if (LevelOf(ctx) is int level and (1 or 77))
            {
                _inExternalRecord = HasClause(ctx, c => c.externalClause() is not null)
                    || (level == 1
                        && ctx.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause()
                            ?.Select(c => c.redefinesClause()).FirstOrDefault(r => r is not null)
                            ?.dataReference().cobolWord() is { } redefined
                        && NameKeys.WordOf(redefined) is { } redefinedKey
                        && _level01External.TryGetValue(redefinedKey, out bool external) && external);
                if (level == 1 && ctx.dataName() is { } dataName && NameKeys.WordOf(dataName) is { } name)
                    _level01External[name] = HasClause(ctx, c => c.externalClause() is not null);
            }
            return base.VisitDataDescriptionEntry(ctx);
        }

        private static CobolParserCore.DataDescriptionEntryContext? EnclosingEntry(Antlr4.Runtime.RuleContext ctx)
        {
            for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
                if (a is CobolParserCore.DataDescriptionEntryContext e) return e;
            return null;
        }

        private static int? LevelOf(CobolParserCore.DataDescriptionEntryContext e) =>
            int.TryParse(e.levelNumber()?.GetText(), System.Globalization.NumberStyles.None,
                System.Globalization.CultureInfo.InvariantCulture, out int level) ? level : null;

        /// <summary>The one sibling scan over an entry's <c>dataDescriptionClauses</c> list.</summary>
        private static bool HasClause(CobolParserCore.DataDescriptionEntryContext e, Func<CobolParserCore.DataDescriptionClauseContext, bool> test) =>
            e.dataDescriptionBody()?.dataDescriptionClauses()?.dataDescriptionClause()?.Any(test) ?? false;

        /// <summary>The one sibling scan over the enclosing entry's <c>dataDescriptionClauses</c> list.</summary>
        private static bool EntryHasClause(Antlr4.Runtime.RuleContext ctx, Func<CobolParserCore.DataDescriptionClauseContext, bool> test) =>
            EnclosingEntry(ctx) is { } e && HasClause(e, test);

        /// <summary>The report-group PRESENT WHEN clause (ISO §2023:13.18.41 Format 1; P10 Step 13) — a COBOL-2002
        /// introduction (the 2002 RW modernization; PRESENT itself is §2023:8.9-reserved "added 2002").
        /// Recognition-based: the rule is report-section-exclusive (never shared with data/screen entries), and
        /// the binder drops the condition on its own staging paths, so recognition is the drop-proof home.</summary>
        public override object? VisitReportPresentWhenClause(CobolParserCore.ReportPresentWhenClauseContext ctx)
        {
            Check(Constructs.ReportPresentWhen2002, "the PRESENT WHEN clause (report group description)");
            return base.VisitChildren(ctx);
        }

        /// <summary>The report-group VARYING clause (ISO §2023:13.18.64; P10 Step 13) — a COBOL-2002 introduction
        /// (the repetition-counter half of the 2002 RW modernization). Recognition-based; report-section-exclusive
        /// rule. The §2023:13.18.64.3 SRs stay bind-time (COBOL1559).</summary>
        public override object? VisitReportVaryingClause(CobolParserCore.ReportVaryingClauseContext ctx)
        {
            Check(Constructs.ReportVarying2002, "the VARYING clause (report group description)");
            return base.VisitChildren(ctx);
        }

        /// <summary>The 2002 COLUMN-clause forms (ISO §2023:13.18.14 Format 1; P10 Step 13): more than one operand
        /// (the SR10 "multiple COLUMN clause"), a relative PLUS operand, the COL/COLS/COLUMNS/NUMBERS/ARE
        /// spellings, or the LEFT/CENTER/RIGHT alignment phrase (§2023:13.18.14.4 GR6; kb/Work PB1220) — the COBOL-85
        /// form was exactly <c>COLUMN NUMBER IS integer-1</c>. ARE needs no test of its own: the grammar admits it
        /// only after COLUMNS, COLS or NUMBERS (§2023:13.18.14.3 SR4; kb/Work PB1221), each of which is tested. Fires at
        /// most once per written clause, naming the form that made it 2002; report-section-exclusive rule.</summary>
        public override object? VisitReportColumnClause(CobolParserCore.ReportColumnClauseContext ctx)
        {
            string? form = ctx.reportColumnOperand().Length > 1 ? "the multiple COLUMN clause form"
                : ctx.reportColumnOperand().Any(o => o.reportRelativeSign() is not null) ? "the relative (PLUS) COLUMN operand"
                : ctx.reportColumnAlignment() is { } aligned   // the §2023:13.18.14.4 GR6 alignment phrase
                    ? $"the {aligned.GetText().ToUpperInvariant()} alignment word of the COLUMN clause"
                : (ctx.COL() ?? ctx.COLS() ?? ctx.COLUMNS() ?? ctx.NUMBERS()) is { } spelled
                    ? $"the {spelled.GetText().ToUpperInvariant()} spelling of the COLUMN clause"
                : null;
            if (form is not null)
                Check(Constructs.ReportMultiColumn2002, form + " (report group description)");
            return base.VisitChildren(ctx);
        }

        /// <summary>The 2002 SOURCE-clause forms (ISO §2023:13.18.53.2; kb/Work PB506): more than one operand (the SR6
        /// multi-operand form, distributed over the entry's repetitions by §2023:13.18.53.4 GR4) or the SOURCES/ARE
        /// spellings — the COBOL-85 form was exactly <c>SOURCE IS identifier-1</c>, matching the single-operand
        /// LINE and COLUMN clauses it repeats with. Fires at most once per written clause; report-section-exclusive
        /// rule, so recognition is the drop-proof home (the VisitReportColumnClause precedent).</summary>
        public override object? VisitReportSourceClause(CobolParserCore.ReportSourceClauseContext ctx)
        {
            if (ctx.SOURCES() is not null || ctx.ARE() is not null || ctx.reportValueOperand().Length > 1)
                Check(Constructs.ReportMultiSource2002, "the multiple SOURCE operand / SOURCES clause forms (report group description)");
            // The COBOL-85 operand is `identifier-1` alone (kb/Work PB3964): any other operand — an arithmetic
            // expression, a function, a literal, even a parenthesized identifier — is §2023:13.18.53.2's
            // arithmetic-expression-1, and so is the rounded phrase (§2023:13.18.53.3 SR3). The SUM clause shares the
            // operand production but not this clause's edition history, so it is not asked here.
            // A function-identifier or method invocation written as the whole operand is identifier-1, not an
            // expression (§2023:15.2; §1985:IV.4.3.8.3.3 SR3 admits an alphanumeric function wherever an identifier is,
            // kb/Work PB5240): whether it is the 2002 function operand depends on its category, which only the bind
            // knows, so the bound arm asks it (GateReportSourceFunctions).
            if (ctx.reportValueOperand().Any(o => SoleOperand.DataRef(o.arithmeticExpression()) is null
                                                  && SoleOperand.TemporaryIdentifier(o.arithmeticExpression()) is null))
                Check(Constructs.ReportSourceExpression2002, "an arithmetic expression or function as a SOURCE operand (report group description)");
            if (ctx.roundedPhrase() is not null)
                Check(Constructs.ReportSourceRounded2002, "the ROUNDED phrase of the SOURCE clause (report group description)");
            return base.VisitChildren(ctx);
        }

        /// <summary>The word FILLER as a report group description entry's name (ISO §2023:13.18.20.3 SR3, §2023:13.18.20.4 GR1;
        /// kb/Work PB3964): ANSI X3.23-1985's entry is <c>level-number [data-name-1]</c>, an unnamed entry written by
        /// omitting the name, and ISO/IEC 1989:2002 Annex F.2 item 53 allows FILLER "in the report section". The data
        /// description entry's FILLER is COBOL-85 and is not asked (<c>dataDescriptionEntry</c> is another rule).
        /// Fires once per written entry; report-section-exclusive rule, so recognition is the drop-proof home.</summary>
        public override object? VisitReportGroupEntry(CobolParserCore.ReportGroupEntryContext ctx)
        {
            if (ctx.dataName()?.FILLER() is not null)
                Check(Constructs.ReportFiller2002, "the word FILLER as a report group description entry name");
            return base.VisitChildren(ctx);
        }

        /// <summary>The CONTROL HEADING / CONTROL FOOTING operand of the TYPE clause (ISO §2023:13.18.57.2 Format 2; kb/Work
        /// PB5116). §1985:XIII.3.20.2 (the TYPE clause, printed folio XIII-55) braces it, {CONTROL HEADING | CH} {data-name-1 | FINAL}, so at COBOL-85 the
        /// operand is required and OR PAGE does not exist (ISO/IEC 1989:2002 Annex F.2 item 87 adds it); the ON / FOR word
        /// is <see cref="VisitReportControlName"/>'s. Fires once per written form; report-section-exclusive rule.</summary>
        public override object? VisitReportGroupType(CobolParserCore.ReportGroupTypeContext ctx)
        {
            bool control = ctx.CH() is not null || ctx.CF() is not null || ctx.CONTROL() is not null;
            if (control && ctx.reportControlName() is null)
                Check(Constructs.ReportControlOperandForms2002,
                    $"TYPE {WrittenSource.Of(ctx)} without its control operand (report group description)");
            if (ctx.OR() is { } or)
            {
                using var _ = Sink.At(or.Symbol);
                Check(Constructs.ReportControlOperandForms2002, "the OR PAGE phrase of TYPE CONTROL HEADING (report group description)");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>The optional word ON or FOR before a TYPE clause's control operand (ISO §2023:13.18.57.2 Format 2):
        /// §1985:XIII.3.20.2 prints the operand alone (kb/Work PB5116).</summary>
        public override object? VisitReportControlName(CobolParserCore.ReportControlNameContext ctx)
        {
            if ((ctx.ON() ?? ctx.FOR()) is { } word)
            {
                using var _ = Sink.At(word.Symbol);
                Check(Constructs.ReportControlOperandForms2002,
                    $"the word {word.GetText().ToUpperInvariant()} before a TYPE clause's control operand (report group description)");
            }
            if (ctx.dataReference() is { } name)
                GateCobol85ControlName(name, "TYPE clause's control operand (report group description)", mayBeQualified: false);
            return base.VisitChildren(ctx);
        }

        /// <summary>The operands of the CONTROL clause of a report description entry (ISO §2023:13.18.16; kb/Work PB5573): each
        /// data-name-1 is a control name, asked by <see cref="GateCobol85ControlName"/>.</summary>
        public override object? VisitReportControlClause(CobolParserCore.ReportControlClauseContext ctx)
        {
            foreach (var name in ctx.dataReference())
                GateCobol85ControlName(name, "CONTROL clause operand (report description)", mayBeQualified: true);
            return base.VisitChildren(ctx);
        }

        /// <summary>⛔ THE 1985 FORM OF A CONTROL NAME, ASKED IN ONE PLACE FOR EVERY CLAUSE THAT WRITES ONE (kb/Work PB5573,
        /// PB5910): the CONTROL clause's data-name-1, the TYPE clause's CONTROL HEADING / CONTROL FOOTING operand and the SUM
        /// clause's RESET ON operand. §1985:III.2: a 'data-name' "must not be reference-modified, subscripted, or qualified unless
        /// specifically permitted by the rules of the format". The CONTROL clause permits qualification (§1985:XIII.3.7.3 SR1,
        /// "Data-name-1 may be qualified"); the printed TYPE clause (folio XIII-55) permits nothing, its §1985:XIII.3.20.3 SR4
        /// asking only that the operand "must be specified in the CONTROL clause of the corresponding report description entry",
        /// and neither does the SUM clause (§1985:XIII.3.19.3 SR4: "Data-name-2 must be one of the data-names specified in the
        /// CONTROL clause for this report"), so <paramref name="mayBeQualified"/> is the clause's answer. ISO/IEC 1989:2002 adds
        /// reference modification to all three (13.16.15.2 SR4, 13.16.55.2 SR10, 13.16.52.2 SR7) and qualification to the TYPE
        /// and RESET operands (13.16.55.2 SR10, 13.16.52.2 SR7; §2023:13.18.57.3 SR10 and §2023:13.18.54.3 SR8 the same). So the
        /// reference modifier and a qualifier where the clause permits none are 2002 forms, read where every reference reads them
        /// (<c>ReferenceResolver.ReadWritten</c>: a modifier on the word or on a qualifier, <c>WS-KEY OF WS-REC (1:1)</c>). A
        /// subscript is not asked: a subscripted control name is refused at every edition (COBOL1699, COBOL0899), so a 2002
        /// refusal beside it would name an edition that does not admit it either.</summary>
        private void GateCobol85ControlName(CobolParserCore.DataReferenceContext name, string where, bool mayBeQualified)
        {
            var written = ReferenceResolver.ReadWritten(name);
            using var _ = Sink.At(name);
            if (written.IsReferenceModified)
                Check(Constructs.ReportControlReferenceModification2002, $"the reference-modified {where} {WrittenSource.Of(name)}");
            if (!mayBeQualified && written.Qualifiers.Count > 0)
                Check(Constructs.ReportControlNameQualification2002, $"the qualified {where} {WrittenSource.Of(name)}");
        }

        /// <summary>The RESET ON operand of the SUM clause (§1985:XIII.3.19.2 data-name-2; kb/Work PB5910), a control name asked
        /// by <see cref="GateCobol85ControlName"/> with no qualification permitted (§1985:XIII.3.19.3 SR4 gives none). RESET ON
        /// FINAL names no data item and is not asked.</summary>
        public override object? VisitReportSumReset(CobolParserCore.ReportSumResetContext ctx)
        {
            if (ctx.dataReference() is { } name)
                GateCobol85ControlName(name, "SUM clause's RESET operand (report group description)", mayBeQualified: false);
            return base.VisitChildren(ctx);
        }

        /// <summary>The '+' symbol for PLUS in a relative LINE or NEXT GROUP operand (ISO §2023:13.18.35.3 SR1, §2023:13.18.37.3
        /// SR2: "PLUS and + are synonyms"; kb/Work PB3964): ANSI X3.23-1985 prints the word alone and ISO/IEC 1989:2002
        /// Annex F.2 item 115 lists "PLUS or MINUS can be the symbol '+' or '-'". The ONE production
        /// <c>reportRelativeSign</c> is every relative operand's spelling (kb/Work PB951), so ONE visit is every clause's
        /// gate. A COLUMN operand is not asked: its relative form is whole a 2002 introduction, gated at the clause
        /// (<c>VisitReportColumnClause</c>), and a second COBOL0900 would say the same thing twice.</summary>
        public override object? VisitReportRelativeSign(CobolParserCore.ReportRelativeSignContext ctx)
        {
            if (ctx.PLUS() is not null && ctx.Parent is not CobolParserCore.ReportColumnOperandContext)
                Check(Constructs.ReportPlusSymbol2002, "the '+' symbol for PLUS in a relative report operand");
            return base.VisitChildren(ctx);
        }

        /// <summary>The 2002 LINE-clause forms (ISO §2023:13.18.35 Format 1; P10 Step 13): more than one operand
        /// (the SR10 "multiple LINE clause") or the LINES/NUMBERS/ARE spellings — the COBOL-85 form was
        /// <c>LINE NUMBER IS</c> with ONE operand. Fires at most once per written clause, naming the form that made
        /// it 2002 — a single-operand <c>LINES 3</c> is reported as the LINES spelling, never as a multiple LINE
        /// clause; report-section-exclusive rule.</summary>
        public override object? VisitReportLineClause(CobolParserCore.ReportLineClauseContext ctx)
        {
            string? form = ctx.reportLineOperand().Length > 1 ? "the multiple LINE clause form"
                : (ctx.LINES() ?? ctx.NUMBERS() ?? ctx.ARE()) is { } spelled
                    ? $"the {spelled.GetText().ToUpperInvariant()} spelling of the LINE clause"
                : null;
            if (form is not null)
                Check(Constructs.ReportMultiLine2002, form + " (report group description)");
            return base.VisitChildren(ctx);
        }

        /// <summary>A LINE operand of NEXT PAGE with no integer (kb/Work PB5242): §1985:XIII.3.15.2 prints
        /// <c>LINE NUMBER IS {integer-1 [ON NEXT PAGE] | PLUS integer-2}</c>, so every COBOL-85 line is established by an
        /// integer (§1985:XIII.3.15.4 GR1); ISO/IEC 1989:2002 13.16.33.1 Format 1 adds the third alternative
        /// <c>ON NEXT PAGE</c>. Fires once per written operand; report-section-exclusive rule.</summary>
        public override object? VisitReportLineOperand(CobolParserCore.ReportLineOperandContext ctx)
        {
            if (ctx.NEXT() is not null && ctx.integerOperand() is null)
                Check(Constructs.ReportLineNextPage2002, "a LINE operand of NEXT PAGE with no integer (report group description)");
            return base.VisitChildren(ctx);
        }

        /// <summary>The WITH RESET phrase of NEXT GROUP NEXT PAGE (kb/Work PB5242): §1985:XIII.3.16.2 prints
        /// <c>NEXT GROUP IS {integer-1 | PLUS integer-2 | NEXT PAGE}</c>, and ISO/IEC 1989:2002 Annex F.2 item 115 lists
        /// "WITH RESET phrase added to NEXT PAGE". Fires once per written clause.</summary>
        public override object? VisitReportNextGroupClause(CobolParserCore.ReportNextGroupClauseContext ctx)
        {
            if (ctx.RESET() is { } reset)
            {
                using var _ = Sink.At(reset.Symbol);
                Check(Constructs.ReportNextPageReset2002, "the WITH RESET phrase of NEXT GROUP NEXT PAGE (report group description)");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>The 2002 forms of the SUM clause (kb/Work PB5242). §1985:XIII.3.19.2 prints
        /// <c>{SUM {identifier-1}... [UPON {data-name-1}...]}... [RESET ON {data-name-2 | FINAL}]</c>: no OF, no ROUNDED,
        /// and an addend that is an identifier (§1985:XIII.3.19.3 SR1: "Identifier-1 must reference a numeric data item";
        /// a numeric function is not one, §1985:IV.4.3.8.3.3 SR4 confining it to an arithmetic expression). ISO/IEC
        /// 1989:2002 13.16.52.1 adds the three, and Annex F.2 item 115 lists "SUM clause has many changes". The ROUNDED
        /// phrase closes the whole clause, so it is asked here; OF and the addends are each group's
        /// (<see cref="VisitReportSumGroup"/>).</summary>
        public override object? VisitReportSumClause(CobolParserCore.ReportSumClauseContext ctx)
        {
            if (ctx.roundedPhrase() is { } rounded)
            {
                using var _ = Sink.At(rounded);
                Check(Constructs.ReportSumForms2002, "the ROUNDED phrase of the SUM clause (report group description)");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>The word OF after SUM, and an addend that is not an identifier (an arithmetic expression, a literal, a
        /// figurative constant or a function), in one SUM group (kb/Work PB5242; <see cref="VisitReportSumClause"/>
        /// carries the rule). Fires at most once per written group, naming the first 2002 form it holds.</summary>
        public override object? VisitReportSumGroup(CobolParserCore.ReportSumGroupContext ctx)
        {
            string? form = ctx.OF() is not null ? "the word OF after SUM"
                : ctx.reportValueOperand().Any(o => SoleOperand.DataRef(o.arithmeticExpression()) is null)
                    ? "a SUM addend that is not an identifier (an arithmetic expression, literal or function)"
                : null;
            if (form is not null)
                Check(Constructs.ReportSumForms2002, form + " (report group description)");
            return base.VisitChildren(ctx);
        }

        /// <summary>The word IS of the RD CODE clause (kb/Work PB5242): §1985:XIII.3.6.2 prints <c>CODE literal-1</c>;
        /// ISO/IEC 1989:2002 13.16.12.1 prints <c>CODE IS {literal-1 | identifier-1}</c>. The identifier operand is its
        /// own syntax rule's refusal at COBOL-85 (COBOL2713, ReportSectionBinder.BindCodeClause).</summary>
        public override object? VisitReportCodeClause(CobolParserCore.ReportCodeClauseContext ctx)
        {
            if (ctx.IS() is { } word)
            {
                using var _ = Sink.At(word.Symbol);
                Check(Constructs.ReportCodeIs2002, "the word IS of the CODE clause (report description)");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>The page width and the omitted page limit of the RD PAGE clause (kb/Work PB5242). §1985:XIII.3.8.2
        /// prints <c>PAGE [LIMIT IS | LIMITS ARE] integer-1 [LINE | LINES]</c> and its phrases: integer-1 is required and
        /// there is no width; ISO/IEC 1989:2002 13.16.37.1 adds <c>integer-2 {COLS | COLUMNS}</c>, and its SR2 lets either
        /// integer stand alone. Only PAGE is underlined in the 1985 bracket (the PDF page rendered), so <c>PAGE IS 20</c> and
        /// <c>PAGE LIMIT 20</c> are COBOL-85 and are not asked (kb/Work PB3751's reading). The phrases are
        /// <see cref="VisitReportPageSubclause"/>'s.</summary>
        public override object? VisitReportPageClause(CobolParserCore.ReportPageClauseContext ctx)
        {
            if (ctx.reportPageWidth() is { } width)
            {
                using var _ = Sink.At(width);
                Check(Constructs.ReportPageForms2002, (ctx.integerOperand() is null
                    ? "the PAGE clause without its page limit" : "the page width (COLS or COLUMNS) of the PAGE clause")
                    + " (report description)");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>The 2002 forms of a PAGE clause phrase (kb/Work PB5242): §1985:XIII.3.8.2 prints
        /// <c>[HEADING integer-2] [FIRST DETAIL integer-3] [LAST DETAIL integer-4] [FOOTING integer-5]</c>, with no LAST
        /// CONTROL HEADING phrase, no DE or CH abbreviation and no IS before the integer; ISO/IEC 1989:2002 13.16.37.1 adds
        /// the three, its SR1 "FIRST DE is synonymous with FIRST DETAIL, LAST CH is synonymous with LAST CONTROL HEADING".
        /// Fires at most once per written phrase, naming the first 2002 form it holds.</summary>
        public override object? VisitReportPageSubclause(CobolParserCore.ReportPageSubclauseContext ctx)
        {
            string? form = (ctx.CONTROL() ?? ctx.CH()) is not null ? "the LAST CONTROL HEADING phrase"
                : ctx.DE() is not null ? "the DE abbreviation of DETAIL"
                : ctx.IS() is not null ? "the word IS before a phrase's integer"
                : null;
            if (form is not null)
                Check(Constructs.ReportPageForms2002, form + " of the PAGE clause (report description)");
            return base.VisitChildren(ctx);
        }

        /// <summary>Whether <paramref name="ctx"/> (a data-description clause) sits inside a real
        /// <c>dataDescriptionEntry</c> whose level is NEITHER 66 nor 88 — i.e. exactly the entries the binder routes
        /// through <c>DataBinder.BindEntry</c>'s storage-clause loop (the former gate site). It excludes two families:
        /// (1) a level-66 RENAMES / level-88 condition-name entry, which <c>BindEntries</c> intercepts BEFORE the
        /// clause loop (<c>lvl is 66 or 88</c> → continue), so a clause mis-attached to one was never gated; and
        /// (2) — the 14g.3-review correction (DEVLOG 736) — a report-group or screen-section entry, which reuse the
        /// SHARED <c>occursClause</c> rule (CobolReportWriter.g4 / CobolScreen.g4) but are bound by neither BindEntry
        /// nor <c>OdoBindOccursSpec</c> (report groups → COBOL0899; screen sections are unbound), so a bare tree
        /// walk over-fired OCCURS DYNAMIC there. A POSITIVE "inside a gated data entry" test reproduces the binder's
        /// exact reach; the four data-only clauses (BASED/TYPE/PROPERTY/TYPEDEF, never shared with report/screen)
        /// always satisfy it, so their behavior is unchanged.</summary>
        private static bool InGatedDataEntry(Antlr4.Runtime.RuleContext ctx)
        {
            for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
                if (a is CobolParserCore.DataDescriptionEntryContext e)
                    return e.levelNumber()?.GetText() is not ("66" or "88");
            return false;   // no dataDescriptionEntry ancestor — a report-group / screen-section clause the binder never gated
        }

        // ── Step 14g.3: the OO class/interface definition + OCCURS DYNAMIC gates ───────────────────────────────
        // Two OO-2002 introductions (a CLASS-ID / INTERFACE-ID compilation unit) + one 2014 introduction (OCCURS
        // DYNAMIC). All parse-arm: a class/interface gate would UNDER-count from a bound-arm home — OoClassTable
        // drops a duplicate/colliding definition with a `continue` BEFORE it enters the built table, yet the former
        // gate fired for EVERY parse node (before that continue) — and the OCCURS DYNAMIC gate would OVER-count a
        // per-DataItem bound-arm walk (a TYPEDEF template's dynamic table is cloned into each TYPE reference, but the
        // former gate fired once per source occursClause). Recognition fires once per parse node — byte-identical to
        // the former OoClassTable.Build / OdoBindOccursSpec Checks (same constructId + where-string, incl. the
        // name-embedding class/interface where-strings). Class/interface definitions are top-level compilation units
        // (not data-description entries), so they need no level-66/88 guard; OCCURS DYNAMIC does (the binder skipped
        // those levels before OdoBindOccursSpec ran).

        /// <summary>A class definition (CLASS-ID compilation unit, ISO §2023:11.2/§2023:11.3) — a COBOL-2002 introduction. The
        /// where-string embeds the class-name exactly as the former OoClassTable.Build site (<c>className(0)</c> — the
        /// class's own name, not an INHERITS base).</summary>
        public override object? VisitClassDefinition(CobolParserCore.ClassDefinitionContext ctx)
        {
            Check(Constructs.ClassDefinition2002,
                $"class definition '{ctx.classIdParagraph().className(0).GetText()}' (CLASS-ID compilation unit)");
            return base.VisitChildren(ctx);
        }

        /// <summary>An interface definition (INTERFACE-ID compilation unit, ISO §2023:11.5/§2023:11.6) — a COBOL-2002
        /// introduction. The where-string embeds <c>interfaceName(0)</c> (the interface's own name), matching the
        /// former OoClassTable.Build site.</summary>
        public override object? VisitInterfaceDefinition(CobolParserCore.InterfaceDefinitionContext ctx)
        {
            Check(Constructs.InterfaceDefinition2002,
                $"interface definition '{ctx.interfaceName(0).GetText()}' (INTERFACE-ID compilation unit)");
            return base.VisitChildren(ctx);
        }

        /// <summary>The OCCURS DYNAMIC clause (a dynamic-capacity table, ISO §2023:13.18.38 Format 4; data-model D9) — a
        /// COBOL-2014 introduction. Gated on the DYNAMIC alternative of the shared <c>occursClause</c> rule (matching
        /// <c>OdoBindOccursSpec</c>'s <c>occ.DYNAMIC()</c> test), once per source clause; a fixed / Format-2 OCCURS is
        /// untouched. The <see cref="InGatedDataEntry"/> guard restricts firing to a DATA-description entry — the sole
        /// reach of the former <c>OdoBindOccursSpec</c> (called only from <c>BindEntry</c>): the same <c>occursClause</c>
        /// rule ALSO appears in report-group and screen-section entries, which the binder never gated, so a bare tree
        /// walk over-fired there (the 14g.3-review correction, DEVLOG 736).</summary>
        public override object? VisitOccursClause(CobolParserCore.OccursClauseContext ctx)
        {
            if (ctx.DYNAMIC() is not null && InGatedDataEntry(ctx))
                Check(Constructs.OccursDynamic2014, "the OCCURS DYNAMIC clause");
            // The report-writer format (ISO §2023:13.18.38 format 3) is a COBOL-2002 introduction — the COBOL-85 report
            // group description entry had NO OCCURS clause, which is why its whole repeating-entry family
            // (multiple LINE/COLUMN, VARYING, PRESENT WHEN) gates at 2002 beside it. The shared `occursClause`
            // rule serves data, report-group and screen entries alike, so the arm keys on the ANCESTOR (the 14g.3
            // shared-rule lesson) rather than on any clause token.
            if (InReportGroupEntry(ctx))
                Check(Constructs.ReportOccurs2002, "the OCCURS clause (report group description)");
            return base.VisitChildren(ctx);
        }

        /// <summary>True when <paramref name="ctx"/> sits inside a REPORT GROUP description entry (ISO §2023:13.15) —
        /// the ancestor test the shared <c>occursClause</c> rule needs to tell a repeating report entry from a
        /// data-division or screen-section table.</summary>
        private static bool InReportGroupEntry(Antlr4.Runtime.RuleContext ctx)
        {
            for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
                if (a is CobolParserCore.ReportGroupEntryContext) return true;
            return false;
        }

        // ── Step 14g.4: the file-control / SPECIAL-NAMES / PROCEDURE-DIVISION-header clause gates ───────────────
        // Seven COBOL-2002 introductions on config/file-control/PD-header clauses, ALL parse-arm (recognition). None
        // needs a resolved fact — each is a dedicated clause node with a constant where-string. SHARING/LOCK-MODE were
        // recon-classified bound-arm ("key on FileModel.Sharing/LockMode"), but that is the SAME inverted rationale the
        // 14g.2 review corrected for TYPEDEF: a bound-arm gate keyed on the resolved FileModel would DROP the 0900 if
        // the file is discarded on a SELECT error, whereas the binder fired it on the clause's PRESENCE in the
        // file-control loop — so recognition is byte-exact and drop-proof. The scope match holds because every program
        // unit (top-level AND nested — CallCollectUnits recurses nestedProgram), every class, and every factory gets
        // its OWN DataBinder whose BindDeclarations runs SpecialNamesBinder.BindSpecialNames + BindFileControl + CallBindLinkage; the
        // parse-arm's single whole-tree walk equals the UNION of those per-scope binder walks. The one scope asymmetry
        // is PROCEDURE DIVISION RETURNING/RAISING: the procedureDivision rule is SHARED by program and method PDs, but
        // CallBindLinkage gates PROGRAM units only (methods bind via OoDataBinder.BindMethodData) — so those two gates carry the
        // InMethodDefinition guard (the 14g.3 shared-rule lesson).

        /// <summary>The SELECT … SHARING clause (ISO §2023:12.4.5.15) — a COBOL-2002 introduction. Its OPEN-statement twin
        /// (same constructId, the "OPEN SHARING phrase" where-string) already gates from <see cref="VisitOpenStatement"/>;
        /// both fire parse-arm.</summary>
        public override object? VisitSharingClause(CobolParserCore.SharingClauseContext ctx)
        { Check(Constructs.FileSharingClause2002, "the SHARING clause"); return base.VisitChildren(ctx); }

        /// <summary>The SELECT … LOCK MODE clause (ISO §2023:12.4.5.9) — a COBOL-2002 introduction. The §2023:12.4.5.9.3 SR2
        /// (WITH LOCK ON MULTIPLE RECORDS vs sequential) validation stays in the binder; this arm only names the edition.</summary>
        public override object? VisitLockModeClause(CobolParserCore.LockModeClauseContext ctx)
        { Check(Constructs.LockModeClause2002, "the LOCK MODE clause"); return base.VisitChildren(ctx); }

        /// <summary>The file-control COLLATING SEQUENCE clause (ISO §2023:12.4.5.7 — programmable INDEXED record-key
        /// collating) — a COBOL-2002 introduction. Parses at all editions (superset); this arm names the edition
        /// below 2002. Recognition-fire on the clause's presence, drop-proof on a SELECT error (DEVLOG 724).</summary>
        public override object? VisitFileCollatingSequenceClause(CobolParserCore.FileCollatingSequenceClauseContext ctx)
        { Check(Constructs.FileCollatingClause2002, "the file COLLATING SEQUENCE clause"); return base.VisitChildren(ctx); }

        /// <summary>The USING phrase of the ASSIGN clause (ISO §2023:12.4.5.3 GR3b — dynamic file assignment, §2023:9.1.21) —
        /// a COBOL-2002 introduction, on BOTH arms of <c>assignClause</c>: the <c>TO … USING data-name-1</c> tail and
        /// the bare <c>ASSIGN USING data-name-1</c>. One token test covers both, because USING is the only token the
        /// two arms share past ASSIGN and no other file-control rule spells it.
        /// <para>THE EDGE IS QUOTED (kb/Work PB746, PB3965; the construct catalogue <c>assign-using-2002</c> and VCR row 7.27
        /// carry the quotations): §1985:VII.2.3.4 GR3 associates the file with "a storage medium referenced by
        /// implementor-name-1 or literal-1" only; §2002:12.3.4.3 GR3b adds the USING phrase, and §2002:F.2 item 119
        /// states the change. Recognition-fire on the clause, so a SELECT that also fails to bind still names its edition.</para></summary>
        public override object? VisitAssignClause(CobolParserCore.AssignClauseContext ctx)
        {
            if (ctx.USING() is not null)
                Check(Constructs.AssignUsing2002, "the USING phrase of the ASSIGN clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The LINE SEQUENTIAL phrase of the ORGANIZATION clause (ISO §2023:12.4.5.10.3 GR2: "The LINE
        /// SEQUENTIAL phrase specifies that the file organization is line sequential") — a COBOL-2023 introduction.
        /// <para>THE EDITION IS DERIVED, NOT INHERITED (kb/Work PB688). The Foreword's list of the main changes
        /// this third edition makes over ISO/IEC 1989:2014 names "Line Sequential file organization" outright, so
        /// — unlike its 85↔2002 neighbours in this block — the introducing edition needs no older standard; Annex E
        /// happens to carry no item for it. §2023:9.1.7.2 is why it is a PHRASE and not a fourth organization: §2023:9.1.6
        /// still names exactly three organizations and §2023:9.1.7.2 splits the SEQUENTIAL one into its record- and
        /// line- delimited types, which is the {LINE|RECORD} inner choice of the §2023:12.4.5.10.2 general format.
        /// The clause parses at every edition (the grammar is the 2023 superset); this arm names the edition below
        /// 2023. Recognition-fire on the clause's presence, so a SELECT that ALSO fails to bind still names its
        /// edition instead of dropping the 0900 with the discarded FileModel (DEVLOG 724).</para>
        /// <para>The OTHER half of that 2023 inner choice gates HERE too, from the same token test (kb/Work PB706):
        /// the written-out `RECORD` of `RECORD SEQUENTIAL`. RECORD is an OPTIONAL word (rendered §2023:12.4.5.10.2 —
        /// not underlined; §2023:5.2.3), so the grammar writes the arm `RECORD? SEQUENTIAL` and only the RECORD token's
        /// presence is the 2023 spelling; bare `SEQUENTIAL` is the same alternative and stays legal at every edition
        /// (§2023:12.4.5.10.3 GR6 — the absent clause implies it).</para></summary>
        public override object? VisitOrganizationClause(CobolParserCore.OrganizationClauseContext ctx)
        {
            var type = ctx.organizationType();
            if (type?.LINE() is not null)
                Check(Constructs.FileOrganizationLineSequential2023,
                    "the LINE SEQUENTIAL phrase of the ORGANIZATION clause");
            else if (type?.RECORD() is not null)
                Check(Constructs.FileOrganizationRecordSequential2023,
                    "the RECORD SEQUENTIAL phrase of the ORGANIZATION clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The SUPPRESS WHEN phrase of the ALTERNATE RECORD KEY clause (ISO §2023:12.4.5.6.2) — a COBOL-2023
        /// addition (Introduction p.27 / Annex E.3.3 item 42). Parses at all editions (superset); this arm names
        /// the edition below 2023. Recognition-fire on the dedicated phrase rule (DEVLOG-736-safe).</summary>
        public override object? VisitAlternateKeySuppressWhen(CobolParserCore.AlternateKeySuppressWhenContext ctx)
        { Check(Constructs.AlternateKeySuppressWhen2023, "the SUPPRESS WHEN phrase of the ALTERNATE RECORD KEY clause"); return base.VisitChildren(ctx); }

        /// <summary>The SOURCE phrase of the RECORD KEY and ALTERNATE RECORD KEY clauses (ISO §2023:12.4.5.12.2 /
        /// §2023:12.4.5.6.2) — a COBOL-2002 introduction, quoted: §1985:IX.2.7.2 prints <c>RECORD KEY IS data-name-1</c>
        /// only and §2002:F.2 item 110 states the change (VCR row 7.36, kb/Work PB3965). ONE arm for both
        /// clauses: they share the one grammar rule, so neither can be gated without the other (kb/Work PB1099).</summary>
        public override object? VisitRecordKeySourcePhrase(CobolParserCore.RecordKeySourcePhraseContext ctx)
        { Check(Constructs.RecordKeySource2002, "the SOURCE phrase of the RECORD KEY or ALTERNATE RECORD KEY clause"); return base.VisitChildren(ctx); }

        /// <summary>ALPHABET … FOR ALPHANUMERIC/NATIONAL (ISO §2023:12.3.7) — a COBOL-2002 introduction; the base ALPHABET
        /// clause is version-invariant. One of the three SPECIAL-NAMES FOR-phrase sites (all one constructId +
        /// where-string), gated once per clause on the FOR phrase's presence at its ISO position between the name
        /// and IS (a trailing FOR phrase is refused at every edition by ClosedFormatPass — kb/Work PB977).
        /// The UCS-4/UTF-8/UTF-16 coded-set phrases (§2023:12.3.7.2, the FOR NATIONAL branch) are §2023:8.9
        /// CONTEXT-SENSITIVE words arriving as plain cobolWord entries — recognized here BY TEXT (never lexer
        /// keywords) and gated as their own 2002 introduction (alphabet-national-2002).</summary>
        public override object? VisitAlphabetClause(CobolParserCore.AlphabetClauseContext ctx)
        {
            if (ctx.specialNamesForPhrase() is not null)
                Check(Constructs.SpecialNamesForNational2002, "the FOR ALPHANUMERIC/NATIONAL phrase");
            if (ctx.alphabetDefinition() is { } def && def.alphabetEntry() is [{ ChildCount: 1 } entry]
                && entry.GetChild(0) is CobolParserCore.CobolWordContext w
                && _cobolWords.Resolve(w.GetText()) is "UCS-4" or "UTF-8" or "UTF-16")
                Check(Constructs.AlphabetNational2002, $"the ALPHABET {w.GetText().ToUpperInvariant()} phrase");
            // `IS LOCALE [locale-name-2]` (§2023:12.3.7.2, either branch) — the locale facility's collating sequence, a 2002
            // introduction (Annex A.4.9 item 10; kb/Work PB101). The grammar recognizes the phrase at every edition as
            // its own rule (alphabetLocalePhrase — LOCALE is its formatWord keyword, kb/Work PB764), which the binder reads too.
            if (ctx.alphabetDefinition()?.alphabetLocalePhrase() is not null)
                Check(Constructs.AlphabetLocale2002, "the ALPHABET LOCALE phrase");
            return base.VisitChildren(ctx);
        }

        public override object? VisitDynamicLengthStructureClause(CobolParserCore.DynamicLengthStructureClauseContext ctx)
        {
            // The SPECIAL-NAMES DYNAMIC LENGTH STRUCTURE clause (ISO §2023:12.3.7.2; kb/Work PB829) — a COBOL-2014
            // introduction with the DYNAMIC LENGTH clause it serves. Gated on RECOGNITION: DYNAMIC is reserved at
            // every edition, so the clause parses at all four and the sub-2014 answer is this explanatory
            // introduction diagnostic, not a parse error.
            Check(Constructs.DynamicLengthStructure2014, "the DYNAMIC LENGTH STRUCTURE clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The SPECIAL-NAMES ORDER TABLE clause (ISO §2023:12.3.7.2 — the cultural ordering table
        /// STANDARD-COMPARE names, §2023:12.3.7.4 GR17): a 2002 introduction, gated on recognition (kb/Work PB101).
        /// <para>⚠ The grammar recognizes the clause at EVERY edition (unlike the LOCALE clause's edition-gated
        /// predicate — TABLE is reserved at all four, so ORDER + TABLE has no competing '85 reading), which is
        /// precisely what makes this gate reachable below 2002: the answer there is this explanatory
        /// introduction diagnostic rather than a parse error at the word TABLE.</para></summary>
        public override object? VisitOrderTableClause(CobolParserCore.OrderTableClauseContext ctx)
        {
            Check(Constructs.OrderTable2002, "the ORDER TABLE clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The OBJECT-COMPUTER CHARACTER CLASSIFICATION clause (ISO §2023:12.3.6.2 — Annex A.4.9 item 7; kb/Work PB64
        /// T5): a 2002 introduction, gated on recognition (the clause parses at every edition — CLASSIFICATION is a
        /// context-sensitive word matched by text).</summary>
        public override object? VisitCharacterClassificationClause(CobolParserCore.CharacterClassificationClauseContext ctx)
        {
            Check(Constructs.CharacterClassification2002, "the OBJECT-COMPUTER CHARACTER CLASSIFICATION clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The SPECIAL-NAMES LOCALE clause (ISO §2023:12.3.7.2 — the locale facility's declaration, Annex A.4.9 item
        /// 10; kb/Work PB64 T1): a 2002 introduction, gated on recognition. The grammar recognizes the clause by SHAPE at
        /// every edition (the '85 switch shapes are excluded by its predicate), so below 2002 the answer is this
        /// explanatory introduction diagnostic rather than a parse error at the clause's own literal.</summary>
        public override object? VisitLocaleClause(CobolParserCore.LocaleClauseContext ctx)
        {
            Check(Constructs.SpecialNamesLocale2002, "the SPECIAL-NAMES LOCALE clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>SET LOCALE … (ISO §2023:14.9.39 Format 11) / SET … TO LOCALE … (Format 12) — the locale facility's statements
        /// (Annex A.4.9 item 9; kb/Work PB64 T1), 2002 introductions gated on recognition. The two formats share one parse
        /// rule; the words' POSITION tells them apart (format 12's LOCALE follows the identifier and TO).</summary>
        public override object? VisitSetLocaleStatement(CobolParserCore.SetLocaleStatementContext ctx)
        {
            bool save = ctx.setLocaleSource() is null;   // F12 has no Format-11 TO operand
            Check(save ? Constructs.SetSaveLocale2002 : Constructs.SetLocale2002,
                save ? "SET … TO LOCALE (save-locale, §2023:14.9.39 Format 12)" : "SET LOCALE (set-locale, §2023:14.9.39 Format 11)");
            return base.VisitChildren(ctx);
        }

        /// <summary>PROGRAM COLLATING SEQUENCE's national surface (ISO §2023:12.3.6.2) — alphabet-name-2 of the
        /// two-name IS form and the FOR ALPHANUMERIC/FOR NATIONAL forms are 2002 introductions (the 85 format is
        /// the single-name IS form); one gate per clause on recognition.</summary>
        public override object? VisitProgramCollatingSequenceClause(CobolParserCore.ProgramCollatingSequenceClauseContext ctx)
        {
            if (ctx.collatingForPhrase().Length > 0 || ctx.cobolWord().Length > 1)
                Check(Constructs.ProgramCollatingNational2002,
                    "the PROGRAM COLLATING SEQUENCE alphabet-name-2 / FOR ALPHANUMERIC/NATIONAL forms");
            return base.VisitChildren(ctx);
        }

        /// <summary>A program or function source unit WITHOUT the IDENTIFICATION DIVISION header (ISO §2023:11.2.1 prints
        /// `[ IDENTIFICATION DIVISION. ]` in brackets): a 2002 relaxation — X3.23-1985 required the header (kb/Work
        /// PB829). The class, factory, object, interface and method units reach the same optional header through
        /// their own rules (Core/CobolOO.g4), whose units are themselves 2002 introductions gated elsewhere.</summary>
        public override object? VisitIdentificationDivision(CobolParserCore.IdentificationDivisionContext ctx)
        {
            if (ctx.IDENTIFICATION() is null)
                Check(Constructs.IdentificationHeaderOptional2002, "a source unit without the IDENTIFICATION DIVISION header");
            return base.VisitChildren(ctx);
        }

        /// <summary>An INPUT-OUTPUT SECTION with no file-control-entry (kb/Work PB5167): the section without FILE-CONTROL and the
        /// paragraph without an entry are ISO/IEC 1989:2002's brackets (§2023:12.4.2, §2023:12.4.4.2); X3.23-1985 prints FILE-CONTROL
        /// unbracketed and its entry in braces (§1985:IV.6.2.3.1, §1985:VII.2.2.2). Fires once per written section.</summary>
        public override object? VisitInputOutputSection(CobolParserCore.InputOutputSectionContext ctx)
        {
            if (ctx.fileControlParagraph() is not { } fileControl || fileControl.fileControlClauseGroup().Length == 0)
                Check(Constructs.FileControlEntryOptional2002, "an INPUT-OUTPUT SECTION with no file-control-entry");
            return base.VisitChildren(ctx);
        }

        /// <summary>The REPOSITORY paragraph is 2002's (§2023:12.3.8); every entry kind is gated by <see cref="VisitRepositoryEntry"/>, so
        /// the header alone is asked only when it writes no entry, the one shape no entry gate sees (kb/Work PB5167).</summary>
        public override object? VisitRepositoryParagraph(CobolParserCore.RepositoryParagraphContext ctx)
        {
            if (ctx.repositoryEntry().Length == 0)
                Check(Constructs.RepositoryParagraph2002, "the REPOSITORY paragraph");
            return base.VisitChildren(ctx);
        }

        /// <summary>OBJECT-COMPUTER clauses WITHOUT computer-name-1 (ISO §2023:12.3.6.2 — the name is optional and the
        /// clauses may follow the period directly): a 2002 relaxation — X3.23-1985 hung MEMORY SIZE / PROGRAM COLLATING
        /// SEQUENCE / SEGMENT-LIMIT off a REQUIRED computer-name (kb/Work PB78). The empty paragraph is legal at every
        /// edition; only a clause without a name is gated. CHARACTER CLASSIFICATION itself BINDS since kb/Work PB64 T5
        /// (the A.4.9 locale module is implemented; the COBOL1518 non-support era is over).
        /// <para>⛔ THE ERROR PRODUCTION IS NO CLAUSE (kb/Work PB3373). A residue run the format does not print
        /// (<c>OBJECT-COMPUTER. "LIT".</c>) parses as an <c>objectComputerClause</c> whose one child is
        /// <c>unrecognizedClause</c>, which ClosedFormatPass refuses by name; counting it here added a false
        /// "clause without computer-name-1" at 85 for a paragraph that writes no clause at all.</para></summary>
        public override object? VisitObjectComputerParagraph(CobolParserCore.ObjectComputerParagraphContext ctx)
        {
            if (ctx.computerName() is null && ctx.objectComputerClause().Any(c => c.unrecognizedClause() is null))
                Check(Constructs.ComputerNameOptional2002, "an OBJECT-COMPUTER clause without computer-name-1");
            GateComputerName(ctx.computerName(), "OBJECT-COMPUTER");
            GateLonePeriod(ctx, "OBJECT-COMPUTER");
            return base.VisitChildren(ctx);
        }

        /// <summary>SOURCE-COMPUTER followed by a second period and no entry (kb/Work PB5170); see <see cref="GateLonePeriod"/>.
        /// <para>The WITH DEBUGGING MODE clause WITHOUT computer-name-1 is the OBJECT-COMPUTER clauses' 2002 relaxation:
        /// §1985:VI.4.3.2 prints <c>[ computer-name [ WITH DEBUGGING MODE ] . ]</c>, the clause inside the name's bracket,
        /// and §2002:12.2.4.1 two independent brackets (kb/Work PB5609). The clause's own obsolete/removed gate is
        /// <see cref="VisitDebuggingModeClause"/>.</para></summary>
        public override object? VisitSourceComputerParagraph(CobolParserCore.SourceComputerParagraphContext ctx)
        {
            if (ctx.computerName() is null && ctx.debuggingModeClause() is not null)
                Check(Constructs.ComputerNameOptional2002, "the SOURCE-COMPUTER WITH DEBUGGING MODE clause without computer-name-1");
            GateComputerName(ctx.computerName(), "SOURCE-COMPUTER");
            GateLonePeriod(ctx, "SOURCE-COMPUTER");
            return base.VisitChildren(ctx);
        }

        /// <summary>⛔ §1985:IV.4.2.2.1.2 — AT COBOL-85 A COMPUTER-NAME IS NO IMPLEMENTOR-NAME (kb/Work PB5795; COBOL7624). "Computer-name is
        /// a system-name." (§1985:VI.4.3.3 SR1, §1985:VI.4.4.3 SR1), and the three types of system-name, computer-name, implementor-name and
        /// language-name, "form disjoint sets; a given system-name may belong to one and only one of them". This implementation's
        /// computer-names are every well-formed system-name (DOC-A.1-198) but its implementor-names, which are every name it specifies
        /// at any position, read from the ONE registry of them (<see cref="ImplementorNameRegistry"/>, kb/Work PB5884): the SPECIAL-NAMES
        /// device-, feature- and switch-names, the ALPHABET code-names (X3.23-1985's implementor-name-2 of the ALPHABET clause), the
        /// ASSIGN device classes and the RECORD DELIMITER names. It specifies no language-name (§1985:VI.6.12.3 SR1: the ENTER
        /// statement is not provided, kb/Work PB5308), so no word is refused as one. The rule is 1985's alone: §2002:8.3.1.1.2 and
        /// §2023:8.3.2.3.1 keep the disjointness for device-name, feature-name and switch-name, and computer-name is not among them.</summary>
        private void GateComputerName(CobolParserCore.ComputerNameContext? name, string paragraph)
        {
            if (_p._edition.Year >= 2002 || name is null) return;
            string word = name.GetText();
            if (ImplementorNameRegistry.Lookup(word) is not { } row) return;
            using var _ = Sink.At(name);
            _p._sink.Report(new EditionDiagnostic(DiagnosticCatalog.ComputerNameIsImplementorName.Code, EditionSeverity.Error,
                DiagnosticCatalog.ComputerNameIsImplementorName.Id,
                $"the {paragraph} computer-name {CobolNames.UpperFold(word)} is one of this implementation's implementor-names ({row.Description})"
                + " — §1985:IV.4.2.2.1.2: \"Within a given implementation these three types of system-names form disjoint "
                + "sets; a given system-name may belong to one and only one of them.\"", CobolNames.UpperFold(word),
                DiagnosticCatalog.ComputerNameIsImplementorName.IsoSection));
        }

        /// <summary>SPECIAL-NAMES followed by a second period and no clause (kb/Work PB5170); see <see cref="GateLonePeriod"/>.</summary>
        public override object? VisitSpecialNamesParagraph(CobolParserCore.SpecialNamesParagraphContext ctx)
        {
            GateLonePeriod(ctx, "SPECIAL-NAMES");
            return base.VisitChildren(ctx);
        }

        /// <summary>The second separator period of a configuration paragraph that writes no entry: the 1985 formats
        /// (§1985:VI.4.3.2, §1985:VI.4.4.2, §1985:VI.4.5.2) print it inside the bracket that holds the entries, and the 2002
        /// formats print it outside, with a syntax rule letting it go when nothing is written (kb/Work PB5170). Read through
        /// the one reader, <see cref="ParagraphPeriods.LonePeriod"/>.</summary>
        private void GateLonePeriod(Antlr4.Runtime.ParserRuleContext paragraph, string name)
        {
            if (ParagraphPeriods.LonePeriod(paragraph) is not { } period) return;
            using var _ = Sink.At(period.Symbol);
            Check(Constructs.ConfigurationParagraphLonePeriod2002, $"{name} followed by a second separator period and no entry");
        }

        /// <summary>CLASS … FOR ALPHANUMERIC/NATIONAL (ISO §2023:12.3.7) — the second SPECIAL-NAMES FOR-phrase site.
        /// <para>⛔ THE GATE TESTS THE SUBRULE, NEVER THE WORD (kb/Work PB695). It used to read <c>ctx.FOR()</c>,
        /// and FOR is an OPTIONAL WORD in this format (folio 290 rules ALPHANUMERIC and NATIONAL and nothing
        /// else): the moment the grammar let the user omit it, a word-keyed gate would have stopped firing and
        /// `CLASS X IS "0" NATIONAL` would have compiled silently at COBOL-85. All three sites now share
        /// <c>specialNamesForPhrase</c> and all three ask the same question of it.</para></summary>
        public override object? VisitClassDefinitionClause(CobolParserCore.ClassDefinitionClauseContext ctx)
        {
            if (ctx.specialNamesForPhrase() is not null)
                Check(Constructs.SpecialNamesForNational2002, "the FOR ALPHANUMERIC/NATIONAL phrase");
            // §1985:VI.4.5.2 prints no IN phrase for CLASS, and §1985:VI.4.5.4 GR10 takes a numeric literal as "The ordinal
            // number of a character within the native character set"; the 2002 phrase changes the class's members, so it
            // is refused below 2002 rather than read (kb/Work PB5172).
            if (ctx.IN() is { } inWord)
            {
                using var _ = Sink.At(inWord.Symbol);
                Check(Constructs.ClassClauseInAlphabet2002, "the IN alphabet-name phrase of the CLASS clause");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>SYMBOLIC CHARACTERS … FOR ALPHANUMERIC/NATIONAL (ISO §2023:12.3.7) — the third SPECIAL-NAMES FOR-phrase
        /// site, keyed on the shared subrule for the reason spelled out on <see cref="VisitClassDefinitionClause"/>.
        /// The base SYMBOLIC CHARACTERS clause stays accepted-inert.</summary>
        public override object? VisitSymbolicCharactersClause(CobolParserCore.SymbolicCharactersClauseContext ctx)
        {
            if (ctx.specialNamesForPhrase() is not null)
                Check(Constructs.SpecialNamesForNational2002, "the FOR ALPHANUMERIC/NATIONAL phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>The FD FORMAT clause (ISO §2023:13.18.24; ISO/IEC 1989:2002 §13.16.22) — a COBOL-2002 introduction: §2023:8.9 reserves FORMAT
        /// from 2002, and at COBOL-85 the word is a user-defined name. Parse-arm: the clause is recognised at the file description entry and
        /// its syntax rules are the binder's (<c>ResolveRecordFormatPass</c>, kb/Work PB5578).</summary>
        public override object? VisitFormatClause(CobolParserCore.FormatClauseContext ctx)
        {
            Check(Constructs.FormatClause2002, "the FORMAT clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The SELECT WHEN clause of a record description entry (ISO §2023:13.18.51; ISO/IEC 1989:2002 §13.16.49) — a COBOL-2002
        /// introduction. The level screen (SR1) and SR2 - SR6 are the binder's (kb/Work PB5578).</summary>
        public override object? VisitSelectWhenClause(CobolParserCore.SelectWhenClauseContext ctx)
        {
            if (InGatedDataEntry(ctx)) Check(Constructs.SelectWhenClause2002, "the SELECT WHEN clause");
            return base.VisitChildren(ctx);
        }

        /// <summary>The FD CODE-SET clause's NATIONAL half (ISO §2023:13.18.13.2; kb/Work PB110) — alphabet-name-2 and the
        /// FOR phrases entered at 2002 with the national repertoire; the '85 format was the single-name IS form.</summary>
        public override object? VisitCodeSetClause(CobolParserCore.CodeSetClauseContext ctx)
        {
            if (ctx.codeSetForPhrase().Length > 0 || ctx.cobolWord().Length > 1)
                Check(Constructs.CodeSetNational2002, "the CODE-SET national phrases (alphabet-name-2 / FOR)");
            return base.VisitChildren(ctx);
        }

        /// <summary>PROCEDURE DIVISION … RETURNING (ISO §2023:14.2) — a COBOL-2002 introduction. Gated only OUTSIDE a method
        /// (the shared procedureDivision rule serves both, but CallBindLinkage — the former gate site — runs for program
        /// units only; a method's RETURNING binds through OoDataBinder.BindMethodData, ungated). §2023:14.2.3 GR6/SR1 stay bind-time.</summary>
        public override object? VisitReturningClause(CobolParserCore.ReturningClauseContext ctx)
        {
            if (!InMethodDefinition(ctx))
                Check(Constructs.ProcedureReturning2002, "the PROCEDURE DIVISION RETURNING phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>PROCEDURE DIVISION … RAISING (ISO §2023:14.2.2) — a COBOL-2002 introduction. Same program-only scope as
        /// RETURNING; the RAISING clause's EC semantics stay in StatementBinder.Exceptions.</summary>
        public override object? VisitRaisingClause(CobolParserCore.RaisingClauseContext ctx)
        {
            if (!InMethodDefinition(ctx))
                Check(Constructs.ProcedureRaising2002, "the PROCEDURE DIVISION RAISING phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>PROCEDURE DIVISION USING … BY VALUE (ISO §2023:14.2.2 using-phrase :23641) — a COBOL-2002
        /// introduction, the header-side twin of <see cref="Constructs.CallByValue2002"/> (one-construct-one-gate:
        /// §2023:14.2 header vs §2023:14.9.4 statement). Fires on RECOGNITION, once per BY VALUE parameter phrase, in
        /// programs, functions, AND methods alike (a method-header occurrence below 2002 is already inside the
        /// gated class construct — the extra where-string only sharpens the report). The §2023:14.2.2 SR2 class
        /// restriction and the §2023:14.2.3 GR10 value-copy semantics stay bind-time (LinkageBinder.CallBindLinkage).</summary>
        public override object? VisitUsingByValue(CobolParserCore.UsingByValueContext ctx)
        {
            Check(Constructs.PdHeaderByValue2002, "the PROCEDURE DIVISION USING BY VALUE phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>The LOCAL-STORAGE SECTION (ISO §2023:13.6 — automatic data) — a COBOL-2002 introduction. Fires on
        /// RECOGNITION wherever the shared <c>dataDivision</c> rule carries it (programs, functions, AND methods
        /// alike — a method occurrence below 2002 is already inside the gated class construct; the extra 0900 only
        /// sharpens the report, the VisitUsingByValue posture). The §2023:13.6.4 GR1 activation-state semantics
        /// (automatic data — initial state on every activation, §2023:14.6.2.3.2) stay bind/emit-time
        /// (<c>ForestSlice.LocalStorageRoots</c> + the P10 RECURSIVE-WS activation-state model).</summary>
        public override object? VisitLocalStorageSection(CobolParserCore.LocalStorageSectionContext ctx)
        {
            Check(Constructs.LocalStorageSection2002, "the LOCAL-STORAGE SECTION");
            return base.VisitChildren(ctx);
        }

        // ── Step 14g.5: the REPOSITORY specifier gates ────────────────────────────────────────────────────────
        /// <summary>A REPOSITORY CLASS / INTERFACE / PROPERTY / PROGRAM specifier (ISO §2023:12.3.8) — each a COBOL-2002
        /// introduction. Parse-arm (recognition): the entry is one <c>repositoryEntry</c> node, mirroring the binder's
        /// PROPERTY→PROGRAM→INTERFACE→CLASS <c>else if</c> order and its name-embedding where-strings. The
        /// FUNCTION-intrinsic alternatives are version-invariant (ungated). ⚠ Like the SPECIAL-NAMES / file-control
        /// gates, REPOSITORY is in the CONFIGURATION SECTION, so for a CLASS the former per-scope binder gated it
        /// 0/1/2× (the flagged OO-env double/zero-bind, DEVLOG 738); the parse-arm fires the spec-correct ONCE. The
        /// property and program-prototype NAMES still register for reference resolution in <c>DataBinder</c>.</summary>
        public override object? VisitRepositoryEntry(CobolParserCore.RepositoryEntryContext ctx)
        {
            if (ctx.PROPERTY() is not null && ctx.propertyName() is { } pn)
                Check(Constructs.RepositoryProperty2002, $"REPOSITORY PROPERTY '{pn.GetText()}'");
            // §2023:12.3.8.2's program-specifier (kb/Work PB237) — the ONE surface that declares a program-prototype-name.
            // The whole program-prototype facility is 2002 (the '85 CALL general format has Format 1 only), so the
            // declaration gate and the Format-2 CALL / prototype CANCEL gates all key on the same edition.
            else if (ctx.PROGRAM() is not null && ctx.programPrototypeName() is { } ppn)
                Check(Constructs.RepositoryProgram2002, $"REPOSITORY PROGRAM '{ppn.GetText()}'");
            else if (ctx.INTERFACE() is not null && ctx.interfaceName() is { } ifn)
                Check(Constructs.RepositoryInterface2002, $"REPOSITORY INTERFACE '{ifn.GetText()}'");
            else if (ctx.CLASS() is not null && ctx.className() is { } cn)
                Check(Constructs.RepositoryClass2002, $"REPOSITORY CLASS '{cn.GetText()}'");
            // §2023:12.3.8.2's intrinsic-function-specifier (`FUNCTION ALL INTRINSIC`, `FUNCTION name … INTRINSIC`) and
            // user-defined-function-specifier (`FUNCTION name [AS literal-5]`): the three FUNCTION alternatives are one
            // specifier family and one 2002 introduction (kb/Work PB2589). It is the declaration §2023:8.4.3.2.3 SR2 requires
            // before a function-identifier may omit the word FUNCTION, so an '85 program cannot write the omitted form.
            else if (ctx.FUNCTION() is not null)
                Check(Constructs.RepositoryFunction2002, ctx.ALL() is not null
                    ? "REPOSITORY FUNCTION ALL INTRINSIC"
                    : $"REPOSITORY FUNCTION {string.Join(' ', ctx.functionName().Select(f => f.GetText()))}");
            return base.VisitChildren(ctx);
        }

        // ── Step 14h.2: the SELF-IDENTIFYING statement gates ─────────────────────────────────────────────────
        // Each construct is ONE dedicated grammar rule → the parse node IS the identity; the gate fires once per
        // statement on RECOGNITION (never per operand — a multi-operand FREE / a compound ALTER is ONE node), so a
        // below-edition occurrence names its edition even when the statement ALSO fails to bind (DEVLOG 724 — the
        // bound-arm dropped ALLOCATE's + DELETE FILE's 0900 on the BoundNop/BoundUnsupported error paths). Each
        // keeps its former bound-arm/bind-time where-string verbatim.

        /// <summary>UNLOCK (ISO §2023:14.9.47) — a COBOL-2002 introduction.</summary>
        public override object? VisitUnlockStatement(CobolParserCore.UnlockStatementContext ctx)
        { Check(Constructs.UnlockStatement2002, "the UNLOCK statement"); return base.VisitChildren(ctx); }

        /// <summary>FREE (ISO §2023:14.9.15) — a COBOL-2002 introduction (one Check for the whole pointer list).</summary>
        public override object? VisitFreeStatement(CobolParserCore.FreeStatementContext ctx)
        { Check(Constructs.Free2002, "the FREE statement"); return base.VisitChildren(ctx); }

        /// <summary>ALTER (ISO §2023:14.9.2) — obsolete '85, REMOVED by 2002 (one Check for a compound ALTER).</summary>
        public override object? VisitAlterStatement(CobolParserCore.AlterStatementContext ctx)
        { Check(Constructs.AlterRemoved2002, "the ALTER statement"); return base.VisitChildren(ctx); }

        /// <summary>ENTER (§1985:VI.6.12.2) — obsolete '85, REMOVED by 2002 (VCR Table 7 row 7.16), gated on recognition like ALTER (kb/Work
        /// PB6231: the binder used to ask this gate itself). The statement is provided at no edition: <c>StatementBinder.BindEnter</c> reads
        /// this gate's verdict and refuses the statement with COBOL7240 where the verdict is no error (at 85, and under <c>--permissive</c>).</summary>
        public override object? VisitEnterStatement(CobolParserCore.EnterStatementContext ctx)
        { Check(Constructs.EnterRemoved2002, "the ENTER statement"); return base.VisitChildren(ctx); }

        /// <summary>DELETE FILE (ISO 2023 §2023:14.9.10 Format 2) — a COBOL-2023 introduction. Recognition-based so a
        /// below-2023 DELETE FILE names its edition even when the file is undeclared (the binder returns a
        /// BoundUnsupported before a BoundKeyedDeleteFile — the bound-arm dropped it, DEVLOG 724).</summary>
        public override object? VisitDeleteFileStatement(CobolParserCore.DeleteFileStatementContext ctx)
        { Check(Constructs.DeleteFile2023, "the DELETE FILE statement"); return base.VisitChildren(ctx); }

        /// <summary>SET ADDRESS OF (ISO §2023:14.9.39 Format 7) — a COBOL-2002 introduction, gated on RECOGNITION of its
        /// spelling. The ONE <c>setToStatement</c> rule carries every <c>SET … TO</c> shape (kb/Work PB4231), and a
        /// statement that spells the ADDRESS phrase — an <c>ADDRESS OF data-name-1</c> receiver anywhere in the receiving
        /// LIST, or a §2023:8.4.3.11 data-address-identifier sender — is Format 7 by that spelling
        /// (<see cref="SetToStatementCst.SpellsAddressPhrase"/>, the same question SetBinder routes on), so one parse
        /// override is one Check per statement however the operands are spelled (kb/Work PB450). The plain
        /// <c>SET p TO q</c> / <c>SET p TO NULL</c> spelling is no recognition: only the resolved receivers make it
        /// Format 7.</summary>
        public override object? VisitSetToStatement(CobolParserCore.SetToStatementContext ctx)
        {
            if (ctx.SpellsAddressPhrase()) Check(Constructs.SetAddress2002, "SET ADDRESS OF (ISO §2023:14.9.39 Format 7)");
            return base.VisitChildren(ctx);
        }

        /// <summary>An ADDRESS-IDENTIFIER operand (ISO §2023:8.4.3.1.2 identifier Format 9 — the §2023:8.4.3.11 data arm or
        /// the §2023:8.4.3.13 program arm) — a COBOL-2002 introduction with the pointer classes (kb/Work PB239). The
        /// <c>addressIdentifier</c> rule is the operand's GENERAL spelling; the SET Formats 7 and 9 name their
        /// senders' arms directly and carry their own statement gates, so this override fires exactly for the
        /// surfaces that take the identifier as an ordinary operand — today the CALL argument (§2023:14.9.4.3 SR3/SR4)
        /// — and for every future surface that spells it through the same rule.</summary>
        public override object? VisitAddressIdentifier(CobolParserCore.AddressIdentifierContext ctx)
        { Check(Constructs.AddressIdentifier2002, "an address-identifier operand (ISO §2023:8.4.3.1.2 Format 9)"); return base.VisitChildren(ctx); }

        /// <summary>ALLOCATE (ISO §2023:14.9.3) — a COBOL-2002 introduction. Recognition-based so a below-2002 ALLOCATE
        /// names its edition even when its RETURNING fails to resolve (SR3/0869; the bind-time gate that formerly
        /// carried this — StatementBinder.Ptr.cs — is removed this commit, DEVLOG 724).</summary>
        public override object? VisitAllocateStatement(CobolParserCore.AllocateStatementContext ctx)
        { Check(Constructs.Allocate2002, "the ALLOCATE statement"); return base.VisitChildren(ctx); }

        // ── Step 14h.3: the PHRASE statement gates ───────────────────────────────────────────────────────────
        // A phrase's presence within a statement rule is purely syntactic — detectable from the parse tree without
        // any resolved fact. Each fires ONCE per statement (an Any-over-the-child-list where a statement can carry
        // the phrase on several clauses, matching the binder which collapsed them to one bound attribute). The
        // STOP RUN … STATUS gate rides the existing VisitStopStatement above.

        /// <summary>OPEN … SHARING (ISO §2023:14.9.27) — a COBOL-2002 introduction. Fires ONCE per OPEN even when several
        /// openClauses carry SHARING: the gate answers "does this statement use a post-85 construct", one edition
        /// diagnostic per statement, so the Any-over-the-groups is deliberate. It is NOT a claim that the phrase is
        /// statement-scoped — since kb/Work PB316 each group's phrase binds to its own <c>BoundOpenFile</c>.</summary>
        public override object? VisitOpenStatement(CobolParserCore.OpenStatementContext ctx)
        {
            if (ctx.openClause().Any(c => c.sharingPhrase() is not null))
                Check(Constructs.FileSharingClause2002, "the OPEN SHARING phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>GOBACK … RETURNING/GIVING (ISO §2023:14.9.18) — a COBOL-2002 introduction. The RETURNING operand is
        /// the ONLY direct <c>dataReference</c> child of <c>gobackStatement</c> (the RAISING tail nests its own), so
        /// its presence ≡ the phrase. EXCLUDE a method context: inside a METHOD, GOBACK is a method-return
        /// (<c>BoundMethodReturn</c>, ungated) — CallBindGoback short-circuits to OoBindMethodGoback when InMethod,
        /// so the former bound-arm gate (keyed on BoundGoback.ReturningSource) never saw it. A UDF GOBACK is NOT
        /// excluded (it binds through CallBindGoback like a program). Recognition-based so an undeclared RETURNING
        /// operand (a BoundUnsupported before BoundGoback) still names its edition (DEVLOG 724).</summary>
        public override object? VisitGobackStatement(CobolParserCore.GobackStatementContext ctx)
        {
            if (ctx.dataReference() is not null && !InMethodDefinition(ctx))
                Check(Constructs.GobackReturning2002, "GOBACK … RETURNING");
            // GOBACK itself is a 2002 introduction (§2023:14.9.18; §2023:14.9.16 in 2002 — Exec Step E, folded from the
            // CallBinder gate). Fires only for a BARE GOBACK: when RETURNING is present its more-specific 0900
            // (above) subsumes the 0880, and a METHOD GOBACK is a method return, never an activation return
            // (§2023:14.9.18.4 GR4 — the same InMethodDefinition exclusion the binder's InMethod short-circuit gave).
            else if (ctx.dataReference() is null && !InMethodDefinition(ctx))
                Check(Constructs.GobackBare2002, "the GOBACK statement");
            // GOBACK … WITH NORMAL/ERROR STATUS (§2023:14.9.18.2) — a COBOL-2023 introduction (annex item 32: GOBACK
            // "now allows the same status phrase as the STOP statement"). DISTINCT edition from the STOP-status
            // gate (StopRunStatus2002 = 2002); the shared statusPhrase rule is 2002-gated on STOP, 2023 on GOBACK.
            // ⛔ NO InMethodDefinition EXCLUSION, unlike the two gates above, and the asymmetry is the rule's
            // (kb/Work PB411). Those two exclude a method because §2023:14.9.18.4 GR4 makes a method's GOBACK a
            // different STATEMENT MEANING — a method return, not an activation return — so the phrase they gate
            // is not the phrase that was written. This gate asks a different question: was this SYNTAX available
            // in the targeted edition? §2023:14.9.18.2 is the ONE general format a method's GOBACK is written in, the
            // status phrase was added to it at 2023, and §2023:14.9.18.3 SR6/SR7/SR8 carry no context qualifier at
            // all. Measured before the fix: `GOBACK WITH ERROR STATUS 5.` inside a method compiled clean at
            // --std 2002 and --std 2014 while the byte-identical statement in a program drew COBOL0900.
            // ⛔ `.Length > 0`, NOT `is not null`: §2023:14.9.18.2's tail is a CHOICE-INDICATOR group, so
            // gobackStatement carries `(raisingPhrase | statusPhrase)*` and ANTLR's accessor returns an ARRAY —
            // which is never null, so the null test fired this gate on EVERY GOBACK (kb/Work PB407; measured:
            // a bare `GOBACK.` at --std 2002 drew COBOL0900 naming a phrase it did not write). STOP's own
            // check above stays a null test because `stopStatement` still writes `(statusPhrase)?`.
            if (ctx.statusPhrase().Length > 0)
                Check(Constructs.GobackStatus2023, "the GOBACK … WITH NORMAL/ERROR STATUS phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>CALL phrases: ON OVERFLOW (the COBOL-74 synonym for ON EXCEPTION, REMOVED at 2023), RETURNING and the AS
        /// phrase. OVERFLOW fires on the ON OVERFLOW phrase (matching BoundCallProgram.UsedOverflowSpelling). An ARGUMENT's
        /// spelling (BY VALUE, OMITTED, a literal or expression) is judged in ONE place at every edition,
        /// CallBinder.Format1Narrowing, which reports the 2002 introduction below 2002 and the vendor extension under
        /// --permissive (kb/Work PB4503): gating it here too reported it twice and contradicted the permissive verdict.</summary>
        public override object? VisitCallStatement(CobolParserCore.CallStatementContext ctx)
        {
            // The phrases are the ONE conditionalPhrases rule (kb/Work PB3830).
            if (ConditionalPhrases.HasFamily(ctx.conditionalPhrases(), ConditionalPhraseFamily.Overflow))
                Check(Constructs.CallOnOverflowRemoved2023, "the CALL statement");
            // CALL … RETURNING (§2023:14.9.4) — a 2002 introduction (Exec Step E — folded from the CallBinder gate).
            if (ctx.callReturningPhrase() is not null)
                Check(Constructs.CallReturning2002, "CALL … RETURNING");
            // CALL … AS {NESTED | program-prototype-name-1} (§2023:14.9.4.2 Format 2) — a 2002 introduction with the
            // program prototypes (§2023:8.9 reserves NESTED from 2002). The FMT-14.9.4.2 row carried this as residue
            // and kb/Work PB239 re-measured it: an 85 compile accepted `CALL "X" AS NESTED` silently.
            if (ctx.callAsPhrase() is not null)
                Check(Constructs.CallAsPhrase2002, "the CALL … AS phrase (ISO §2023:14.9.4.2 Format 2)");
            return base.VisitChildren(ctx);
        }

        /// <summary>END-DISPLAY (§2023:14.9.11.2, a COBOL-2002 addition like every explicit scope terminator of the
        /// 2002 wave) — the registered end-accept twin had a gate and this had NONE, so `DISPLAY X END-DISPLAY`
        /// was silently accepted at 85 (kb/Work PB134).</summary>
        public override object? VisitDisplayStatement(CobolParserCore.DisplayStatementContext ctx)
        {
            for (int i = 0; i < ctx.ChildCount; i++)
                if (ctx.GetChild(i) is Antlr4.Runtime.Tree.ITerminalNode { Symbol.Type: CobolLexer.END_DISPLAY })
                {
                    Check(Constructs.EndDisplay2002, "the DISPLAY statement");
                    break;
                }
            // §1985:VI.6.10.3 SR2: "If literal-1 is numeric, then it must be an unsigned integer." ISO/IEC 1989:2002 Annex F.2
            // item 46 lifts the sign half ("If the literal in a DISPLAY statement is numeric, it may be signed") and its
            // 14.8.10.2 prints no rule on the literal at all, so one row answers both halves: a signed literal, and one with
            // a digit position right of the decimal point (display-numeric-literal-2002; kb/Work PB4305, PB5074).
            foreach (var literal in ctx.literal())
                if (literal.numericLiteral()?.signedNumericLiteral() is { } n && !Cobol85OperandForms.IsUnsignedIntegerLiteral(n))
                {
                    using var _ = Sink.At(literal);
                    Check(Constructs.DisplayNumericLiteral2002, $"the numeric literal {WrittenSource.Of(literal)}, which is not an unsigned integer, as a DISPLAY operand");
                }
            return base.VisitChildren(ctx);
        }

        /// <summary>END-ACCEPT (ISO §2023:14.9.1, a 2002 introduction): <c>acceptStatement</c> admits the terminator at every
        /// edition and this gate checks it (kb/Work PB134); and the four-digit-year temporal phrases, also 2002's.</summary>
        public override object? VisitAcceptStatement(CobolParserCore.AcceptStatementContext ctx)
        {
            for (int i = 0; i < ctx.ChildCount; i++)
                if (ctx.GetChild(i) is Antlr4.Runtime.Tree.ITerminalNode { Symbol.Type: CobolLexer.END_ACCEPT })
                {
                    Check(Constructs.EndAccept2002, "the ACCEPT statement");
                    break;
                }
            // The four-digit-year temporal phrases (§2023:14.9.1 — the 1985 formats list only bare DATE / DAY /
            // DAY-OF-WEEK / TIME): a 2002 introduction (Exec Step E — folded from the AcceptDisplayBinder gate).
            if (ctx.acceptSource() is { } src && (src.YYYYMMDD() ?? src.YYYYDDD()) is not null)
                Check(Constructs.AcceptFourDigitYear2002,
                    src.DATE() is not null ? "ACCEPT FROM DATE YYYYMMDD" : "ACCEPT FROM DAY YYYYDDD");
            return base.VisitChildren(ctx);
        }

        // ── Exec Step E: the folded binder-inline gates (PLAN-bindtime-gating-migration §4.1 task #13) ──────────────────
        // Each was an inline `DialectLevel` gate that moved VERBATIM with its verb at P7 Step 10; folded here so
        // the two-arm pass is the ONE gating funnel and every gate enters the version matrix (its registry row
        // carries the negative witness). Recognition-based (DEVLOG 724): a below-edition construct names its
        // edition even when it ALSO fails to bind. The catalog-driven per-NAME windows (the D8 intrinsic windows,
        // the ExceptionCatalog EC-name windows, the PictureAnalyzer symbol rows, the digit caps) STAY binder-side
        // by design — their version facts live in their own tables, not in the construct catalogue — as do the two
        // sanctioned BEHAVIORAL edition reads (the <2002 keyword-omitted FUNCTION routing, the ≥2002 MOVE CORR
        // pair-selection window) and the SYNCHRONIZED-on-group site (sync-on-group-2023 — bind-side because
        // "has subordinates" is not a parse-tree fact, but through the canonical Check funnel since CA14, so it
        // is no longer a severity exception: NO site makes an introduction lenient).

        /// <summary>INSPECT BACKWARD (ISO §2023:14.9.22.2; VCR row 77) — a COBOL-2023 introduction.</summary>
        public override object? VisitInspectStatement(CobolParserCore.InspectStatementContext ctx)
        {
            if (ctx.BACKWARD() is not null)
                Check(Constructs.InspectBackward2023, "INSPECT BACKWARD");
            return base.VisitChildren(ctx);
        }

        /// <summary>The INITIALIZE post-85 surface (ISO §2023:14.9.20) — WITH FILLER / TO VALUE / TO DEFAULT / the
        /// THEN connective, each a 2002 introduction with its own pinned code (REPLACING itself is COBOL-85).</summary>
        public override object? VisitInitializeStatement(CobolParserCore.InitializeStatementContext ctx)
        {
            if (ctx.FILLER() is not null)
                Check(Constructs.InitializeFiller2002, "INITIALIZE … WITH FILLER");
            if (ctx.initializeCategoryToValue() is not null)
                Check(Constructs.InitializeToValue2002, "INITIALIZE … TO VALUE");
            if (ctx.initializeDefaultPhrase() is not null)
                Check(Constructs.InitializeToDefault2002, "INITIALIZE … TO DEFAULT");
            if (ctx.initializeReplacingPhrase()?.THEN() is not null)
                Check(Constructs.InitializeThenReplacing2002, "INITIALIZE … THEN REPLACING");
            return base.VisitChildren(ctx);
        }

        /// <summary>⛔ THE CATEGORY-NAME WORDS THAT POST-DATE COBOL-85 (ISO §2023:14.9.20.2 "where category-name is:";
        /// kb/Work PB415). Eight of the printed thirteen entered with the editions that made their DATA CATEGORY
        /// possible, and §2023:8.9 reserves each word from exactly that edition — BOOLEAN, DATA-POINTER, NATIONAL,
        /// NATIONAL-EDITED, OBJECT-REFERENCE and PROGRAM-POINTER from 2002, FUNCTION-POINTER from 2014,
        /// MESSAGE-TAG from 2023 (tests/version-matrix/reserved-words.json, and
        /// <c>InitializeLaneDriftTests</c> pins this mapping against it so a new word cannot be mis-banded).
        /// The five COBOL-85 words are ungated.
        /// <para>The gate is HERE and not in the grammar on purpose: a category-name slot can hold nothing but a
        /// category-name, so no user-defined word competes for it and there is nothing for a
        /// <c>userWordHere</c> predicate to disambiguate — a named COBOL0900 that says which edition
        /// introduced the word beats the "no viable alternative" a grammar predicate would produce.</para></summary>
        public override object? VisitInitializeCategoryName(CobolParserCore.InitializeCategoryNameContext ctx)
        {
            string? id =
                ctx.BOOLEAN() is not null || ctx.DATA_POINTER() is not null || ctx.NATIONAL() is not null
                    || ctx.NATIONAL_EDITED() is not null || ctx.OBJECT_REFERENCE() is not null
                    || ctx.PROGRAM_POINTER() is not null ? Constructs.InitializeCategory2002
                : ctx.FUNCTION_POINTER() is not null ? Constructs.InitializeCategory2014
                : ctx.MESSAGE_TAG() is not null ? Constructs.InitializeCategory2023
                : null;                                   // the COBOL-85 five: ALPHABETIC/ALPHANUMERIC[-EDITED]/NUMERIC[-EDITED]
            if (id is not null) Check(id, $"INITIALIZE category-name {ctx.GetText()}");
            return base.VisitChildren(ctx);
        }

        /// <summary>⛔ ONE CATEGORY PER REPLACING ITEM AT COBOL-85 (kb/Work PB5180). §1985:VI.6.17.2 prints the five
        /// category words of a REPLACING item in plain braces with no choice indicators, and §1985:IV.2.1.4: "When
        /// braces, { } , enclose a portion of a general format, one of the options contained within the braces must be
        /// either explicitly specified or implicitly selected." The choice indicators that make a category-name a SET
        /// (ISO §2023:14.9.20.2, §2023:5.2.6.4) are in the ISO/IEC 1989:2002 format (14.8.19.1), so a REPLACING item
        /// naming two or more categories is the 2002 form: the second word is where the 1985 item ends. Asked of the
        /// REPLACING item only — the VALUE phrase's category-name is a 2002 phrase whole (initialize-to-value-2002).</summary>
        public override object? VisitInitializeReplacingItem(CobolParserCore.InitializeReplacingItemContext ctx)
        {
            if (ctx.initializeCategory()?.initializeCategoryName() is { Length: > 1 } names)
            {
                using var _ = Sink.At(names[1]);
                Check(Constructs.InitializeReplacingCategorySet2002,
                    $"INITIALIZE REPLACING {WrittenSource.Of(ctx.initializeCategory())} DATA, more than one category in one item");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>The optional word RECORD after REWRITE's record-name or FILE file-name (§2023:14.9.35.2): §1985:VII.4.5.2
        /// and §1985:IX.4.6.2 print REWRITE record-name-1 [FROM identifier-1] with no such word, and the 2002 format adds
        /// it (kb/Work PB5159).</summary>
        public override object? VisitRewriteStatement(CobolParserCore.RewriteStatementContext ctx)
        {
            GateFilePhrase(ctx.FILE(), "REWRITE");
            if (ctx.RECORD() is { } record)
            {
                using var _ = Sink.At(record.Symbol);
                Check(Constructs.RewriteRecordWord2002, "the word RECORD after the record-name of a REWRITE statement");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>The <c>FILE file-name-1</c> alternative of a WRITE or REWRITE (§2023:14.9.51.2, §2023:14.9.35.2): the
        /// 1985 formats print <c>record-name-1</c> alone (§1985:VII.4.7.2, §1985:VII.4.5.2), and the 2002 formats add FILE
        /// (§2002:14.8.47.1, §2002:14.8.33.1). One gate for both statements (kb/Work PB5579).</summary>
        public override object? VisitWriteStatement(CobolParserCore.WriteStatementContext ctx)
        {
            GateFilePhrase(ctx.FILE(), "WRITE");
            GateRetryLockPlace(ctx);
            return base.VisitChildren(ctx);
        }

        /// <summary>WHERE A WRITE'S <c>[ retry-phrase ] [ WITH LOCK | WITH NO LOCK ]</c> PAIR STANDS (kb/Work PB5620) — asked
        /// here, from the written order alone, for every WRITE. The 2002 Format 1 prints the pair AFTER the END-OF-PAGE
        /// phrases (§2002:14.8.47.1, rendered PDF page 580); the 2014 and 2023 Format 1 print it BEFORE them
        /// (§2014:14.9.47.1, §2023:14.9.51.2); and Format 2 prints it before INVALID KEY at every edition. The grammar
        /// parses the pair in either place as ONE element (<c>writeStatement</c>'s two alternatives), so this method
        /// is the one reader of which place was written:
        /// <list type="bullet">
        /// <item>after an END-OF-PAGE phrase: the 2002 place, <c>write-lock-phrases-after-end-of-page-2002</c> (COBOL0902
        /// from 2014, an error strict and a warning under --permissive with the meaning kept);</item>
        /// <item>before an END-OF-PAGE phrase: the 2014 place, <c>write-lock-phrases-before-end-of-page-2014</c> (COBOL0900
        /// below 2014);</item>
        /// <item>after conditional phrases none of which is an END-OF-PAGE phrase (INVALID KEY): no edition prints the
        /// pair there, so §2023:5.2.1's sequence rule refuses it at every edition (COBOL2987).</item>
        /// </list>
        /// A WRITE with no conditional phrase writes the pair in a place every edition prints, and the 1985 edition,
        /// which prints neither phrase, refuses the pair itself (<see cref="VisitRetryPhrase"/>,
        /// <see cref="VisitRecordLockPhrase"/>); the place rows still name their own edges there.</summary>
        private void GateRetryLockPlace(CobolParserCore.WriteStatementContext ctx)
        {
            if (ctx.retryLockPhrases() is not { } pair || ctx.conditionalPhrases() is not { } phrases
                || phrases.conditionalPhrase().Length == 0)
                return;
            bool afterPhrases = pair.Start.TokenIndex > phrases.Start.TokenIndex;
            bool endOfPage = ConditionalPhrases.HasFamily(phrases, ConditionalPhraseFamily.EndOfPage);
            using var _ = Sink.At(pair);
            string written = $"the phrase '{WrittenSource.Of(pair)}'";
            if (afterPhrases && endOfPage)
                Check(Constructs.WriteLockPhrasesAfterEndOfPage2002, written);
            else if (endOfPage)
                Check(Constructs.WriteLockPhrasesBeforeEndOfPage2014, written);
            else if (afterPhrases)
                _p._sink.Report(new EditionDiagnostic(DiagnosticCatalog.FormatElementOutOfOrder.Code, EditionSeverity.Error,
                    DiagnosticCatalog.FormatElementOutOfOrder.Id,
                    $"WRITE: '{WrittenSource.Of(pair)}' is written after the INVALID KEY phrases, but every edition's Format 2 "
                    + "prints the retry phrase and the WITH LOCK phrase before them (§2002:14.8.47.1, §2023:14.9.51.2), and no "
                    + "rule of that format frees the order, so the elements shall be written in the sequence the format "
                    + "gives (§2023:5.2.1)", "WRITE", DiagnosticCatalog.FormatElementOutOfOrder.IsoSection));
        }

        private void GateFilePhrase(Antlr4.Runtime.Tree.ITerminalNode? file, string verb)
        {
            if (file is null) return;
            using var _ = Sink.At(file.Symbol);
            Check(Constructs.WriteRewriteFilePhrase2002, $"{verb} FILE file-name-1");
        }

        /// <summary>The <c>FROM { identifier-1 | literal-1 }</c> phrase of WRITE, REWRITE and RELEASE (ISO §2023:14.9.51.2,
        /// §2023:14.9.35.2, §2023:14.9.32.2) — X3.23-1985 allows only an identifier as the FROM operand of all three; the
        /// literal form (a figurative constant included) is 2002+. ONE grammar rule carries the phrase for every
        /// statement that takes it, so this one gate covers each of them by construction (kb/Work PB2650: it used to
        /// be RELEASE's alone, and WRITE / REWRITE … FROM literal-1 compiled clean at --std 85). The statement is
        /// named from the phrase's parent, whose first token is its verb.</summary>
        public override object? VisitRecordFromPhrase(CobolParserCore.RecordFromPhraseContext ctx)
        {
            if (ctx.sendingOperand()?.literal() is not null)
                Check(Constructs.FromLiteral2002,
                    $"{((Antlr4.Runtime.ParserRuleContext)ctx.Parent).Start.Text.ToUpperInvariant()} … FROM literal-1");
            return base.VisitChildren(ctx);
        }

        /// <summary>The Format-2 in-place table SORT (ISO §2023:14.9.40) — a 2002 introduction. The F2 shape is
        /// syntactic: a SORT with neither USING/GIVING nor INPUT/OUTPUT procedures (F1 requires an input AND an
        /// output leg, §2023:14.9.40.2), so recognition never needs the operand's resolved name class.</summary>
        public override object? VisitSortStatement(CobolParserCore.SortStatementContext ctx)
        {
            if (ctx.sortUsingPhrase() is null && ctx.sortInputProcedurePhrase() is null
                && ctx.sortGivingPhrase() is null && ctx.sortOutputProcedurePhrase() is null)
                Check(Constructs.TableSort2002, "SORT of a table (Format 2, ISO §2023:14.9.40)");
            return base.VisitChildren(ctx);
        }

        /// <summary>SORT/MERGE COLLATING SEQUENCE's national surface (ISO §2023:14.9.40.2 / §2023:14.9.24.2 —
        /// §2023:14.9.40.3 SR2 national collating): alphabet-name-2 of the IS form and the FOR ALPHANUMERIC/FOR
        /// NATIONAL forms are 2002 introductions (the national class); one gate per phrase on recognition.</summary>
        public override object? VisitSortCollatingPhrase(CobolParserCore.SortCollatingPhraseContext ctx)
        {
            if (ctx.cobolWord().Length > 1 || ctx.collatingForPhrase().Length > 0)
                Check(Constructs.SortCollatingNational2002, "COLLATING SEQUENCE alphabet-name-2 / FOR forms");
            return base.VisitChildren(ctx);
        }

        /// <summary>RAISE (ISO §2023:14.9.29) — the 2002+ exception-condition statement.</summary>
        public override object? VisitRaiseStatement(CobolParserCore.RaiseStatementContext ctx)
        { Check(Constructs.RaiseStatement2002, "the RAISE statement"); return base.VisitChildren(ctx); }

        /// <summary>RESUME (ISO §2023:14.9.33) — the 2002+ exception-recovery statement.</summary>
        public override object? VisitResumeStatement(CobolParserCore.ResumeStatementContext ctx)
        { Check(Constructs.ResumeStatement2002, "the RESUME statement"); return base.VisitChildren(ctx); }

        /// <summary>SET LAST EXCEPTION TO OFF (ISO §2023:14.9.39 Format 13) — the 2002+ saved-exception form.</summary>
        public override object? VisitSetLastExceptionStatement(CobolParserCore.SetLastExceptionStatementContext ctx)
        { Check(Constructs.SetLastException2002, "SET LAST EXCEPTION TO OFF"); return base.VisitChildren(ctx); }

        /// <summary>SET CONTENT OF … TO … (ISO §2023:14.9.39.2 Format 15, numeric-content) — a COBOL-2014 introduction.
        /// A RECOGNITION gate, not a semantic one: the statement is self-identifying from its own grammar rule, so a
        /// below-edition occurrence names its edition even when the statement would also fail SR31/SR32.</summary>
        public override object? VisitSetContentStatement(CobolParserCore.SetContentStatementContext ctx)
        { Check(Constructs.SetNumericContent2014, "the SET CONTENT OF … TO … statement (numeric-content, Format 15)"); return base.VisitChildren(ctx); }

        /// <summary>The statement-level RAISING phrase (ISO §2023:14.9.18.2 / §2023:14.9.14.2 F2 — the ONE rule GOBACK and
        /// the EXIT forms share) — 2002+ exception propagation. Distinct from the PROCEDURE DIVISION header
        /// RAISING clause (<c>raisingClause</c> → procedure-raising-2002).</summary>
        public override object? VisitRaisingPhrase(CobolParserCore.RaisingPhraseContext ctx)
        { Check(Constructs.StatementRaising2002, "the GOBACK / EXIT … RAISING phrase"); return base.VisitChildren(ctx); }

        /// <summary>The AS externalized-name phrase (ISO §2023:8.3.2.2 2)) wherever an identification-division
        /// paragraph prints it — PROGRAM-ID §2023:11.10.2, FUNCTION-ID §2023:11.5.2, CLASS-ID §2023:11.3.2, INTERFACE-ID
        /// §2023:11.6.2, METHOD-ID §2023:11.7.2 — and on §2023:12.3.8.2's program-specifier, which shares the grammar rule.
        /// A 2002 introduction: X3.23-1985's PROGRAM-ID paragraph has no AS phrase and AS is user-definable
        /// there (the user-word-as-2002 twin). ONE arm for one rule, so a sixth AS site is gated by writing
        /// `externalizedNamePhrase?` and nothing else (kb/Work PB303). The specifier's OWN
        /// repository-program-2002 gate stands beside this one exactly as options-paragraph-2002 stands beside
        /// arithmetic-standard-2002 — two true statements about one line of source.</summary>
        public override object? VisitExternalizedNamePhrase(CobolParserCore.ExternalizedNamePhraseContext ctx)
        {
            Check(Constructs.ExternalizedNameAs2002, "the AS externalized-name phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>The FUNCTION-ID paragraph of a function DEFINITION (§2023:11.5 Format 1) — with its END FUNCTION marker
        /// (§2023:10.7.2), a COBOL-2002 introduction (kb/Work PB988, row FMT-10.7.2). The prototype format is gated once,
        /// on its <c>prototypePhrase</c>, by <see cref="VisitPrototypePhrase"/>; END FUNCTION closing a PROGRAM-ID
        /// unit is §2023:10.6.1's keyword rule at every edition (<c>SourceUnitShape</c>), so recognizing the paragraph
        /// covers every END FUNCTION an 85 source can write.</summary>
        public override object? VisitFunctionIdParagraph(CobolParserCore.FunctionIdParagraphContext ctx)
        {
            if (ctx.prototypePhrase() is null)
                Check(Constructs.FunctionDefinition2002, "a FUNCTION-ID paragraph (user-defined function definition)");
            return base.VisitChildren(ctx);
        }

        /// <summary>The IS PROTOTYPE tail — FUNCTION-ID's prototype format and §2023:11.10.2 Format 2 (PROGRAM-ID), both
        /// COBOL-2002 introductions. ONE parse node, <c>prototypePhrase</c>, identifies both, so the gate is
        /// recognition-fired here (kb/Work PB894). It used to be a BOUND-arm check over <c>BoundUnit.IsPrototype</c>,
        /// adjudicated there only because the FUNCTION-ID tail had no rule of its own; once the shared rule existed
        /// a parse rule identified the construct, and PB353's placement rule puts the gate on the parse arm.</summary>
        public override object? VisitPrototypePhrase(CobolParserCore.PrototypePhraseContext ctx)
        {
            if (ctx.Parent is CobolParserCore.FunctionIdParagraphContext)
                Check(Constructs.FunctionPrototype2002, "a FUNCTION-ID … IS PROTOTYPE (function prototype)");
            else
                Check(Constructs.ProgramPrototype2002, "a PROGRAM-ID … IS PROTOTYPE (program prototype)");
            return base.VisitChildren(ctx);
        }

        /// <summary>PROGRAM-ID … RECURSIVE (ISO §2023:11.10) — a 2002 introduction. Recognized by TOKEN TYPE within
        /// the attribute list (the END-ACCEPT scan idiom), never by word text — the AS phrase is a sibling
        /// of the attribute list, not a member of it, so it cannot collide.</summary>
        public override object? VisitProgramIdAttributes(CobolParserCore.ProgramIdAttributesContext ctx)
        {
            if (FindsToken(ctx, CobolLexer.RECURSIVE))
                Check(Constructs.ProgramIdRecursive2002, "PROGRAM-ID … RECURSIVE");
            return base.VisitChildren(ctx);
        }

        private static bool FindsToken(Antlr4.Runtime.Tree.IParseTree node, int tokenType)
        {
            if (node is Antlr4.Runtime.Tree.ITerminalNode t) return t.Symbol.Type == tokenType;
            for (int i = 0; i < node.ChildCount; i++)
                if (FindsToken(node.GetChild(i), tokenType)) return true;
            return false;
        }

        /// <summary>The OPTIONS paragraph (ISO §2023:11.9) — a 2002 introduction (§2002:11.8.1 prints
        /// `OPTIONS. [ arithmetic-clause ] [ entry-convention-clause ] .` and §2002:F.1 item 6 adds the reserved
        /// word OPTIONS; kb/Work PB3965). The binder still returns <c>OptionsModel.Default</c> below 2002 (silent routing — this
        /// arm owns the diagnostic). The 2014-only clauses carry their own arms below (P10 Step 12).</summary>
        public override object? VisitOptionsParagraph(CobolParserCore.OptionsParagraphContext ctx)
        { Check(Constructs.OptionsParagraph2002, "the OPTIONS paragraph"); return base.VisitChildren(ctx); }

        /// <summary>The ARITHMETIC clause's mode keywords (ISO §2023:11.9.5; P10 Step 12). STANDARD is the dual-window
        /// 2002 mode: introduced 2002, obsolete 2014, DROPPED by 2023 (Annex E.2 item 21 — use STANDARD-DECIMAL);
        /// the Removed verdict is error-strict / warning-permissive (a permissive 2023 compile continues under
        /// standard arithmetic). STANDARD-BINARY / STANDARD-DECIMAL are 2014 keywords of the 2002 clause — their
        /// introduction edges live HERE now that the paragraph parses at 2002 (NATIVE needs no arm: the paragraph
        /// row IS its introduction).</summary>
        public override object? VisitArithmeticMethod(CobolParserCore.ArithmeticMethodContext ctx)
        {
            if (ctx.STANDARD() is not null)
                Check(Constructs.ArithmeticStandard2002, "ARITHMETIC IS STANDARD");
            if (ctx.STANDARD_DECIMAL() is not null)
                Check(Constructs.ArithmeticStandardDecimal2014, "ARITHMETIC IS STANDARD-DECIMAL");
            if (ctx.STANDARD_BINARY() is not null)
                Check(Constructs.ArithmeticStandardBinary2014, "ARITHMETIC IS STANDARD-BINARY");
            return base.VisitChildren(ctx);
        }

        // ── The 2014-only OPTIONS clauses (ISO §2023:11.9.6–§2023:11.9.11; P10 Step 12): with the paragraph gate at
        // 2002, each 2014 clause fires its own introduction row on RECOGNITION. ENTRY-CONVENTION is NOT one of
        // them: the clause is in ISO/IEC 1989:2002 (11.8.5, ENTRY-CONVENTION IS entry-convention-name-1) and only
        // its COBOL alternative is 2014 (the FCD format and GR2; kb/Work PB4611). ────────────────────────────

        /// <summary>DEFAULT ROUNDED (ISO §2023:11.9.6) — a 2014 clause of the 2002 OPTIONS paragraph.</summary>
        public override object? VisitDefaultRoundedClause(CobolParserCore.DefaultRoundedClauseContext ctx)
        { Check(Constructs.OptionsDefaultRounded2014, "the DEFAULT ROUNDED clause"); return base.VisitChildren(ctx); }

        /// <summary>INTERMEDIATE ROUNDING (ISO §2023:11.9.11) — a 2014 clause of the 2002 OPTIONS paragraph.</summary>
        public override object? VisitIntermediateRoundingClause(CobolParserCore.IntermediateRoundingClauseContext ctx)
        { Check(Constructs.OptionsIntermediateRounding2014, "the INTERMEDIATE ROUNDING clause"); return base.VisitChildren(ctx); }

        /// <summary>ENTRY-CONVENTION (ISO §2023:11.9.7.2) — the clause with an entry-convention-name is a 2002 clause
        /// (the paragraph's own gate asks that edge); the COBOL alternative of the format is the 2014 addition
        /// (§2023:11.9.7.4 GR2: "When COBOL is specified, the naming convention and mapping of method-names and
        /// program-names are as specified in 8.3.2.2"), so the row is asked of that alternative alone (kb/Work
        /// PB4611: the whole clause drew a false COBOL0900 beside the COBOL2385 a named convention earns).</summary>
        public override object? VisitEntryConventionClause(CobolParserCore.EntryConventionClauseContext ctx)
        {
            if (ctx.entryConventionName().formatWord() is not null)
                Check(Constructs.OptionsEntryConvention2014, "ENTRY-CONVENTION IS COBOL");
            return base.VisitChildren(ctx);
        }

        /// <summary>FLOAT-BINARY (ISO §2023:11.9.8) — a 2014 clause of the 2002 OPTIONS paragraph.</summary>
        public override object? VisitFloatBinaryClause(CobolParserCore.FloatBinaryClauseContext ctx)
        { Check(Constructs.OptionsFloatBinary2014, "the FLOAT-BINARY clause"); return base.VisitChildren(ctx); }

        /// <summary>FLOAT-DECIMAL (ISO §2023:11.9.9) — a 2014 clause of the 2002 OPTIONS paragraph.</summary>
        public override object? VisitFloatDecimalClause(CobolParserCore.FloatDecimalClauseContext ctx)
        { Check(Constructs.OptionsFloatDecimal2014, "the FLOAT-DECIMAL clause"); return base.VisitChildren(ctx); }

        /// <summary>OPTIONS INITIALIZE (ISO §2023:11.9.10) — a 2023 clause of the 2002 OPTIONS paragraph (Annex E §2023:E.3.3
        /// item 33: a NEW 2023 clause using already-reserved words, not a 2014 clause).</summary>
        public override object? VisitOptionsInitializeClause(CobolParserCore.OptionsInitializeClauseContext ctx)
        { Check(Constructs.OptionsInitialize2023, "the OPTIONS INITIALIZE clause"); return base.VisitChildren(ctx); }

        /// <summary>CURRENCY SIGN … WITH PICTURE SYMBOL (ISO §2023:12.3.7) — the 1985 clause had only the
        /// single-character literal form; the PICTURE SYMBOL form is 2002+.</summary>
        public override object? VisitCurrencySignClause(CobolParserCore.CurrencySignClauseContext ctx)
        {
            if (ctx.PIC() is not null)
                Check(Constructs.CurrencyPictureSymbol2002, "CURRENCY SIGN … WITH PICTURE SYMBOL");
            return base.VisitChildren(ctx);
        }

        /// <summary>Whether <paramref name="ctx"/> is nested inside a METHOD definition (the parse-tree analogue of
        /// the binder's <c>InMethod</c> flag) — the GOBACK-RETURNING exclusion.</summary>
        private static bool InMethodDefinition(Antlr4.Runtime.RuleContext ctx)
        {
            for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
                if (a is CobolParserCore.MethodDefinitionContext) return true;
            return false;
        }

        // ── Step 14h.4a: the clean expression/phrase gates (one unambiguous detection point each) ─────────────

        /// <summary>The logical XOR / EXCLUSIVE-OR operator (ISO §2023:8.8.4.9) — a COBOL-2023 introduction, recognized as
        /// the ONE <c>xorOperator</c> node every tier spells it through (the condition's leading and succeeding tiers
        /// and the EVALUATE partial-expression spine alike). The gate used to hang off <c>logicalXorExpression</c>
        /// alone, so an XOR inside a partial expression (<c>WHEN &gt; 5 XOR &lt; 3</c>) compiled clean below 2023
        /// (kb/Work PB1390). The body is <see cref="LogicalOperatorGate"/>, shared with the directive stage.</summary>
        public override object? VisitXorOperator(CobolParserCore.XorOperatorContext ctx)
        {
            LogicalOperatorGate.Check(_p._edition, _p._sink, ctx);
            return base.VisitChildren(ctx);
        }

        /// <summary>The LOGICAL NOT of an abbreviated relation (<c>A &gt; B AND NOT &gt;= C</c>; §1985:VI.6.3.3 GRL2.2) — the
        /// grammar's one <c>negatedAbbreviatedRelation</c> node, which the superset grammar parses at every edition. Its two shapes have two
        /// edition histories, so the gate asks <see cref="NegatedAbbreviationForms.Of"/> which one it is (kb/Work PB5123,
        /// review R1-1). NOT before an IS-led simple relational operator (<c>NOT IS &gt; C</c>) stays legal in 2002, where
        /// §2002:8.8.4.2.4.3 GR2b makes it part of the operator, and leaves the format in 2014 (§2014:8.8.4.2.4.1). Every
        /// other shape is prohibited from 2002: NOT before 'greater than or equal to' and 'less than or equal to'
        /// (§2002:F.1 item 22) and NOT before IS NOT (§2002:8.8.4.2.4.2 SR3).</summary>
        public override object? VisitNegatedAbbreviatedRelation(CobolParserCore.NegatedAbbreviatedRelationContext ctx)
        {
            if (NegatedAbbreviationForms.Of(ctx) == NegatedAbbreviationForm.IsLedSimpleOperator)
                Check(Constructs.AbbreviatedNotIsSimpleOperatorRemoved2014, "NOT before an IS-led simple relational operator of an abbreviated relation");
            else
                Check(Constructs.AbbreviatedNotLogicalRemoved2002, "NOT before the relational operator of an abbreviated relation");
            return base.VisitChildren(ctx);
        }

        /// <summary>The target-less <c>GO TO.</c> (ISO §2023:14.9.17; the ANSI-85 alterable GO TO, REMOVED by 2002) —
        /// the grammar's third <c>goToStatement</c> alternative, asked of the ONE format classifier rather than
        /// re-derived from optional children (kb/Work PB412). The condition used to be spelled
        /// <c>procedureName().Length == 0 &amp;&amp; dataReference() is null</c> here AND, in its own words, at
        /// <c>BindGoTo</c> and <c>AlterBindBareGoTo</c> — three copies of one format rule, and a
        /// <c>GO TO DEPENDING</c> with no names slipped between them. No shape can now reach this visitor that
        /// is not one of the two printed formats or this gated legacy arm.</summary>
        public override object? VisitGoToStatement(CobolParserCore.GoToStatementContext ctx)
        {
            if (GoToFormats.Of(ctx) is GoToFormat.AnsiAlterable)
                Check(Constructs.BareGotoRemoved2002, "the GO TO statement");
            return base.VisitChildren(ctx);
        }

        /// <summary>ROUNDED MODE IS (ISO §2023:14.7.4) — a COBOL-2014 introduction (the explicit MODE phrase + the 8-mode
        /// set); a bare ROUNDED is version-invariant. One <c>roundedPhrase</c> per receiver → one node here,
        /// matching the per-receiver RoundingOf gate.</summary>
        public override object? VisitRoundedPhrase(CobolParserCore.RoundedPhraseContext ctx)
        {
            if (ctx.roundingModeName() is not null)
                Check(Constructs.RoundedModeIs2014, "the ROUNDED MODE IS phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>The RETRY phrase (ISO §2023:14.7.9) on OPEN/READ/WRITE/REWRITE/DELETE/DELETE-FILE — a COBOL-2002
        /// introduction. ONE grammar rule at six sites → one override; the phrase's very EXISTENCE is already
        /// governed by the grammar (the OPEN site's <c>{is2002()||retryPhraseAhead()}?</c> forward-detect only
        /// enters the phrase on an unambiguous numeric tail), so presence IS the gate — matching the former
        /// GateRetryIntro (once per phrase).</summary>
        public override object? VisitRetryPhrase(CobolParserCore.RetryPhraseContext ctx)
        {
            Check(Constructs.RetryPhrase2002, "the RETRY phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>The verb lock-RETENTION phrase (WITH LOCK / WITH NO LOCK) on READ/WRITE/REWRITE
        /// (ISO §2023:14.9.30/.51/.35) — a COBOL-2002 introduction. The where-string names the verb from the parent
        /// statement type (matching CheckRecordLockPhrase's <c>verb</c> argument). DISTINCT from the READ …
        /// ADVANCING ON LOCK occurrence (same constructId, a different where-string —
        /// <see cref="VisitReadAdvancingOnLock"/>, moved here from the bound arm by kb/Work PB353) and from
        /// IGNORING LOCK: §2023:14.9.30.2 prints all three as separate syntax elements, all three now gate on
        /// recognition, and a READ writing more than one reports the introduction once per phrase.</summary>
        public override object? VisitRecordLockPhrase(CobolParserCore.RecordLockPhraseContext ctx)
        {
            string verb = (ctx.Parent is CobolParserCore.RetryLockPhrasesContext pair ? pair.Parent : ctx.Parent) switch
            {
                CobolParserCore.WriteStatementContext => "WRITE",
                CobolParserCore.RewriteStatementContext => "REWRITE",
                _ => "READ",   // readStatement — the sequential (StatementBinder) and keyed (KeyedIo) READ both route here
            };
            Check(Constructs.RecordLockPhrase2002, $"a record-lock phrase on {verb}");
            return base.VisitChildren(ctx);
        }

        /// <summary>READ … IGNORING LOCK (ISO §2023:14.9.30) — the SAME COBOL-2002 introduction as the retention
        /// phrase above, and it needs its own override only because §2023:14.9.30.2 prints the two in DIFFERENT
        /// brackets, so kb/Work PB331 had to give them different grammar rules. ⛔ WITHOUT THIS THE SPLIT WOULD
        /// HAVE SHIPPED `READ … IGNORING LOCK` UNGATED AT --std 85 (feedback_edition_gate_sweep): the phrase's
        /// only edition gate was its membership of <c>recordLockPhrase</c>. Same where-string as the READ arm
        /// above, so a program writing both phrases reports the introduction once per phrase, as it always did.</summary>
        public override object? VisitReadIgnoringLock(CobolParserCore.ReadIgnoringLockContext ctx)
        {
            Check(Constructs.RecordLockPhrase2002, "a record-lock phrase on READ");
            return base.VisitChildren(ctx);
        }

        // ── Step 14h.5: the four I/O PHRASE gates that stayed on the bound arm (kb/Work PB353) ────────────────
        // ⛔ THEY WERE CLASSIFIED "SEMANTIC" AND THEY ARE NOT. The bound arm keyed them on
        // `BoundKeyedStart.Mode ∈ {First,Last}`, `BoundKeyedStart.Length != null`, the READ nodes' `Kind == Previous`
        // and their `AdvancingOnLock` — and every one of those members is assigned from a PARSE fact alone
        // (`st.FIRST()/st.LAST()`, `kp.startWithLength()`, `readDirection PREVIOUS`, `readAdvancingOnLock`), with
        // no file organization, access mode, USAGE or category anywhere in the decision. So the bound-tree home
        // bought no precision and cost the diagnostic on every path that bails out BEFORE the node is built.
        // MEASURED at --std 85 before this move: `START NOSUCHF FIRST` → COBOL1639 alone; `START SDF FIRST`
        // on an SD → COBOL1692 alone; `START IXF KEY = NOSUCHK WITH LENGTH 3` → COBOL1639 + the PB236
        // deferral alone; `READ NOSUCHF PREVIOUS ADVANCING ON LOCK` → COBOL1639 alone. Four statements
        // naming a post-85 construct, four compilations that never named the edition.
        // The where-strings are byte-identical to the bound-arm sites they replace.

        /// <summary>The INVOKE statement (ISO §2023:14.9.23) — a COBOL-2002 introduction. <c>invokeStatement</c> is a
        /// dedicated grammar rule reached from exactly one place (<c>StatementBinder</c> → <c>OoBindInvoke</c>),
        /// so presence IS the gate — and recognition fixes both halves of the bound arm's <c>case BoundInvoke</c>:
        /// an INVOKE whose target resolves to neither a data item nor a class returns COBOL0823 before any
        /// node exists (it named no edition at --std 85), and <c>BoundInvoke</c> is equally the bound form of a
        /// PROPERTY get/set re-write and of NEW / SELF-NEW, which the where-string called "the INVOKE
        /// statement" (kb/Work PB353).</summary>
        public override object? VisitInvokeStatement(CobolParserCore.InvokeStatementContext ctx)
        { Check(Constructs.Invoke2002, "the INVOKE statement"); return base.VisitChildren(ctx); }

        /// <summary>The communication facility (ISO/IEC 1989:2002 Annex A; kb/Work PB4677): accepted at COBOL-85, obsolete at 2002, deleted by 2014, each of its
        /// constructs gated on RECOGNITION because every rule is the union grammar, so a statement is named even where no communication section declares its cd-name.</summary>
        public override object? VisitCommunicationSection(CobolParserCore.CommunicationSectionContext ctx)
        { Check(Constructs.CommunicationFacilityRemoved2014, "the COMMUNICATION SECTION"); return base.VisitChildren(ctx); }

        public override object? VisitAcceptMessageCountStatement(CobolParserCore.AcceptMessageCountStatementContext ctx)
        { Check(Constructs.CommunicationFacilityRemoved2014, "the ACCEPT MESSAGE COUNT statement"); return base.VisitChildren(ctx); }

        public override object? VisitEnableStatement(CobolParserCore.EnableStatementContext ctx)
        { Check(Constructs.CommunicationFacilityRemoved2014, "the ENABLE statement"); return base.VisitChildren(ctx); }

        public override object? VisitDisableStatement(CobolParserCore.DisableStatementContext ctx)
        { Check(Constructs.CommunicationFacilityRemoved2014, "the DISABLE statement"); return base.VisitChildren(ctx); }

        public override object? VisitPurgeStatement(CobolParserCore.PurgeStatementContext ctx)
        { Check(Constructs.CommunicationFacilityRemoved2014, "the PURGE statement"); return base.VisitChildren(ctx); }

        public override object? VisitCommunicationReceiveStatement(CobolParserCore.CommunicationReceiveStatementContext ctx)
        { Check(Constructs.CommunicationFacilityRemoved2014, "the RECEIVE statement (communication facility)"); return base.VisitChildren(ctx); }

        public override object? VisitCommunicationSendStatement(CobolParserCore.CommunicationSendStatementContext ctx)
        { Check(Constructs.CommunicationFacilityRemoved2014, "the SEND statement (communication facility)"); return base.VisitChildren(ctx); }

        /// <summary>The COBOL-85 password of ENABLE and DISABLE, which ISO/IEC 1989:2002 A.2.2.1 and A.2.3.1 no longer print.</summary>
        public override object? VisitCommunicationKeyPhrase(CobolParserCore.CommunicationKeyPhraseContext ctx)
        { Check(Constructs.CommunicationKeyPhraseRemoved2002, "the KEY phrase"); return base.VisitChildren(ctx); }

        /// <summary>The asynchronous messaging statements, RECEIVE (ISO §2023:14.9.31) and SEND (§2023:14.9.38) — a COBOL-2023
        /// introduction (§2023:E.3.2 item 1), gated on RECOGNITION (kb/Work PB374). Both arms are the union grammar:
        /// they parse at every edition, because §2023:8.9 reserves the two verbs at COBOL-85 for the '85 communication
        /// module and at 2023 for this facility with a user-word gap between, so the reservation predicate they used to
        /// carry recognized the 2023 formats at --std 85 and compiled them under a warning naming the 2023 facility.
        /// At 2023 the binder binds it (MessagingBinder).</summary>
        public override object? VisitMessagingReceiveStatement(CobolParserCore.MessagingReceiveStatementContext ctx)
        { Check(Constructs.AsyncMessaging2023, "the RECEIVE statement (asynchronous messaging)"); return base.VisitChildren(ctx); }

        /// <summary>SEND — the RECEIVE arm's twin; see <see cref="VisitMessagingReceiveStatement"/>.</summary>
        public override object? VisitMessagingSendStatement(CobolParserCore.MessagingSendStatementContext ctx)
        { Check(Constructs.AsyncMessaging2023, "the SEND statement (asynchronous messaging)"); return base.VisitChildren(ctx); }

        /// <summary>The VALIDATE statement (ISO §2023:14.9.50) — a COBOL-2002 introduction, gated on RECOGNITION (kb/Work
        /// PB3148). The arm is the union grammar like RECEIVE and SEND, so <c>VALIDATE WS-A.</c> at --std 85 reaches here
        /// and names the edition instead of failing as a bare parse error at its operand. From 2002 the statement is
        /// accepted inert by the binder (COBOL1580, Annex A.4.14).</summary>
        public override object? VisitValidateFacilityStatement(CobolParserCore.ValidateFacilityStatementContext ctx)
        { Check(Constructs.ValidateStatement2002, "the VALIDATE statement"); return base.VisitChildren(ctx); }

        /// <summary>A clause of the §2023:13.16.2 validation-clauses group — the VALIDATE facility's data description
        /// syntax, a COBOL-2002 introduction, gated on RECOGNITION (kb/Work PB5007). The arm is the union grammar, so at
        /// --std 85 <c>05 A PIC X(4) DEFAULT IS "AB".</c> reaches here and names the edition where the {is2002()}?
        /// construct gate made it a generic COBOL5506 or COBOL1941. From 2002 <c>DeclinedFacilityPass</c> refuses the
        /// clause by name (COBOL1708, Annex A.4.14). Ungated by entry kind, as the decline is: the clause is refused
        /// wherever it is written. Nothing below it is diagnosed (one diagnostic per clause, the decline's posture).
        /// A COBOL-85 name spelled DEFAULT, PRESENT, VALIDATE-STATUS or VAL-STATUS never reaches here: the
        /// reservation gate retypes a declared free word to a user-defined word.</summary>
        public override object? VisitValidationClause(CobolParserCore.ValidationClauseContext ctx)
        {
            Check(Constructs.ValidationClauses2002, $"the {DeclinedFacilityPass.ClauseName(ctx)} clause");
            return null;
        }

        /// <summary>The §2023:13.18.63 format-5 content-validation tail of a level-88 VALUE clause — the same COBOL-2002
        /// facility and the same recognition gate as <see cref="VisitValidationClause"/> (kb/Work PB5007).</summary>
        public override object? VisitValidateValidPhrase(CobolParserCore.ValidateValidPhraseContext ctx)
        {
            Check(Constructs.ValidationClauses2002,
                $"the VALUE clause's '{(ctx.VALID() is not null ? "VALID" : "INVALID")}' phrase");
            return null;
        }

        /// <summary>The INLINE METHOD INVOCATION (ISO §2023:8.4.3.4 — the §2023:8.4.3.1.2 Format 4 identifier), gated
        /// with the rest of the object-orientation facility at 2002 (kb/Work PB428).
        /// <para>⛔ IT IS GATED ON RECOGNITION AND IT NOW CAN BE, which is the whole reason the row changed.
        /// The registry row used to read <c>inline-method-invocation-2023</c> and carried its own reason for
        /// staying PENDING: "the identifier(args) form has NO distinctive token (ambiguous with subscripting
        /// and function-reference), so below 2023 it does not yield a distinct COBOL0900". That was true of
        /// the misnamed shape the grammar had; the REAL construct is led by the §2023:8.7.4 invocation operator
        /// <c>::</c>, which is unambiguous with everything — so a below-2002 inline invocation names the
        /// edition instead of failing as punctuation.</para>
        /// <para>THE EDITION EDGE IS QUOTED from the edition texts (kb/Work PB3965): §2002:8.4.2.4 defines the
        /// construct ("Inline method invocation references a temporary data item returned from invocation of a
        /// method") on an operand "of class object" (§2002:8.4.2.4.2 SR2); COBOL-85's identifier is a function-identifier
        /// or a qualified, subscripted, reference-modified data-name (§1985:IV.4.3.8.5), over three classes of data,
        /// "alphabetic, numeric, and alphanumeric" (§1985:IV.4.3.3 p1); and §2002:F.2 item 82 states the change:
        /// "Support for object oriented programming has been added."</para></summary>
        public override object? VisitInlineMethodInvocation(CobolParserCore.InlineMethodInvocationContext ctx)
        {
            Check(Constructs.InlineMethodInvocation2002, "an inline method invocation (the '::' operator)");
            return base.VisitChildren(ctx);
        }

        /// <summary>The object-view (ISO §2023:8.4.3.5, identifier Format 5 — <c>identifier-1 AS …</c>; kb/Work PB1425), gated
        /// on RECOGNITION like its Format-4 sibling above, and on the same quoted edge (kb/Work PB3965): §2002:8.4.2.5
        /// defines it on an operand "of class object" (§2002:8.4.2.5.2 SR1), COBOL-85's identifier and its three classes of
        /// data have no such form (§1985:IV.4.3.8.5, §1985:IV.4.3.3 p1), and §2002:F.2 item 82 states the change. The receiving superset parse (§2023:8.4.3.5.3 SR2, a <c>nonReceivableIdentifier</c> carrying
        /// the AS phrase) is the same construct written where it is refused, so it is gated alike and a COBOL-85 program
        /// is told the edition.</summary>
        public override object? VisitObjectView(CobolParserCore.ObjectViewContext ctx)
        {
            Check(Constructs.ObjectView2002, "an object-view (identifier AS class, interface or UNIVERSAL)");
            return base.VisitChildren(ctx);
        }

        /// <inheritdoc cref="VisitObjectView"/>
        public override object? VisitNonReceivableIdentifier(CobolParserCore.NonReceivableIdentifierContext ctx)
        {
            if (ctx.objectViewPhrase().Length != 0)
                Check(Constructs.ObjectView2002, "an object-view (identifier AS class, interface or UNIVERSAL)");
            return base.VisitChildren(ctx);
        }

        /// <summary>START … FIRST / … LAST (ISO §2023:14.9.41.2 general format — <c>cite.py --check 14.9.41.2 "FIRST"</c>
        /// OK, the printed alternative stack <c>FIRST | LAST | KEY …</c>) — a COBOL-2002 introduction. FIRST and
        /// LAST are ONE construct gated once, and §2023:14.9.41.3 SR2 ("If the organization of the file referenced by
        /// file-name-1 is sequential, either the FIRST or the LAST phrase shall be specified" —
        /// <c>cite.py --check 14.9.41.3</c> OK) makes the phrase MANDATORY on a sequential file rather than
        /// different there, so the gate cannot depend on the organization and must not be reachable only through
        /// the arm that resolves one.</summary>
        public override object? VisitStartStatement(CobolParserCore.StartStatementContext ctx)
        {
            if (ctx.FIRST() is not null || ctx.LAST() is not null)
                Check(Constructs.StartFirstLast2002, $"START {(ctx.LAST() is not null ? "LAST" : "FIRST")}");
            return base.VisitChildren(ctx);
        }

        /// <summary>START … KEY … WITH LENGTH (ISO §2023:14.9.41.2 — the printed <c>[ WITH LENGTH
        /// arithmetic-expression-1 ]</c> bracket; <c>cite.py --check 14.9.41.2 "arithmetic-expression-1"</c> OK
        /// lands on that very line — quote the operand, not <c>"WITH LENGTH"</c>, which the underline markup
        /// splits) — a COBOL-2002 introduction, one Check per phrase. Its own
        /// override rather than a branch of the START one because <c>startWithLength</c> is its own grammar rule
        /// with exactly one use site (<c>startKeyPhrase</c>), so presence IS the gate. §2023:14.9.41.3 SR8 ("If the
        /// LENGTH phrase is specified, file-name-1 shall reference a file with indexed organization" —
        /// <c>cite.py --check 14.9.41.3 "If the LENGTH phrase is specified, file-name-1 shall reference a file
        /// with indexed organization"</c> OK) restricts the phrase to indexed organization; that is a SYNTAX RULE
        /// the binder reports separately and NOT this gate's business — an ill-organized START must still name the
        /// edition of the phrase it wrote.</summary>
        public override object? VisitStartWithLength(CobolParserCore.StartWithLengthContext ctx)
        {
            Check(Constructs.StartWithLength2002, "the START … WITH LENGTH phrase");
            return base.VisitChildren(ctx);
        }

        /// <summary>START … KEY with a REVERSE-SEARCH relational operator — LESS, NOT GREATER or LESS OR EQUAL,
        /// symbols included — a COBOL-2002 introduction (start-reverse-operators-2002, kb/Work PB370). ISO
        /// §2023:14.9.41.4 splits the operator set by search direction: GR9 b) (<c>cite.py --check 14.9.41.4 "If the
        /// relational operator is LESS, NOT GREATER, or LESS OR EQUAL, the file position indicator is set to the
        /// relative record number of the first logical record in the file whose key satisfies the comparison
        /// searching the file in reverse order"</c> OK) for a relative file and GR17 d) (<c>cite.py --check
        /// 14.9.41.4 "If the relational operator is LESS, NOT GREATER, or LESS OR EQUAL, the file is searched in
        /// reverse order"</c> OK) for an indexed one, and §2023:A.3 item 39 (<c>cite.py --check A.3 "the relational
        /// operators LESS, NOT GREATER, or LESS OR EQUAL in the START statement are dependent on the capabilities of
        /// the processor"</c> OK) binds that set to READ … PREVIOUS as ONE reverse-access capability — the
        /// capability <see cref="VisitReadDirection"/> gates at 2002. The operator is folded by
        /// <see cref="RelationalOperators.Of"/>, the fold the binder gives the same START
        /// (<c>KeyedIoBinder</c>), so "reverse" is decided once: <see cref="RelationalOperator.Less"/> and
        /// <see cref="RelationalOperator.LessOrEqual"/> are exactly GR9 b)'s LESS / NOT GREATER / LESS OR EQUAL, and
        /// NOT LESS (<see cref="RelationalOperator.GreaterOrEqual"/>) stays in the COBOL-85 forward set. On
        /// the parse arm, like its two START siblings, because the operator is a PARSE fact: an ill-organized or
        /// unbindable START still names the edition of what it wrote.</summary>
        public override object? VisitStartKeyPhrase(CobolParserCore.StartKeyPhraseContext ctx)
        {
            var op = ctx.comparisonOperator();
            if (RelationalOperators.Of(op) is RelationalOperator.Less or RelationalOperator.LessOrEqual)
                Check(Constructs.StartReverseOperators2002,
                    "START … KEY " + string.Join(" ", op.children.Select(t => t.GetText())));
            return base.VisitChildren(ctx);
        }

        /// <summary>READ … PREVIOUS (ISO §2023:14.9.30.2 Format 1 braces) — a COBOL-2002 introduction. The gate is on
        /// the PREVIOUS alternative of <c>readDirection</c> only: NEXT is the non-underlined default alternative
        /// (§2023:14.9.30.3 SR8 — <c>cite.py --check 14.9.30.3 "the PREVIOUS phrase"</c> OK: "If neither the NEXT
        /// phrase nor the PREVIOUS phrase is specified and ACCESS MODE SEQUENTIAL is specified … the NEXT phrase
        /// is implied"), so an implied direction is not a written phrase and does not gate. ONE override serves
        /// the sequential and the keyed READ alike — <c>readDirection</c> has a single use site — which is the
        /// organization-independence kb/Work PB334 won for the bound arm, now unconditional.</summary>
        public override object? VisitReadDirection(CobolParserCore.ReadDirectionContext ctx)
        {
            if (ctx.PREVIOUS() is not null)
                Check(Constructs.ReadPrevious2002, "READ … PREVIOUS");
            return base.VisitChildren(ctx);
        }

        /// <summary>READ … ADVANCING ON LOCK (ISO §2023:14.9.30.2 bracket 1) — the SAME COBOL-2002 record-lock
        /// introduction as <see cref="VisitRecordLockPhrase"/> and <see cref="VisitReadIgnoringLock"/>, and the
        /// last of the three printed lock spellings to reach the parse arm. ⛔ Until kb/Work PB353 this ONE
        /// construct id fired from BOTH arms — two of its three spellings on recognition, this one on
        /// <c>BoundRead.AdvancingOnLock</c> / <c>BoundKeyedRead.AdvancingOnLock</c> — which is precisely the "a Check for any one construct fires from
        /// EXACTLY one arm" invariant this pass documents, broken. §2023:14.9.30.3 SR6 ("None of the phrases ADVANCING,
        /// AT END, NEXT, NOT AT END, or PREVIOUS shall be specified if ACCESS MODE RANDOM is specified in the file
        /// control entry for file-name-1" — <c>cite.py --check 14.9.30.3 "ADVANCING"</c> OK) restricts WHERE the
        /// phrase may be written; <c>Validation.CheckReadRandomAccessPhrases</c> reports that from the binder, and
        /// the EDITION of the phrase is not conditional on the access mode the binder resolves.
        /// The where-string is the bound arm's, not the retention phrase's — the two are distinct occurrences and
        /// a READ writing both still reports the introduction once per phrase.</summary>
        public override object? VisitReadAdvancingOnLock(CobolParserCore.ReadAdvancingOnLockContext ctx)
        {
            Check(Constructs.RecordLockPhrase2002, "the READ … ADVANCING ON LOCK phrase");
            return base.VisitChildren(ctx);
        }

        // ── Step 14h.4b: the boolean-operator gate (the delicate case) ──────────────────────────────────────────
        // The boolean OPERATORS gate is detected at the primaryCondition / computeStatement ALTITUDE with a
        // whole-subtree operator scan (BooleanOperatorGate) — never per booleanExpression node: the tiers nest via parentheses /
        // the relation form, so a per-node gate would over-count. The national and boolean LITERAL gates are not here: a
        // literal's format is a property of its token, gated position-blind by LiteralScreen.GateFormat (kb/Work PB5416).

        /// <summary>⭐ THE boolean-operator introduction gate — ONE rule, called once per GRAMMAR SITE that hosts
        /// a top-level <c>booleanExpression</c>. B-AND/B-OR/B-XOR/B-NOT are a COBOL-2002 introduction (ISO
        /// §2023:8.7.2) and the four boolean SHIFT operators a COBOL-2023 one (§2023:8.8.2 GR8).
        /// <para>⚠ THE GATE IS PER-SITE, NOT PER-NODE, AND THAT IS DELIBERATE: the <c>booleanExpression</c>
        /// tiers nest through parentheses and through the relation form, so a gate hanging off the tier rule
        /// itself would fire once per nesting level and multiply the diagnostic. Passing a site's operand(s)
        /// here fires exactly once for that site, matching the binder's own altitude
        /// (<c>HasBoolOp</c> in ConditionBinder.BindPrimaryBoolean).</para>
        /// <para>⛔ IT WAS COPIED PER SITE UNTIL PB46 ADDED A THIRD ONE. Two identical four-line bodies is the
        /// point at which a new grammar site silently ships UNGATED — a 2023 shift operator accepted under
        /// <c>--std 2002</c>. The hosting sites are enumerated by <c>BooleanExpressionGateSiteDriftTests</c>,
        /// which reads the .g4 files, so a fourth one fails a test instead of passing silently.</para>
        /// <para>⛔ THE BODY IS <see cref="BooleanOperatorGate"/>, SHARED WITH THE DIRECTIVE STAGE (kb/Work PB1370): a
        /// compile-time boolean expression is a site too, and it is parsed from a directive fragment this walk never
        /// reaches, so the conditional-compilation stage asks the same body there.</para></summary>
        private void GateBooleanOperators(params CobolParserCore.BooleanExpressionContext?[] operands) =>
            BooleanOperatorGate.Check(_p._edition, _p._sink, operands);

        /// <summary>Site — the ONE activation-argument operand brace, <c>expressionArgument</c> (kb/Work PB6437): CALL's
        /// keyword-less and BY CONTENT boolean-expression-1 (§2023:14.9.4.2 Format 2; fix-queue PB46, kb/Work PB130), the INVOKE
        /// statement's keyword-less and BY CONTENT boolean-expression-1 (§2023:14.9.23.2; PB46), and the inline method
        /// invocation's (§2023:8.4.3.4.2, whose §2023:8.4.3.4.4 GR1 makes them INVOKE's arguments; kb/Work PB428). Four
        /// overrides gated these one rule-copy each until the brace became one rule. The BooleanOperators2002 half is
        /// unreachable for the INVOKE forms (the constructs are themselves 2002) but live for CALL; the SHIFT half is live
        /// everywhere: <c>BY CONTENT B1 B-SHIFT-L 2</c> is a 2023 operator inside a 2002 statement.</summary>
        public override object? VisitExpressionArgument(CobolParserCore.ExpressionArgumentContext ctx)
        {
            GateBooleanOperators(ctx.booleanExpression());
            return base.VisitChildren(ctx);
        }

        /// <summary>The omitted-argument facility's callee surfaces (kb/Work PB133 wave C) — COBOL-2002 introductions on
        /// one construct row: the OPTIONAL formal-parameter phrase (§2023:14.2.2) and the §2023:8.8.4.8 omitted-argument condition.
        /// The CALL's OMITTED argument is CallBinder.Format1Narrowing's (kb/Work PB4503).</summary>
        public override object? VisitUsingParameter(CobolParserCore.UsingParameterContext ctx)
        {
            if (ctx.OPTIONAL() is not null)
                Check(Constructs.OmittedArguments2002, "the OPTIONAL formal parameter");
            return base.VisitChildren(ctx);
        }

        /// <summary>PROCEDURE DIVISION USING … [BY] REFERENCE (ISO §2023:14.2.1 using-phrase) — a COBOL-2002 introduction,
        /// the twin of <see cref="VisitUsingByValue"/>: the 1985 header is <c>PROCEDURE DIVISION [USING {data-name-1} ...]</c>
        /// with no BY phrase (§1985:X.5.1, kb/Work PB5901). Fires on recognition of REFERENCE, once per phrase; the
        /// node exists only when REFERENCE is written, so a plain <c>USING L1</c> never reaches it.</summary>
        public override object? VisitUsingByReference(CobolParserCore.UsingByReferenceContext ctx)
        {
            Check(Constructs.PdHeaderByReference2002, "the PROCEDURE DIVISION USING BY REFERENCE phrase");
            if (ctx.OPTIONAL() is not null)
                Check(Constructs.OmittedArguments2002, "the OPTIONAL formal parameter");
            return base.VisitChildren(ctx);
        }

        public override object? VisitComparisonExpression(CobolParserCore.ComparisonExpressionContext ctx)
        {
            if (ctx.OMITTED() is not null)
                Check(Constructs.OmittedArguments2002, "the omitted-argument condition");
            return base.VisitChildren(ctx);
        }

        /// <summary>Site 1 — a boolean expression in a CONDITION (§2023:8.8.4.2.2 relation / §2023:8.8.4.3 simple
        /// condition). A B-op-free comparison uses the untouched shared comparison rule and never enters here.</summary>
        public override object? VisitPrimaryCondition(CobolParserCore.PrimaryConditionContext ctx)
        {
            GateBooleanOperators(ctx.booleanExpression());
            return base.VisitChildren(ctx);
        }

        /// <summary>Site — an EVALUATE selection SUBJECT that is boolean-expression-1 (§2023:14.9.13.2; kb/Work PB1412).
        /// The same introduction gates as every other host: the operators (2002) and the shifts (2023).</summary>
        public override object? VisitEvaluateSubject(CobolParserCore.EvaluateSubjectContext ctx)
        {
            GateBooleanOperators(ctx.booleanExpression());
            return base.VisitChildren(ctx);
        }

        /// <summary>Site — an EVALUATE selection OBJECT that is boolean-expression-2 (§2023:14.9.13.2; kb/Work PB1412). The
        /// partial-expression object's gate is the binder's (<c>EvaluateBinder</c>'s partial-expression arm), because
        /// three parses make that one form and only the bound symbol tells a bare class-name from identifier-2
        /// (kb/Work PB5179, PB843).</summary>
        public override object? VisitEvaluateWhenItem(CobolParserCore.EvaluateWhenItemContext ctx)
        {
            GateBooleanOperators(ctx.booleanExpression());
            return base.VisitChildren(ctx);
        }

        /// <summary>Site 2 — the COMPUTE Format 2 RHS (ISO §2023:14.9.8). The F1 arithmetic alternative has no
        /// <c>booleanExpression</c>.</summary>
        public override object? VisitComputeStatement(CobolParserCore.ComputeStatementContext ctx)
        {
            GateBooleanOperators(ctx.booleanExpression());
            return base.VisitChildren(ctx);
        }

        /// <summary>§2023:14.9.23.2's OMITTED operand of the INVOKE statement (kb/Work PB757), on the same construct row as
        /// CALL's twin. The argument's boolean operators are gated at <see cref="VisitExpressionArgument"/>.</summary>
        public override object? VisitInvokeArgument(CobolParserCore.InvokeArgumentContext ctx)
        {
            if (ctx.OMITTED() is not null)
                Check(Constructs.OmittedArguments2002, "the OMITTED argument");
            return base.VisitChildren(ctx);
        }

        /// <summary>An intrinsic-function ARGUMENT that is a boolean expression (§2023:8.4.3.2.3 SR8; kb/Work PB65 —
        /// `INTEGER-OF-BOOLEAN(BIT-A B-AND BIT-B)`): the same boolean-operator introduction gates as every other
        /// boolean-expression site (the 2002 data / the 2023 shift operators).</summary>
        public override object? VisitFunctionArgument(CobolParserCore.FunctionArgumentContext ctx)
        {
            GateBooleanOperators(ctx.booleanExpression());
            return base.VisitChildren(ctx);
        }

        /// <summary>A concatenation expression — the <c>&amp;</c> operator joining literals (ISO §2023:8.8.3) — is a
        /// COBOL-2002 introduction (concat-operator-2002; roadmap D6). POSITION-BLIND:
        /// §2023:8.8.3.3 GR3 lets a concat stand anywhere a literal may (VALUE clauses,
        /// SPECIAL-NAMES operands, statement operands, FUNCTION arguments), and no data-side gate covers the
        /// construct — recognition of the parse node IS the one funnel. One Check per concatenation
        /// expression; the &amp; token appears in no other rule, so recognition is exact. The §2023:8.8.3.2 SR
        /// checks (same class / no ALL figurative / 8,191 cap) are the binder's ConcatFolder — edition-
        /// invariant semantics, not gates.</summary>
        public override object? VisitConcatenationExpression(CobolParserCore.ConcatenationExpressionContext ctx)
        {
            Check(Constructs.ConcatOperator2002, "a concatenation expression (the & operator)");
            return base.VisitChildren(ctx);
        }

        /// <summary>A STRING statement whose DELIMITED phrase is OMITTED — ISO §2023:14.9.43.3 SR9, "The DELIMITED phrase may
        /// be omitted only immediately preceding the INTO phrase. If it is omitted, DELIMITED BY SIZE is implied" — is a
        /// post-1985 form (string-delimited-omitted-2002; VCR row 7.31, kb/Work PB1567): COBOL-85's STRING closes every
        /// sending group with its DELIMITED phrase. The omission is visible in exactly one place, the LAST sending phrase
        /// (an earlier phrase with no DELIMITED of its own belongs to the next one's, SR9's own reading), and is
        /// reported there.</summary>
        public override object? VisitStringStatement(CobolParserCore.StringStatementContext ctx)
        {
            if (ctx.stringSendingPhrase() is [.., { } last] && last.delimitedByPhrase() is null)
            {
                using var _ = Sink.At(last);
                Check(Constructs.StringDelimitedOmitted2002, "a STRING statement with no DELIMITED phrase before INTO");
            }
            return base.VisitChildren(ctx);
        }

        /// <summary>The relational operator <c>&lt;&gt;</c> — "an abbreviation for NOT EQUAL" (ISO §2023:8.7.5.2 SR11), a special
        /// character word of §2023:8.3.2.4.2 SR2) — is a COBOL-2014 introduction (not-equal-operator-2014, kb/Work PB1459,
        /// PB3604): the COBOL-85 operators are the GREATER / LESS / EQUAL forms, their symbols and NOT, the 2002 text's
        /// clause 8.7.5.2 ends its abbreviation rules at <c>&lt;=</c> (§2002:8.7.5.2 SR8), and §2014:E.3 item 23 adds
        /// "The symbol &lt;&gt; … as an extended relational operator" (kb/Work PB3965). The one arm that answers for
        /// every relation condition, because <c>comparisonOperator</c> is the only rule that spells the NOTEQUAL token.
        /// One Check per operator written; the word forms (<c>NOT EQUAL TO</c>, <c>NOT =</c>) are COBOL-85 and never reach it.
        /// The body is <see cref="RelationalOperatorGate"/>, shared with the directive stage: a <c>&gt;&gt;IF</c> relation is
        /// a fragment this walk never reaches (kb/Work PB3604).</summary>
        public override object? VisitComparisonOperator(CobolParserCore.ComparisonOperatorContext ctx)
        {
            RelationalOperatorGate.Check(_p._edition, _p._sink, ctx);
            return base.VisitChildren(ctx);
        }


        // Which cobolWord token TYPES the funnel checks POSITION-BLIND (P2.4, refined — DEVLOG 585): IDENTIFIER
        // occurrences are ALWAYS genuine words (the lexer didn't tokenize them), and they carry the whole
        // newly-reserved payload (the Annex-E 2023 additions lex as IDENTIFIER). The six EC-band tokens are ALSO
        // checked everywhere — §2023:8.9-reserved since 2002 (except the context-sensitive STATEMENT, inert in the
        // table) and their keyword uses parse through dedicated statement rules, never a name slot. The REMAINING
        // allowlisted tokens (the screen/report/OPTIONS bands: COL, COLUMN, AUTO, …) are checked POSITION-AWARE
        // instead (the P2.8 W2 adversarial review of the former blanket exclusion): the permissive grammar can
        // bind their KEYWORD occurrences into optional entry-name slots (RW104A binds the report COLUMN clause's
        // keyword into the report-group entry-name slot), so a position-blind check false-rejects conforming
        // CCVS-85 programs. They reject only in a position provably a user-word use — IsProvableUserWordPosition.
        private static readonly HashSet<int> CheckedTokenTypes =
        [
            CobolLexer.IDENTIFIER,
            CobolLexer.RAISE, CobolLexer.RAISING, CobolLexer.RESUME,
            CobolLexer.CONDITION, CobolLexer.EC, CobolLexer.STATEMENT,
            // The 2023 logical-operator words (the W3 XOR regating, VCR rows 32/41): admitted to cobolWord as
            // user words below 2023; their keyword occurrences parse through the operator alternative, never a
            // name slot — so, like the EC band, they are position-safe to check everywhere.
            CobolLexer.XOR, CobolLexer.EXCLUSIVE_OR,
            // The 2002 boolean operators (ISO §2023:8.7.2): user words at 85, funnel-0901'd at ≥2002. Their keyword
            // occurrences parse only through the booleanExpression tiers, never a name slot — position-safe.
            CobolLexer.B_AND, CobolLexer.B_OR, CobolLexer.B_XOR, CobolLexer.B_NOT,
            // The 2002 GROUP-USAGE clause word (ISO §2023:13.18.29; D20/PB79): a user word at 85, funnel-0901'd at ≥2002.
            // Its keyword occurrence parses only through groupUsageClause, never a name slot — position-safe.
            CobolLexer.GROUP_USAGE,
            // The 2002 file-sharing §2023:8.9-reserved words (SHARING/RETRY/UNLOCK): user words at 85, 0901'd ≥2002.
            // Keyword occurrences parse only through the gated sharing/lock rules, never a name slot.
            CobolLexer.SHARING, CobolLexer.RETRY, CobolLexer.UNLOCK,
            // The X3.23-1985 notInGrammar 85-acceptance words (VCR Table 7 rows 7.15–7.18): '85-reserved, user
            // words at later editions per the §2023:8.9 table (RERUN/ENTER free ≥2002, DEBUGGING ≥2014, the rest
            // ≥2023). Their keyword occurrences parse through dedicated rules, never a name slot.
            CobolLexer.FACTORY,   // §2023:11.4 (2002+): keyword slots are factoryParagraph/END FACTORY/FACTORY OF only — position-blind safe (the EC-band argument)
            CobolLexer.OVERRIDE,  // §2023:11.7 (2002+): the METHOD-ID attribute slot is a direct token — position-blind safe
            CobolLexer.GET, CobolLexer.PROPERTY, CobolLexer.INTERFACE,   // §2023:11.6/§2023:11.7/§2023:13.18.42 (2002+): keyword slots are direct tokens — position-blind safe. IMPLEMENTS is §2023:8.10 context-sensitive: NEVER here.
            CobolLexer.PROTOTYPE, // §2023:11.5 (2002+): the keyword occurs only in the functionIdParagraph `IS PROTOTYPE` tail — a direct token, never a name slot — position-blind safe (the UDF-3 wave)
            CobolLexer.CONSTANT,  // §2023:13.10/§2023:13.18.15 (2002+): keyword slots are the constantEntryBody head and `CONSTANT RECORD` — direct tokens, never a name slot — position-blind safe (P10 Step 15; the PROTOTYPE precedent)
            CobolLexer.AS,        // §2023:13.10 (2002+): the sole keyword slot is the constantEntryBody `AS` — a direct token, never a name slot — position-blind safe (the CONSTANT twin)
            CobolLexer.PROGRAM_POINTER,  // §2023:13.18.60 (2002+): the sole keyword slot is the programPointerUsage head — a direct token — position-blind safe (P10 Step 7)
            CobolLexer.FUNCTION_POINTER, // §2023:13.18.60 (2014+): the sole keyword slot is the functionPointerUsage head — a direct token — position-blind safe (P10 Step 7)
            CobolLexer.RERUN, CobolLexer.ENTER, CobolLexer.EVERY, CobolLexer.CLOCK_UNITS,
            CobolLexer.DEBUGGING, CobolLexer.REFERENCES, CobolLexer.PROCEDURES,
        ];

        /// <summary>
        /// The §2023:8.9 reserved-word funnel (P2.4): every user-defined word reaches the tree through the
        /// <c>cobolWord</c> rule — IDENTIFIER plus the allowlisted context-keyword tokens — so ONE text-based
        /// check here covers 2023-new words that lex as IDENTIFIER (COMMIT, FINALLY, …) AND the EC-band tokens
        /// the 2023 edition reserves (RAISE/RAISING/RESUME/CONDITION/EC). The grammar stays a permissive superset
        /// ("legal user word at every edition"); this arm enforces per edition — position-blind for
        /// <see cref="CheckedTokenTypes"/>, position-AWARE for every other allowlisted context keyword
        /// (<see cref="IsProvableUserWordPosition"/> — the P2.8 W2 subset). Only high-confidence rows reject
        /// (<see cref="ReservedWordSet.RejectsAt"/> — the conservative policy); severity routes through
        /// <see cref="EditionSeverityPolicy"/> (error strict / warning permissive, the 0901 band row).
        /// </summary>

        public override object? VisitCobolWord(CobolParserCore.CobolWordContext ctx)
        {
            // §2023:8.3.2.1 word-length ceiling — a COBOL word is "not more than 63 characters" at COBOL-2023; the
            // limit was 31 in 2002/2014 and 30 in 1985 (E.3.3 item 11: a 2023 RELAXATION — the OPPOSITE direction
            // from a new-feature introduction gate, so it is NOT a 0900 construct). Fire below 2023 for 32–63-char
            // words, and at EVERY edition for >63 (a hard cap). Checked for every COBOL word regardless of role
            // (reserved words are all short — only user-defined words reach the limit); deduped per distinct word.
            // A word the CLIENT wrote into an expansion's text (an actual, the renamed header) is the written tree's to judge, where the
            // client wrote it: this walk of the expansion's text must not report it again at the EXPANDS entry (kb/Work PB4721).
            if (clientWritten.Contains(ctx.Start)) return base.VisitChildren(ctx);
            string raw = ctx.Start.Text;
            int max = CobolWordRule.MaxLength(_p._edition.Year);   // ONE ceiling — the directive stages share it
            // §2023:8.3.2.1's OTHER half — the word CHARACTER SET (fix-queue R02; the underscore's 2002 gate, the extended
            // letters' 2002 gate and Annex B.3 — kb/Work PB1402) — is asked of every word the LEXER produced, in
            // WordCharacterScreen (Frontend), not here: this funnel walks the parse tree and so never ran on a source
            // that does not parse (kb/Work PB3845).
            if (CobolCharacterRepertoire.LengthInCharacters(raw) > max && (_overlongWords ??= []).Add(CobolNames.Fold(raw)))
                _p._sink.Report(new EditionDiagnostic(DiagnosticCatalog.WordLengthExceeded.Code,
                    EditionSeverity.Error, DiagnosticCatalog.WordLengthExceeded.Id,
                    CobolWordRule.LengthViolation(raw, _p._edition.Year)!, "", _p._edition.Cite("§1985:IV.4.2.2.1", "ISO §2023:8.3.2.1")));
            if (!CheckedTokenTypes.Contains(ctx.Start.Type) && !IsProvableUserWordPosition(ctx))
                return base.VisitChildren(ctx);
            string word = CobolNames.UpperFold(ctx.Start.Text);
            // A BARE word argument of a function reference may be a §15 PHRASE WORD (FIND-STRING ANYCASE,
            // CONVERT HEX/NAT/ANUM/BYTE, MODULE-NAME CURRENT/ACTIVATING/NESTED/STACK/TOP-LEVEL, …) — a use OF
            // the reserved word, not a user-defined-word use (§2023:8.4.3.2.3 SR8 + the per-function §15 argument
            // rules; the EXCEPTION-OBJECT precedent below). The position is NOT provable: only the sole-word
            // shape skips — a subscripted/qualified/compound argument is provably an operand and stays
            // funneled, and a genuine data-item collision is still caught at its DECLARATION slot. (P7
            // Step 12: arguments parse as real trees, so phrase words reach cobolWord — the former SUB-token
            // capture never surfaced them here.)
            if (IsBareFunctionArgumentWord(ctx))
                return base.VisitChildren(ctx);
            // ⛔ NO KEYWORD SLOT IS EXEMPTED HERE, AND THE ABSENCE IS THE DESIGN (kb/Work PB764). This method used to
            // carry a LADDER — six `ctx.Parent is …Context` arms (ENTRY-CONVENTION, CALL AS NESTED, the SPECIAL-NAMES
            // LOCALE clause, ALPHABET IS LOCALE, PICTURE LOCALE, CHARACTER CLASSIFICATION) and an ancestor walk over
            // SET LOCALE — each saying "this cobolWord is the general format's own keyword, not a name". A keyword
            // standing where its format prints it is a use OF the word (ISO §2023:5.2.2 / §2023:5.2.3), outside §2023:8.3.2.1 SR1
            // entirely; but a list of the places that happens is exactly what forgot `SORT … WITH DUPLICATES IN ORDER`
            // for two trains (kb/Work PB704). Those keywords now parse as `formatWord` — IDENTIFIER, never cobolWord —
            // so this funnel does not meet them BY CONSTRUCTION, and the next general format that spells a keyword by
            // text needs no C# here (`FormatWordDriftTests` fails if it borrows cobolWord instead).
            // ⚠ The ladder was also WRONG in two slots: it exempted ENTRY-CONVENTION's entry-convention-name-1 and the
            // LOCALE clause's external-locale-name-1, which are SYSTEM-NAMES (§2023:8.3.2.3.1) — and §2023:8.3.2.1 SR1 forbids
            // a reserved word as a system-name exactly as it does as a user-defined word. They reach the funnel now.
            // What remains below is not position-keyed. A DECLINED construct is refused whole by the pass that owns it, and THIS walk never
            // enters one: VisitChildren above skips every node DeclinedFacilityPass.IsDeclined answers for, so a word inside a declined
            // construct cannot reach this funnel and needs no per-word ancestor walk to the root (kb/Work PB6819).
            // EXCEPTION-OBJECT ANYWHERE INSIDE A STATEMENT is a reference to the PREDEFINED OBJECT REFERENCE
            // (§2023:8.4.3.6), never a user-defined word: §2023:8.4.3.6.3 SR2 declares the name ("implicitly described as
            // class object and category object reference, as an external data item, and as a universal object
            // reference") and the §2023:8.9 reservation is exactly what makes the reference unambiguous — a program
            // CANNOT have defined a word with this spelling, so there is no user-defined word to complain about.
            // ⛔ THIS USED TO BE A POSITION WALK (an `objectReference` / SET-statement ancestor), i.e. a
            // THIRD opinion about what the name is, narrowed to the one statement that could bind it — so
            // `MOVE U TO EXCEPTION-OBJECT` and `IF EXCEPTION-OBJECT = NULL` each drew "'EXCEPTION-OBJECT' is a
            // reserved word and cannot be used as a user-defined word" beside "'EXCEPTION-OBJECT' is not
            // defined", a pair of contradictory falsehoods. The RESOLVER now knows the register
            // (ReferenceResolver → ExceptionObjectPlace) and the receiving chokepoint screens §2023:8.4.3.6.3 SR1, so
            // every statement position is bound by rule and the funnel has nothing to add (kb/Work PB922).
            // A DECLARATION still keeps the funnel: the walk stops at the enclosing statement, and a data
            // description entry has none — which is what must reject `01 EXCEPTION-OBJECT PIC X.`
            if (Binding.Procedure.Verbs.OoBinder.OoIsExceptionObject(ctx.Start.Text, _cobolWords))
                for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
                    if (a is CobolParserCore.StatementContext)
                        return base.VisitChildren(ctx);
            // Under WITH DEBUGGING MODE a DEBUG-* occurrence is the X3.23-1985 REGISTER (DEBUG-ITEM family), not a
            // user-defined word — a legal '85 reference to the now-modeled debug facility (VCR Table 7 row 7.17;
            // the switch-ABSENT case never gets here — comment treatment skips the section body). The binder
            // resolves it to a DebugRegisterPlace, so ACCEPT it here (no §2023:8.9 violation, no not-implemented note).
            // ⛔ ONLY AS A REFERENCE: a DECLARATION (`02 DEBUG-NAME PIC X.`) has no enclosing statement and keeps the
            // funnel, because DEBUG-NAME and its family are reserved at COBOL-85 (kb/Work PB4903, review R1-1): the register
            // exempts the reference, never a user-defined word of the same spelling.
            if (_debuggingModeDeclared && word.StartsWith("DEBUG-", StringComparison.Ordinal))
                for (Antlr4.Runtime.RuleContext? a = ctx.Parent; a is not null; a = a.Parent)
                    if (a is CobolParserCore.StatementContext)
                        return base.VisitChildren(ctx);
            FlagReservedUserWord(word, ctx.Start);
            return base.VisitChildren(ctx);
        }

        /// <summary>⛔ THE ONE §2023:8.9 reserved-word report — both walks that can reach a user-defined-word
        /// position call it, so the message, the code, the once-per-word suppression and the severity have a
        /// single definition (<c>feedback_one_rule_one_place</c>; it was written out twice, and the second copy
        /// is exactly where a fix would have been forgotten).
        /// <para>The severity routes through the ONE policy and the VERDICT is COMPUTED from the word's own
        /// reservation interval, never asserted here. Hard-coding <c>Removed</c> made <c>--permissive</c> accept
        /// a RE-RESERVED word (RECEIVE, END-RECEIVE) as a user-defined word at COBOL-85, where the '85
        /// communication module reserves it and no conforming '85 program could contain one — a
        /// not-yet-introduced construct getting the migration mode's leniency (CA14's policy; these two were
        /// found by the introduction-axis theory the fix added).</para></summary>
        /// <para><paramref name="word"/> is the Annex C fold the reservation is looked up by and the once-per-word key;
        /// <paramref name="token"/> is the word's token. Its spelling (<c>CobolKeywords.Spelling</c> of the SOURCE's extent,
        /// <c>WrittenSource.Of</c>: the letters the source writes, the basic ones upper-cased; a synonym the lexer retyped to its
        /// original's keyword token carries the original's text, kb/Work PB4573) is read only once the word is rejected, so a
        /// word the funnel accepts allocates nothing (kb/Work PB4591); the message names it (kb/Work PB4312: a word
        /// a <c>&gt;&gt;COBOL-WORDS RESERVE</c> made reserved, written <c>CAFÉ</c>, was named by its fold, <c>'CAFé'</c>).</para>
        /// <para>⛔ A KEYWORD TOKEN IS ASKED OF <see cref="ReservedWordSet.KeywordToken"/>, NOT OF THE SET'S DE-RESERVATIONS
        /// (kb/Work PB4589). The lexer's retype has already applied the directive to it: a de-reserved word is an
        /// <c>IDENTIFIER</c>, and a synonym (EQUATE literal-2, SUBSTITUTE literal-5) is its original's keyword token carrying the
        /// original's text (kb/Work PB4573), the original the synonym STANDS FOR and so is reserved with (ISO §2023:7.3.10.4 GR2,
        /// GR4; §2023:8.3.2.1 SR1). The suppression of a SUBSTITUTE'd original (literal-4, a user-defined word now, GR4) is the
        /// right answer for the word the source writes as an <c>IDENTIFIER</c> and the wrong one for the synonym that replaced
        /// it: asking it of the original's text read <c>01 RCV</c> after <c>SUBSTITUTE "RECEIVE" BY "RCV"</c> as a user word.
        /// The view keeps the RESERVE layer (GR5), which names words the lexer may well have a token for (REMARKS, PACKED).
        /// The parser's gate reads the generated table through the same once-only rule
        /// (<c>CobolParserCoreBase.userWordHere</c>).</para>
        /// <para>A synonym the gate ADMITTED (<c>--permissive</c> restoring the pre-removal reading of a word §2023:8.9 took away) is
        /// an <c>IDENTIFIER</c> whose text is still the original's, and is the same synonym: when the suppression alone is what
        /// stops the original rejecting, the source's own spelling says whether the token is the freed original or its synonym
        /// (<see cref="CobolWordsMap.SynonymOf"/>). The common case allocates nothing.</para>
        private void FlagReservedUserWord(string word, Antlr4.Runtime.IToken token)
        {
            var reserved = token.Type == CobolLexer.IDENTIFIER && !IsSynonymOfAFreedWord(word, token)
                ? _reservedWords : _reservedWords.KeywordToken;
            if (!reserved.RejectsAt(word, _p._edition.Year) || !(_flaggedWords ??= []).Add(word)) return;
            _p.ReportReservedWord(reserved, word,
                ReservedWordSet.UserWordViolationMessage(CobolKeywords.Spelling(WrittenSource.Of(token)), _cobolWords, _p._edition.Year));
        }

        /// <summary>True when <paramref name="token"/>, an <c>IDENTIFIER</c> whose Annex C fold is <paramref name="word"/>, is the
        /// SYNONYM of a word this compilation group's suppression freed (SUBSTITUTE literal-4 to literal-5) rather than the freed
        /// word itself: only a suppressed word §2023:8.9 reserves can be asked, so the source spelling is read for it alone.</summary>
        private bool IsSynonymOfAFreedWord(string word, Antlr4.Runtime.IToken token)
            => !_reservedWords.RejectsAt(word, _p._edition.Year) && _reservedWords.KeywordToken.RejectsAt(word, _p._edition.Year)
               && _cobolWords.SynonymOf(CobolKeywords.Spelling(WrittenSource.Of(token))) is not null;

        /// <summary>kb/Work PB137/PB300/PB693/PB4206: the generated <c>reservedGatedWord</c> rule keeps a reservation-gated
        /// word parseable in a USER-DEFINED-WORD slot (a declaration, or a procedure-name reference) at the editions where
        /// §2023:8.9 reserves it, precisely so this funnel can NAME the word — it bypasses cobolWord entirely, so the §2023:8.9
        /// check must meet it here.
        /// <para>⛔ SLOT-LIST-FREE AND WORD-LIST-FREE BY CONSTRUCTION. The arm hangs on the SHARED RULE, not on
        /// the slots that use it: every use of <c>reservedGatedWord</c> is a user-defined-word slot by construction (the
        /// rule exists only to re-admit a word §2023:8.9 forbids as a user-defined word, so its presence in the tree IS
        /// the §2023:8.3.2.1 rule-1 violation), which is why <c>dataName</c>, <c>programName</c> and <c>procedureName</c> all
        /// get their 0901 with no second override — and why the NEXT such slot needs no C# at all (CLAUDE.md rule 5). It
        /// was <c>VisitDataName</c>, reading <c>ctx.reservedGatedWord()</c>, and before that a hand-written
        /// <c>ctx.COMMIT() is not null ? "COMMIT" : …</c> word list that had already gone stale (CRT/CURSOR).
        /// Every alternative of the rule is a SINGLE token, so the subrule's own text IS the word.</para>
        /// <para>FILLER is deliberately NOT reached: it is a separate <c>dataName</c> alternative, and not a
        /// user-defined word at all.</para>
        /// <para>The one SYSTEM-NAME slot that offers the rule, <c>computerName</c> (kb/Work PB5804), takes it only where §2023:8.9
        /// leaves the word free (<c>gatedWordFreeHere</c>), so it never reaches this arm; §2023:8.3.2.1 SR1 bars a reserved word
        /// from a system-name too, so the arm would be right there as well.</para></summary>
        public override object? VisitReservedGatedWord(CobolParserCore.ReservedGatedWordContext ctx)
        {
            FlagReservedUserWord(CobolNames.UpperFold(ctx.GetText()), ctx.Start);
            return base.VisitChildren(ctx);
        }
    }
}
