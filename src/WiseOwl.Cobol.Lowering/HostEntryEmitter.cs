// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;
using WiseOwl.Cobol.Lowering.Tree;
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE .NET HOST ENTRY — A GENERATED CALLER (DESIGN-external-repository §4.3, §4.4). For every
/// outermost program and every function unit — a definition, or a prototype the group does not also define — the module
/// declares one <c>public static class</c> whose <c>Call</c> is the .NET counterpart of a CALL statement naming the unit,
/// and whose <c>Cancel</c> (a program's only) is the counterpart of a CANCEL statement. ISO §2023:14.2.3 GR13: "When either the
/// activating or the activated runtime element is other than a COBOL runtime element, the implementor shall specify the
/// restrictions and mechanisms for all supported language products"; this is that mechanism for .NET, and its one
/// restriction — the landing loses nothing — is <see cref="HostLanding"/>'s.
/// <para>⛔ <b>IT IS A CALLER, NOT A SECOND BOUNDARY.</b> The body is exactly the parts DESIGN-external-repository §4.3 lists, which the §17.3 drift
/// test asserts on the emitted corpus: <c>__CobolModule.EnsureRegistered()</c> (a definition's entry only); one
/// <see cref="HostLanding"/> landing per formal into a detached storage of the formal's own description, with the alias
/// grouping (one storage for one variable given to two formals of one description, <see cref="HostLanding.RequireDistinct"/>
/// for two descriptions); one <c>CobolArg</c> per formal over that storage, stating the
/// description a CALL site that checks EC-PROGRAM-ARG-MISMATCH states; exactly one <c>ProgramRegistry.CallProgram</c> with
/// <c>callerPath: null</c> (the outermost boundary, kb/Work R48) and <c>siteArgMismatchChecking: true</c>; a
/// <c>finally</c> of <see cref="HostLanding"/> decodes; the RETURNING decode. No catch clause, no instance, no mapping of
/// an EC condition: every activation step stays <c>ProgramTable.CallProgram</c>'s.</para>
/// <para><b>The signature attributes are the unit's record, transcribed.</b> With <c>--repository-update on</c> the binder wrote
/// each published unit's record (<see cref="BoundUnit.Record"/>; DESIGN-external-repository §6.2, §9.1), and
/// <see cref="RepositoryAttributeNodes"/> transcribes it onto the class, the <c>Call</c> parameters and its return value; a unit
/// without one carries its identity alone.</para>
/// <para>⛔ <b>THE DETACHED STORAGE IS IMAGE-STORED FOR A FIXED-POINT FORMAL.</b> ISO §2023:14.2.3 GR9 allocates "a data item with
/// the same description and the same number of bytes as the formal parameter"; the entry holds a fixed-point one as its
/// record image (the CALL lane's TEXT crossing of an image-stored numeric item, with the item's <c>NumProfile</c>), so the
/// write-back sees the CONTENT the activated program left — the content a REDEFINES alias or a reference modification can
/// leave — and decodes it only when the class test NUMERIC is true of it (ISO §2023:8.8.4.4.4 GR3n);
/// <see cref="HostLanding.TryDecode"/>). A native cell could not hold such content to be refused.</para>
/// </summary>
/// <param name="atoms">The module's one §2023:8.5.1.12 atom table (<c>ProgramEmitter._atoms</c>, emitted after the entries): the
/// shape a variable-length record's area states, so the activated program's formal is laid over it.</param>
/// <param name="dataEmitterFor">A unit's data-division emitter over the host-entry class named, whose tree names the numeric profiles given as that class's fields
/// (<see cref="TreeEmission.OfHostEntry"/>), which states the DESCRIPTION'S fresh cell of a formal (<see cref="DataEmitter.FreshArea"/>) for a record the host builds an area of.</param>
/// <param name="editionYear">The ISO edition the compilation targets, which names the condition a function's locate miss raises
/// (<see cref="Editions.ExceptionNameRule.NameInEdition"/>).</param>
internal sealed class HostEntryEmitter(SignEncoding signEncoding, GroupAtomTable atoms,
    Func<DataBindResult, string, IReadOnlyList<DataItem>, DataEmitter> dataEmitterFor, int editionYear)
{
    /// <summary>Emit the host-entry class of every unit the compilation publishes (<paramref name="entryUnits"/>,
    /// <see cref="BoundCompilation.EntryUnits"/>: DESIGN-external-repository §7.2), each named by the one allocator in the module
    /// namespace's type scope (<paramref name="moduleTypes"/> — the names the module already declares there). A group item
    /// <see cref="PublishedRecordEmitter.Renders"/> refuses is an internal compiler error in <c>EmitEntry</c>, never a missing
    /// entry (the binder admits no such shape: COBOL0853, COBOL0854). Returns the classes, in the order of <paramref name="entryUnits"/>: declarations of the
    /// module, which the module's builder places (kb/Work PB6980).</summary>
    internal ImmutableArray<TypeDecl> Emit(IReadOnlyList<BoundUnit> entryUnits, IEnumerable<string> moduleTypes)
    {
        var scope = CsNameScope.ModuleTypes(moduleTypes);
        return [.. entryUnits.Select(unit => EmitEntry(unit, CsNames.Allocate(DataItem.Sanitize(unit.Name), scope)))];
    }

    /// <summary>One formal (or the RETURNING item) as the entry handles it: <paramref name="Host"/> is its host type's tree type — for a group, its published record
    /// struct (<paramref name="Record"/>, named <paramref name="RecordName"/> in the class) — and <paramref name="Activation"/> the §2023:14.8.2 description the binder
    /// built for it (<see cref="BoundUnit.FormalDescriptions"/>, <see cref="BoundUnit.ReturningDescription"/>), null for an item with no crossing form.
    /// <paramref name="Position"/> is its <c>Call</c> parameter's index (the RETURNING item has none), <paramref name="Cell"/> the local of its detached storage.</summary>
    private sealed record Item(DataItem Description, ActivationDescription? Activation, HostType Type, EmitType Host, bool NullableReference,
        PublishedRecordEmitter.RecordMethods? Record, string? RecordName, string Name, int Position, Local Cell, string? Profile, bool ByValue, bool Optional,
        string? Seed = null)
    {
        /// <summary>The variable the <c>Call</c> parameter names: the host type, or its <see cref="Nullable{T}"/> for an OPTIONAL formal of a value type (null is the
        /// omitted argument, §2023:14.9.4.4 GR11).</summary>
        public EmitType Variable => Optional && IsValueType(Type) ? NullableOf(Host) : Host;

        /// <summary>Whether the variable is annotated possibly null: an object reference, or an OPTIONAL formal of a reference type.</summary>
        public Nullability Nullability => NullableReference || (Optional && !IsValueType(Type)) ? Nullability.Nullable : Nullability.Oblivious;

        /// <summary>A record holding references: its storage is the CALL lane's cell area, which the argument's carrier reads and writes through closures.</summary>
        public bool IsArea => Type.Kind is HostTypeKind.Group && PublishedRecordEmitter.HoldsSlots(Description);
    }

    private TypeDecl EmitEntry(BoundUnit unit, string className)
    {
        // ONE scope for the records and the Call parameters, claimed in source order: the Call body names each record
        // type by its simple name, so a parameter spelled like one would shadow it (DESIGN-external-repository §4.3 "Names").
        var members = CsNameScope.HostEntry(className);
        var classType = new ModuleType(className);
        int serial = 0;
        var profiles = new List<(string Field, EmitExpr Init)>();
        var memberProfiles = new Dictionary<DataItem, string>(ReferenceEqualityComparer.Instance);
        // A numeric member of a published record: its description's profile, one field per member however often the
        // record's landing and decode name it.
        string MemberProfile(DataItem leaf)
        {
            if (memberProfiles.TryGetValue(leaf, out var field)) return field;
            field = $"__hm{memberProfiles.Count}";
            memberProfiles.Add(leaf, field);
            profiles.Add((field, NumProfileTree.Of(leaf.Pic!, signEncoding)));
            return field;
        }
        var records = new List<(DataItem Group, string Name)>();
        // The fresh cells of the records the host builds an AREA of that holds variable-length components (the description's
        // own factory: DataEmitter.FreshArea), and the numeric profiles the seeds name (a description's `_P_<uid>` fields,
        // declared once here as the program class declares them).
        var seeds = new List<(string Field, EmitExpr Factory)>();
        var seedProfiles = new HashSet<string>(StringComparer.Ordinal);
        var b = new EmitBuilder();
        using var shell = b.Family(EmitFamily.ProgramShell);
        Item Describe(DataItem description, ActivationDescription? activation, string name, int position, bool byValue, bool optional)
        {
            int n = serial++;
            HostType type = HostSurface.TypeOf(description);
            string? profile = null;
            if (CallEmitter.BoundaryProfileNode(description, signEncoding) is { } init)
            {
                profile = $"__hp{n}";
                profiles.Add((profile, init));
            }
            string? seed = null;
            if (type.Kind is HostTypeKind.Group && PublishedRecordEmitter.HoldsSlots(description) && PublishedRecordEmitter.HoldsComponents(description))
            {
                seed = $"__hs{n}";
                var profiled = DataItem.DescendantsOf(description).Where(d => d.IsElementary && d.Pic is { Category: PicCategory.Numeric }).ToList();
                seeds.Add((seed, dataEmitterFor(unit.Data, className, profiled).FreshArea(description, description.ByteWidth, firstOrdinal: 0)));
                foreach (var leaf in profiled)
                    if (seedProfiles.Add(leaf.ProfileName))
                        profiles.Add((leaf.ProfileName, NumProfileTree.Of(leaf.Pic!, signEncoding)));
            }
            var cell = b.NewLocal($"__hc{n}", CellType(type, description));
            if (type.Kind is HostTypeKind.Group)
            {
                string recordName = Record(description);
                var record = new PublishedRecordEmitter.RecordMethods(new ModuleType($"{className}.{recordName}"));
                return new Item(description, activation, type, record.Self, false, record, recordName, name, position, cell, profile, byValue, optional, seed);
            }
            var (host, nullableReference) = PublishedRecordEmitter.HostTreeType(type, description);
            return new Item(description, activation, type, host, nullableReference, null, null, name, position, cell, profile, byValue, optional, seed);
        }
        // A group formal's published record struct, named `<word>_Record` in the class's member scope (DESIGN-external-repository §4.3 "Names").
        string Record(DataItem group)
        {
            if (!PublishedRecordEmitter.Renders(group))
                throw new InvalidOperationException($"HostEntryEmitter: {(unit.IsFunction ? "function" : "program")} '{unit.Name}' has the group "
                    + $"'{group.CobolName}' as a formal or RETURNING item, which PublishedRecordEmitter.Renders refuses; the binder admits no such "
                    + "shape (kb/Work PB3273), so a DOC-A.1-141 row and a compile-time refusal must precede any withholding (DESIGN-external-repository §7.2).");
            string name = CsNames.Allocate($"{DataItem.Sanitize(group.CobolName ?? "FILLER")}_Record", members);
            records.Add((group, name));
            return name;
        }

        if (unit.FormalDescriptions.Count != unit.Data.Linkage.Formals.Count)
            throw new InvalidOperationException($"HostEntryEmitter: entry unit '{unit.Name}' has {unit.Data.Linkage.Formals.Count} formals and "
                + $"{unit.FormalDescriptions.Count} bound descriptions (BackendAnswers describes every entry unit's formals)");
        var formals = unit.Data.Linkage.Formals
            .Select((f, i) => Describe(f.Item, unit.FormalDescriptions[i],
                CsNames.Allocate(DataItem.Sanitize(f.Item.CobolName ?? "FILLER"), members), i, f.ByValue, f.Optional))
            .ToList();
        Item? returning = unit.Data.Linkage.Returning is { } r ? Describe(r, unit.ReturningDescription, "__hr", -1, false, false) : null;
        // The records render first, so every member profile they name is declared with the formals' own.
        var published = new PublishedRecordEmitter(b, className, MemberProfile);
        var recordTypes = records.Select(r => published.Emit(r.Group, r.Name)).ToList();
        var call = new CallBuilder(atoms, editionYear, b, unit, classType, formals, returning).Method();

        // ⛔ THE CLASS IS A DECLARED TYPE (kb/Work PB6912 step 4): its repository record, its profile and seed fields, its published records (nested
        // record structs), its Call and its Cancel are nodes.
        var decl = ImmutableArray.CreateBuilder<EmitMember>();
        foreach (var (field, init) in profiles)
            decl.Add(b.Stamp(new FieldDecl(field, RuntimeRefs.Types.NumProfile, Nullability.Oblivious, IsStatic: true, IsReadOnly: true, Visibility.Private, [], init)));
        // the description's fresh cell
        foreach (var (field, factory) in seeds)
            decl.Add(b.Stamp(new FieldDecl(field, CellFactoryType, Nullability.Oblivious, IsStatic: true, IsReadOnly: true, Visibility.Private, [], factory)));
        decl.AddRange(recordTypes);
        // The unit's repository record (DESIGN-external-repository §6.2 "Anchoring"): its identity always; with
        // --repository-update on, its signature too — the unit facts on [CobolUnit], the record's tables on the class,
        // each formal's tree on its own Call parameter (formals and records are both in LINKAGE order) and the RETURNING
        // item's on the return value.
        var record = unit.Record;
        decl.Add(record is null ? call : call with
        {
            Parameters = [.. call.Parameters.Select((p, i) => p with { Attributes = [.. RepositoryAttributes.FormalAttributes(record.Formals[i]).Select(a => RepositoryAttributeNodes.Node(b, a))] })],
            ReturnAttributes = record.Returning is { } returningRecord ? [.. RepositoryAttributes.ReturningAttributes(returningRecord).Select(a => RepositoryAttributeNodes.Node(b, a))] : [],
        });
        // A host's CANCEL is no COBOL statement of any edition, so it obeys the current GR5: CANCEL the unit (ISO §2023:14.9.5) in the
        // current run unit.
        if (!unit.IsFunction)
            decl.Add(b.Stamp(new MethodDecl("Cancel", [], Void, Nullability.Oblivious, IsStatic: true, Visibility.Public, b.Block(b.Do(b.Call(RuntimeRefs.ProgramRegistry.Cancel, null,
                b.Constant(Str, unit.ExternalizedName), b.Constant(Str, null), b.Constant(BoolType, true)))), [])));
        var attributes = ImmutableArray.CreateBuilder<AttributeUse>();
        attributes.Add(RepositoryAttributeNodes.Node(b, RepositoryAttributes.UnitAttribute(unit.RepositoryKind, unit.Name, unit.ExternalizedName, record)));
        if (record is not null)
            foreach (var table in RepositoryAttributes.TableAttributes(record))
                attributes.Add(RepositoryAttributeNodes.Node(b, table));
        return b.Stamp(new TypeDecl(className, TypeDeclKind.StaticClass, Visibility.Public, [], decl.ToImmutable(), attributes.ToImmutable()));
    }

    private static readonly EmitType Void = new PrimitiveType(Primitive.Void);
    private static readonly EmitType BoolType = new PrimitiveType(Primitive.Boolean);
    private static readonly EmitType Str = new PrimitiveType(Primitive.String);
    private static readonly EmitType IntType = new PrimitiveType(Primitive.Int32);
    private static readonly EmitType CharType = new PrimitiveType(Primitive.Char);
    /// <summary>A description's fresh-cell factory, <c>Func&lt;StorageCell&gt;</c> (<see cref="DataEmitter.FreshArea"/>).</summary>
    private static readonly EmitType CellFactoryType = new GenericInstance(RuntimeRefs.Types.Func_1, [RuntimeRefs.Types.StorageCell]);
    private static readonly EmitType NullableProfile = NullableOf(RuntimeRefs.Types.NumProfile);
    private static readonly EmitType NullableArg = NullableOf(RuntimeRefs.Types.CobolArg);

    private static EmitType NullableOf(EmitType value) => new GenericInstance(RuntimeRefs.Types.Nullable_1, [value]);

    /// <summary><c>ManagedPointer&lt;T&gt;</c>, the cell of a detached storage of a <paramref name="value"/> carrier.</summary>
    private static EmitType CellOf(EmitType value) => new GenericInstance(RuntimeRefs.Types.ManagedPointer_1, [value]);

    /// <summary>The type of a formal's detached storage (<see cref="CallBuilder.Storage"/>): a record holding references is its cell area (<c>StorageCell</c>), a
    /// variable-length record its carrier's cell, any other group, numeric or text item a cell of its image characters, and a floating-point, index, pointer, object
    /// reference or message-tag item a cell of its own carrier.</summary>
    private static EmitType CellType(HostType type, DataItem d) => type.Kind switch
    {
        HostTypeKind.Group => PublishedRecordEmitter.HoldsSlots(d) ? RuntimeRefs.Types.StorageCell
            : PublishedRecordEmitter.HoldsComponents(d) ? CellOf(RuntimeRefs.Types.CobolVarGroup) : CellOf(Str),
        HostTypeKind.Integer or HostTypeKind.Decimal or HostTypeKind.Dec or HostTypeKind.Text => CellOf(Str),
        _ => CellOf(PublishedRecordEmitter.HostTreeType(type, d).Type),
    };

    /// <summary>Whether the host type is a value type, so an OPTIONAL formal's parameter is a <see cref="Nullable{T}"/>.</summary>
    private static bool IsValueType(HostType t) =>
        t.Kind is HostTypeKind.Group or HostTypeKind.Integer or HostTypeKind.Decimal or HostTypeKind.Dec or HostTypeKind.Float or HostTypeKind.Index or HostTypeKind.MessageTag
        || t is { Kind: HostTypeKind.Pointer, CsType: "ProgramPointer" or "FunctionPointer" };

    /// <summary>⛔ <c>Call</c>, AS NODES (kb/Work PB6912 step 4): exactly the parts DESIGN-external-repository §4.3 lists, in its order (the class comment above).</summary>
    private sealed class CallBuilder(GroupAtomTable atoms, int editionYear, EmitBuilder b, BoundUnit unit, ModuleType classType, List<Item> formals, Item? returning)
    {
        private readonly Local _bad = b.NewLocal("__hbad", RuntimeRefs.Types.FormatException);
        // The cells of the records holding references: the argument's carrier reads and writes each through a closure (OverField), so each is a captured variable of
        // the body's one closure environment.
        private readonly int _environment = b.NewEnvironment();
        private readonly ImmutableArray<Local> _captured = [.. formals.Append(returning).OfType<Item>().Where(f => f.IsArea).Select(f => f.Cell)];

        /// <summary>A formal's <c>Call</c> parameter: BY VALUE by value, BY REFERENCE by <c>ref</c> (the variable the activated program's stores reach, ISO
        /// §2023:14.2.3 GR8), and nullable when the formal is OPTIONAL (null is the omitted argument, §2023:14.9.4.4 GR11).</summary>
        private ParameterDecl Parameter(Item f) => b.Stamp(new ParameterDecl(f.Name, f.Variable, f.Nullability, null, RefKind: f.ByValue ? EmitRefKind.None : EmitRefKind.Ref));

        private ParamPlace Param(Item f) => b.ParamAt(f.Position, f.Name, f.Variable);

        /// <summary>The place of a cell: a captured variable of the closure environment, or a local.</summary>
        private EmitPlace CellAt(Item f) => _captured.Contains(f.Cell) ? b.Captured(_environment, f.Cell) : b.LocalAt(f.Cell);

        private EmitExpr Cell(Item f) => b.Load(CellAt(f));

        private EmitExpr S(string value) => b.Constant(Str, value);

        private EmitExpr I(int value) => b.Constant(IntType, value);

        private EmitExpr Flag(bool value) => b.Constant(BoolType, value);

        /// <summary>The <c>in</c> argument of a profile field of the class.</summary>
        private EmitExpr ProfileIn(string field) => b.AddressOf(ProfileAt(field), EmitRefKind.In);

        private FieldPlace ProfileAt(string field) => b.FieldAt(null, new FieldRef(classType, field, RuntimeRefs.Types.NumProfile, true));

        /// <summary>A value into a target of <paramref name="target"/>'s type: wrapped in its <see cref="Nullable{T}"/> for an OPTIONAL formal of a value type.</summary>
        private EmitExpr Into(EmitType target, EmitExpr value) =>
            ReferenceEquals(target, value.Type) || EmitTypeText.Same(target, value.Type) ? value
            : target is GenericInstance { Definition: var definition, Args: [var inner] } && EmitTypeText.Same(definition, RuntimeRefs.Types.Nullable_1) && EmitTypeText.Same(inner, value.Type)
                ? b.New(RuntimeRefs.Nullable_1.New.On(inner), value)
                : throw new InvalidOperationException($"internal: a host entry's {EmitTypeText.Format(value.Type)} value has no conversion to its target {EmitTypeText.Format(target)}");

        /// <summary>Whether an OPTIONAL formal's argument was omitted: its variable is null (of a value type, <c>!HasValue</c> on the parameter's own storage; rule B9).
        /// The text's <c>x is null</c> made Roslyn copy the <c>ref</c> parameter's <c>Nullable&lt;T&gt;</c> to a temporary before reading <c>HasValue</c>; the call reads it
        /// in place, which is the IL a CIL back end emits too (kb/Work PB6912: the one IL change of the conversion, proven the only one by the oracle).</summary>
        private EmitExpr Omitted(Item f) => f.Optional && IsValueType(f.Type)
            ? b.Unary(UnaryOp.Not, b.Call(RuntimeRefs.Nullable_1.get_HasValue.On(f.Host), b.AddressOf(Param(f))))
            : b.IsNull(b.Load(Param(f)));

        private EmitStmt ThrowFirstRefusal() => b.If(b.IsNull(b.Load(b.LocalAt(_bad)), negated: true), b.Block(b.Throw(b.Load(b.LocalAt(_bad)))));

        internal MethodDecl Method()
        {
            var body = new List<EmitStmt>();
            if (!unit.IsPrototype)
                body.Add(b.Commented(b.Do(b.Call(new MethodRef(new ModuleType(ModuleNamespace.RegistrarClass), "EnsureRegistered", [], Void, true, 0), null)),
                    "this assembly's programs, once per run unit (DESIGN-external-repository §11.2)"));
            // 1. Landing, before anything is activated (DESIGN-external-repository §4.3 "One storage for one variable passed twice"). Only two ref
            //    parameters of one CLR type can refer to one variable. One description: one storage, so the earlier
            //    formal's cell is the later one's when the variable is one (the landing's AreSame arm). Two descriptions:
            //    one storage cannot be both, so the variable is refused by its own statement, and every such statement
            //    precedes the FIRST landing, so the shape rule is decided before any value is: a value one formal would
            //    refuse never hides that the call is malformed. The two storages' cells are of different types whenever
            //    the descriptions land differently (an index and a PIC 99 item are both `ref long`; NIST IC207A), so the
            //    refusal is never an arm of the landing.
            var aliases = new List<(Func<EmitExpr> Test, Item Earlier)>[formals.Count];
            for (int i = 0; i < formals.Count; i++)
            {
                var f = formals[i];
                aliases[i] = [];
                if (f.ByValue) continue;
                for (int j = i - 1; j >= 0; j--)
                {
                    var e = formals[j];
                    if (e.ByValue || !EmitTypeText.Same(e.Host, f.Host) || (e.Optional != f.Optional && IsValueType(e.Type))) continue;
                    EmitExpr SameVariable() => b.Call(new MethodInstance(RuntimeRefs.Unsafe.AreSame, [e.Variable]), null, b.AddressOf(Param(e)), b.AddressOf(Param(f)));
                    // The arm shares only a storage that exists, so one null variable is landed as two would be (DESIGN-external-repository §4.3):
                    // an OPTIONAL later formal is omitted before the arm is asked (below), and when only the earlier
                    // formal is OPTIONAL it was omitted, so the later one lands the null by its own row (a text refuses
                    // it, a data pointer's is NULL).
                    if (unit.FormalsOfOneDescription.Contains((j, i)))
                        aliases[i].Add((e.Optional && !f.Optional ? () => b.Logical(LogicalOp.AndAlso, SameVariable(), b.IsNull(Cell(e), negated: true)) : SameVariable, e));
                    else
                        body.Add(b.Do(b.Call(RuntimeRefs.HostLanding.RequireDistinct, null, SameVariable(), S(e.Name), S(f.Name))));
                }
            }
            //    Then each host value into a detached storage of its formal's description, exactly or refused (HostLanding).
            for (int i = 0; i < formals.Count; i++)
            {
                var f = formals[i];
                EmitExpr landed = Storage(f);
                for (int k = aliases[i].Count - 1; k >= 0; k--)
                    landed = b.Conditional(aliases[i][k].Test(), Cell(aliases[i][k].Earlier), landed);
                if (f.Optional) landed = b.Conditional(Omitted(f), b.Constant(f.Cell.Type, null), landed);
                body.Add(Land(f, landed));
            }
            if (returning is not null)
                body.Add(Land(returning, ReceiverSeed(returning)));
            // 2. One CobolArg per formal over that storage, as a CALL site that checks EC-PROGRAM-ARG-MISMATCH renders it.
            EmitExpr args = formals.Count == 0 ? b.Call(new MethodInstance(RuntimeRefs.Array.Empty, [RuntimeRefs.Types.CobolArg]), null)
                : b.ArrayInit(RuntimeRefs.Types.CobolArg, [.. formals.Select(Arg)]);
            EmitExpr ret = returning is null ? b.Constant(NullableArg, null) : b.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.CobolArg), ArgOver(returning, CobolPassMode.Reference));
            bool decodes = formals.Any(f => !f.ByValue) || returning is not null;
            if (decodes) body.Add(b.LocalDecl(_bad, b.Constant(RuntimeRefs.Types.FormatException, null)));
            // 3. The one activation boundary — the outermost one (callerPath null), with the activating half of GR3 d) on.
            var activate = b.Do(b.Call(RuntimeRefs.ProgramRegistry.CallProgram, null, S(unit.ExternalizedName), b.Constant(Str, null), args, ret,
                S(unit.IsFunction ? Editions.ExceptionNameRule.NameInEdition("EC-FUNCTION-NOT-FOUND", editionYear) : "EC-PROGRAM-NOT-FOUND"),
                Flag(true), b.Constant(new ArrayType(Str), null), Flag(false), Flag(unit.IsFunction), b.Constant(Str, null), b.Constant(Str, null), b.Constant(Str, null)));
            if (formals.Any(f => !f.ByValue))
                // 4. Write-back, whether the boundary returned or threw: each BY REFERENCE variable decoded by its formal's
                //    description, by the one validity rule; content that fails it leaves the variable unchanged.
                body.Add(b.Try(b.Block(activate), [], b.Block([.. formals.Where(f => !f.ByValue).Select(f =>
                    f.Optional ? b.If(b.IsNull(Cell(f), negated: true), b.Block(Decode(f, Param(f)))) : Decode(f, Param(f)))])));
            else body.Add(activate);
            if (returning is not null)
            {
                var result = b.NewLocal("__hres", returning.Host);
                body.Add(b.LocalDecl(result, b.Default(returning.Host)));
                body.Add(Decode(returning, b.LocalAt(result)));
                if (decodes) body.Add(ThrowFirstRefusal());
                body.Add(b.Return(b.Load(b.LocalAt(result))));
            }
            else if (decodes) body.Add(ThrowFirstRefusal());
            var block = _captured.IsEmpty ? b.Block([.. body]) : b.Block(b.DisplayClass(_environment, _captured, false, b.Block([.. body])));
            return b.Stamp(new MethodDecl("Call", [.. formals.Select(Parameter)], returning?.Host ?? Void,
                returning?.NullableReference == true ? Nullability.Nullable : Nullability.Oblivious, IsStatic: true, Visibility.Public, block, []));
        }

        /// <summary>The cell's one store: a captured cell is stored through its environment, any other is a local declared with its value.</summary>
        private EmitStmt Land(Item f, EmitExpr value) =>
            _captured.Contains(f.Cell) ? b.Do(b.Store(CellAt(f), value)) : b.LocalDecl(f.Cell, value);

        /// <summary><c>ManagedPointer&lt;T&gt;.Cell(value)</c>.</summary>
        private EmitExpr NewCell(EmitType value, EmitExpr initial) => b.Call(RuntimeRefs.ManagedPointer_1.Cell.On(value), null, initial);

        /// <summary>The detached storage of a formal's description, landed from its host value: the record a BY CONTENT argument is given (§2023:14.2.3 GR9) and a BY VALUE one (§2023:14.2.3 GR10), which the entry allocates for every formal.</summary>
        internal EmitExpr Storage(Item f)
        {
            EmitExpr Value() => f.Optional && IsValueType(f.Type)
                ? b.Call(RuntimeRefs.Nullable_1.GetValueOrDefault.On(f.Host), b.AddressOf(Param(f)))
                : b.Load(Param(f));
            DataItem d = f.Description;
            // A group: its published record's image, every member landed exactly (PublishedRecordEmitter), crossing as the
            // CALL lane's TEXT crossing of a group of its description.
            if (f.Record is { } r)
            {
                EmitExpr receiver = f.Optional ? Value() : b.AddressOf(Param(f));
                return f.IsArea
                    // A record holding references: the CALL lane's cell area, its image and its slots — and,
                    // when it also holds variable-length components, those in the cell's component slots, the cell the
                    // description's own fresh cell.
                    ? b.Call(r.Area(f.Seed is not null), receiver, [S(f.Name), .. Seed(f)])
                    : PublishedRecordEmitter.HoldsComponents(d)
                    // A variable-length record: the CALL lane's variable-length carrier of its description (ISO §2023:8.5.1.12).
                    ? NewCell(RuntimeRefs.Types.CobolVarGroup, b.Call(r.Var, receiver, S(f.Name), S("")))
                    : NewCell(Str, GroupCrossing(d, b.Call(r.Land, receiver, S(f.Name), S(""))));
            }
            PicInfo pic = d.Pic ?? throw Unsupported(f);
            var member = b.Constant(Str, null);
            return f.Type.Kind switch
            {
                HostTypeKind.Integer or HostTypeKind.Decimal or HostTypeKind.Dec =>
                    NewCell(Str, FormatImage(b, Unsigned16(b, pic, HostEntryEmitter.Land(b, Value(), ProfileIn(f.Profile!), S(f.Name), member)), ProfileIn(f.Profile!))),
                // A data pointer's NULL is the runtime's Null singleton (the value the predefined address NULL denotes),
                // never a .NET null reference, which the activated program's pointer reads would dereference.
                HostTypeKind.Pointer when pic.Category is PicCategory.Pointer =>
                    NewCell(f.Host, b.Coalesce(Value(), b.Load(b.FieldAt(null, RuntimeRefs.ManagedPointer.Null)))),
                HostTypeKind.Float or HostTypeKind.Index or HostTypeKind.Pointer or HostTypeKind.ObjectReference or HostTypeKind.MessageTag =>
                    NewCell(f.Host, Value()),
                HostTypeKind.Text when d.IsAnyLength =>
                    NewCell(Str, b.Call(RuntimeRefs.HostLanding.LandVariable, null, Value(), I(RuntimeApi.UnstatedBoundaryLength), Flag(pic.Category is PicCategory.Boolean), S(f.Name), member)),
                HostTypeKind.Text when d.IsDynamicLength =>
                    NewCell(Str, b.Call(RuntimeRefs.HostLanding.LandVariable, null, Value(), I(d.DynMaxSize), Flag(pic.Category is PicCategory.Boolean), S(f.Name), member)),
                HostTypeKind.Text =>
                    NewCell(Str, b.Call(RuntimeRefs.HostLanding.LandText, null, Value(), I(CallEmitter.BoundaryImageWidth(d)), Flag(d.Justified), Flag(pic.Category is PicCategory.Boolean),
                        S(f.Name), member)),
                _ => throw Unsupported(f),
            };
        }

        /// <summary>The description's fresh-cell factory a record holding references and variable-length components builds its area from.</summary>
        private IEnumerable<EmitExpr> Seed(Item f) =>
            f.Seed is null ? [] : [b.Load(b.FieldAt(null, new FieldRef(classType, f.Seed, CellFactoryType, true)))];

        /// <summary>A group's record image (<paramref name="image"/>, one character per byte) as the CALL lane's TEXT crossing
        /// of a group of <paramref name="group"/>'s description carries it (<c>CallArgumentNodes.BoundaryImage</c>): the image
        /// itself, except that a bit or national group crosses as the elementary item it is treated as (ISO §2023:14.8.2.1's NOTE) — its boolean or national character positions.</summary>
        private EmitExpr GroupCrossing(DataItem group, EmitExpr image) =>
            !group.IsAsIfElementary ? image
            : group.GroupUsage is GroupUsage.National ? b.Call(RuntimeRefs.NationalImage.ReadWindow, null, image, I(0), I(group.AsIfPic!.Length))
            : b.Call(RuntimeRefs.CobolBits.ReadWindow, null, image, I(0), I(group.AsIfPic!.Length));

        /// <summary>The inverse of <see cref="GroupCrossing"/>: the record image a group's crossing text carries.</summary>
        private EmitExpr GroupImage(DataItem group, EmitExpr crossing) =>
            !group.IsAsIfElementary ? crossing
            : group.GroupUsage is GroupUsage.National ? b.Call(RuntimeRefs.NationalImage.Bytes, null, crossing)
            : b.Call(RuntimeRefs.CobolBits.Pack_String_Int32, null, crossing, I(group.AsIfPic!.Length));

        /// <summary>The RETURNING item's storage, allocated by the entry as an activating COBOL element allocates it (ISO
        /// §2023:14.2.3 GR6 NOTE 1): the initial content of its description's storage form — for a group, the image of a record
        /// the host would construct (text members spaces, numbers zero).</summary>
        private EmitExpr ReceiverSeed(Item r)
        {
            DataItem d = r.Description;
            if (r.Record is { } record)
            {
                EmitExpr blank = b.New(record.New);
                return r.IsArea
                    ? b.Call(record.Area(r.Seed is not null), blank, [S(r.RecordName!), .. Seed(r)])
                    : PublishedRecordEmitter.HoldsComponents(d)
                    ? NewCell(RuntimeRefs.Types.CobolVarGroup, b.Call(record.Var, blank, S(r.RecordName!), S("")))
                    : NewCell(Str, GroupCrossing(d, b.Call(record.Land, blank, S(r.RecordName!), S(""))));
            }
            PicInfo pic = d.Pic ?? throw Unsupported(r);
            return r.Type.Kind switch
            {
                HostTypeKind.Integer or HostTypeKind.Decimal or HostTypeKind.Dec =>
                    NewCell(Str, FormatImage(b, b.Convert(I(0), new PrimitiveType(Primitive.Int128), ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Implicit_Int32),
                        ProfileIn(r.Profile!))),
                HostTypeKind.Pointer when pic.Category is PicCategory.Pointer => NewCell(r.Host, b.Load(b.FieldAt(null, RuntimeRefs.ManagedPointer.Null))),
                HostTypeKind.Float or HostTypeKind.Index or HostTypeKind.Pointer or HostTypeKind.ObjectReference or HostTypeKind.MessageTag =>
                    NewCell(r.Host, b.Default(r.Host)),
                HostTypeKind.Text when d.IsAnyLength || d.IsDynamicLength => NewCell(Str, S("")),
                HostTypeKind.Text => NewCell(Str, b.New(RuntimeRefs.String.New_Char_Int32, b.Constant(CharType, pic.Category is PicCategory.Boolean ? '0' : ' '),
                    I(CallEmitter.BoundaryImageWidth(d)))),
                _ => throw Unsupported(r),
            };
        }

        /// <summary>A formal's <c>CobolArg</c>: the omitted-argument carrier for an OPTIONAL formal given null (§2023:14.9.4.4
        /// 11)), else <see cref="ArgOver"/> in the formal's own mode.</summary>
        private EmitExpr Arg(Item f)
        {
            var arg = ArgOver(f, f.ByValue ? CobolPassMode.Value : CobolPassMode.Reference);
            return f.Optional
                ? b.Conditional(b.IsNull(Cell(f)), NewArg(CobolPassMode.Reference, b.Load(b.FieldAt(null, RuntimeRefs.ManagedPointer.Null)), b.Constant(NullableProfile, null), null), arg)
                : arg;
        }

        /// <summary><c>new CobolArg(mode, carrier, num, …, Area: area)</c>, every argument stated (the C# printer leaves out the trailing ones at their defaults).</summary>
        private EmitExpr NewArg(CobolPassMode mode, EmitExpr carrier, EmitExpr num, EmitExpr? area) =>
            b.New(RuntimeRefs.CobolArg.New, b.Constant(RuntimeRefs.Types.CobolPassMode, (int)mode), carrier, num, b.Constant(new ArrayType(RuntimeRefs.Types.GroupAtom), null),
                I(RuntimeApi.UnstatedBoundaryLength), b.Constant(RuntimeRefs.Types.ActivationDescription, null), area ?? b.Constant(RuntimeRefs.Types.CellPointer, null),
                b.Constant(NullableOf(RuntimeRefs.Types.MoveSending), null));

        /// <summary>⛔ THE ARGUMENT OVER THE DETACHED STORAGE, stating what a CALL site that checks EC-PROGRAM-ARG-MISMATCH
        /// states for storage of this description (<c>CallEmitter</c>'s carried description): a numeric
        /// item's <c>NumProfile</c>, the fixed storage length (§2023:14.8.2.3.2 GRL2.1), and the §2023:14.8.2 description, so §2023:14.9.4.4 GR3d
        /// compares it with the activated program's formal when that program enables the check. The length and the description
        /// are stated by the CALL lane's own renderer, <see cref="CallEmitter.Described(EmitBuilder, EmitExpr, int, EmitExpr?)"/>
        /// (DESIGN-external-repository §17.3 "One renderer").</summary>
        private EmitExpr ArgOver(Item f, CobolPassMode mode)
        {
            // A record holding references crosses as a COBOL argument of cell-backed storage does (CallEmitter.AreaOf): its
            // characters, and the cell area the activated program's formal is laid over (ISO §2023:14.2.3 GR8).
            EmitExpr carrier = Cell(f);
            EmitExpr? area = null;
            if (f.IsArea)
            {
                var value = b.Stamp(new ParameterDecl("__v", Str, Nullability.Oblivious, null));
                carrier = b.Call(RuntimeRefs.ManagedPointer_1.OverField.On(Str), null,
                    b.Lambda(_environment, [], b.Block(b.Return(b.Load(b.FieldAt(Cell(f), RuntimeRefs.StorageCell.Ref)))), new GenericInstance(RuntimeRefs.Types.Func_1, [Str]), isStatic: false),
                    b.Lambda(_environment, [value], b.Block(b.Do(b.Store(b.FieldAt(Cell(f), RuntimeRefs.StorageCell.Ref), b.Load(b.ParamAt(0, "__v", Str))))),
                        new GenericInstance(RuntimeRefs.Types.Action_1, [Str]), isStatic: false));
                // A record that also holds variable-length components states the group's §2023:8.5.1.12 atoms and its first component
                // (ordinal 0 of its own cell), as a CALL's area of such a group does (CallEmitter.AreaOf): the formal of the
                // same storage is laid over this area only when it can show it shares the shape (CobolArgAdapt.Area).
                var at = b.New(RuntimeRefs.CellPointer.New_StorageCell_Int64, Cell(f), b.Constant(new PrimitiveType(Primitive.Int64), 0L));
                area = PublishedRecordEmitter.HoldsComponents(f.Description)
                    ? b.ObjectInit(at, b.PropertyInit(RuntimeRefs.CellPointer.DynBase, I(0)),
                        b.PropertyInit(RuntimeRefs.CellPointer.Shape, atoms.RefNode(b, VariableLengthCompatibility.GroupAtoms(f.Description)!)))
                    : at;
            }
            var built = NewArg(mode, b.Convert(carrier, RuntimeRefs.Types.ManagedPointer, ConversionKind.Reference),
                f.Profile is { } p ? b.New(RuntimeRefs.Nullable_1.New.On(RuntimeRefs.Types.NumProfile), b.Load(ProfileAt(p))) : b.Constant(NullableProfile, null), area);
            return CallEmitter.Described(b, built, StorageLength(f), f.Activation is { } d ? ActivationDescriptionTree.Of(d) : null);
        }

        /// <summary>⛔ THE ONE VALIDITY RULE (DESIGN-external-repository §4.3 "Write-back and RETURNING"): the storage's content
        /// decoded into <paramref name="target"/> by its description — a numeric content only when the class test NUMERIC is
        /// true of it (<see cref="HostLanding.TryDecode"/>), keeping the first refusal in <c>__hbad</c> and the target
        /// unchanged. Decoding never narrows: the host type holds every value the storage can (<see cref="HostSurface"/>).</summary>
        private EmitStmt Decode(Item f, EmitPlace target)
        {
            bool isReturning = ReferenceEquals(f, returning);
            string word = isReturning ? f.Description.CobolName ?? "RETURNING" : f.Name;
            EmitType targetType = isReturning ? f.Host : f.Variable;
            EmitStmt Assign(EmitExpr value) => b.Do(b.Store(target, Into(targetType, value)));
            if (f.Record is { } record)
            {
                var got = b.NewLocal("__hg", record.Self);
                EmitExpr test = f.IsArea
                    // The cell area read back: its image, each reference from its slot, and its components from its slots.
                    ? b.Call(record.TryGetArea, null, Cell(f), S(word + "."), b.AddressOf(b.LocalAt(_bad)), b.AddressOf(b.LocalAt(got), EmitRefKind.Out))
                    : PublishedRecordEmitter.HoldsComponents(f.Description)
                    ? b.Call(record.TryGetCarrier, null, CellValue(f, RuntimeRefs.Types.CobolVarGroup), b.Constant(RuntimeRefs.Types.StorageCell, null), S(word + "."),
                        b.AddressOf(b.LocalAt(_bad)), b.AddressOf(b.LocalAt(got), EmitRefKind.Out))
                    : b.Call(record.TryGet, null, GroupImage(f.Description, CellValue(f, Str)), b.Constant(RuntimeRefs.Types.StorageCell, null), I(0), S(word + "."),
                        b.AddressOf(b.LocalAt(_bad)), b.AddressOf(b.LocalAt(got), EmitRefKind.Out));
                return b.Block(b.LocalDecl(got), b.If(test, b.Block(Assign(b.Load(b.LocalAt(got))))));
            }
            PicInfo pic = f.Description.Pic ?? throw Unsupported(f);
            return f.Type.Kind is HostTypeKind.Integer or HostTypeKind.Decimal or HostTypeKind.Dec
                ? NumericDecode(b, f.Type, pic, CellValue(f, Str), ProfileIn(f.Profile!), () => S(word), Assign, b.LocalAt(_bad), null)
                : Assign(CellValue(f, f.Type.Kind is HostTypeKind.Text ? Str : f.Host));
        }

        /// <summary>A cell's <c>Value</c>.</summary>
        private EmitExpr CellValue(Item f, EmitType value) => b.Call(RuntimeRefs.ManagedPointer_1.get_Value.On(value), Cell(f));
    }

    /// <summary>The fixed storage length the argument states: the CALL lane's own rule
    /// (<see cref="CallEmitter.ArgumentLength(DataItem, CallCrossing)"/>) for the detached storage's crossing.</summary>
    private static int StorageLength(Item f) =>
        CallEmitter.ArgumentLength(f.Description, ActivationCrossing.Of(f.Description, CrossingStorage.HostImage));

    /// <summary><c>HostLanding.Land(value, in profile, parameter, member)</c> (<see cref="HostLanding"/>): the overload of the value's host type, the one C# binds.</summary>
    internal static EmitExpr Land(EmitBuilder b, EmitExpr value, EmitExpr profile, EmitExpr parameter, EmitExpr member) =>
        b.Call(value.Type switch
        {
            PrimitiveType { Kind: Primitive.Int64 } => RuntimeRefs.HostLanding.Land_Int64_RefNumProfile_String_String,
            PrimitiveType { Kind: Primitive.Int128 } => RuntimeRefs.HostLanding.Land_Int128_RefNumProfile_String_String,
            PrimitiveType { Kind: Primitive.UInt128 } => RuntimeRefs.HostLanding.Land_UInt128_RefNumProfile_String_String,
            PrimitiveType { Kind: Primitive.Decimal } => RuntimeRefs.HostLanding.Land_Decimal_RefNumProfile_String_String,
            var t when EmitTypeText.Same(t, RuntimeRefs.Types.CobolDec) => RuntimeRefs.HostLanding.Land_CobolDec_RefNumProfile_String_String,
            var t => throw new InvalidOperationException($"HostEntryEmitter.Land: no landing of a {EmitTypeText.Format(t)} host value"),   // partial function: the host value types the landing rows cover
        }, null, value, profile, parameter, member);

    /// <summary>An UNSIGNED 16-byte binary item's landed value is its container's BITS (<c>HostLanding.Land</c>), read as the unsigned value it is
    /// (<see cref="CobolNum.FormatImage(UInt128, in NumProfile)"/>): the landed <c>Int128</c> converted to <c>UInt128</c>.</summary>
    internal static EmitExpr Unsigned16(EmitBuilder b, PicInfo pic, EmitExpr landed) =>
        IsUnsigned16(pic) ? b.Convert(landed, new PrimitiveType(Primitive.UInt128), ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_UInt128) : landed;

    /// <summary><c>CobolNum.FormatImage(number, in profile)</c> of an <c>Int128</c> or, for an unsigned 16-byte item, a <c>UInt128</c> (<see cref="Unsigned16(EmitBuilder, PicInfo, EmitExpr)"/>).</summary>
    internal static EmitExpr FormatImage(EmitBuilder b, EmitExpr number, EmitExpr profile) =>
        b.Call(EmitTypeText.Is(number.Type, Primitive.UInt128) ? RuntimeRefs.CobolNum.FormatImage_UInt128_RefNumProfile : RuntimeRefs.CobolNum.FormatImage_Int128_RefNumProfile,
            null, number, profile);

    /// <summary>⛔ THE ONE NUMERIC DECODE of a fixed-point item's record image into its host type — an elementary formal's storage and a published record's member alike
    ///: <see cref="HostLanding.TryDecode"/>'s validity rule (the first refusal kept in <paramref name="failure"/>, the target unchanged and
    /// <paramref name="onFail"/> run), then the host type's exact conversion:
    /// <c>{ Int128 __hu; if (HostLanding.TryDecode(image, in profile, name, ref failure, out __hu)) assign(convert); else onFail }</c>.</summary>
    internal static EmitStmt NumericDecode(EmitBuilder b, HostType type, PicInfo pic, EmitExpr image, EmitExpr profile, Func<EmitExpr> name, Func<EmitExpr, EmitStmt> assign,
        EmitPlace failure, EmitStmt? onFail)
    {
        var int128 = new PrimitiveType(Primitive.Int128);
        var hu = b.NewLocal("__hu", int128);
        EmitExpr Hu() => b.Load(b.LocalAt(hu));
        var scale = b.Constant(new PrimitiveType(Primitive.Int32), pic.Scale);
        var tryDecode = b.Call(RuntimeRefs.HostLanding.TryDecode, null, image, profile, name(), b.AddressOf(failure), b.AddressOf(b.LocalAt(hu), EmitRefKind.Out));
        Block? otherwise = onFail is null ? null : b.Block(onFail);
        if (type.Kind is HostTypeKind.Dec && IsUnsigned16(pic))
        {
            var hd = b.NewLocal("__hd", RuntimeRefs.Types.CobolDec);
            return b.Block(b.LocalDecl(hu), b.LocalDecl(hd),
                b.If(b.Logical(LogicalOp.AndAlso, tryDecode, b.Call(RuntimeRefs.HostLanding.TryDec, null, Unsigned16(b, pic, Hu()), scale, name(), b.AddressOf(failure),
                    b.AddressOf(b.LocalAt(hd), EmitRefKind.Out))), b.Block(assign(b.Load(b.LocalAt(hd)))), otherwise));
        }
        EmitExpr convert = type.Kind switch
        {
            HostTypeKind.Integer => type.CsType switch
            {
                "UInt128" => b.Convert(Hu(), new PrimitiveType(Primitive.UInt128), ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_UInt128),
                "Int128" => b.Call(RuntimeRefs.HostLanding.Integer, null, Hu(), scale),
                _ => b.Convert(b.Call(RuntimeRefs.HostLanding.Integer, null, Hu(), scale), new PrimitiveType(Primitive.Int64), ConversionKind.UserDefined, false,
                    RuntimeRefs.Int128.op_Explicit_Int128_Returns_Int64),
            },
            HostTypeKind.Decimal => b.Call(RuntimeRefs.HostLanding.Decimal, null, Hu(), scale),
            HostTypeKind.Dec => b.Call(RuntimeRefs.HostLanding.Dec, null, Hu(), scale),
            _ => throw new InvalidOperationException($"HostEntryEmitter.NumericDecode: {type.Kind} is not a fixed-point row"),   // partial function: the fixed-point host type rows only
        };
        return b.Block(b.LocalDecl(hu), b.If(tryDecode, b.Block(assign(convert)), otherwise));
    }

    private static bool IsUnsigned16(PicInfo pic) =>
        pic is { Truncation: NumericTruncation.BinaryCapacity, Signed: false, StorageWidth: 16 };

    private static InvalidOperationException Unsupported(Item f) =>
        new($"HostEntryEmitter: the host entry has no landing for '{f.Description.CobolName}' ({f.Type.Kind})");
}
