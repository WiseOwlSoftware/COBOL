// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Globalization;
using System.Reflection;
using System.Reflection.Emit;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;
using System.Text;

namespace WiseOwl.Cobol.Tests.Shared;

/// <summary>
/// THE DECODED VIEW OF AN EMITTED ASSEMBLY (kb/Work PB6834 package P3): an assembly and its portable PDB, read with
/// System.Reflection.Metadata and rendered as one canonical text, so two writers' outputs compare as text. It renders
/// everything the writer seam states (<c>IIlWriter</c>'s contract) and nothing a writer may legitimately choose:
/// <list type="bullet">
/// <item>RENDERED IN ROW ORDER (the seam fixes the order): TypeDef, Field, MethodDef, Param, the custom attributes of
/// each parent, InterfaceImpl, MethodImpl, the PDB's Document, MethodDebugInformation and LocalScope rows.</item>
/// <item>RENDERED AS SORTED MULTISETS (a writer numbers them as it meets them, but must write each once): AssemblyRef,
/// TypeRef, TypeSpec, MemberRef, MethodSpec. A duplicated row is a second line, so it shows.</item>
/// <item>NEVER RENDERED (identifiers and heap layout, which the contract leaves to each writer): the MVID, the PDB id,
/// time stamps, heap offsets, token row numbers of references, StandAloneSig row sharing.</item>
/// </list>
/// Every token an instruction carries is rendered RESOLVED (a reference by its name and signature), every branch
/// target as the INDEX of the instruction it lands on, every exception-clause bound and sequence-point offset likewise.
/// The opcode table is <see cref="OpCodes"/>, not the seam's own <c>IlOp</c>, so the view is an independent reading.
/// Anything the reader cannot place (a branch into the middle of an instruction, an unknown opcode) is rendered as
/// such, never dropped, so a writer's corruption shows as a difference rather than a decoder crash.
/// </summary>
internal static class IlDecodedView
{
    /// <summary>Render <paramref name="pe"/> and, when given, <paramref name="pdb"/>.</summary>
    public static string Decode(byte[] pe, byte[]? pdb)
    {
        using var peReader = new PEReader(ImmutableArray.Create(pe));
        MetadataReader md = peReader.GetMetadataReader();
        var names = new Names(md);
        var w = new StringBuilder();

        RenderHeaders(w, peReader, md, names);
        RenderAssembly(w, md, names);
        var bodies = new Dictionary<MethodDefinitionHandle, DecodedBody>();
        RenderTypes(w, peReader, md, names, bodies);
        RenderReferences(w, md, names);
        if (pdb is not null) RenderPdb(w, pdb, md, names, bodies);
        return w.ToString();
    }

    /// <summary>What a writer stated for one body: its opcodes (by encoding), max stack and code size.</summary>
    public sealed record BodyFacts(ImmutableArray<ushort> Opcodes, int MaxStack, int CodeSize, bool Tiny);

    /// <summary>The bodies of <paramref name="pe"/> by <c>Type::Method</c> (a nested type as <c>Outer/Inner</c>).</summary>
    public static IReadOnlyDictionary<string, BodyFacts> Bodies(byte[] pe)
    {
        using var peReader = new PEReader(ImmutableArray.Create(pe));
        MetadataReader md = peReader.GetMetadataReader();
        var names = new Names(md);
        var bodies = new Dictionary<string, BodyFacts>(StringComparer.Ordinal);
        foreach (MethodDefinitionHandle mh in md.MethodDefinitions)
        {
            MethodDefinition m = md.GetMethodDefinition(mh);
            if (m.RelativeVirtualAddress == 0) continue;
            MethodBodyBlock body = peReader.GetMethodBody(m.RelativeVirtualAddress);
            ImmutableArray<ushort> opcodes = [.. ReadInstructions(body.GetILBytes()!, md, names).Select(i => (ushort)i.Op.Value)];
            bodies.Add($"{names.TypeDef(m.GetDeclaringType())}::{md.GetString(m.Name)}",
                new BodyFacts(opcodes, body.MaxStack, body.GetILBytes()!.Length, IsTiny(peReader, m.RelativeVirtualAddress)));
        }
        return bodies;
    }

    /// <summary>One decoded instruction: its IL offset, its opcode, its operand rendered by NAME (a member as
    /// <c>Type::Name signature</c>, a field as <c>field Type::Name : type</c>, a string quoted) and its branch targets.</summary>
    public sealed record Instruction(int Offset, OpCode Op, string Operand, ImmutableArray<int> Targets)
    {
        /// <summary>A call, <c>newobj</c>, <c>ldftn</c> or <c>ldvirtftn</c>: the operand names a method.</summary>
        public bool IsMember => Op.OperandType == OperandType.InlineMethod;

        /// <summary>A field access (<c>ldfld</c>, <c>stfld</c>, <c>ldflda</c>, <c>ldsfld</c>, <c>stsfld</c>, <c>ldsflda</c>): the operand names a field.</summary>
        public bool IsField => Op.OperandType == OperandType.InlineField;

        /// <summary>A <c>ldstr</c>: the operand is the quoted string.</summary>
        public bool IsString => Op.OperandType == OperandType.InlineString;

        /// <summary>An unconditional branch (<c>br</c>, <c>br.s</c>).</summary>
        public bool IsUnconditionalBranch => Op.FlowControl == FlowControl.Branch;
    }

    /// <summary>A method body decoded: the method's handle, <c>Type::Name signature</c> and instructions in offset order.</summary>
    public sealed record DecodedMethod(MethodDefinitionHandle Handle, string Key, ImmutableArray<Instruction> Instructions);

