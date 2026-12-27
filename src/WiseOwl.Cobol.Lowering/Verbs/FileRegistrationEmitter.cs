// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Runtime.Control;
using WiseOwl.Cobol.Runtime.IO;

namespace WiseOwl.Cobol.Lowering.Verbs;

/// <summary>
/// Emits a file connector's registration with the runtime: the assignment and executing element, LINAGE, the record areas
/// (national, SAME RECORD AREA, the record-format selector), RERUN, RESERVE, the code set and the sharing mode. One of the
/// parts <see cref="SequentialIoEmitter"/> composes. Every registration is a node of family
/// <see cref="EmitFamily.FilesAndDeclaratives"/>; the per-statement operands (the executing element's assignment and LINAGE values, the operand entry a
/// statement names) are nodes in the family of the statement that asks for them.
/// </summary>
internal sealed class FileRegistrationEmitter(EmitContext ctx, NumericRenderer num, PlaceTable places, ConditionRenderer conditions, SequentialIoEmitter io, EcState ecState)
{
    private static readonly PrimitiveType Str = new(Primitive.String);
    private static readonly PrimitiveType Int = new(Primitive.Int32);
    private static readonly PrimitiveType Long = new(Primitive.Int64);
    private static readonly PrimitiveType Flag = new(Primitive.Boolean);
    private static readonly PrimitiveType Char = new(Primitive.Char);

    private EmitBuilder B => ctx.NodeBuilder;

    private PlaceTree Places => (ctx.Tree ?? throw new InvalidOperationException("a file's registration is emitted where no unit tree is open")).Places;

    /// <summary>The connector key of <paramref name="file"/>: its name, or the minted-key field of an object's file (<see cref="UseTierEmitter.FileKey"/>).</summary>
    private EmitExpr Key(EmitBuilder b, FileModel file) => UseTierEmitter.FileKey(b, file, ctx.Tree?.Self);

    /// <summary><paramref name="value"/>, or the argument at <paramref name="position"/> left out so its parameter's default is passed (rule B20): a registration leaves out
    /// what the connector defaults, so the arguments after it are named.</summary>
    internal static EmitExpr Or(EmitBuilder b, MethodTarget target, int position, EmitExpr? value) => value ?? b.Omitted(target, position);

    /// <summary>The registrations of every SELECTed file (at <c>Main</c> start): a sequential file and a report file here; a relative
    /// or indexed file through <paramref name="keyedIo"/>'s <see cref="KeyedIoEmitter.Registration"/>, which the caller hands in so
    /// that this emitter holds no reference to the keyed one (the keyed emitter takes this one at construction). The
    /// ASSIGN target becomes a host path at run time (the runtime's <c>ResolveHostPath</c>); the record width is the FD record-area
    /// image width.</summary>
    public ImmutableArray<EmitStmt> FileRegistration(KeyedIoEmitter keyedIo)
    {
        var b = B;
        using var family = b.Family(EmitFamily.FilesAndDeclaratives);
        var list = ImmutableArray.CreateBuilder<EmitStmt>();
        foreach (var file in ctx.Data.Files.Declared)
        {
            if (file.IsSortMerge) continue;   // an SD is the runtime's sort work (ISO §2023:13.4.6; D-SWK), never a host file
            // the record-less arm is decided once, above the organization split. Asking it
            // once per arm could answer differently, and a legal record-description-less FD
            // (ISO §2023:13.4.5.3 SR3) would then produce no file connector on either arm and its first I-O verb would abort
            // the run unit. Every such FD carries §2023:14.9.30.4 GR6's implied record description, synthesized at
            // bind time (FileSectionBinder.MaterializeImpliedRecord), so exactly two shapes reach here with no record:
            //   • a REPORT FILE, which legally has none (ISO §2023:9.1.22 / §2023:13.18.46 / §2023:13.4.5.3 SR8) and must still
            //     register, or its OPEN falls through to the keyed registries and the report engine's writes go
            //     into a void (an OPEN that silently does nothing); its record width
            //     is the widest hosted report's line width;
            //   • a SELECT with no file description entry at all, which §2023:13.4.5.4 GR1 leaves connector-less and
            //     the front end has already diagnosed, there is nothing to register.
            if (file.Records.Count == 0)
            {
                if (file.IsReportFile)
                {
                    int width = Math.Max(1, ctx.Data.Reports.Declared
                        .Where(r => ReferenceEquals(r.File, file))
                        .Select(r => r.LineWidth).DefaultIfEmpty(1).Max());
                    // The width is the widest RD's line width, not a record length: the connector is registered as a
                    // file with no record description, so no rule comparing its bytes with a record length (the
                    // layout notice) applies to it.
                    list.Add(b.Do(b.Call(RuntimeRefs.CobolFile.RegisterReport, null, Key(b, file), b.Constant(Str, file.AssignTarget), b.Constant(Int, width),
                        b.Constant(Flag, file.Optional), b.Constant(Str, file.CobolName), b.Constant(Int, ctx.Data.DialectLevel))));
                    // The SAME connector properties every other registration declares: a report
                    // file has input-output areas (§2023:12.4.5.14.3 GR1), §2023:13.4.5.2 Format 3 prints CODE-SET for it
                    // (§2023:13.18.13.4 GR1 converts "during output operations"), and its SELECT is a Format 3 entry
                    // that may write SHARING / LOCK MODE (§2023:12.4.5.15, §2023:12.4.5.9). This arm does not `continue` past
                    // all three: that would write native "ABC" for `FD RPT CODE-SET IS EB REPORT IS R` where the EBCDIC medium
                    // holds C1C2C3, and refuse a reader '61' on a report file declared SHARING WITH ALL OTHER as if it
                    // had written no clause.
                    list.AddRange(AreaRegistrations(b, file));
                    list.AddRange(SharingRegistration(b, file));
                }
                continue;
            }
            if (!file.IsSequential)
            {
                list.AddRange(keyedIo.Registration(b, file));   // relative/indexed connectors
                list.AddRange(SharingRegistration(b, file));
                continue;
            }
            // A variable-length file registers its record-size bounds (ISO §2023:13.18.43.4 GR9/GR10): the connector
            // length-frames its records and enforces the GR14 '44' boundary checks.
            // A variable-length record (D-FRA) implies Format 2 (§2023:13.18.43.4 GR5) and reaches past
            // the character area, and so does a Format 2 clause whose integer-3 exceeds every description,
            // so the connector learns the file's largest record (FileModel.RecordReadBound, GR14/GR15's truncation bound)
            // separately from the area width it pads to.
            var register = RuntimeRefs.CobolFile.Register;
            bool vary = file.RecordSizeVaries;
            int recordMax = file.RecordReadBound > file.RecordWidth ? file.RecordReadBound : 0;
            list.Add(b.Do(b.Call(register, null, Key(b, file), b.Constant(Str, file.AssignTarget), b.Constant(Int, file.RecordWidth),
                b.Constant(Flag, file.Organization == FileOrganization.LineSequential), b.Constant(Flag, file.Optional),
                Or(b, register, 5, vary ? b.Constant(Int, file.VaryMin) : null), Or(b, register, 6, vary ? b.Constant(Int, file.VaryMax) : null),
                b.Constant(Str, file.CobolName), b.Constant(Int, ctx.Data.DialectLevel),
                Or(b, register, 9, recordMax > 0 ? b.Constant(Int, recordMax) : null), Or(b, register, 10, file.WrittenWithAdvancing ? b.Constant(Flag, true) : null))));
            list.AddRange(AreaRegistrations(b, file));
            list.AddRange(RecordFormatRegistration(b, file));
            list.AddRange(SharingRegistration(b, file));
        }
        return list.ToImmutable();
    }

