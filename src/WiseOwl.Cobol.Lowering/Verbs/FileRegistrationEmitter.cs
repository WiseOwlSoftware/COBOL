// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Runtime.IO;
using WiseOwl.Cobol.Lowering.Roslyn;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// Emits a file connector's registration with the runtime: the assignment and executing element, LINAGE, the record areas
/// (national, SAME RECORD AREA, the record-format selector), RERUN, RESERVE, the code set and the sharing mode. One of the
/// parts <see cref="SequentialIoEmitter"/> composes (DESIGN-architecture-review §8.3).
/// </summary>
internal sealed class FileRegistrationEmitter(EmitContext ctx, PlaceTable places, ConditionRenderer conditions, SequentialIoEmitter io)
{

    /// <summary>Emit one <c>Register</c> per SELECTed file (at <c>Main</c> start): a sequential file and a report file here; a relative
    /// or indexed file through <paramref name="keyedIo"/>'s <see cref="KeyedIoEmitter.EmitRegistration"/>, which the caller hands in so
    /// that this emitter holds no reference to the keyed one (the keyed emitter takes this one at construction). The
    /// ASSIGN target becomes a host path at run time (the runtime's <c>ResolveHostPath</c>); the record width is the FD record-area
    /// image width.</summary>
    public void EmitFileRegistration(CodeWriter w, KeyedIoEmitter keyedIo)
    {
        foreach (var file in ctx.Data.Files.Declared)
        {
            if (file.IsSortMerge) continue;   // an SD is the runtime's sort work (ISO §2023:13.4.6; D-SWK) — never a host file
            // ⛔ THE RECORD-LESS ARM IS DECIDED ONCE, ABOVE THE ORGANIZATION SPLIT. Asking it
            // twice would answer differently (the sequential arm registering only a REPORT file, and
            // KeyedIoEmitter.EmitRegistration returning outright), so a legal record-description-less FD
            // (ISO §2023:13.4.5.3 SR3) would produce NO file connector on either arm and its first I-O verb would abort
            // the run unit. Every such FD carries §2023:14.9.30.4 GR6's implied record description, synthesized at
            // bind time (FileControlBinder.MaterializeImpliedRecord), so exactly TWO shapes reach here with no record:
            //   • a REPORT FILE, which legally has none (ISO §2023:9.1.22 / §2023:13.18.46 / §2023:13.4.5.3 SR8) and MUST still
            //     register, or its OPEN falls through to the keyed registries and the report engine's writes go
            //     into a void (the silent-OPEN-no-op hazard, REPORT_WRITER_DESIGN §7); its record width
            //     is the widest hosted report's line width;
            //   • a SELECT with NO file description entry at all, which §2023:13.4.5.4 GR1 leaves connector-less and
            //     the front end has already diagnosed — there is nothing to register.
            if (file.Records.Count == 0)
            {
                if (file.IsReportFile)
                {
                    int width = Math.Max(1, ctx.Data.Reports.Declared
                        .Where(r => ReferenceEquals(r.File, file))
                        .Select(r => r.LineWidth).DefaultIfEmpty(1).Max());
                    // The width is the widest RD's LINE WIDTH, not a record length: the connector is registered as a
                    // file with NO record description, so no rule comparing its bytes with a record length (the
                    // layout notice) applies to it.
                    w.Line($"{RuntimeApi.FileRegisterReport(FileKeyExpr(file), CsLiteral(file.AssignTarget), $"{width}", file.Optional ? "true" : "false", ctx.Data.DialectLevel, CsLiteral(file.SelectName))};");
                    // ⛔ The SAME connector properties every other registration declares: a report
                    // file has input-output areas (§2023:12.4.5.14.3 GR1), §2023:13.4.5.2 Format 3 prints CODE-SET for it
                    // (§2023:13.18.13.4 GR1 converts "during output operations"), and its SELECT is a Format 3 entry
                    // that may write SHARING / LOCK MODE (§2023:12.4.5.15, §2023:12.4.5.9). This arm does not `continue` past
                    // all three: that would write native "ABC" for `FD RPT CODE-SET IS EB REPORT IS R` where the EBCDIC medium
                    // holds C1C2C3, and refuse a reader '61' on a report file declared SHARING WITH ALL OTHER as if it
                    // had written no clause.
                    EmitAreaRegistrations(w, file);
                    EmitSharingRegistration(w, file);
                }
                continue;
            }
            if (!file.IsSequential) { keyedIo.EmitRegistration(w, file); EmitSharingRegistration(w, file); continue; }   // relative/indexed connectors
            bool lineSeq = file.Organization == FileOrganization.LineSequential;
            // A variable-length file registers its record-size bounds (ISO §2023:13.18.43.4 GR9/GR10) — the connector
            // length-frames its records and enforces the GR14 '44' boundary checks.
            // A variable-length record (D-FRA) implies Format 2 (§2023:13.18.43.4 GR5) and reaches past
            // the character area, and so does a Format 2 clause whose integer-3 exceeds every description,
            // so the connector learns the file's largest record (FileModel.RecordReadBound, GR14/GR15's truncation bound)
            // separately from the area width it pads to.
            string vary = file.RecordSizeVaries ? $", {file.VaryMin}, {file.VaryMax}" : "";
            int recordMax = file.RecordReadBound > file.RecordWidth ? file.RecordReadBound : 0;
            w.Line($"{RuntimeApi.FileRegister(FileKeyExpr(file), CsLiteral(file.AssignTarget), $"{file.RecordWidth}", lineSeq ? "true" : "false", file.Optional ? "true" : "false", ctx.Data.DialectLevel, vary, CsLiteral(file.SelectName), recordMax, file.WrittenWithAdvancing)};");
            EmitAreaRegistrations(w, file);
            EmitRecordFormatRegistration(w, file);
            EmitSharingRegistration(w, file);
        }
    }

