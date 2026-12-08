// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.DataDivision;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Verbs;
using static WiseOwl.Cobol.Lowering.Emit.EmitText;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Compiler.Backend;
using System.Collections.Immutable;

namespace WiseOwl.Cobol.Lowering;

/// <summary>
/// ⛔ THE .NET HOST ENTRY — A GENERATED CALLER (DESIGN-external-repository §4.3, §4.4; kb/Work PB2099). For every
/// outermost program and every function unit — a definition, or a prototype the group does not also define — the module
/// declares one <c>public static class</c> whose <c>Call</c> is the .NET counterpart of a CALL statement naming the unit,
/// and whose <c>Cancel</c> (a program's only) is the counterpart of a CANCEL statement. ISO §2023:14.2.3 GR13: "When either the
/// activating or the activated runtime element is other than a COBOL runtime element, the implementor shall specify the
/// restrictions and mechanisms for all supported language products"; this is that mechanism for .NET, and its one
/// restriction — the landing loses nothing — is <see cref="HostLanding"/>'s.
/// <para>⛔ <b>IT IS A CALLER, NOT A SECOND BOUNDARY.</b> The body is exactly the parts §2023:4.3 lists, which the §17.3 drift
/// test asserts on the emitted corpus: <c>__CobolModule.EnsureRegistered()</c> (a definition's entry only); one
/// <see cref="HostLanding"/> landing per formal into a detached storage of the formal's own description, with the alias
/// grouping (one storage for one variable given to two formals of one description, <see cref="HostLanding.RequireDistinct"/>
/// for two descriptions); one <c>CobolArg</c> per formal over that storage, stating the
/// description a CALL site that checks EC-PROGRAM-ARG-MISMATCH states; exactly one <c>ProgramRegistry.CallProgram</c> with
/// <c>callerPath: null</c> (the outermost boundary, kb/Work R48) and <c>siteArgMismatchChecking: true</c>; a
/// <c>finally</c> of <see cref="HostLanding"/> decodes; the RETURNING decode. No catch clause, no instance, no mapping of
/// an EC condition: every activation step stays <c>ProgramTable.CallProgram</c>'s.</para>
/// <para><b>The signature attributes are the unit's record, transcribed.</b> With <c>--repository-update on</c> the binder wrote
/// each published unit's record (<see cref="BoundUnit.Record"/>; DESIGN-external-repository §6.2, §9.1; kb/Work PB4319), and
/// <see cref="RepositoryAttributeRenderer"/> transcribes it onto the class, the <c>Call</c> parameters and its return value; a unit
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
/// <param name="dataEmitterFor">A unit's data-division emitter over the host-entry class named (its numeric profiles are that class's), which states the DESCRIPTION'S fresh cell of a formal
/// (<see cref="DataEmitter.FreshArea"/>) for a record the host builds an area of.</param>
/// <param name="editionYear">The ISO edition the compilation targets, which names the condition a function's locate miss raises
/// (<see cref="Editions.ExceptionNameRule.NameInEdition"/>; kb/Work PB6107).</param>
internal sealed class HostEntryEmitter(SignEncoding signEncoding, GroupAtomTable atoms,
    Func<DataBindResult, string, DataEmitter> dataEmitterFor, int editionYear)
{
    /// <summary>Emit the host-entry class of every unit the compilation publishes (<paramref name="entryUnits"/>,
    /// <see cref="BoundCompilation.EntryUnits"/>: DESIGN-external-repository §7.2), each named by the one allocator in the module
    /// namespace's type scope (<paramref name="moduleTypes"/> — the names the module already declares there). A group item
    /// <see cref="PublishedRecordEmitter.Renders"/> refuses is an internal compiler error in <c>EmitEntry</c>, never a missing
    /// entry (the binder admits no such shape since kb/Work PB3273: COBOL0853, COBOL0854).</summary>
    internal void Emit(IReadOnlyList<BoundUnit> entryUnits, IEnumerable<string> moduleTypes, CodeWriter w)
    {
        var scope = CsNameScope.ModuleTypes(moduleTypes);
        foreach (var unit in entryUnits)
            EmitEntry(unit, CsNames.Allocate(DataItem.Sanitize(unit.Name), scope), w);
    }

    /// <summary>One formal (or the RETURNING item) as the entry handles it; <paramref name="CsType"/> is its host type's
    /// C# spelling — for a group, its published record struct — and <paramref name="Activation"/> the §2023:14.8.2 description
    /// the binder built for it (<see cref="BoundUnit.FormalDescriptions"/>, <see cref="BoundUnit.ReturningDescription"/>;
    /// kb/Work PB2403), null for an item with no crossing form.</summary>
    private sealed record Item(DataItem Description, ActivationDescription? Activation, HostType Type, string CsType, string Name,
        string Cell, string? Profile, bool ByValue, bool Optional, string? Seed = null);

    private void EmitEntry(BoundUnit unit, string className, CodeWriter w)
    {
        // ONE scope for the records and the Call parameters, claimed in source order: the Call body names each record
        // type by its simple name, so a parameter spelled like one would shadow it (§2023:4.3 "Names"; review w1093b R1-1).
        var members = CsNameScope.HostEntry(className);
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
        Item Describe(DataItem description, ActivationDescription? activation, string name, bool byValue, bool optional)
        {
            int n = serial++;
            HostType type = HostSurface.TypeOf(description);
            string? profile = null;
            if (CallEmitter.BoundaryProfileNode(description, signEncoding) is { } init)
            {
                profile = $"__hp{n}";
                profiles.Add((profile, init));
            }
            string csType = type.CsType ?? Record(description);
            string? seed = null;
            if (type.Kind is HostTypeKind.Group && PublishedRecordEmitter.HoldsSlots(description) && PublishedRecordEmitter.HoldsComponents(description))
            {
                seed = $"__hs{n}";
                seeds.Add((seed, dataEmitterFor(unit.Data, className).FreshArea(description, description.ByteWidth, firstOrdinal: 0)));
                foreach (var leaf in DataItem.DescendantsOf(description).Where(d => d.IsElementary && d.Pic is { Category: PicCategory.Numeric }))
                    if (seedProfiles.Add(leaf.ProfileName))
                        profiles.Add((leaf.ProfileName, NumProfileTree.Of(leaf.Pic!, signEncoding)));
            }
            return new Item(description, activation, type, csType, name, $"__hc{n}", profile, byValue, optional, seed);
        }
        // A group formal's published record struct, named `<word>_Record` in the class's member scope (§2023:4.3 "Names").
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
                CsNames.Allocate(DataItem.Sanitize(f.Item.CobolName ?? "FILLER"), members), f.ByValue, f.Optional))
            .ToList();
        Item? returning = unit.Data.Linkage.Returning is { } r ? Describe(r, unit.ReturningDescription, "__hr", false, false) : null;
        // The records render first, so every member profile they name is declared with the formals' own.
        var b = new EmitBuilder();
        using var shell = b.Family(EmitFamily.ProgramShell);
        var published = new PublishedRecordEmitter(b, className, MemberProfile);
        var recordTypes = records.Select(r => published.Emit(r.Group, r.Name)).ToList();

        // ⛔ THE CLASS IS A DECLARED TYPE (kb/Work PB6912 step 4): its repository record, its profile and seed fields, its published records (nested
        // record structs) and its Cancel are nodes; Call is a run of its emitter's text where it stands (the class-body door, DESIGN-emit-tree.md section 5).
        var decl = ImmutableArray.CreateBuilder<EmitMember>();
        foreach (var (field, init) in profiles)
            decl.Add(b.Stamp(new FieldDecl(field, RuntimeRefs.Types.NumProfile, Nullability.Oblivious, IsStatic: true, IsReadOnly: true, Visibility.Private, [], init)));
        // the description's fresh cell (kb/Work PB3273)
        foreach (var (field, factory) in seeds)
            decl.Add(b.Stamp(new FieldDecl(field, CellFactoryType, Nullability.Oblivious, IsStatic: true, IsReadOnly: true, Visibility.Private, [], factory)));
        decl.AddRange(recordTypes);
        // The unit's repository record (DESIGN-external-repository §6.2 "Anchoring"): its identity always; with
        // --repository-update on, its signature too — the unit facts on [CobolUnit], the record's tables on the class,
        // each formal's tree on its own Call parameter (formals and records are both in LINKAGE order) and the RETURNING
        // item's on the return value.
        var record = unit.Record;
        var callRun = w.OpenMembers();
        string returnType = returning is null ? "void" : returning.CsType;
        string signature = string.Join(", ", formals.Select((f, i) =>
            (record is null ? "" : RepositoryAttributeRenderer.FormalRecord(record.Formals[i]) + " ") + ParameterText(f)));
        if (record?.Returning is { } returningRecord)
            w.Line(RepositoryAttributeRenderer.ReturningRecord(returningRecord));
        using (w.Block($"public static {returnType} Call({signature})"))
            EmitCallBody(unit, formals, returning, w);
        decl.Add(callRun.Close());
        // A host's CANCEL is no COBOL statement of any edition, so it obeys the current GR5 (kb/Work PB5241): CANCEL the unit (ISO §2023:14.9.5) in the
        // current run unit.
        if (!unit.IsFunction)
            decl.Add(b.Stamp(new MethodDecl("Cancel", [], Void, Nullability.Oblivious, IsStatic: true, Visibility.Public, b.Block(b.Do(b.Call(RuntimeRefs.ProgramRegistry.Cancel, null,
                b.Constant(Str, unit.ExternalizedName), b.Constant(Str, null), b.Constant(BoolType, true)))), [])));
        var attributes = ImmutableArray.CreateBuilder<AttributeUse>();
        attributes.Add(RepositoryAttributeNodes.Node(b, RepositoryAttributes.UnitAttribute(unit.RepositoryKind, unit.Name, unit.ExternalizedName, record)));
        if (record is not null)
            foreach (var table in RepositoryAttributes.TableAttributes(record))
                attributes.Add(RepositoryAttributeNodes.Node(b, table));
        w.Declare(b.Stamp(new TypeDecl(className, TypeDeclKind.StaticClass, Visibility.Public, [], decl.ToImmutable(), attributes.ToImmutable())));
    }

    private static readonly EmitType Void = new PrimitiveType(Primitive.Void);
    private static readonly EmitType BoolType = new PrimitiveType(Primitive.Boolean);
    private static readonly EmitType Str = new PrimitiveType(Primitive.String);
    /// <summary>A description's fresh-cell factory, <c>Func&lt;StorageCell&gt;</c> (<see cref="DataEmitter.FreshArea"/>).</summary>
    private static readonly EmitType CellFactoryType = new GenericInstance(RuntimeRefs.Types.Func_1, [RuntimeRefs.Types.StorageCell]);

    /// <summary>A formal's <c>Call</c> parameter: BY VALUE by value, BY REFERENCE by <c>ref</c> (the variable the
    /// activated program's stores reach, ISO §2023:14.2.3 GR8), and nullable when the formal is OPTIONAL (null is the omitted
    /// argument, §2023:14.9.4.4 GR11).</summary>
    private static string ParameterText(Item f) =>
        $"{(f.ByValue ? "" : "ref ")}{f.CsType}{(f.Optional && !f.CsType.EndsWith('?') ? "?" : "")} {f.Name}";

    /// <summary>Whether the host type is a value type, so an OPTIONAL formal's parameter is a <see cref="Nullable{T}"/>.</summary>
    private static bool IsValueType(HostType t) =>
        t.Kind is HostTypeKind.Group or HostTypeKind.Integer or HostTypeKind.Decimal or HostTypeKind.Dec or HostTypeKind.Float or HostTypeKind.Index or HostTypeKind.MessageTag
        || t is { Kind: HostTypeKind.Pointer, CsType: "ProgramPointer" or "FunctionPointer" };

    private void EmitCallBody(BoundUnit unit, List<Item> formals, Item? returning, CodeWriter w)
    {
        if (!unit.IsPrototype)
            w.Line($"{ModuleNamespace.RegistrarClass}.EnsureRegistered();   // this assembly's programs, once per run unit (DESIGN-external-repository §11.2)");
        // 1. Landing, before anything is activated (§2023:4.3 "One storage for one variable passed twice"). Only two ref
        //    parameters of one CLR type can refer to one variable. One description: one storage, so the earlier
        //    formal's cell is the later one's when the variable is one (the landing's AreSame arm). Two descriptions:
        //    one storage cannot be both, so the variable is refused by its own statement, and every such statement
        //    precedes the FIRST landing, so the shape rule is decided before any value is: a value one formal would
        //    refuse never hides that the call is malformed. The two storages' cells are of different types whenever
        //    the descriptions land differently (an index and a PIC 99 item are both `ref long`; NIST IC207A), so the
        //    refusal is never an arm of the landing.
        var aliases = new string[formals.Count];
        for (int i = 0; i < formals.Count; i++)
        {
            var f = formals[i];
            aliases[i] = "";
            if (f.ByValue) continue;
            for (int j = i - 1; j >= 0; j--)
            {
                var e = formals[j];
                if (e.ByValue || e.CsType != f.CsType || (e.Optional != f.Optional && IsValueType(e.Type))) continue;
                string sameVariable = $"global::System.Runtime.CompilerServices.Unsafe.AreSame(ref {e.Name}, ref {f.Name})";
                // The arm shares only a storage that exists, so one null variable is landed as two would be (§2023:4.3):
                // an OPTIONAL later formal is omitted before the arm is asked (below), and when only the earlier
                // formal is OPTIONAL it was omitted, so the later one lands the null by its own row (a text refuses
                // it, a data pointer's is NULL).
                if (unit.FormalsOfOneDescription.Contains((j, i)))
                    aliases[i] += $"{sameVariable}{(e.Optional && !f.Optional ? $" && {e.Cell} is not null" : "")} ? {e.Cell} : ";
                else
                    w.Line($"{RuntimeApi.Access.HostLandingRequireDistinct}({sameVariable}, {CsLiteral(e.Name)}, {CsLiteral(f.Name)});");
            }
        }
        //    Then each host value into a detached storage of its formal's description, exactly or refused (HostLanding).
        for (int i = 0; i < formals.Count; i++)
        {
            var f = formals[i];
            string landed = aliases[i] + Storage(f);
            if (f.Optional) landed = $"{f.Name} is null ? null : {landed}";
            w.Line($"var {f.Cell} = {landed};");
        }
        if (returning is not null)
            w.Line($"var {returning.Cell} = {ReceiverSeed(returning)};");
        // 2. One CobolArg per formal over that storage, as a CALL site that checks EC-PROGRAM-ARG-MISMATCH renders it.
        string args = formals.Count == 0 ? "global::System.Array.Empty<CobolArg>()"
            : $"new CobolArg[] {{ {string.Join(", ", formals.Select(Arg))} }}";
        string ret = returning is null ? "null" : ArgOver(returning, CobolPassMode.Reference);
        string notFound = unit.IsFunction
            ? $", notFoundEc: \"{Editions.ExceptionNameRule.NameInEdition("EC-FUNCTION-NOT-FOUND", editionYear)}\", asFunction: true"
            : "";
        bool decodes = formals.Any(f => !f.ByValue) || returning is not null;
        if (decodes) w.Line("global::System.FormatException? __hbad = null;");
        // 3. The one activation boundary — the outermost one (callerPath null), with the activating half of GR3 d) on.
        string call = $"{RuntimeApi.Access.ProgramRegistryCallProgram}({CsLiteral(unit.ExternalizedName)}, null, {args}, {ret}{notFound}, "
            + "siteArgMismatchChecking: true);";
        if (formals.Any(f => !f.ByValue))
        {
            w.Line($"try {{ {call} }}");
            // 4. Write-back, whether the boundary returned or threw: each BY REFERENCE variable decoded by its formal's
            //    description, by the one validity rule; content that fails it leaves the variable unchanged.
            using (w.Block("finally"))
                foreach (var f in formals.Where(f => !f.ByValue))
                    w.Line(f.Optional ? $"if ({f.Cell} is not null) {{ {Decode(f, f.Name)} }}" : Decode(f, f.Name));
        }
        else w.Line(call);
        if (returning is not null)
        {
            w.Line($"{returning.CsType} __hres = default;");
            w.Line(Decode(returning, "__hres"));
        }
        if (decodes) w.Line("if (__hbad is not null) throw __hbad;");
        if (returning is not null) w.Line("return __hres;");
    }

    /// <summary>The detached storage of a formal's description, landed from its host value (§2023:14.2.3 9)/10)).</summary>
    private string Storage(Item f)
    {
        string value = f.Optional && IsValueType(f.Type) ? $"{f.Name}.GetValueOrDefault()" : f.Name;
        DataItem d = f.Description;
        // A group: its published record's image, every member landed exactly (PublishedRecordEmitter), crossing as the
        // CALL lane's TEXT crossing of a group of its description.
        if (f.Type.Kind is HostTypeKind.Group)
            return PublishedRecordEmitter.HoldsSlots(d)
                // A record holding references: the CALL lane's cell area (kb/Work PB2087), its image and its slots — and,
                // when it also holds variable-length components, those in the cell's component slots, the cell the
                // description's own fresh cell (kb/Work PB3273).
                ? $"{value}.__Area({CsLiteral(f.Name)}{(f.Seed is null ? "" : $", {f.Seed}")})"
                : PublishedRecordEmitter.HoldsComponents(d)
                // A variable-length record: the CALL lane's variable-length carrier of its description (ISO §2023:8.5.1.12).
                ? RuntimeApi.VarGroupCell($"{value}.__Var({CsLiteral(f.Name)})")
                : $"ManagedPointer<string>.Cell({GroupCrossing(d, $"{value}.__Land({CsLiteral(f.Name)})")})";
        PicInfo pic = d.Pic ?? throw Unsupported(f);
        string member = "null";
        return f.Type.Kind switch
        {
            HostTypeKind.Integer or HostTypeKind.Decimal or HostTypeKind.Dec =>
                $"ManagedPointer<string>.Cell({RuntimeApi.NumFormatImage(Unsigned16(pic, $"{RuntimeApi.Access.HostLandingLand}({value}, {f.Profile}, {CsLiteral(f.Name)}, {member})"), f.Profile!)})",
            // A data pointer's NULL is the runtime's Null singleton (the value the predefined address NULL denotes),
            // never a .NET null reference, which the activated program's pointer reads would dereference.
            HostTypeKind.Pointer when pic.Category is PicCategory.Pointer =>
                $"ManagedPointer<{pic.EmitType()}>.Cell({value} ?? {RuntimeApi.Access.ManagedPointerNull})",
            HostTypeKind.Float or HostTypeKind.Index or HostTypeKind.Pointer or HostTypeKind.ObjectReference
                or HostTypeKind.MessageTag =>
                $"ManagedPointer<{pic.EmitType()}>.Cell({value})",
            HostTypeKind.Text when d.IsAnyLength =>
                $"ManagedPointer<string>.Cell({RuntimeApi.Access.HostLandingLandVariable}({value}, {RuntimeApi.UnstatedBoundaryLength},{Bool(pic.Category is PicCategory.Boolean)}, {CsLiteral(f.Name)}, {member}))",
            HostTypeKind.Text when d.IsDynamicLength =>
                $"ManagedPointer<string>.Cell({RuntimeApi.Access.HostLandingLandVariable}({value}, {d.DynMaxSize}, {Bool(pic.Category is PicCategory.Boolean)}, {CsLiteral(f.Name)}, {member}))",
            HostTypeKind.Text =>
                $"ManagedPointer<string>.Cell({RuntimeApi.Access.HostLandingLandText}({value}, {CallEmitter.BoundaryImageWidth(d)}, {Bool(d.Justified)}, {Bool(pic.Category is PicCategory.Boolean)}, {CsLiteral(f.Name)}, {member}))",
            _ => throw Unsupported(f),
        };
    }

    /// <summary>A group's record image (<paramref name="image"/>, one character per byte) as the CALL lane's TEXT crossing
    /// of a group of <paramref name="group"/>'s description carries it (<c>CallEmitter.CallStringRead</c>): the image
    /// itself, except that a bit or national group crosses as the elementary item it is treated as (ISO §2023:14.8.2.1's NOTE,
    /// kb/Work PB1166) — its boolean or national character positions.</summary>
    private static string GroupCrossing(DataItem group, string image) =>
        !group.IsAsIfElementary ? image
        : group.GroupUsage is GroupUsage.National ? RuntimeApi.NatReadWindow(image, "0", $"{group.AsIfPic!.Length}")
        : RuntimeApi.BitsReadWindow(image, "0", $"{group.AsIfPic!.Length}");

    /// <summary>The inverse of <see cref="GroupCrossing"/>: the record image a group's crossing text carries.</summary>
    private static string GroupImage(DataItem group, string crossing) =>
        !group.IsAsIfElementary ? crossing
        : group.GroupUsage is GroupUsage.National ? RuntimeApi.NatBytes(crossing)
        : RuntimeApi.BitsPack(crossing, $"{group.AsIfPic!.Length}");

    /// <summary>An UNSIGNED 16-byte binary item's landed value is its container's BITS (<c>HostLanding.Land</c>), which the
    /// image is formatted from as the unsigned value it is (<see cref="CobolNum.FormatImage(UInt128, in NumProfile)"/>).</summary>
    internal static string Unsigned16(PicInfo pic, string landed) =>
        IsUnsigned16(pic) ? $"unchecked((UInt128){landed})" : landed;

    private static bool IsUnsigned16(PicInfo pic) =>
        pic is { Truncation: NumericTruncation.BinaryCapacity, Signed: false, StorageWidth: 16 };

    /// <summary>The RETURNING item's storage, allocated by the entry as an activating COBOL element allocates it (ISO
    /// §2023:14.2.3 GR6 NOTE 1): the initial content of its description's storage form — for a group, the image of a record
    /// the host would construct (text members spaces, numbers zero).</summary>
    private static string ReceiverSeed(Item r)
    {
        DataItem d = r.Description;
        if (r.Type.Kind is HostTypeKind.Group)
            return PublishedRecordEmitter.HoldsSlots(d)
                ? $"new {r.CsType}().__Area({CsLiteral(r.CsType)}{(r.Seed is null ? "" : $", {r.Seed}")})"
                : PublishedRecordEmitter.HoldsComponents(d)
                ? RuntimeApi.VarGroupCell($"new {r.CsType}().__Var({CsLiteral(r.CsType)})")
                : $"ManagedPointer<string>.Cell({GroupCrossing(d, $"new {r.CsType}().__Land({CsLiteral(r.CsType)})")})";
        PicInfo pic = d.Pic ?? throw Unsupported(r);
        return r.Type.Kind switch
        {
            HostTypeKind.Integer or HostTypeKind.Decimal or HostTypeKind.Dec =>
                $"ManagedPointer<string>.Cell({RuntimeApi.NumFormatImage("(Int128)0", r.Profile!)})",
            HostTypeKind.Pointer when pic.Category is PicCategory.Pointer => $"ManagedPointer<{pic.EmitType()}>.Cell({RuntimeApi.Access.ManagedPointerNull})",
            HostTypeKind.Float or HostTypeKind.Index or HostTypeKind.Pointer or HostTypeKind.ObjectReference
                or HostTypeKind.MessageTag =>
                $"ManagedPointer<{pic.EmitType()}>.Cell(default!)",
            HostTypeKind.Text when d.IsAnyLength || d.IsDynamicLength => "ManagedPointer<string>.Cell(\"\")",
            HostTypeKind.Text => $"ManagedPointer<string>.Cell(new string('{(pic.Category is PicCategory.Boolean ? '0' : ' ')}', {CallEmitter.BoundaryImageWidth(d)}))",
            _ => throw Unsupported(r),
        };
    }

    /// <summary>A formal's <c>CobolArg</c>: the omitted-argument carrier for an OPTIONAL formal given null (§2023:14.9.4.4
    /// 11)), else <see cref="ArgOver"/> in the formal's own mode.</summary>
    private string Arg(Item f)
    {
        string arg = ArgOver(f, f.ByValue ? CobolPassMode.Value : CobolPassMode.Reference);
        return f.Optional
            ? $"{f.Cell} is null ? new CobolArg({RuntimeApi.PassModeText(CobolPassMode.Reference)}, {RuntimeApi.Access.ManagedPointerNull}, null) : {arg}"
            : arg;
    }

    /// <summary>⛔ THE ARGUMENT OVER THE DETACHED STORAGE, stating what a CALL site that checks EC-PROGRAM-ARG-MISMATCH
    /// states for storage of this description (<c>CallEmitter</c>'s carried description, kb/Work PB873/PB165): a numeric
    /// item's <c>NumProfile</c>, the fixed storage length (§2023:14.8.2.3.2 1)), and the §2023:14.8.2 description, so §2023:14.9.4.4 GR3d
    /// compares it with the activated program's formal when that program enables the check. The length and the description
    /// are stated by the CALL lane's own renderer, <see cref="CallEmitter.Described(string, int, string?)"/>
    /// (DESIGN-external-repository §17.3 "One renderer").</summary>
    private string ArgOver(Item f, CobolPassMode mode)
    {
        // A record holding references crosses as a COBOL argument of cell-backed storage does (CallEmitter.AreaOf): its
        // characters, and the cell area the activated program's formal is laid over (ISO §2023:14.2.3 GR8).
        string carrier = f.Cell, area = "";
        if (f.Type.Kind is HostTypeKind.Group && PublishedRecordEmitter.HoldsSlots(f.Description))
        {
            carrier = $"ManagedPointer<string>.OverField(() => {f.Cell}.Ref, __v => {{ {f.Cell}.Ref = __v; }})";
            // A record that also holds variable-length components states the group's §2023:8.5.1.12 atoms and its first component
            // (ordinal 0 of its own cell), as a CALL's area of such a group does (CallEmitter.AreaOf): the formal of the
            // same storage is laid over this area only when it can show it shares the shape (CobolArgAdapt.Area).
            area = PublishedRecordEmitter.HoldsComponents(f.Description)
                ? $", Area: {RuntimeApi.ArgArea(f.Cell, "0", "0", atoms.Ref(VariableLengthCompatibility.GroupAtoms(f.Description)!))}"
                : $", Area: {RuntimeApi.ArgArea(f.Cell, "0")}";
        }
        string built = $"new CobolArg({RuntimeApi.PassModeText(mode)}, {carrier}, {f.Profile ?? "null"}{area})";
        string? description = f.Activation is { } d ? EmitHole.Text(ActivationDescriptionTree.Of(d)) : null;
        return CallEmitter.Described(built, StorageLength(f), description);
    }

    /// <summary>The fixed storage length the argument states: the CALL lane's own rule
    /// (<see cref="CallEmitter.ArgumentLength(DataItem, CallCrossing)"/>) for the detached storage's crossing.</summary>
    private static int StorageLength(Item f) =>
        CallEmitter.ArgumentLength(f.Description, ActivationCrossing.Of(f.Description, CrossingStorage.HostImage));

    /// <summary>⛔ THE ONE VALIDITY RULE (DESIGN-external-repository §4.3 "Write-back and RETURNING"): the storage's content
    /// decoded into <paramref name="target"/> by its description — a numeric content only when the class test NUMERIC is
    /// true of it (<see cref="HostLanding.TryDecode"/>), keeping the first refusal in <c>__hbad</c> and the target
    /// unchanged. Decoding never narrows: the host type holds every value the storage can (<see cref="HostSurface"/>).</summary>
    private static string Decode(Item f, string target)
    {
        string word = f.Name == "__hr" ? f.Description.CobolName ?? "RETURNING" : f.Name;
        if (f.Type.Kind is HostTypeKind.Group)
            return $"{{ if ({f.CsType}.__TryGet"
                + (PublishedRecordEmitter.HoldsSlots(f.Description)
                    // The cell area read back: its image, each reference from its slot, and its components from its slots.
                    ? $"Area({f.Cell}"
                    : PublishedRecordEmitter.HoldsComponents(f.Description) ? $"({f.Cell}.Value, null"
                    : $"({GroupImage(f.Description, $"{f.Cell}.Value")}, null, 0")
                + $", {CsLiteral(word + ".")}, ref __hbad, out var __hg)) {target} = __hg; }}";
        PicInfo pic = f.Description.Pic ?? throw Unsupported(f);
        return f.Type.Kind is HostTypeKind.Integer or HostTypeKind.Decimal or HostTypeKind.Dec
            ? NumericDecode(f.Type, pic, $"{f.Cell}.Value", f.Profile!, CsLiteral(word), target, "__hbad", "")
            : $"{target} = {f.Cell}.Value;";
    }

    /// <summary>⛔ THE ONE NUMERIC DECODE of a fixed-point item's record image <paramref name="image"/> into
    /// <paramref name="target"/> of its host type — an elementary formal's storage and a published record's member alike:
    /// <see cref="HostLanding.TryDecode"/>'s validity rule (the first refusal kept in <paramref name="failure"/>, the
    /// target unchanged and <paramref name="onFail"/> run), then the host type's exact conversion.</summary>
    internal static string NumericDecode(HostType type, PicInfo pic, string image, string profile, string name, string target,
        string failure, string onFail)
    {
        string scale = $"{pic.Scale}";
        string tryDecode = $"{RuntimeApi.Access.HostLandingTryDecode}({image}, {profile}, {name}, ref {failure}, out Int128 __hu)";
        if (type.Kind is HostTypeKind.Dec && IsUnsigned16(pic))
            return $"{{ if ({tryDecode} && {RuntimeApi.Access.HostLandingTryDec}(unchecked((UInt128)__hu), {scale}, {name}, ref {failure}, "
                + $"out CobolDec __hd)) {target} = __hd;{onFail} }}";
        string convert = type.Kind switch
        {
            HostTypeKind.Integer => type.CsType switch
            {
                "UInt128" => "unchecked((UInt128)__hu)",
                "Int128" => $"{RuntimeApi.Access.HostLandingInteger}(__hu, {scale})",
                _ => $"(long){RuntimeApi.Access.HostLandingInteger}(__hu, {scale})",
            },
            HostTypeKind.Decimal => $"{RuntimeApi.Access.HostLandingDecimal}(__hu, {scale})",
            HostTypeKind.Dec => $"{RuntimeApi.Access.HostLandingDec}(__hu, {scale})",
            _ => throw new InvalidOperationException($"HostEntryEmitter.NumericDecode: {type.Kind} is not a fixed-point row"),
        };
        return $"{{ if ({tryDecode}) {target} = {convert};{onFail} }}";
    }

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

    /// <summary>The node form of <see cref="Unsigned16(PicInfo, string)"/>: an unsigned 16-byte item's landed <c>Int128</c> is its bits, read as <c>UInt128</c>.</summary>
    internal static EmitExpr Unsigned16(EmitBuilder b, PicInfo pic, EmitExpr landed) =>
        IsUnsigned16(pic) ? b.Convert(landed, new PrimitiveType(Primitive.UInt128), ConversionKind.UserDefined, false, RuntimeRefs.Int128.op_Explicit_Int128_Returns_UInt128) : landed;

    /// <summary><c>CobolNum.FormatImage(number, in profile)</c> of an <c>Int128</c> or, for an unsigned 16-byte item, a <c>UInt128</c> (<see cref="Unsigned16(EmitBuilder, PicInfo, EmitExpr)"/>).</summary>
    internal static EmitExpr FormatImage(EmitBuilder b, EmitExpr number, EmitExpr profile) =>
        b.Call(EmitTypeText.Is(number.Type, Primitive.UInt128) ? RuntimeRefs.CobolNum.FormatImage_UInt128_RefNumProfile : RuntimeRefs.CobolNum.FormatImage_Int128_RefNumProfile,
            null, number, profile);

    /// <summary>The node form of <see cref="NumericDecode(HostType, PicInfo, string, string, string, string, string, string)"/>, the one numeric decode while the entry's
    /// <c>Call</c> is still text (kb/Work PB6912): <c>{ Int128 __hu; if (HostLanding.TryDecode(image, in profile, name, ref failure, out __hu)) assign(convert); else onFail }</c>.</summary>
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
            _ => throw new InvalidOperationException($"HostEntryEmitter.NumericDecode: {type.Kind} is not a fixed-point row"),   // partial function: the fixed-point rows only, as the text twin
        };
        return b.Block(b.LocalDecl(hu), b.If(tryDecode, b.Block(assign(convert)), otherwise));
    }

    private static string Bool(bool b) => b ? "true" : "false";

    private static InvalidOperationException Unsupported(Item f) =>
        new($"HostEntryEmitter: the host entry has no landing for '{f.Description.CobolName}' ({f.Type.Kind})");
}