    /// <summary>The executing runtime element's own ASSIGN specification (§2023:12.4.5.3 GR3 a)/b)), the operand every emitted OPEN (and the SORT/MERGE
    /// statement's association of its own sort-merge file) passes with its LINAGE values (<see cref="LinageArg"/>), rendered here, inside the
    /// element that runs the statement: the content of data-name-1 when the file control entry writes the USING phrase, else the literal/device value.
    /// <para><b>The rule.</b> ISO §2023:12.4.5.3 GR3 makes the association an act of the STATEMENT, <i>"The
    /// association occurs at the time of execution of an OPEN, SORT, or MERGE statement that referenced
    /// file-name-1"</i>, and both arms name the element that performs it: a) <i>"identified by the specification
    /// of device-name-1 or the value of literal-1 in the source unit that specifies the OPEN, SORT, or MERGE
    /// statement"</i>, b) <i>"identified by the content of the data item referenced by data-name-1 in the runtime
    /// element that executes the OPEN, SORT, or MERGE statement"</i>. §2023:13.18.34.4 GR6b 1 does the same for the
    /// LINAGE operands at the completion of an OPEN OUTPUT.</para>
    /// <para><b>Why it cannot be installed on the connector.</b> A file connector is not per-element and not
    /// per-activation: an EXTERNAL one is a single object per run unit shared by every describing element
    /// (§2023:13.18.22.4 GR4 a, whose file control entries §2023:12.4.5.3 GR1 b requires only to be consistent, unlike
    /// GR1 i's FILE STATUS, which must name the same external item), and a RECURSIVE unit's internal one is
    /// unit-scoped last-used state across activations (§2023:8.6.4 / §2023:14.6.2.3.3). A connector-held
    /// closure therefore answered with whichever element/activation installed it LAST, which is the executing one
    /// only by accident. Rendering the operands at the statement makes the right answer structural: the emitting
    /// unit is the executing element, and the emitted expression reads the live activation's storage.</para>
    /// <para>An unresolvable USING operand falls back to the static specification, <c>COBOL1810</c>/
    /// <c>COBOL1811</c> (§2023:12.4.5.2 SR7) have already rejected the program, so this only keeps emission
    /// total.</para></summary>
    internal (EmitExpr Assign, bool Dynamic) ExecutingAssignment(EmitBuilder b, FileModel file)
    {
        if (file.AssignUsingItem is { } item && places.OccurrenceOf(item, file.AssignUsingOccurrence) is { } p)
            // the item's characters (an elementary alphanumeric leaf's carrier, an alphanumeric group's image): the one operand-to-characters reader
            return (new OperandCharacters(num).AsString(new BoundFieldOperand(p)), true);
        return (b.Constant(Str, file.AssignTarget), false);
    }