    /// <summary>⛔ THE EXECUTING RUNTIME ELEMENT'S OWN FILE-STATEMENT OPERANDS — the <c>assign, assignDynamic,
    /// page</c> triple every emitted OPEN (and the SORT/MERGE implicit opens) passes, rendered HERE, inside the
    /// element that runs the statement.
    /// <para><b>The rule.</b> ISO §2023:12.4.5.3 GR3 makes the association an act of the STATEMENT — <i>"The
    /// association occurs at the time of execution of an OPEN, SORT, or MERGE statement that referenced
    /// file-name-1"</i> — and both arms name the element that performs it: a) <i>"identified by the specification
    /// of device-name-1 or the value of literal-1 in the source unit that specifies the OPEN, SORT, or MERGE
    /// statement"</i>, b) <i>"identified by the content of the data item referenced by data-name-1 in the runtime
    /// element that executes the OPEN, SORT, or MERGE statement"</i>. §2023:13.18.34.4 GR6b 1 does the same for the
    /// LINAGE operands at the completion of an OPEN OUTPUT.</para>
    /// <para><b>Why it cannot be installed on the connector.</b> A file connector is not per-element and not
    /// per-activation: an EXTERNAL one is a single object per run unit shared by every describing element
    /// (§2023:13.18.22.4 GR4 a, whose file control entries §2023:12.4.5.3 GR1 b requires only to be CONSISTENT — unlike
    /// GR1 i's FILE STATUS, which must name the same external item), and a RECURSIVE unit's internal one is
    /// unit-scoped last-used state across activations (§2023:8.6.4 / §2023:14.6.2.3.3). A connector-held
    /// closure therefore answered with whichever element/activation installed it LAST, which is the executing one
    /// only by accident. Rendering the operands at the statement makes the right answer structural: the emitting
    /// unit IS the executing element, and the emitted expression reads the LIVE activation's storage.</para>
    /// <para>An unresolvable USING operand falls back to the static specification — <c>COBOL1810</c>/
    /// <c>COBOL1811</c> (§2023:12.4.5.2 SR7) have already rejected the program, so this only keeps emission
    /// total.</para></summary>
    internal string ExecutingElementArgs(FileModel file)
    {
        var (assign, dynamic) = ExecutingAssignment(file);
        return RuntimeApi.ExecutingElementArgs(assign, dynamic, LinageArg(file));
    }