    /// <summary>Every method body of <paramref name="pe"/>, decoded, in metadata order.</summary>
    public static IReadOnlyList<DecodedMethod> Methods(byte[] pe)
    {
        using var peReader = new PEReader(ImmutableArray.Create(pe));
        MetadataReader md = peReader.GetMetadataReader();
        var names = new Names(md);
        var methods = new List<DecodedMethod>();
        foreach (MethodDefinitionHandle mh in md.MethodDefinitions)
        {
            MethodDefinition m = md.GetMethodDefinition(mh);
            if (m.RelativeVirtualAddress == 0) continue;
            byte[] il = peReader.GetMethodBody(m.RelativeVirtualAddress).GetILBytes()!;
            methods.Add(new DecodedMethod(mh, names.Token(mh),
                [.. ReadInstructions(il, md, names).Select(i => new Instruction(i.Offset, i.Op, i.Operand, [.. i.Targets]))]));
        }
        return methods;
    }

    /// <summary>How two views differ, as a failed comparison prints it: the lines only <paramref name="expected"/> holds
    /// (<c>  - </c>) and the lines only <paramref name="actual"/> holds (<c>  + </c>), each with its line number, as
    /// multisets so an inserted line does not shift every later one into the report. A line that moved shows on both sides.</summary>
    public static string Difference(string expected, string actual, int maxLines = 40)
    {
        string[] a = expected.Split('\n'), b = actual.Split('\n');
        var w = new StringBuilder();
        Side(a, b, "  - ");
        Side(b, a, "  + ");
        if (w.Length == 0 && expected != actual)
        {
            // The same lines in another order: report the first positions that differ.
            for (int i = 0, shown = 0; i < a.Length && shown < maxLines; i++)
                if (a[i] != b[i])
                {
                    w.Append(CultureInfo.InvariantCulture, $"  - {a[i]}   (line {i + 1}, reordered)\n  + {b[i]}   (line {i + 1}, reordered)\n");
                    shown++;
                }
        }
        return w.Length == 0 ? "(no difference)" : w.ToString();

        void Side(string[] mine, string[] theirs, string mark)
        {
            var remaining = theirs.CountBy(l => l).ToDictionary(StringComparer.Ordinal);
            int shown = 0;
            for (int i = 0; i < mine.Length && shown < maxLines; i++)
            {
                if (remaining.TryGetValue(mine[i], out int n) && n > 0) { remaining[mine[i]] = n - 1; continue; }
                w.Append(mark).Append(mine[i]).Append(CultureInfo.InvariantCulture, $"   (line {i + 1})\n");
                shown++;
            }
        }
    }

    /// <summary>THE RECORDED WRITER DIFFERENCE IN THE COFF HEADER (the lead's ruling, kb/Work PB6834): Mono.Cecil sets
    /// <see cref="Characteristics.Bit32Machine"/> and System.Reflection.Metadata does not, and either may set
    /// <see cref="Characteristics.LargeAddressAware"/>. The loader ignores both bits for an IL-only image (its bitness is
    /// CorFlags', ECMA-335 II.25.3.3.1), so the view masks exactly these two; <c>TheImageKind_IsStated</c> asserts the bits
    /// that do matter (ExecutableImage, Dll, ILONLY without 32BITREQUIRED or 32BITPREFERRED) for each writer.</summary>
    public const Characteristics WriterChosenCharacteristics = Characteristics.LargeAddressAware | Characteristics.Bit32Machine;

    /// <summary>THE RECORDED WRITER DIFFERENCE IN THE DEBUG DIRECTORY (the lead's ruling, kb/Work PB6834): the
    /// System.Reflection.Metadata writer adds a Reproducible entry (its deterministic content id) and Mono.Cecil does
    /// not. The view leaves it out; <c>TheReproducibleEntry_IsTheSrmWritersAlone</c> asserts it present for one and
    /// absent for the other, so a change on either side is seen.</summary>
    public const DebugDirectoryEntryType WriterChosenDebugEntry = DebugDirectoryEntryType.Reproducible;

    private static void RenderHeaders(StringBuilder w, PEReader pe, MetadataReader md, Names names)
    {
        PEHeaders h = pe.PEHeaders;
        w.Append(CultureInfo.InvariantCulture, $"pe machine={h.CoffHeader.Machine} characteristics=[{h.CoffHeader.Characteristics & ~WriterChosenCharacteristics}] magic={h.PEHeader!.Magic} subsystem={h.PEHeader.Subsystem}\n");
        w.Append(CultureInfo.InvariantCulture, $"cor flags=[{h.CorHeader!.Flags}] runtime={h.CorHeader.MajorRuntimeVersion}.{h.CorHeader.MinorRuntimeVersion}");
        int entry = h.CorHeader.EntryPointTokenOrRelativeVirtualAddress;
        w.Append(" entrypoint=").Append(entry == 0 ? "none" : names.Token(MetadataTokens.EntityHandle(entry))).Append('\n');
        w.Append(CultureInfo.InvariantCulture, $"metadata version={md.MetadataVersion}\n");
        foreach (DebugDirectoryEntry d in pe.ReadDebugDirectory())
        {
            if (d.Type == WriterChosenDebugEntry) continue;
            w.Append(CultureInfo.InvariantCulture, $"debug {d.Type} version={d.MajorVersion}.{d.MinorVersion}");
            if (d.Type == DebugDirectoryEntryType.CodeView)
            {
                CodeViewDebugDirectoryData cv = pe.ReadCodeViewDebugDirectoryData(d);
                w.Append(CultureInfo.InvariantCulture, $" path={cv.Path} age={cv.Age}");
            }
            else if (d.Type == DebugDirectoryEntryType.PdbChecksum)
                w.Append(" algorithm=").Append(pe.ReadPdbChecksumDebugDirectoryData(d).AlgorithmName);
            w.Append('\n');
        }
    }