    /// <summary>The executing element's LINAGE operand values (ISO §2023:13.18.34.4 GR6) as a <c>Func&lt;LinagePage&gt;?</c>, or
    /// the null delegate for an FD with no LINAGE clause. One rendering for both operand forms: GR6 a) literals fold to
    /// constants, GR6 b) data-names render this element's field reads. The runtime calls the delegate only at the three GR6 b)
    /// times (OPEN OUTPUT completion, WRITE ADVANCING PAGE, page-overflow WRITE), so a subscripted operand (COBOL-2002,
    /// §2002:13.16.32.2 SR1) is identified there and nowhere else (§2002:13.16.32.3 GR6b). Passed by every OPEN
    /// and every sequential WRITE entry, which is what makes the OO path (a class's FD) carry LINAGE for free: the statement
    /// supplies it, so there is no per-registration install for a second emit path to forget. The lambda captures the executing
    /// element (its fields, or an OO method's locals), so it belongs to that element and is never held by the connector
    /// (<c>LinagePage</c>'s rule). A lambda that reads a data item is cached per element, built once and reused by every statement
    /// (<c>__linageReader_n ??= () => ...</c>): a field of the program class, or a local of an OO method's activation
    /// (<see cref="EnterMethodLinageReaders"/>), so a WRITE allocates nothing. An all-literal clause is a static lambda.</summary>
    internal EmitExpr LinageArg(EmitBuilder b, FileModel file)
    {
        var reader = new GenericInstance(RuntimeRefs.Types.Func_1, [RuntimeRefs.Types.LinagePage]);
        if (file.Linage is not { } lin) return b.Constant(reader, null);
        var nullableInt = new GenericInstance(RuntimeRefs.Types.Nullable_1, [Int]);
        // GR1: TOP and BOTTOM are zero when absent; an absent FOOTING phrase is no value at all ("no end-of-page condition independent of the page overflow
        // condition exists"), so it is the null int? and GR6 b) 2's value rule applies to every footing start that IS specified, zero included
        EmitExpr footing = lin.Footing is null ? b.Default(nullableInt) : b.New(RuntimeRefs.Nullable_1.New.On(Int), LinageOperand(b, lin.Footing));
        var linage = b.New(RuntimeRefs.LinagePage.New, LinageOperand(b, lin.Body), footing, LinageOperand(b, lin.Top), LinageOperand(b, lin.Bottom));
        bool reads = lin.Operands.Any(o => o.Item is not null);
        var lambda = b.Lambda(null, [], b.Block(b.Return(linage)), reader, isStatic: !reads);
        if (!reads) return lambda;
        EmitPlace Slot()
        {
            if (_methodLinageReaders is { } locals)
            {
                if (!locals.TryGetValue(file, out var local)) locals[file] = local = b.NewLocal($"__linageReader_{locals.Count}", reader);
                return b.LocalAt(local);
            }
            if (!_linageReaders.TryGetValue(file, out var name)) _linageReaders[file] = name = $"__linageReader_{_linageReaders.Count}";
            var self = ctx.RequiredTree("FileRegistrationEmitter: a LINAGE file's cached operand reader").Self;
            return b.FieldAt(b.Load(b.ThisAt(self)), new FieldRef(self, name, reader, false));
        }
        return b.Coalesce(b.Load(Slot()), b.Store(Slot(), lambda));
    }

    /// <summary>The program class's cached LINAGE readers (<see cref="LinageArg"/>), by file, named as the statements named them.</summary>
    private readonly Dictionary<FileModel, string> _linageReaders = new(ReferenceEqualityComparer.Instance);

    /// <summary>The OO method's cached LINAGE readers while its statements are emitted (<see cref="EnterMethodLinageReaders"/>); null otherwise.</summary>
    private Dictionary<FileModel, Local>? _methodLinageReaders;

    /// <summary>The fields of the cached LINAGE readers the program class's statements named (<see cref="LinageArg"/>), taken once
    /// the statements are emitted.</summary>
    internal ImmutableArray<EmitMember> TakeLinageReaderFields(EmitBuilder b)
    {
        var reader = new GenericInstance(RuntimeRefs.Types.Func_1, [RuntimeRefs.Types.LinagePage]);
        var fields = _linageReaders.Values.Select(name => (EmitMember)(b.Stamp(new FieldDecl(name, reader, Nullability.Nullable, false, false, Visibility.Private, [])) with
        {
            Comments = [b.Stamp(new Comment("a LINAGE file's cached operand reader (ISO §2002:13.16.32.3 GR6b)", CommentPlacement.EndOfLine))],
        })).ToImmutableArray();
        _linageReaders.Clear();
        return fields;
    }

    /// <summary>Begin an OO method's statements: its cached LINAGE readers are locals of the activation.</summary>
    internal void EnterMethodLinageReaders() => _methodLinageReaders = new(ReferenceEqualityComparer.Instance);

    /// <summary>End an OO method's statements: the declarations of the cached LINAGE readers they named, for the method body to place
    /// before the local functions that capture them.</summary>
    internal ImmutableArray<EmitStmt> TakeMethodLinageReaders(EmitBuilder b)
    {
        var locals = _methodLinageReaders ?? throw new InvalidOperationException("internal: an OO method's LINAGE readers are taken outside its statements");
        _methodLinageReaders = null;
        var reader = new GenericInstance(RuntimeRefs.Types.Func_1, [RuntimeRefs.Types.LinagePage]);
        return [.. locals.Values.Select(local => (EmitStmt)b.Commented(b.LocalDecl(local, b.Constant(reader, null)),
            "a LINAGE file's cached operand reader (ISO §2002:13.16.32.3 GR6b)"))];
    }