    /// <summary>⛔ THE ONE RENDERING OF THE EXECUTING ELEMENT'S ASSIGN SPECIFICATION (§2023:12.4.5.3 GR3 a)/b)): the
    /// content of data-name-1 when the file control entry writes the USING phrase, else the literal/device value.
    /// Shared by the OPEN entries (<see cref="ExecutingElementArgs"/>) and by the SORT/MERGE statement's association
    /// of its OWN sort-merge file (<see cref="SortEmitter"/>), so the two cannot render the
    /// operand differently.</summary>
    internal (string Assign, bool Dynamic) ExecutingAssignment(FileModel file)
    {
        if (file.AssignUsingItem is { } item && places.OccurrenceOf(item, file.AssignUsingSubscripts) is { } p)
            // OperandText.FieldImage is THE operand-to-character-image renderer for every shape — an elementary
            // alphanumeric leaf reads its carrier, an alphanumeric group its generated AsImage(). No second arm.
            return (OperandText.FieldImage(p), true);
        return (CsLiteral(file.AssignTarget), false);
    }

    /// <summary>The executing element's LINAGE operand values (ISO §2023:13.18.34.4 GR6) as a <c>LinagePage</c>, or
    /// <c>null</c> for an FD with no LINAGE clause. ONE rendering for both operand forms — GR6 a) literals fold to
    /// constants, GR6 b) data-names render this element's field reads, evaluated by the runtime at the three GR6 b)
    /// times (OPEN OUTPUT completion, WRITE ADVANCING PAGE, page-overflow WRITE). Passed by every OPEN and every
    /// sequential WRITE entry, which is what makes the OO path (a class's FD) carry LINAGE for free: the statement
    /// supplies it, so there is no per-registration install for a second emit path to forget.</summary>
    internal string LinageArg(FileModel file) =>
        file.Linage is { } lin
            ? RuntimeApi.LinagePageExpr(io.LinageOpExpr(lin.Body, absent: "0"),
                io.LinageOpExpr(lin.Footing, absent: "null"),           // GR1 — an ABSENT phrase, not the value 0
                io.LinageOpExpr(lin.Top, absent: "0"), io.LinageOpExpr(lin.Bottom, absent: "0"))
            : "null";

    /// <summary>⛔ §2023:14.9.30.4 GR15's RECORD-AREA CATEGORY, told to the connector: "If the
    /// record-area associated with file-name-1 is specified implicitly or explicitly as ALPHANUMERIC, a trailing
    /// space is defined to be the alphanumeric space character. If the record-area associated with file-name-1 is
    /// specified implicitly or explicitly as NATIONAL, a trailing space is defined to be the national space
    /// character." The connector pads a short record to the record width, and it is the only place that knows how
    /// long the physical record was — so it, not the emitter, must know which space to use. The area is national
    /// exactly when a record description is (<see cref="FileModel.RecordAreaIsNational"/> over
    /// <see cref="FileModel.IsNationalRecord"/>, the ONE category reader, never a re-derivation from the leaves).
    /// Emitted only for a national area, so every other program's registration is unchanged byte for byte.
    /// <para>⛔ ANY record description of the FD, not merely the WIDEST one. §2023:13.18.33.4 GR3 —
    /// "Multiple level 1 entries subordinate to a FD or SD entry represent implicit redefinitions of the same
    /// area" (§2023:9.1.2's NOTE says the same) — makes every record description of an FD describe the SAME record
    /// area, so an area one of them declares national IS "specified … as national", which is what the READ's pad and
    /// decoding key on. Keying on <see cref="FileModel.AreaRecord"/> alone read the
    /// category off whichever description happened to be widest: <c>01 L-REC PIC N(4). 01 L-BYTES PIC X(8).</c>
    /// (the shape of golden <c>2002/pb327_national_line_sequential_fill</c>) registered NOTHING, so that file's
    /// READ padded alphanumerically and the record area held half a national position.</para>
    /// <para>⛔ THE FLAG IS THE AREA'S, NEVER A WRITE'S. §2023:14.9.51.4 GR21/GR22 and §2023:14.9.35.4 GR17 key on
    /// <i>record-name-1</i>, which an FD carrying BOTH a national and an alphanumeric record description does not
    /// share with its area, so a WRITE / REWRITE names its own category (<see cref="EmitWrite"/>,
    /// <see cref="EmitRewrite"/>: <c>nationalRecord:</c>) and the connector's trailing-space strip, space fill,
    /// character-set screen and on-medium encoding of a written record never read this flag.</para></summary>
    internal static void EmitNationalAreaRegistration(CodeWriter w, FileModel file)
    {
        if (file.RecordAreaIsNational)
            w.Line($"{RuntimeApi.FileRegisterNationalArea(FileKeyExpr(file))};");
    }