    private static void RenderAssembly(StringBuilder w, MetadataReader md, Names names)
    {
        AssemblyDefinition a = md.GetAssemblyDefinition();
        w.Append(CultureInfo.InvariantCulture,
            $"assembly {md.GetString(a.Name)} version={a.Version} flags=[{a.Flags}] hash={a.HashAlgorithm} culture='{md.GetString(a.Culture)}' key={Hex(md.GetBlobBytes(a.PublicKey))}\n");
        RenderAttributes(w, md, names, a.GetCustomAttributes(), "  ");
        ModuleDefinition m = md.GetModuleDefinition();
        w.Append(CultureInfo.InvariantCulture, $"module {md.GetString(m.Name)} generation={m.Generation}\n");
        RenderAttributes(w, md, names, md.GetCustomAttributes(EntityHandle.ModuleDefinition), "  ");
    }

    private static void RenderTypes(StringBuilder w, PEReader pe, MetadataReader md, Names names, Dictionary<MethodDefinitionHandle, DecodedBody> bodies)
    {
        foreach (TypeDefinitionHandle th in md.TypeDefinitions)
        {
            TypeDefinition t = md.GetTypeDefinition(th);
            w.Append(CultureInfo.InvariantCulture, $"type {names.TypeDef(th)} flags=[{t.Attributes}]");
            if (!t.BaseType.IsNil) w.Append(" extends ").Append(names.Type(t.BaseType));
            if (!t.GetDeclaringType().IsNil) w.Append(" nested-in ").Append(names.TypeDef(t.GetDeclaringType()));
            TypeLayout layout = t.GetLayout();
            if (!layout.IsDefault) w.Append(CultureInfo.InvariantCulture, $" layout pack={layout.PackingSize} size={layout.Size}");
            w.Append('\n');
            RenderAttributes(w, md, names, t.GetCustomAttributes(), "  ");
            // InterfaceImpl rows are sorted by Class, then by the Interface coded index (II.22.23), whose value depends on
            // the row numbers a writer gave its references: the rows of one class are rendered sorted by name.
            foreach (string line in t.GetInterfaceImplementations()
                .Select(ih => "  implements " + names.Type(md.GetInterfaceImplementation(ih).Interface)).Order(StringComparer.Ordinal))
                w.Append(line).Append('\n');
            foreach (FieldDefinitionHandle fh in t.GetFields())
            {
                FieldDefinition f = md.GetFieldDefinition(fh);
                w.Append(CultureInfo.InvariantCulture, $"  field {md.GetString(f.Name)} : {f.DecodeSignature(names, null)} flags=[{f.Attributes}]\n");
                RenderAttributes(w, md, names, f.GetCustomAttributes(), "    ");
            }
            foreach (MethodDefinitionHandle mh in t.GetMethods())
            {
                MethodDefinition m = md.GetMethodDefinition(mh);
                w.Append(CultureInfo.InvariantCulture, $"  method {md.GetString(m.Name)} {Signature(m.DecodeSignature(names, null))} flags=[{m.Attributes}] impl=[{m.ImplAttributes}]\n");
                foreach (ParameterHandle ph in m.GetParameters())
                {
                    Parameter p = md.GetParameter(ph);
                    w.Append(CultureInfo.InvariantCulture, $"    param {p.SequenceNumber} '{md.GetString(p.Name)}' flags=[{p.Attributes}]\n");
                    RenderAttributes(w, md, names, p.GetCustomAttributes(), "      ");
                }
                RenderAttributes(w, md, names, m.GetCustomAttributes(), "    ");
                if (m.RelativeVirtualAddress != 0)
                {
                    DecodedBody body = DecodeBody(pe.GetMethodBody(m.RelativeVirtualAddress), IsTiny(pe, m.RelativeVirtualAddress), md, names);
                    bodies.Add(mh, body);
                    w.Append(body.Text);
                }
            }
            // MethodImpl rows: ECMA-335 II.22.27 sorts the table by Class only, so the rows of one class are in a writer's
            // order; they are rendered sorted. That the table IS sorted is SortedTableViolations' check.
            foreach (string line in t.GetMethodImplementations().Select(ih =>
                {
                    MethodImplementation impl = md.GetMethodImplementation(ih);
                    return $"  override {names.Token(impl.MethodDeclaration)} by {names.Token(impl.MethodBody)}";
                }).Order(StringComparer.Ordinal))
                w.Append(line).Append('\n');
        }
    }