    /// <summary>The <c>int</c> value of one LINAGE clause operand (ISO §2023:13.18.34.4 GR6): the fixed literal (GR6 a), or the data item's current value (GR6 b, scale 0
    /// by SR2's elementary-unsigned-integer rule), landed as an integer and narrowed by the one saturating narrowing (a bare <c>(int)</c> would wrap a 10-digit LINAGE value
    /// back into a small page); zero for an absent TOP or BOTTOM phrase (GR1). A declared data-name that does not resolve to storage fails loud.</summary>
    private EmitExpr LinageOperand(EmitBuilder b, LinageOperand? op)
    {
        if (op is null) return b.Constant(Int, 0);
        if (op.Literal is { } lit) return b.Constant(Int, lit);
        if (op.Item is { } item && places.OccurrenceOf(item, op.Occurrence) is { } p) return NumericRenderer.HostInt32Node(num.FieldNum(p));
        return new NumNodes(b).Loud(Int, $"LINAGE operand '{op.DataName}' is not resolvable to storage (ISO §2023:13.18.34.3 SR2)");
    }

    /// <summary>§2023:14.9.30.4 GR15's record-area category, told to the connector: "If the
    /// record-area associated with file-name-1 is specified implicitly or explicitly as ALPHANUMERIC, a trailing
    /// space is defined to be the alphanumeric space character. If the record-area associated with file-name-1 is
    /// specified implicitly or explicitly as NATIONAL, a trailing space is defined to be the national space
    /// character." The connector pads a short record to the record width, and it is the only place that knows how
    /// long the physical record was, so it, not the emitter, must know which space to use. The area is national
    /// exactly when a record description is (<see cref="FileModel.RecordAreaIsNational"/> over
    /// <see cref="FileModel.IsNationalRecord"/>, the one category reader, never a re-derivation from the leaves).
    /// Registered only for a national area.
    /// <para>Any record description of the FD, not merely the widest one. §2023:13.18.33.4 GR3,
    /// "Multiple level 1 entries subordinate to a FD or SD entry represent implicit redefinitions of the same
    /// area" (§2023:9.1.2's NOTE says the same), makes every record description of an FD describe the same record
    /// area, so an area one of them declares national IS "specified … as national", which is what the READ's pad and
    /// decoding key on. Keying on <see cref="FileModel.AreaRecord"/> alone would read the
    /// category off whichever description happened to be widest: <c>01 L-REC PIC N(4). 01 L-BYTES PIC X(8).</c>
    /// would register nothing, so that file's
    /// READ would pad alphanumerically and the record area would hold half a national position.</para>
    /// <para>The flag is the area's, never a write's. §2023:14.9.51.4 GR21/GR22 and §2023:14.9.35.4 GR17 key on
    /// <i>record-name-1</i>, which an FD carrying both a national and an alphanumeric record description does not
    /// share with its area, so a WRITE / REWRITE names its own category (<c>nationalRecord:</c>) and the connector's trailing-space strip, space fill,
    /// character-set screen and on-medium encoding of a written record never read this flag.</para></summary>
    private ExprStmt? NationalAreaRegistration(EmitBuilder b, FileModel file) =>
        file.RecordAreaIsNational ? b.Do(b.Call(RuntimeRefs.CobolFile.RegisterNationalArea, null, Key(b, file))) : null;

    /// <summary>The connector properties a file description (or, for RESERVE, the file control entry) declares
    /// about its RECORD area, its input-output areas and its medium,
    /// registered immediately after the registration for every organization alike: one call site per registration
    /// so the next such property is a line here and not three edits at the registrations.</summary>
    internal ImmutableArray<EmitStmt> AreaRegistrations(EmitBuilder b, FileModel file)
    {
        var list = ImmutableArray.CreateBuilder<EmitStmt>();
        void Add(EmitStmt? statement) { if (statement is not null) list.Add(statement); }
        Add(NationalAreaRegistration(b, file));   // §2023:14.9.30.4 GR15
        // §2023:14.9.51.4 GR21 / GR22: a RECORD clause WITH the DEPENDING phrase keeps a line sequential
        // record at data-name-1's length, the connector's trailing-space strip is off for it.
        if (file.Varying is { DependingOperand: not null }) Add(b.Do(b.Call(RuntimeRefs.CobolFile.RegisterRecordLengthFromDepending, null, Key(b, file))));
        Add(CodeSetRegistration(b, file));        // §2023:13.18.13.4 GR2/GR6
        if (file.CodeSetNationalMedium is { } national)
            Add(b.Do(b.Call(RuntimeRefs.CobolFile.RegisterNationalCodeSet, null, Key(b, file), b.Constant(RuntimeRefs.Types.NationalMediumCode, (int)national))));
        // §2023:12.4.5.14.3 GR1's input-output area count: "If the RESERVE clause is specified, the number of input-output areas allocated is equal to the value of
        // integer-1". Registered ONLY when the file control entry writes the clause: without it the connector keeps the implementor's count
        // (IoAreaSizing.ImplementorInputOutputAreas, docs/conformance DOC-A.1-164).
        if (file.ReserveAreas is { } areas) Add(b.Do(b.Call(RuntimeRefs.CobolFile.RegisterReserve, null, Key(b, file), b.Constant(Int, areas))));
        // The I-O-CONTROL RERUN clause's integer-1 RECORDS form (§1985:VII.2.12.4 GR2d): the device implementor-name-1 names and the number of records of this file
        // (file-name-2) between rerun points. Registered ONLY for a file such a clause names.
        if (file.RerunRecords is { } point)
            Add(b.Do(b.Call(RuntimeRefs.CobolFile.RegisterRerunRecords, null, Key(b, file), b.Constant(Long, point.Every), b.Constant(Str, point.Device), b.Constant(Str, file.CobolName))));
        return list.ToImmutable();
    }