    /// <summary>⛔ THE CONNECTOR PROPERTIES a file description (or, for RESERVE, the file control entry) declares
    /// ABOUT ITS RECORD AREA, ITS INPUT-OUTPUT AREAS AND ITS MEDIUM,
    /// emitted immediately after the registration for every organization alike — ONE call site per registration
    /// so the next such property is a line HERE and not three edits at the registrations (kb/Work PB793).</summary>
    internal static void EmitAreaRegistrations(CodeWriter w, FileModel file)
    {
        EmitNationalAreaRegistration(w, file);   // §2023:14.9.30.4 GR15
        // §2023:14.9.51.4 GR21 / GR22: a RECORD clause WITH the DEPENDING phrase keeps a line sequential
        // record at data-name-1's length — the connector's trailing-space strip is off for it.
        if (file.Varying is { DependingOperand: not null })
            w.Line($"{RuntimeApi.FileRegisterRecordLengthFromDepending(FileKeyExpr(file))};");
        EmitCodeSetRegistration(w, file);        // §2023:13.18.13.4 GR2/GR6 (kb/Work PB793)
        EmitReserveRegistration(w, file);        // §2023:12.4.5.14.3 GR1
        EmitRerunRegistration(w, file);          // §1985:VII.2.12.4 GR2 d
    }

    /// <summary>The I-O-CONTROL RERUN clause's integer-1 RECORDS form (§1985:VII.2.12.4 GR2d), told to the connector:
    /// the device implementor-name-1 names and the number of records of this file (file-name-2) between rerun points.
    /// Emitted ONLY for a file such a clause names, so every other program's registration is unchanged byte for byte;
    /// reached through <see cref="EmitAreaRegistrations"/>, which every registering arm calls.</summary>
    private static void EmitRerunRegistration(CodeWriter w, FileModel file)
    {
        if (file.RerunRecords is { } point)
            w.Line($"{RuntimeApi.FileRegisterRerunRecords(FileKeyExpr(file), point.Every, CsLiteral(point.Device), CsLiteral(file.SelectName))};");
    }

    /// <summary>§2023:12.4.5.14.3 GR1's input-output area count, told to the connector: <i>"If the RESERVE clause is
    /// specified, the number of input-output areas allocated is equal to the value of integer-1"</i>. Emitted ONLY
    /// when the file control entry writes the clause — without it the connector keeps the implementor's count
    /// (<c>IoAreaSizing.ImplementorInputOutputAreas</c>, docs/CONFORMANCE.md DOC-A.1-164) — so every other program's
    /// registration is unchanged byte for byte. Reached through <see cref="EmitAreaRegistrations"/>, which every
    /// registering arm calls — the report-file arm included.</summary>
    private static void EmitReserveRegistration(CodeWriter w, FileModel file)
    {
        if (file.ReserveAreas is { } areas)
            w.Line($"{RuntimeApi.FileRegisterReserve(FileKeyExpr(file), areas)};");
    }