    /// <summary>The rows of the tables ECMA-335 II.22 requires sorted that are out of order in <paramref name="pe"/>:
    /// MethodImpl by Class (II.22.27), CustomAttribute by Parent (II.22.10), NestedClass by NestedClass (II.22.32) and
    /// InterfaceImpl by Class then Interface (II.22.23): the sorted tables the seam's writers fill. A reader
    /// binary-searches them, so an unsorted table hides rows rather than failing, and ILVerify does not check the order.</summary>
    public static IReadOnlyList<string> SortedTableViolations(byte[] pe)
    {
        using var peReader = new PEReader(ImmutableArray.Create(pe));
        MetadataReader md = peReader.GetMetadataReader();
        var violations = new List<string>();
        int previous = 0;
        for (int row = 1; row <= md.GetTableRowCount(TableIndex.MethodImpl); row++)
        {
            int @class = MetadataTokens.GetRowNumber(md.GetMethodImplementation(MetadataTokens.MethodImplementationHandle(row)).Type);
            if (@class < previous) violations.Add($"MethodImpl row {row}: Class {@class} after {previous}");
            previous = @class;
        }
        long previousParent = 0;
        for (int row = 1; row <= md.GetTableRowCount(TableIndex.CustomAttribute); row++)
        {
            long parent = HasCustomAttributeCodedIndex(md.GetCustomAttribute(MetadataTokens.CustomAttributeHandle(row)).Parent);
            if (parent < previousParent) violations.Add($"CustomAttribute row {row}: Parent {parent} after {previousParent}");
            previousParent = parent;
        }
        // NestedClass (II.22.32: sorted by NestedClass) and InterfaceImpl (II.22.23: by Class, then Interface) have no
        // row accessor in the reader, so their key columns are read from the table's bytes (II.24.2.6: a TypeDef index is
        // 2 bytes unless TypeDef has more than 0xFFFF rows; the Interface coded index takes the rest of the row).
        int typeDefIndex = md.GetTableRowCount(TableIndex.TypeDef) > 0xFFFF ? 4 : 2;
        int metadata = peReader.PEHeaders.MetadataStartOffset;
        long Column(TableIndex table, int row, int at, int size)
        {
            int offset = metadata + md.GetTableMetadataOffset(table) + (row - 1) * md.GetTableRowSize(table) + at;
            return size == 2 ? BitConverter.ToUInt16(pe, offset) : BitConverter.ToUInt32(pe, offset);
        }
        long previousNested = 0;
        for (int row = 1; row <= md.GetTableRowCount(TableIndex.NestedClass); row++)
        {
            long nested = Column(TableIndex.NestedClass, row, 0, typeDefIndex);
            if (nested <= previousNested) violations.Add($"NestedClass row {row}: NestedClass {nested} after {previousNested}");
            previousNested = nested;
        }
        int interfaceSize = md.GetTableRowSize(TableIndex.InterfaceImpl) - typeDefIndex;
        (long Class, long Interface) previousImpl = (0, 0);
        for (int row = 1; row <= md.GetTableRowCount(TableIndex.InterfaceImpl); row++)
        {
            (long Class, long Interface) impl = (Column(TableIndex.InterfaceImpl, row, 0, typeDefIndex), Column(TableIndex.InterfaceImpl, row, typeDefIndex, interfaceSize));
            if (impl.CompareTo(previousImpl) < 0) violations.Add($"InterfaceImpl row {row}: (Class, Interface) {impl} after {previousImpl}");
            previousImpl = impl;
        }
        return violations;
    }

    /// <summary>The HasCustomAttribute coded index (II.24.2.6): the row shifted left 5, or'd with the table's tag.</summary>
    private static long HasCustomAttributeCodedIndex(EntityHandle parent)
    {
        int tag = parent.Kind switch
        {
            HandleKind.MethodDefinition => 0, HandleKind.FieldDefinition => 1, HandleKind.TypeReference => 2,
            HandleKind.TypeDefinition => 3, HandleKind.Parameter => 4, HandleKind.InterfaceImplementation => 5,
            HandleKind.MemberReference => 6, HandleKind.ModuleDefinition => 7, HandleKind.DeclarativeSecurityAttribute => 8,
            HandleKind.PropertyDefinition => 9, HandleKind.EventDefinition => 10, HandleKind.StandaloneSignature => 11,
            HandleKind.ModuleReference => 12, HandleKind.TypeSpecification => 13, HandleKind.AssemblyDefinition => 14,
            HandleKind.AssemblyReference => 15, HandleKind.AssemblyFile => 16, HandleKind.ExportedType => 17,
            HandleKind.ManifestResource => 18, HandleKind.GenericParameter => 19, HandleKind.GenericParameterConstraint => 20,
            HandleKind.MethodSpecification => 21,
            _ => throw new InvalidOperationException($"{parent.Kind} cannot carry a custom attribute"),
        };
        return ((long)MetadataTokens.GetRowNumber(parent) << 5) | (uint)tag;
    }

    private static void RenderReferences(StringBuilder w, MetadataReader md, Names names)
    {
        Section(w, "assemblyref", md.AssemblyReferences.Select(h =>
        {
            AssemblyReference r = md.GetAssemblyReference(h);
            return $"{md.GetString(r.Name)} version={r.Version} culture='{md.GetString(r.Culture)}' key={Hex(md.GetBlobBytes(r.PublicKeyOrToken))} flags=[{r.Flags}] hash={Hex(md.GetBlobBytes(r.HashValue))}";
        }));
        Section(w, "typeref", md.TypeReferences.Select(h => names.Type(h)));
        Section(w, "typespec", Enumerable.Range(1, md.GetTableRowCount(TableIndex.TypeSpec))
            .Select(i => names.Type(MetadataTokens.TypeSpecificationHandle(i))));
        Section(w, "memberref", md.MemberReferences.Select(h => names.Token(h)));
        Section(w, "methodspec", Enumerable.Range(1, md.GetTableRowCount(TableIndex.MethodSpec))
            .Select(i => names.Token(MetadataTokens.MethodSpecificationHandle(i))));
        Section(w, "table-rows", new[] { TableIndex.StandAloneSig, TableIndex.Constant, TableIndex.FieldRva, TableIndex.Property, TableIndex.Event,
            TableIndex.GenericParam, TableIndex.ModuleRef, TableIndex.ImplMap, TableIndex.ExportedType, TableIndex.ManifestResource, TableIndex.File }
            .Select(t => md.GetTableRowCount(t) == 0 ? null : $"{t}={(t == TableIndex.StandAloneSig ? "present" : md.GetTableRowCount(t).ToString(CultureInfo.InvariantCulture))}")
            .OfType<string>());
    }