    /// <summary>The file's record format, told to the connector (ISO §2023:13.18.24 FORMAT clause, §2023:13.18.51 SELECT WHEN clause; ISO/IEC
    /// 1989:2002 §2002:13.16.22, §2002:13.16.49): the FORMAT clause's kinds, one <c>RecordPlan</c> per record description entry in the order written (the
    /// order SELECT WHEN GR3 evaluates), the byte offset of the conditional variable all the clauses share (SR4), and the CODE-SET alphabet,
    /// which a file translated item by item carries here and not in <see cref="CodeSetRegistration"/>'s whole-record conversion. A file
    /// with SELECT WHEN clauses (<see cref="FileModel.SelectsRecordEntry"/>) then registers the selector: the entries' conditions compiled, in order, over the
    /// internal image the runtime hands it, stored into the file's record area, which every record description of the file overlays
    /// (§2023:13.18.33.4 GR3) and which the READ or WRITE that follows replaces or sends anyway. Registered ONLY for such a file.</summary>
    private ImmutableArray<EmitStmt> RecordFormatRegistration(EmitBuilder b, FileModel file)
    {
        if (file.ConvertsByStatementOperand) return OperandItemsRegistration(b, file);
        if (!file.TranslatesByRecord) return [];
        // A file with no record description entry formats each statement's INTO or FROM operand entry (§2002:13.16.22.3 GR2c): one plan for each, the statement
        // naming its own by the key of the plan (two entries formatted alike share one); with no such statement the file has no record to translate.
        bool byStatement = file.FormatsByStatementOperand;
        var records = byStatement ? file.StatementFormatEntries.DistinctBy(OperandEntryKey).ToList() : file.WrittenRecords.ToList();
        if (byStatement && records.Count == 0) return [];
        var plans = b.ArrayInit(RuntimeRefs.Types.RecordPlan, [.. records.Select(r => Plan(b, file, RecordPlans.Of(r), FileModel.IsNationalRecord(r), byStatement))]);
        var kinds = b.Constant(RuntimeRefs.Types.RecordFormatKinds, (int)(file.Format ?? RecordFormatKinds.None));
        var selecting = records.Select(r => r.SelectWhen).ToList();
        int selector = file.SelectsRecordEntry
            ? selecting.Select((sw, i) => sw?.Condition is { } c ? RecordLayout.OffsetOf(c.Parent, sw.Subscripts) : null).FirstOrDefault(o => o is not null) ?? 0
            : -1;
        EmitExpr? codeSet = file.CodeSetCorrespondence is { } map ? CodeSet(b, map) : null;
        EmitExpr format = byStatement
            ? b.Call(RuntimeRefs.RecordFormat.ByStatementOperand, null, kinds, b.ArrayInit(Str, [.. records.Select(r => (EmitExpr)b.Constant(Str, OperandEntryKey(r)))]), plans,
                Or(b, RuntimeRefs.RecordFormat.ByStatementOperand, 3, codeSet))
            : b.New(RuntimeRefs.RecordFormat.New, kinds, plans, b.Constant(Int, selector), codeSet ?? b.Omitted(RuntimeRefs.RecordFormat.New, 3));
        var list = ImmutableArray.CreateBuilder<EmitStmt>();
        list.Add(b.Do(b.Call(RuntimeRefs.CobolFile.RegisterRecordFormat, null, Key(b, file), format)));
        if (!file.SelectsRecordEntry) return list.ToImmutable();
        var image = b.Stamp(new ParameterDecl("__sw", Str, Nullability.Oblivious, null));
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        if (places.RecordArea(file) is { } area) body.Add(io.ImageInto(b, area, b.Load(b.ParamAt(0, "__sw", Str)), storesIntoOwnItem: false));
        for (int i = 0; i < records.Count; i++)
        {
            if (selecting[i] is not { } sw) continue;
            if (sw.IsOther) { body.Add(b.Commented(b.Return(b.Constant(Int, i)), "SELECT WHEN OTHER (§2023:13.18.51.4 GR3: always true)")); break; }
            if (sw.Condition is not { } cond || places.OccurrenceOf(cond.Parent, sw.Subscripts) is not { } parent) continue;
            // the READ, WRITE or REWRITE that evaluates the condition decides at run time whether EC-RANGE-INVALID is checked (§2023:7.3.25.4 GR6): one selector serves them all
            body.Add(b.Commented(b.If(conditions.Node(new BoundCondition88(parent, cond, CheckRangeInvalid: ecState.Active)), b.Block(b.Return(b.Constant(Int, i)))),
                $"SELECT WHEN {sw.Written} of '{records[i].CobolName}'"));
        }
        body.Add(b.Commented(b.Return(b.Constant(Int, RecordFormat.NoSelection)), "no record description entry selected: I-O status 45 (§2023:13.18.51.4 GR4)"));
        var selectorLambda = b.Lambda(null, [image], b.Block(body.ToImmutable()), new GenericInstance(RuntimeRefs.Types.Func_2, [Str, Int]), isStatic: false);
        list.Add(b.Do(b.Call(RuntimeRefs.CobolFile.RegisterRecordSelector, null, Key(b, file), selectorLambda)));
        return list.ToImmutable();
    }