    /// <summary>⛔ THE FILE'S RECORD FORMAT, told to the connector (ISO §2023:13.18.24 FORMAT clause, §2023:13.18.51 SELECT WHEN clause; ISO/IEC
    /// 1989:2002 §2002:13.16.22, §2002:13.16.49): the FORMAT clause's kinds, one <c>RecordPlan</c> per record description entry in the order written (the
    /// order SELECT WHEN GR3 evaluates), the byte offset of the conditional variable all the clauses share (SR4), and the CODE-SET alphabet,
    /// which a file translated item by item carries here and not in <see cref="EmitCodeSetRegistration"/>'s whole-record conversion. A file
    /// with several record description entries then registers the SELECT WHEN selector: the entries' conditions compiled, in order, over the
    /// internal image the runtime hands it — stored into the file's record area, which every record description of the file overlays
    /// (§2023:13.18.33.4 GR3) and which the READ or WRITE that follows replaces or sends anyway. Emitted ONLY for such a file, so every other
    /// program's registration is unchanged byte for byte.</summary>
    internal void EmitRecordFormatRegistration(CodeWriter w, FileModel file)
    {
        if (!file.TranslatesByRecord) return;
        // A file with no record description entry formats each statement's INTO or FROM operand entry (§2002:13.16.22.3 GR2c): one plan for each, the statement
        // naming its own by the key of the plan (two entries formatted alike share one); with no such statement the file has no record to translate.
        bool byStatement = file.FormatsByStatementOperand;
        var records = byStatement ? file.StatementFormatEntries.DistinctBy(OperandEntryKey).ToList() : file.WrittenRecords.ToList();
        if (byStatement && records.Count == 0) return;
        string plans = string.Join(", ", records.Select(r => RenderPlan(RecordPlans.Of(r), FileModel.IsNationalRecord(r), byStatement)));
        var kinds = file.Format ?? RecordFormatKinds.None;
        string kindsExpr = kinds is RecordFormatKinds.None ? $"{RuntimeApi.Access.RecordFormatKindsNone}"
            : string.Join(" | ", new[] { (RecordFormatKinds.Bit, "Bit"), (RecordFormatKinds.Character, "Character"), (RecordFormatKinds.Numeric, "Numeric") }
                .Where(k => kinds.HasFlag(k.Item1)).Select(k => $"RecordFormatKinds.{k.Item2}"));
        var selecting = records.Select(r => r.SelectWhen).ToList();
        int selector = records.Count > 1 && !byStatement
            ? selecting.Select((sw, i) => sw?.Condition is { } c ? RecordLayout.OffsetInRecord(Root(c.Parent), c.Parent) : null).First(o => o is not null) ?? 0
            : -1;
        string codeSet = file.CodeSetCorrespondence is { } map
            ? "new char[] { " + string.Join(", ", map.Select(c => $"(char){(int)c}")) + " }"
            : "null";
        string key = FileKeyExpr(file);
        string format = byStatement
            ? $"{nameof(RecordFormat)}.{nameof(RecordFormat.ByStatementOperand)}({kindsExpr}, new string[] {{ {string.Join(", ", records.Select(r => CsLiteral(OperandEntryKey(r))))} }}, "
                + $"new {nameof(RecordPlan)}[] {{ {plans} }}, {codeSet})"
            : $"new {nameof(RecordFormat)}({kindsExpr}, new {nameof(RecordPlan)}[] {{ {plans} }}, {selector}, {codeSet})";
        w.Line($"{RuntimeApi.FileRegisterRecordFormat(key, format)};");
        if (records.Count <= 1 || byStatement) return;
        var area = places.RecordArea(file);
        w.Line($"{RuntimeApi.FileRegisterRecordSelector(key, "(string __sw) =>")}");
        w.Line("{");
        w.Indent();
        if (area is not null) w.Node(io.EmitImageInto(area, "__sw", storesIntoOwnItem: false));
        for (int i = 0; i < records.Count; i++)
        {
            if (selecting[i] is not { } sw) continue;
            if (sw.IsOther) { w.Line($"return {i};   // SELECT WHEN OTHER (§2023:13.18.51.4 GR3: always true)"); break; }
            if (sw.Condition is not { } cond || places.Of(cond.Parent) is not { } parent) continue;
            w.Line($"if ({conditions.Render(new BoundCondition88(parent, cond))}) return {i};   // SELECT WHEN {sw.ConditionName} of '{records[i].CobolName}'");
        }
        w.Line($"return {nameof(RecordFormat)}.{nameof(RecordFormat.NoSelection)};   // no record description entry selected: I-O status 45 (§2023:13.18.51.4 GR4)");
        w.Outdent();
        w.Line("});");
    }