    private static void Section(StringBuilder w, string name, IEnumerable<string> lines)
    {
        foreach (string line in lines.Order(StringComparer.Ordinal)) w.Append(name).Append(' ').Append(line).Append('\n');
    }

    private static void RenderAttributes(StringBuilder w, MetadataReader md, Names names, CustomAttributeHandleCollection handles, string indent)
    {
        foreach (CustomAttributeHandle h in handles)
        {
            CustomAttribute a = md.GetCustomAttribute(h);
            w.Append(indent).Append("attribute ").Append(names.Token(a.Constructor)).Append(" blob=").Append(Hex(md.GetBlobBytes(a.Value))).Append('\n');
            CustomAttributeValue<string> value = a.DecodeValue(names);
            foreach (CustomAttributeTypedArgument<string> arg in value.FixedArguments)
                w.Append(indent).Append("  fixed ").Append(Argument(arg)).Append('\n');
            foreach (CustomAttributeNamedArgument<string> arg in value.NamedArguments)
                w.Append(indent).Append(CultureInfo.InvariantCulture, $"  named {arg.Kind} {arg.Name} = ").Append(Argument(new(arg.Type, arg.Value))).Append('\n');
        }
    }

    private static string Argument(CustomAttributeTypedArgument<string> arg) => arg.Value switch
    {
        null => $"{arg.Type} null",
        ImmutableArray<CustomAttributeTypedArgument<string>> items => $"{arg.Type} [{string.Join(", ", items.Select(Argument))}]",
        string s => $"{arg.Type} {Quote(s)}",
        char c => $"{arg.Type} '\\u{(int)c:X4}'",
        IFormattable f => $"{arg.Type} {f.ToString(null, CultureInfo.InvariantCulture)}",
        object o => $"{arg.Type} {o}",
    };

    /// <summary>One method body as text, with the instruction offsets the PDB's IL offsets are mapped by.</summary>
    private sealed record DecodedBody(string Text, ImmutableArray<int> Offsets, int CodeSize)
    {
        /// <summary>The instruction at <paramref name="offset"/> as <c>#i</c>, the end as <c>#end</c>, else the raw offset flagged.</summary>
        public string Index(int offset)
        {
            if (offset == CodeSize) return "#end";
            int i = Offsets.BinarySearch(offset);
            return i >= 0 ? $"#{i}" : $"IL_{offset:X4}(not an instruction)";
        }
    }

    private static readonly Dictionary<ushort, OpCode> s_opcodes = typeof(OpCodes)
        .GetFields(BindingFlags.Public | BindingFlags.Static)
        .Select(f => (OpCode)f.GetValue(null)!)
        .ToDictionary(o => (ushort)o.Value);

    private static List<(int Offset, OpCode Op, string Operand, int[] Targets)> ReadInstructions(byte[] il, MetadataReader md, Names names)
    {
        var instructions = new List<(int Offset, OpCode Op, string Operand, int[] Targets)>();
        int pos = 0;
        while (pos < il.Length)
        {
            int start = pos;
            ushort value = il[pos++];
            if (value == 0xFE && pos < il.Length) value = (ushort)(0xFE00 | il[pos++]);
            if (!s_opcodes.TryGetValue(value, out OpCode op))
            {
                instructions.Add((start, OpCodes.Nop, $"<unknown opcode {value:X4}>", []));
                continue;
            }
            string operand = "";
            int[] targets = [];
            switch (op.OperandType)
            {
                case OperandType.InlineNone: break;
                case OperandType.ShortInlineVar: operand = il[pos++].ToString(CultureInfo.InvariantCulture); break;
                case OperandType.ShortInlineI: operand = ((sbyte)il[pos++]).ToString(CultureInfo.InvariantCulture); break;
                case OperandType.InlineVar: operand = BitConverter.ToUInt16(il, pos).ToString(CultureInfo.InvariantCulture); pos += 2; break;
                case OperandType.InlineI: operand = BitConverter.ToInt32(il, pos).ToString(CultureInfo.InvariantCulture); pos += 4; break;
                case OperandType.InlineI8: operand = BitConverter.ToInt64(il, pos).ToString(CultureInfo.InvariantCulture); pos += 8; break;
                case OperandType.ShortInlineR: operand = "0x" + BitConverter.ToUInt32(il, pos).ToString("X8", CultureInfo.InvariantCulture); pos += 4; break;
                case OperandType.InlineR: operand = "0x" + BitConverter.ToUInt64(il, pos).ToString("X16", CultureInfo.InvariantCulture); pos += 8; break;
                case OperandType.ShortInlineBrTarget: targets = [pos + 1 + (sbyte)il[pos]]; pos += 1; break;
                case OperandType.InlineBrTarget: targets = [pos + 4 + BitConverter.ToInt32(il, pos)]; pos += 4; break;
                case OperandType.InlineSwitch:
                    int count = BitConverter.ToInt32(il, pos);
                    int baseOffset = pos + 4 + 4 * count;
                    targets = [.. Enumerable.Range(0, count).Select(k => baseOffset + BitConverter.ToInt32(il, pos + 4 + 4 * k))];
                    pos = baseOffset;
                    break;
                case OperandType.InlineString:
                    operand = Quote(md.GetUserString(MetadataTokens.UserStringHandle(BitConverter.ToInt32(il, pos) & 0xFFFFFF))); pos += 4; break;
                case OperandType.InlineSig:
                    operand = "sig " + names.Token(MetadataTokens.EntityHandle(BitConverter.ToInt32(il, pos))); pos += 4; break;
                default: // InlineTok, InlineType, InlineMethod, InlineField
                    operand = names.Token(MetadataTokens.EntityHandle(BitConverter.ToInt32(il, pos))); pos += 4; break;
            }
            instructions.Add((start, op, operand, targets));
        }
        return instructions;
    }