    /// <summary>The entries of the WRITE FROM and REWRITE FROM operands a file with a CODE-SET clause and no record description entry converts item by item
    /// (<see cref="FileModel.ConvertsByStatementOperand"/>; ISO §2023:13.18.13.4 GR4), told to the connector beside the alphabet (<see cref="CodeSetRegistration"/>), which
    /// converts the record of every other statement whole. None when every operand holds only items of usage display.</summary>
    private ImmutableArray<EmitStmt> OperandItemsRegistration(EmitBuilder b, FileModel file)
    {
        var entries = file.StatementFormatEntries.DistinctBy(OperandEntryKey).ToList();
        if (entries.Count == 0) return [];
        var create = RuntimeRefs.RecordFormat.ByStatementOperand;
        var format = b.Call(create, null, b.Constant(RuntimeRefs.Types.RecordFormatKinds, (int)RecordFormatKinds.None),
            b.ArrayInit(Str, [.. entries.Select(e => (EmitExpr)b.Constant(Str, OperandEntryKey(e)))]),
            b.ArrayInit(RuntimeRefs.Types.RecordPlan, [.. entries.Select(e => Plan(b, file, RecordPlans.Of(e), FileModel.IsNationalRecord(e), byStatement: true))]), b.Omitted(create, 3));
        return [b.Do(b.Call(RuntimeRefs.CobolFile.RegisterRecordFormat, null, Key(b, file), format))];
    }

    /// <summary>The index, among the file's written record description entries, of the one a WRITE or REWRITE of record-name-1 names, or null when the
    /// statement selects its entry by the SELECT WHEN conditions: the FILE phrase's statement always does (§2023:13.18.51.4 GR2: the clauses have effect
    /// for "REWRITE statements with the FILE phrase, and WRITE statements with the FILE phrase"), and so does every statement at <c>--std 2002</c>
    /// (§2002:13.16.49.3 GR1: "evaluated for READ, REWRITE, and WRITE statements associated with that file"), which
    /// <see cref="DialectBehavior.SelectWhenOnlyForFilePhraseStatements"/> separates. A file without the clauses has nothing to select.</summary>
    internal int? NamedRecordEntry(FileModel file, Place record, bool filePhrase)
    {
        if (filePhrase || !file.SelectsRecordEntry) return null;
        if (!SelectWhenIgnoredByRecordName) return null;
        int index = file.WrittenRecords.ToList().IndexOf(record.Item.Root);
        return index < 0 ? null : index;
    }

    /// <summary>The entry the as-if WRITE of a SORT or MERGE GIVING transfer names, which is "a WRITE statement without any optional phrases" (§2023:14.9.40.4
    /// GR15 b, §2023:14.9.24.4 GR12 b) and so one SELECT WHEN has no effect on where <see cref="NamedRecordEntry"/> says so of a record-name WRITE: the only
    /// entry, or <see cref="RecordFormat.SelectedElseFirst"/> of several, since the transfer names no record. Null when the clauses select it or the file has none.</summary>
    internal int? TransferRecordEntry(FileModel file)
    {
        if (!file.SelectsRecordEntry || !SelectWhenIgnoredByRecordName) return null;
        return file.WrittenRecords.Count() == 1 ? 0 : RecordFormat.SelectedElseFirst;
    }

    /// <summary>Whether the SELECT WHEN clauses have no effect on a WRITE or REWRITE without the FILE phrase (§2023:13.18.51.4 GR2; not at <c>--std 2002</c>).</summary>
    private bool SelectWhenIgnoredByRecordName => DialectBehaviors.IsActive(DialectBehavior.SelectWhenOnlyForFilePhraseStatements, ctx.Data.DialectLevel);

    /// <summary>The entry whose own record, at its current size, a WRITE of <paramref name="record"/> sends, told to the runtime where the length of the record is what
    /// says how many occurrences it has (<see cref="RecordPlans.CountByLength"/>, <c>RecordFormat.OccurrencesToWrite</c>): its index among the file's written record description
    /// entries. Null for every other WRITE.</summary>
    internal int? OwnRecordEntry(FileModel file, Place record)
    {
        if (file.Format is null || !file.HoldsRecord(record.Item) || RecordPlans.CountByLength(record.Item) is null) return null;
        int index = file.WrittenRecords.ToList().IndexOf(record.Item);
        return index < 0 ? null : index;
    }