    /// <summary>The index, among the file's written record description entries, of the one a WRITE or REWRITE of record-name-1 names, or null when the
    /// statement selects its entry by the SELECT WHEN conditions: the FILE phrase's statement always does (§2023:13.18.51.4 GR2: the clauses have effect
    /// for "REWRITE statements with the FILE phrase, and WRITE statements with the FILE phrase"), and so does every statement at <c>--std 2002</c>
    /// (§2002:13.16.49.3 GR1: "evaluated for READ, REWRITE, and WRITE statements associated with that file"), which
    /// <see cref="DialectBehavior.SelectWhenOnlyForFilePhraseStatements"/> separates. A file with one entry has nothing to select.</summary>
    internal string? NamedRecordEntry(FileModel file, Place record, bool filePhrase)
    {
        if (filePhrase || !file.TranslatesByRecord) return null;
        if (!DialectBehaviors.IsActive(DialectBehavior.SelectWhenOnlyForFilePhraseStatements, ctx.Data.DialectLevel)) return null;
        var records = file.WrittenRecords.ToList();
        if (records.Count < 2) return null;
        int index = records.IndexOf(Root(record.Item));
        return index < 0 ? null : index.ToString();
    }

    /// <summary>The statements a READ, WRITE or REWRITE of a file with a FORMAT clause and no record description entry makes just before it executes, naming the entry
    /// of its INTO or FROM operand (ISO/IEC 1989:2002 §2002:13.16.22.3 GR2 c1, c2): the index the binder gave the operand among
    /// <see cref="FileModel.StatementFormatEntries"/>, told to the runtime as the key of its plan (<see cref="OperandEntryKey"/>); a WRITE or REWRITE whose operand holds an
    /// OCCURS DEPENDING ON table of a data item outside the entry also tells it the value, which the statement reads in the program it executes in. Null for every other statement.</summary>
    /// <param name="writes">Whether the statement puts the record on the medium: a READ reads the occurrences from the length of the record.</param>
    internal string? NameOperandEntryStatements(FileModel file, int? statementEntry, bool writes)
    {
        if (statementEntry is not { } index) return null;
        var entry = file.StatementFormatEntries[index];
        string name = FileKeyExpr(file);
        string named = $"{RuntimeApi.FileNameOperandEntry(name, CsLiteral(OperandEntryKey(entry)))};";
        if (!writes || RecordPlans.Of(entry).OutsideCount is not { } count || places.Of(count) is not { } place) return named;
        return named + $" {RuntimeApi.FileNameOperandOutsideCount(name, RuntimeApi.HostInt32(PlaceRenderer.CountRead(place)))};";
    }