    /// <summary>Whether the body at <paramref name="rva"/> has a tiny header (ECMA-335 II.25.4.2: the low two bits of its
    /// first byte are 2), which states no max stack and so implies 8.</summary>
    private static bool IsTiny(PEReader pe, int rva) => (pe.GetSectionData(rva).GetReader().ReadByte() & 0x3) == 0x2;

    private static DecodedBody DecodeBody(MethodBodyBlock body, bool tiny, MetadataReader md, Names names)
    {
        byte[] il = body.GetILBytes()!;
        var instructions = ReadInstructions(il, md, names);

        var decoded = new DecodedBody("", [.. instructions.Select(i => i.Offset)], il.Length);
        var w = new StringBuilder();
        w.Append(CultureInfo.InvariantCulture, $"    body header={(tiny ? "tiny" : "fat")} maxstack={body.MaxStack} initlocals={body.LocalVariablesInitialized} size={body.Size} codesize={il.Length}");
        if (!body.LocalSignature.IsNil)
        {
            ImmutableArray<string> locals = md.GetStandaloneSignature(body.LocalSignature).DecodeLocalSignature(names, null);
            w.Append(" locals=(").Append(string.Join(", ", locals)).Append(')');
        }
        w.Append('\n');
        for (int i = 0; i < instructions.Count; i++)
        {
            var (offset, op, operand, targets) = instructions[i];
            w.Append(CultureInfo.InvariantCulture, $"      #{i} IL_{offset:X4} {op.Name}");
            if (operand.Length > 0) w.Append(' ').Append(operand);
            if (targets.Length > 0) w.Append(' ').Append(string.Join(",", targets.Select(decoded.Index)));
            w.Append('\n');
        }
        foreach (ExceptionRegion r in body.ExceptionRegions)
        {
            w.Append(CultureInfo.InvariantCulture,
                $"      clause {r.Kind} try [{decoded.Index(r.TryOffset)},{decoded.Index(r.TryOffset + r.TryLength)}) handler [{decoded.Index(r.HandlerOffset)},{decoded.Index(r.HandlerOffset + r.HandlerLength)})");
            if (r.Kind == ExceptionRegionKind.Filter) w.Append(" filter ").Append(decoded.Index(r.FilterOffset));
            if (r.Kind == ExceptionRegionKind.Catch) w.Append(" catch ").Append(names.Type(r.CatchType));
            w.Append('\n');
        }
        return decoded with { Text = w.ToString() };
    }