    /// <summary>The statement a READ, WRITE or REWRITE of a file with a FORMAT clause and no record description entry makes just before it executes, naming the entry
    /// of its INTO or FROM operand (ISO/IEC 1989:2002 §2002:13.16.22.3 GR2 c1, c2), and a WRITE or REWRITE of one with a CODE-SET clause alone, naming the FROM
    /// operand's (§2023:13.18.13.4 GR4): the index the binder gave the operand among
    /// <see cref="FileModel.StatementFormatEntries"/>, told to the runtime as the key of its plan (<see cref="OperandEntryKey"/>). None for every other statement.</summary>
    /// <param name="b">The builder of the statement being emitted.</param>
    /// <param name="file">The file the statement names.</param>
    /// <param name="statementEntry">The operand's 0-based index among the file's statement entries, null for a statement
    /// that names none.</param>
    internal ImmutableArray<EmitStmt> NameOperandEntry(EmitBuilder b, FileModel file, int? statementEntry) =>
        statementEntry is { } index
            ? [b.Do(b.Call(RuntimeRefs.CobolFile.NameOperandEntry, null, Key(b, file), b.Constant(Str, OperandEntryKey(file.StatementFormatEntries[index]))))] : [];

    /// <summary>The program's evaluation of the DEPENDING ON data item of <paramref name="plan"/>'s entry (<c>RecordPlan.Occurrences</c>), a function of the record's internal image: a
    /// WRITE whose record is not the entry's own asks it (<c>RecordFormat.OccurrencesToWrite</c>). Where the data item is in the entry, or subscripts that may be name it, the image is
    /// stored into the record area first, as the SELECT WHEN selector stores it (<see cref="RecordFormatRegistration"/>): the item is then that of the record written. Null for a plan that needs none.</summary>
    private EmitExpr? Occurrences(EmitBuilder b, FileModel file, RecordPlanModel plan)
    {
        if (plan.CountByLength is not { Depending: { } count } table) return null;
        var image = b.Stamp(new ParameterDecl("__sw", Str, Nullability.Oblivious, null));
        var body = ImmutableArray.CreateBuilder<EmitStmt>();
        if (RecordPlans.NamedAtRunTime(table.DependingOccurrence) && places.RecordArea(file) is { } area)
            body.Add(io.ImageInto(b, area, b.Load(b.ParamAt(0, "__sw", Str)), storesIntoOwnItem: false));
        var place = places.OccurrenceOf(count, table.DependingOccurrence)
            ?? throw new InvalidOperationException($"no place was built for the DEPENDING ON data item '{count.DisplayName}' of a formatted record");
        body.Add(b.Return(new NumNodes(b).HostInt32(Places.CountRead(place))));
        return b.Lambda(null, [image], b.Block(body.ToImmutable()), new GenericInstance(RuntimeRefs.Types.Func_2, [Str, Int]), isStatic: false);
    }

    /// <summary>The key of an operand entry's plan, the one name a statement and the registration both give it (<c>RecordFormat.ByStatementOperand</c>). It is
    /// a digest of what the plan translates (<see cref="RecordPlanModel"/>: the width, each step's kind, place and numeric profile, its bits and its OCCURS
    /// DEPENDING ON guard, and whether the entry is national), never the entry's place in this program's list: the connector of an EXTERNAL file is one object
    /// for the run unit (§2023:13.18.22.4 GR4a), and each program that describes the file registers its own operands' plans on it, so a place in one program's
    /// list names another program's plan. Two operand entries formatted alike have one key and one plan.</summary>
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
        return Convert.ToHexString(System.Security.Cryptography.SHA256.HashData(System.Text.Encoding.UTF8.GetBytes(identity.ToString())), 0, 8);