    /// <summary>⛔ THE KEY OF AN OPERAND ENTRY'S PLAN, the one name a statement and the registration both give it (<c>RecordFormat.ByStatementOperand</c>). It is
    /// a digest of what the plan translates (<see cref="RecordPlanModel"/>: the width, each step's kind, place and numeric profile, its bits and its OCCURS
    /// DEPENDING ON guard, and whether the entry is national), never the entry's place in this program's list: the connector of an EXTERNAL file is one object
    /// for the run unit (§2023:13.18.22.4 GR4a), and each program that describes the file registers its own operands' plans on it, so a place in one program's
    /// list names another program's plan. Two operand entries formatted alike have one key and one plan. A plan whose entry has an OCCURS DEPENDING ON data item
    /// outside it takes the count from the statement (<see cref="NameOperandEntryStatements"/>), never from the program that registered the plan.</summary>
    private string OperandEntryKey(DataItem entry)
    {
        var plan = RecordPlans.Of(entry);
        var identity = new System.Text.StringBuilder();
        identity.Append(FileModel.IsNationalRecord(entry) ? 'N' : 'A').Append(plan.WholeItem ? "W" : "").Append(plan.Width);
        foreach (var step in plan.Steps)
        {
            identity.Append('|').Append(step.Kind).Append(' ').Append(step.Offset).Append(' ').Append(step.Length);
            if (HasProfile(step)) AppendProfile(step.Pic!);
            if (step.Bits is { } bits) identity.Append(" b ").AppendJoin(',', bits);
            if (step.Guard is { } g)
            {
                identity.Append(" g ").Append(g.CountOffset).Append(' ').Append(g.CountLength).Append(' ').Append(g.Min).Append(' ').Append(g.Max).Append(' ').Append(g.Occurrence);
                if (g.CountPic is { } countPic) AppendProfile(countPic);
            }
        }
        if (plan.OutsideCount is not null) identity.Append("|outside");
        return Convert.ToHexString(System.Security.Cryptography.SHA256.HashData(System.Text.Encoding.UTF8.GetBytes(identity.ToString())), 0, 8);

        void AppendProfile(PicInfo pic)
        {
            foreach (var (member, value) in pic.ProfileValues(ctx.SignEncoding))
                identity.Append(' ').Append(member).Append('=').Append(Convert.ToString(value, System.Globalization.CultureInfo.InvariantCulture));
        }
    }

    /// <summary>Whether a plan step carries the numeric profile of its item (<see cref="RenderStep"/> and <see cref="OperandEntryKey"/>).</summary>
    private static bool HasProfile(PlanStep step) =>
        step.Pic is not null && step.Kind is RecordStepKind.Zoned or RecordStepKind.NationalNumeric or RecordStepKind.Numeric or RecordStepKind.Float;

    private static DataItem Root(DataItem item)
    {
        while (item.Parent is { } parent) item = parent;
        return item;
    }

    /// <summary>One record description entry's plan as the runtime's <c>RecordPlan</c> constructor call.</summary>
    /// <param name="byStatement">The plan is an operand entry's, whose OCCURS DEPENDING ON data item outside the entry is read by the statement that names it, not by the plan.</param>
    private string RenderPlan(RecordPlanModel plan, bool national, bool byStatement)
    {
        var initializers = new List<string>();
        if (national) initializers.Add("National = true");
        if (plan.WholeItem) initializers.Add($"{nameof(RecordPlan.WholeItem)} = true");
        // The data item an OCCURS DEPENDING ON table depends on, outside the record: a WRITE reads its value (§2002:13.16.36.3 GR7, GR9).
        if (!byStatement && plan.OutsideCount is { } count && places.Of(count) is { } place)
            initializers.Add($"{nameof(RecordPlan.OutsideCount)} = () => {RuntimeApi.HostInt32(PlaceRenderer.CountRead(place))}");
        return $"new {nameof(RecordPlan)}({plan.Width}, " + string.Join(", ", plan.Steps.Select(RenderStep)) + ")"
            + (initializers.Count > 0 ? " { " + string.Join(", ", initializers) + " }" : "");
    }