    private static void RenderPdb(StringBuilder w, byte[] pdb, MetadataReader md, Names names, Dictionary<MethodDefinitionHandle, DecodedBody> bodies)
    {
        using MetadataReaderProvider provider = MetadataReaderProvider.FromPortablePdbImage(ImmutableArray.Create(pdb));
        MetadataReader p = provider.GetMetadataReader();
        w.Append("pdb entrypoint=").Append(p.DebugMetadataHeader!.EntryPoint.IsNil ? "none" : names.Token(p.DebugMetadataHeader.EntryPoint)).Append('\n');
        foreach (DocumentHandle dh in p.Documents)
        {
            Document d = p.GetDocument(dh);
            w.Append(CultureInfo.InvariantCulture,
                $"document {p.GetString(d.Name)} language={p.GetGuid(d.Language)} hash-algorithm={p.GetGuid(d.HashAlgorithm)} hash={Hex(p.GetBlobBytes(d.Hash))}\n");
        }
        foreach (MethodDebugInformationHandle h in p.MethodDebugInformation)
        {
            MethodDebugInformation info = p.GetMethodDebugInformation(h);
            if (info.SequencePointsBlob.IsNil) continue;
            MethodDefinitionHandle method = h.ToDefinitionHandle();
            bodies.TryGetValue(method, out DecodedBody? body);
            w.Append("method-debug ").Append(names.Token(method)).Append('\n');
            foreach (SequencePoint sp in info.GetSequencePoints())
            {
                string at = body?.Index(sp.Offset) ?? $"IL_{sp.Offset:X4}(no body)";
                string doc = p.GetString(p.GetDocument(sp.Document).Name);
                if (sp.IsHidden) w.Append(CultureInfo.InvariantCulture, $"  point {at} {doc} hidden\n");
                else w.Append(CultureInfo.InvariantCulture, $"  point {at} {doc} ({sp.StartLine},{sp.StartColumn})-({sp.EndLine},{sp.EndColumn})\n");
            }
        }
        foreach (LocalScopeHandle sh in p.LocalScopes)
        {
            LocalScope s = p.GetLocalScope(sh);
            bodies.TryGetValue(s.Method, out DecodedBody? body);
            string Bound(int offset) => body?.Index(offset) ?? $"IL_{offset:X4}(no body)";
            w.Append("scope ").Append(names.Token(s.Method))
                .Append(CultureInfo.InvariantCulture, $" [{Bound(s.StartOffset)},{Bound(s.EndOffset)}) imports={ImportScopeIndex(s.ImportScope)}\n");
            foreach (LocalVariableHandle vh in s.GetLocalVariables())
            {
                LocalVariable v = p.GetLocalVariable(vh);
                w.Append(CultureInfo.InvariantCulture, $"  local {v.Index} '{p.GetString(v.Name)}' flags=[{v.Attributes}]\n");
            }
            foreach (LocalConstantHandle ch in s.GetLocalConstants())
                w.Append("  constant '").Append(p.GetString(p.GetLocalConstant(ch).Name)).Append("'\n");
        }
        foreach (ImportScopeHandle ih in p.ImportScopes)
        {
            ImportScope scope = p.GetImportScope(ih);
            w.Append(CultureInfo.InvariantCulture, $"import-scope {ImportScopeIndex(ih)} parent={(scope.Parent.IsNil ? "none" : ImportScopeIndex(scope.Parent))}\n");
            // decoded: the blob holds blob-heap offsets and type tokens, which writers number differently
            foreach (ImportDefinition import in scope.GetImports())
            {
                w.Append("  import ").Append(import.Kind);
                if (!import.Alias.IsNil) w.Append(" alias=").Append(Utf8(p, import.Alias));
                if (!import.TargetAssembly.IsNil) w.Append(" assembly=").Append(names.Token(import.TargetAssembly));
                // the target is a type or a namespace by the kind, and the accessor of the other throws
                if (import.Kind is ImportDefinitionKind.ImportType or ImportDefinitionKind.AliasType) w.Append(" type=").Append(names.Type(import.TargetType));
                else if (!import.TargetNamespace.IsNil) w.Append(" namespace=").Append(Utf8(p, import.TargetNamespace));
                w.Append('\n');
            }
        }
        Section(w, "custom-debug", p.CustomDebugInformation.Select(h =>
        {
            CustomDebugInformation c = p.GetCustomDebugInformation(h);
            return $"{c.Parent.Kind} {p.GetGuid(c.Kind)} {Hex(p.GetBlobBytes(c.Value))}";
        }));
        Section(w, "pdb-table-rows", new[] { TableIndex.StateMachineMethod, TableIndex.LocalConstant }
            .Select(t => p.GetTableRowCount(t) == 0 ? null : $"{t}={p.GetTableRowCount(t)}").OfType<string>());
    }

    private static string Utf8(MetadataReader p, BlobHandle h) => Quote(System.Text.Encoding.UTF8.GetString(p.GetBlobBytes(h)));

    private static string ImportScopeIndex(ImportScopeHandle h) => MetadataTokens.GetRowNumber(h).ToString(CultureInfo.InvariantCulture);