        void AppendProfile(PicInfo pic)
        {
            foreach (var (member, value) in pic.ProfileValues(ctx.SignEncoding))
                identity.Append(' ').Append(member).Append('=').Append(Convert.ToString(value, System.Globalization.CultureInfo.InvariantCulture));
        }
    }

    /// <summary>Whether a plan step carries the numeric profile of its item (<see cref="Step"/> and <see cref="OperandEntryKey"/>).</summary>
    private static bool HasProfile(PlanStep step) =>
        step.Pic is not null && step.Kind is RecordStepKind.Zoned or RecordStepKind.NationalNumeric or RecordStepKind.Numeric or RecordStepKind.Float;

    /// <summary>One record description entry's plan as the runtime's <c>RecordPlan</c> construction.</summary>
    /// <param name="b">The builder of the file's registration.</param>
    /// <param name="file">The file.</param>
    /// <param name="plan">The steps that convert the record between its area and the medium.</param>
    /// <param name="national">Whether the record's characters are national ones on the medium.</param>
    /// <param name="byStatement">The plan is an operand entry's: every record translated by it is the operand's own, so it asks for no count (<see cref="Occurrences"/>).</param>
    private EmitExpr Plan(EmitBuilder b, FileModel file, RecordPlanModel plan, bool national, bool byStatement)
    {
        var construction = b.New(RuntimeRefs.RecordPlan.New, b.Constant(Int, plan.Width), b.ArrayInit(RuntimeRefs.Types.RecordStep, [.. plan.Steps.Select(s => Step(b, s))]));
        var inits = ImmutableArray.CreateBuilder<MemberInit>();
        if (national) inits.Add(b.PropertyInit(RuntimeRefs.RecordPlan.National, b.Constant(Flag, true)));
        if (plan.WholeItem) inits.Add(b.PropertyInit(RuntimeRefs.RecordPlan.WholeItem, b.Constant(Flag, true)));
        if (!byStatement && Occurrences(b, file, plan) is { } occurrences) inits.Add(b.PropertyInit(RuntimeRefs.RecordPlan.Occurrences, occurrences));
        return inits.Count == 0 ? construction : b.ObjectInit(construction, inits.ToImmutable());
    }

    /// <summary>One plan step as the runtime's <c>RecordStep</c> construction: its kind, place and width, the numeric profile of a numeric step, the bit positions of a
    /// boolean one, and the OCCURS DEPENDING ON guard of a step inside such a table.</summary>
    private EmitExpr Step(EmitBuilder b, PlanStep step)
    {
        var ctor = RuntimeRefs.RecordStep.New;
        EmitExpr? profile = HasProfile(step) ? NumProfileTree.Of(step.Pic!, ctx.SignEncoding) : null;
        EmitExpr? bits = step.Bits is { } positions ? b.ArrayInit(Int, [.. positions.Select(p => (EmitExpr)b.Constant(Int, p))]) : null;
        var construction = b.New(ctor, b.Constant(RuntimeRefs.Types.RecordStepKind, (int)step.Kind), b.Constant(Int, step.Offset), b.Constant(Int, step.Length),
            profile ?? (bits is null ? b.Omitted(ctor, 3) : b.Default(RuntimeRefs.Types.NumProfile)), bits ?? b.Omitted(ctor, 4));
        if (step.Guard is not { } g) return construction;
        var guard = b.New(RuntimeRefs.RecordGuard.New, b.Constant(Int, g.CountOffset), b.Constant(Int, g.CountLength),
            g.CountPic is { } countPic ? NumProfileTree.Of(countPic, ctx.SignEncoding) : b.Default(RuntimeRefs.Types.NumProfile), b.Constant(Int, g.Min), b.Constant(Int, g.Max),
            b.Constant(Int, g.Occurrence));
        return b.ObjectInit(construction, b.PropertyInit(RuntimeRefs.RecordStep.Guard,
            g.CountPic is { BytesPerPosition: > 1 and var unit } ? b.ObjectInit(guard, b.PropertyInit(RuntimeRefs.RecordGuard.CountUnit, b.Constant(Int, unit))) : guard));
    }

    /// <summary>The §2023:12.3.7.4 GR7 i correspondence of a CODE-SET alphabet as the <c>char[]</c> the connector takes, indexed by medium code unit.</summary>
    private static ArrayInit CodeSet(EmitBuilder b, IEnumerable<char> map) => b.ArrayInit(Char, [.. map.Select(c => (EmitExpr)b.Constant(Char, c))]);

    /// <summary>§2023:13.18.13.4 GR2's on-medium coded character set, told to the connector: the GR7 c / GR7 i
    /// correspondence the CODE-SET clause's alphabet defines, one entry per character of the set (<c>CodedCharacterSet.MediumCorrespondence</c>). Registered ONLY when the set
    /// is not the whole-channel identity (§2023:13.18.13.4 GR7's default and NATIVE / UTF-16 need no conversion at all); a file translated by record plan carries its
    /// alphabet in the plan's format (<see cref="RecordFormatRegistration"/>).</summary>
    private ExprStmt? CodeSetRegistration(EmitBuilder b, FileModel file) =>
        file.CodeSetCorrespondence is not { } map || file.TranslatesByRecord ? null
            : b.Do(b.Call(RuntimeRefs.CobolFile.RegisterCodeSet, null, Key(b, file), CodeSet(b, map)));

    /// <summary>The record-locking registration for a file that declares a SHARING and/or LOCK MODE clause:
    /// it routes the file's READs through record-lock governance (§2023:9.1.16) and records the
    /// SHARING clause's mode. Files with neither clause register nothing: they have no LOCK MODE, so §2023:12.4.5.9.4 GR1
    /// sets no record locks for them. They are not outside the sharing arbitration: every OPEN is arbitrated
    /// against ISO §2023:14.9.27.4 Table 19 by <c>OpenStatement.Attempt</c> whether this call is emitted or
    /// not.
    /// <para>A LOCK-MODE-ONLY FILE has no SHARING mode of its own, so it registers <c>null</c>: the
    /// implementor default of §2023:9.1.15 (<i>"If no specification is made in either location, the
    /// implementor defines the sharing mode in which the file is opened"</i>; a LOCK MODE clause is not such a
    /// specification). It does not register ALL OTHER: the implementor default depends on the open mode
    /// (docs/conformance DOC-A.1-77), so answering ALL OTHER here, in
    /// the emitter, for one file shape only, would be wrong.</para></summary>
    private ImmutableArray<EmitStmt> SharingRegistration(EmitBuilder b, FileModel file)
    {
        if (file.Sharing is null && file.LockMode is null) return [];
        var register = RuntimeRefs.CobolFile.RegisterSharing;
        EmitExpr sharing = file.Sharing is not { } mode ? b.Default(register.ParameterTypes[1])
            : b.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.FileSharing), b.Constant(RuntimeRefs.Types.FileSharing, (int)mode));
        return [b.Do(b.Call(register, null, Key(b, file), sharing, FileOperands.EnumArg(b, register, 2, file.LockMode?.Kind ?? FileLockMode.None),
            b.Constant(Flag, file.LockMode?.Multiple ?? false)))];
    }
}