    private string RenderStep(PlanStep step)
    {
        string profile = HasProfile(step) ? $", {EmitHole.Text(NumProfileTree.Of(step.Pic!, ctx.SignEncoding))}" : "";
        string bits = step.Bits is { } b ? $"{(profile.Length == 0 ? ", default" : "")}, Bits: new int[] {{ {string.Join(", ", b)} }}" : "";
        string guard = step.Guard is { } g
            ? $" {{ {nameof(RecordStep.Guard)} = new {nameof(RecordGuard)}({g.CountOffset}, {g.CountLength}, "
                + $"{(g.CountPic is { } countPic ? EmitHole.Text(NumProfileTree.Of(countPic, ctx.SignEncoding)) : "default")}, {g.Min}, {g.Max}, {g.Occurrence}) }}"
            : "";
        return $"new {nameof(RecordStep)}({nameof(RecordStepKind)}.{step.Kind}, {step.Offset}, {step.Length}{profile}{bits}){guard}";
    }

    /// <summary>§2023:13.18.13.4 GR2's on-medium coded character set, told to the connector: the GR7 c / GR7 i
    /// correspondence the CODE-SET clause's alphabet defines, as a char[] literal indexed by medium code unit — one
    /// entry per character of the set (<c>CodedCharacterSet.MediumCorrespondence</c>). Emitted ONLY when the set
    /// is not the whole-channel identity (§2023:13.18.13.4 GR7's default and NATIVE / UTF-16 need no conversion at
    /// all), so every other program's registration is unchanged byte for byte.</summary>
    private static void EmitCodeSetRegistration(CodeWriter w, FileModel file)
    {
        if (file.CodeSetCorrespondence is not { } map || file.TranslatesByRecord) return;   // a file translated by record plan carries its alphabet in the plan's format (EmitRecordFormatRegistration)
        string literal = "new char[] { " + string.Join(", ", map.Select(c => $"(char){(int)c}")) + " }";
        w.Line($"{RuntimeApi.FileRegisterCodeSet(FileKeyExpr(file), literal)};");
    }

    /// <summary>Emit the RECORD-LOCKING registration for a file that declares a SHARING and/or LOCK MODE clause
    /// (Phase 4d M2-FILE-1) — it routes the file's READs through record-lock governance (§2023:9.1.16) and records the
    /// SHARING clause's mode. Files with neither clause emit nothing: they have no LOCK MODE, so §2023:12.4.5.9.4 GR1
    /// sets no record locks for them. They are NOT outside the sharing arbitration — every OPEN is arbitrated
    /// against ISO §2023:14.9.27.4 Table 19 by <c>FileRegistry.SharedOpenAttempt</c> whether this call is emitted or
    /// not.
    /// <para>⛔ A LOCK-MODE-ONLY FILE HAS NO SHARING MODE OF ITS OWN, so it registers <c>null</c> — the
    /// UNDETERMINED implementor default of §2023:9.1.15 (<i>"If no specification is made in either location, the
    /// implementor defines the sharing mode in which the file is opened"</i>; a LOCK MODE clause is not such a
    /// specification). It does not register ALL OTHER: that would answer the implementor default here, in
    /// the emitter, for one file shape only, while a clause-less file's default stays undecided.</para></summary>
    private void EmitSharingRegistration(CodeWriter w, FileModel file)
    {
        if (file.Sharing == SharingMode.None && file.LockMode is null) return;
        // SharingMode.None (LOCK-MODE-only): the undetermined implementor default — §2023:9.1.15. Every
        // named mode goes through the ONE rendering, SequentialIoEmitter.RuntimeSharing.
        string sharing = file.Sharing == SharingMode.None ? "(FileSharing?)null" : SequentialIoEmitter.RuntimeSharing(file.Sharing);
        string lockMode = (file.LockMode?.Kind ?? LockKind.None) switch
        {
            LockKind.Manual => $"{RuntimeApi.Access.FileLockModeManual}",
            LockKind.Automatic => $"{RuntimeApi.Access.FileLockModeAutomatic}",
            _ => $"{RuntimeApi.Access.FileLockModeNone}",
        };
        bool multiple = file.LockMode?.Multiple ?? false;
        w.Line($"{RuntimeApi.FileRegisterSharing(FileKeyExpr(file), $"{sharing}, {lockMode}, {(multiple ? "true" : "false")}")};");
    }
}