    private static string Signature(MethodSignature<string> s) =>
        $"{(s.Header.IsInstance ? "instance " : "")}{s.Header.CallingConvention.ToString().ToLowerInvariant()}{(s.GenericParameterCount > 0 ? $"`{s.GenericParameterCount}" : "")} {s.ReturnType}({string.Join(", ", s.ParameterTypes)})";

    private static string Hex(byte[] bytes) => bytes.Length == 0 ? "-" : Convert.ToHexStringLower(bytes);

    private static string Quote(string s)
    {
        var w = new StringBuilder("\"");
        foreach (char c in s) w.Append(c is >= ' ' and <= '~' and not '"' and not '\\' ? c.ToString() : $"\\u{(int)c:X4}");
        return w.Append('"').ToString();
    }

    /// <summary>Renders types, signatures and tokens by NAME, so references compare across writers that number rows differently.</summary>
    private sealed class Names(MetadataReader md) : ISignatureTypeProvider<string, object?>, ICustomAttributeTypeProvider<string>
    {
        public string TypeDef(TypeDefinitionHandle h)
        {
            TypeDefinition t = md.GetTypeDefinition(h);
            string name = md.GetString(t.Name);
            if (!t.GetDeclaringType().IsNil) return TypeDef(t.GetDeclaringType()) + "/" + name;
            string ns = md.GetString(t.Namespace);
            return ns.Length == 0 ? name : ns + "." + name;
        }

        public string TypeRef(TypeReferenceHandle h)
        {
            TypeReference t = md.GetTypeReference(h);
            string name = md.GetString(t.Name), ns = md.GetString(t.Namespace);
            string local = ns.Length == 0 ? name : ns + "." + name;
            return t.ResolutionScope.Kind switch
            {
                HandleKind.TypeReference => TypeRef((TypeReferenceHandle)t.ResolutionScope) + "/" + local,
                HandleKind.AssemblyReference => $"[{md.GetString(md.GetAssemblyReference((AssemblyReferenceHandle)t.ResolutionScope).Name)}]{local}",
                _ => $"[{t.ResolutionScope.Kind}]{local}",
            };
        }

        public string Type(EntityHandle h) => h.Kind switch
        {
            HandleKind.TypeDefinition => TypeDef((TypeDefinitionHandle)h),
            HandleKind.TypeReference => TypeRef((TypeReferenceHandle)h),
            HandleKind.TypeSpecification => md.GetTypeSpecification((TypeSpecificationHandle)h).DecodeSignature(this, null),
            _ => $"<{h.Kind}>",
        };

        public string Token(EntityHandle h)
        {
            switch (h.Kind)
            {
                case HandleKind.TypeDefinition or HandleKind.TypeReference or HandleKind.TypeSpecification:
                    return "type " + Type(h);
                case HandleKind.MethodDefinition:
                    MethodDefinition m = md.GetMethodDefinition((MethodDefinitionHandle)h);
                    return $"{TypeDef(m.GetDeclaringType())}::{md.GetString(m.Name)} {Signature(m.DecodeSignature(this, null))}";
                case HandleKind.FieldDefinition:
                    FieldDefinition f = md.GetFieldDefinition((FieldDefinitionHandle)h);
                    return $"field {TypeDef(f.GetDeclaringType())}::{md.GetString(f.Name)} : {f.DecodeSignature(this, null)}";
                case HandleKind.MemberReference:
                    MemberReference r = md.GetMemberReference((MemberReferenceHandle)h);
                    string parent = r.Parent.Kind == HandleKind.MethodDefinition ? Token(r.Parent) : Type(r.Parent);
                    return r.GetKind() == MemberReferenceKind.Field
                        ? $"field {parent}::{md.GetString(r.Name)} : {r.DecodeFieldSignature(this, null)}"
                        : $"{parent}::{md.GetString(r.Name)} {Signature(r.DecodeMethodSignature(this, null))}";
                case HandleKind.MethodSpecification:
                    MethodSpecification s = md.GetMethodSpecification((MethodSpecificationHandle)h);
                    return $"{Token(s.Method)} <{string.Join(", ", s.DecodeSignature(this, null))}>";
                case HandleKind.StandaloneSignature:
                    return "standalone " + Hex(md.GetBlobBytes(md.GetStandaloneSignature((StandaloneSignatureHandle)h).Signature));
                default:
                    return $"<{h.Kind} {MetadataTokens.GetRowNumber(h)}>";
            }
        }

        public string GetArrayType(string elementType, ArrayShape shape) => $"{elementType}[{shape.Rank}]";
        public string GetByReferenceType(string elementType) => elementType + "&";
        public string GetFunctionPointerType(MethodSignature<string> signature) => $"method {Signature(signature)}*";
        public string GetGenericInstantiation(string genericType, ImmutableArray<string> typeArguments) => $"{genericType}<{string.Join(", ", typeArguments)}>";
        public string GetGenericMethodParameter(object? genericContext, int index) => "!!" + index.ToString(CultureInfo.InvariantCulture);
        public string GetGenericTypeParameter(object? genericContext, int index) => "!" + index.ToString(CultureInfo.InvariantCulture);
        public string GetModifiedType(string modifier, string unmodifiedType, bool isRequired) => $"{unmodifiedType} {(isRequired ? "modreq" : "modopt")}({modifier})";
        public string GetPinnedType(string elementType) => elementType + " pinned";
        public string GetPointerType(string elementType) => elementType + "*";
        public string GetPrimitiveType(PrimitiveTypeCode typeCode) => typeCode.ToString().ToLowerInvariant();
        public string GetSZArrayType(string elementType) => elementType + "[]";
        public string GetTypeFromDefinition(MetadataReader reader, TypeDefinitionHandle handle, byte rawTypeKind) => Kind(rawTypeKind) + TypeDef(handle);
        public string GetTypeFromReference(MetadataReader reader, TypeReferenceHandle handle, byte rawTypeKind) => Kind(rawTypeKind) + TypeRef(handle);
        public string GetTypeFromSpecification(MetadataReader reader, object? genericContext, TypeSpecificationHandle handle, byte rawTypeKind) =>
            md.GetTypeSpecification(handle).DecodeSignature(this, genericContext);

        private static string Kind(byte rawTypeKind) => rawTypeKind switch
        {
            (byte)SignatureTypeKind.ValueType => "valuetype ",
            (byte)SignatureTypeKind.Class => "class ",
            _ => "",
        };

        // ICustomAttributeTypeProvider: an enum argument's underlying type is learned from the running framework, which
        // defines every enumeration the fixtures name; one it cannot find is a failure, never a guess.
        public string GetSystemType() => "System.Type";
        public bool IsSystemType(string type) => type is "System.Type" || type.EndsWith("]System.Type", StringComparison.Ordinal);
        public string GetTypeFromSerializedName(string name) => "serialized " + name;

        public PrimitiveTypeCode GetUnderlyingEnumType(string type)
        {
            string clrName = type.StartsWith("serialized ", StringComparison.Ordinal)
                ? type["serialized ".Length..]
                : type[(type.IndexOf(']', StringComparison.Ordinal) + 1)..].Replace('/', '+');
            Type? enumType = System.Type.GetType(clrName) ?? AppDomain.CurrentDomain.GetAssemblies()
                .Select(a => a.GetType(clrName.Split(',')[0])).FirstOrDefault(t => t is not null);
            if (enumType is not { IsEnum: true })
                throw new InvalidOperationException($"the decoded view cannot find the enumeration {type}");
            return System.Type.GetTypeCode(Enum.GetUnderlyingType(enumType)) switch
            {
                TypeCode.SByte => PrimitiveTypeCode.SByte, TypeCode.Byte => PrimitiveTypeCode.Byte,
                TypeCode.Int16 => PrimitiveTypeCode.Int16, TypeCode.UInt16 => PrimitiveTypeCode.UInt16,
                TypeCode.Int32 => PrimitiveTypeCode.Int32, TypeCode.UInt32 => PrimitiveTypeCode.UInt32,
                TypeCode.Int64 => PrimitiveTypeCode.Int64, TypeCode.UInt64 => PrimitiveTypeCode.UInt64,
                var c => throw new InvalidOperationException($"{type} has the underlying type {c}"),
            };
        }
    }
}
