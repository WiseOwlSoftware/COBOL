// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection;
using System.Reflection.Emit;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>One site of a C# compiler idiom the verifier reports: the method, the IL offset the verifier names, and the class.</summary>
internal readonly record struct IlIdiomSite(MethodDefinitionHandle Method, int Offset, string Class);

/// <summary>A <c>ldsflda</c> or <c>stsfld</c> of a readonly static field outside its type's static constructor that is NOT the
/// address-of-initonly idiom: a site the verifier must report untagged (ECMA-335 III.4.12, III.4.30).</summary>
internal readonly record struct IlInitOnlyAccess(MethodDefinitionHandle Method, int Offset, FieldDefinitionHandle Field, string OpCode);

/// <summary>
/// THE TWO C# COMPILER IDIOMS, LOCATED BY THEIR EXACT SHAPE (kb/Work PB6846). <see cref="IlVerifier"/> tags a
/// verifier finding only when it falls on a site found here, so the tag is the instruction AND its context, never an opcode or an
/// error code alone:
/// <list type="bullet">
/// <item><see cref="IlVerifier.AddressOfInitOnly"/>: a <c>ldsflda</c> of a readonly static field, outside its type's static
/// constructor, whose address is consumed, on one straight run of instructions with no branch target between, ONLY by a read:
/// an <c>in</c> parameter of a call or <c>newobj</c> (a by-ref that carries <c>modreq(InAttribute)</c> or
/// <c>[IsReadOnly]</c>), the <c>this</c> of a readonly member that is neither a constructor nor an <c>init</c> accessor,
/// a <c>ldobj</c> or a <c>ldfld</c>. A <c>stobj</c>,
/// <c>initobj</c>, <c>stind</c>, <c>cpobj</c>, a plain <c>ref</c> parameter or any other consumer is not the idiom.</item>
/// <item><see cref="IlVerifier.UnpinIdiom"/>: <c>ldc.i4 0; conv.u</c> (or <c>conv.i</c>) <c>; stloc</c> into a PINNED by-ref
/// local, how a <c>fixed</c> statement ends, the three instructions one straight run.</item>
/// </list>
/// <para>ILVerify does not verify a basic block's successors once the block has reported any finding
/// (<c>ILImporter.PropagateControlFlow</c> returns while the block's error count is non-zero), so an idiom site would hide every
/// block reached only through its own. <see cref="Neutralize"/> writes the copy the verifier checks a second time: each unpin
/// site's three instructions become <c>nop</c>s (their stack effect is none), and each field with an idiom site loses its
/// <c>InitOnly</c> flag; the non-idiom accesses of such a field are listed (<see cref="Sites.NeutralizedFieldAccesses"/>) so the
/// verifier's report of each is checked for, not assumed.</para>
/// </summary>
internal static class IlIdioms
{
    /// <summary>The idiom sites of one image, and what neutralizing them needs.</summary>
    internal sealed class Sites
    {
        public required ImmutableHashSet<IlIdiomSite> Idioms { get; init; }

        /// <summary>The readonly static fields that have an idiom site: the fields <see cref="Neutralize"/> clears.</summary>
        public required ImmutableHashSet<FieldDefinitionHandle> NeutralizedFields { get; init; }

        /// <summary>Every <c>ldsflda</c>/<c>stsfld</c> of a neutralized field outside its type's static constructor that is not the
        /// idiom: each one a finding the verifier owes, which the neutralized copy does not make.</summary>
        public required ImmutableArray<IlInitOnlyAccess> NeutralizedFieldAccesses { get; init; }

        /// <summary>The IL byte ranges (file offset, length) of the unpin sites.</summary>
        public required ImmutableArray<(int Start, int Length)> UnpinRanges { get; init; }

        public bool Any => !Idioms.IsEmpty;
    }

    private static readonly OpCode[] s_oneByte = new OpCode[256], s_twoByte = new OpCode[256];

    static IlIdioms()
    {
        foreach (FieldInfo f in typeof(OpCodes).GetFields(BindingFlags.Public | BindingFlags.Static))
        {
            var op = (OpCode)f.GetValue(null)!;
            if (op.Size == 1) s_oneByte[(byte)op.Value] = op;
            else s_twoByte[(byte)op.Value] = op;
        }
    }

    /// <summary>The idiom sites of <paramref name="pe"/>; <paramref name="resolve"/> opens a referenced assembly by simple name, so a
    /// call into another assembly is matched to its definition (an <c>in</c> parameter of a non-virtual method is marked only by an
    /// attribute on its definition's parameter row).</summary>
    public static Sites Locate(PEReader pe, Func<string, PEReader?> resolve)
    {
        MetadataReader reader = pe.GetMetadataReader();
        var idioms = ImmutableHashSet.CreateBuilder<IlIdiomSite>();
        var neutralized = ImmutableHashSet.CreateBuilder<FieldDefinitionHandle>();
        var accesses = new List<IlInitOnlyAccess>();
        var unpins = ImmutableArray.CreateBuilder<(int, int)>();
        var calls = new CallResolver(reader, resolve);

        foreach (MethodDefinitionHandle handle in reader.MethodDefinitions)
        {
            MethodDefinition method = reader.GetMethodDefinition(handle);
            if (method.RelativeVirtualAddress == 0) continue;
            MethodBodyBlock body = pe.GetMethodBody(method.RelativeVirtualAddress);
            byte[] il = body.GetILBytes()!;
            List<Instruction> code = Decode(il);
            HashSet<int> starts = BlockStarts(code, body);
            bool isOwnCctor = reader.GetString(method.Name) == ".cctor";

            for (int i = 0; i < code.Count; i++)
            {
                Instruction ins = code[i];
                if (ins.Op == OpCodes.Ldsflda || ins.Op == OpCodes.Stsfld)
                {
                    if (MetadataTokens.EntityHandle(ins.Operand) is not { Kind: HandleKind.FieldDefinition } fh) continue;
                    var field = (FieldDefinitionHandle)fh;
                    FieldDefinition fd = reader.GetFieldDefinition(field);
                    if ((fd.Attributes & FieldAttributes.InitOnly) == 0) continue;
                    if (isOwnCctor && fd.GetDeclaringType() == method.GetDeclaringType()) continue;
                    if (ins.Op == OpCodes.Ldsflda && AddressIsOnlyRead(code, i, starts, calls))
                    {
                        idioms.Add(new IlIdiomSite(handle, ins.Offset, IlVerifier.AddressOfInitOnly));
                        neutralized.Add(field);
                    }
                    else accesses.Add(new IlInitOnlyAccess(handle, ins.Offset, field, ins.Op.Name!));
                }
                else if (IsUnpin(reader, body, code, i, starts))
                {
                    idioms.Add(new IlIdiomSite(handle, ins.Offset, IlVerifier.UnpinIdiom));
                    int start = BodyFileOffset(pe, method.RelativeVirtualAddress) + code[i - 2].Offset;
                    unpins.Add((start, ins.Offset + ins.Size - code[i - 2].Offset));
                }
            }
        }

        return new Sites
        {
            Idioms = idioms.ToImmutable(),
            NeutralizedFields = neutralized.ToImmutable(),
            NeutralizedFieldAccesses = [.. accesses.Where(a => neutralized.Contains(a.Field))],
            UnpinRanges = unpins.ToImmutable(),
        };
    }

    /// <summary>A copy of <paramref name="image"/> in which no idiom site is a verifier finding: the unpin sites are <c>nop</c>s
    /// and the neutralized fields are not <c>InitOnly</c>. Patched in place, byte for byte, so nothing else of the image changes
    /// (no writer re-encodes it).</summary>
    public static byte[] Neutralize(byte[] image, PEReader pe, Sites sites)
    {
        byte[] copy = (byte[])image.Clone();
        foreach ((int start, int length) in sites.UnpinRanges) Array.Fill(copy, (byte)0x00, start, length);   // nop
        MetadataReader reader = pe.GetMetadataReader();
        int table = pe.PEHeaders.MetadataStartOffset + reader.GetTableMetadataOffset(TableIndex.Field);
        int rowSize = reader.GetTableRowSize(TableIndex.Field);
        foreach (FieldDefinitionHandle field in sites.NeutralizedFields)
        {
            int at = table + (MetadataTokens.GetRowNumber(field) - 1) * rowSize;   // Flags, the row's first column (II.22.15)
            ushort flags = BitConverter.ToUInt16(copy, at);
            BitConverter.TryWriteBytes(copy.AsSpan(at, 2), (ushort)(flags & ~(ushort)FieldAttributes.InitOnly));
        }
        return copy;
    }

    /// <summary>Whether the address the <c>ldsflda</c> at <paramref name="at"/> pushes is consumed, on its own straight run, only
    /// by a read (the class comment lists them).</summary>
    private static bool AddressIsOnlyRead(List<Instruction> code, int at, HashSet<int> starts, CallResolver calls)
    {
        int above = 0;   // the values pushed above the address
        for (int j = at + 1; j < code.Count; j++)
        {
            Instruction ins = code[j];
            if (starts.Contains(ins.Offset)) return false;
            (int pops, int pushes)? effect = StackEffect(ins, calls);
            if (effect is not (int pops, int pushes)) return false;
            if (pops > above)
            {
                if (ins.Op == OpCodes.Ldobj || ins.Op == OpCodes.Ldfld) return above == 0;
                if (ins.Op == OpCodes.Call || ins.Op == OpCodes.Callvirt || ins.Op == OpCodes.Newobj)
                    return calls.ArgumentIsReadOnlyByRef(ins.Operand, pops - 1 - above, isNewobj: ins.Op == OpCodes.Newobj);
                return false;
            }
            above += pushes - pops;
            if (ins.Op.FlowControl is FlowControl.Branch or FlowControl.Cond_Branch or FlowControl.Return or FlowControl.Throw) return false;
        }
        return false;
    }

    /// <summary><c>ldc.i4 0; conv.u|conv.i; stloc</c> of a pinned by-ref local, one straight run.</summary>
    private static bool IsUnpin(MetadataReader reader, MethodBodyBlock body, List<Instruction> code, int i, HashSet<int> starts)
    {
        Instruction ins = code[i];
        int? local = ins.Op.Value switch
        {
            0x0A or 0x0B or 0x0C or 0x0D => ins.Op.Value - 0x0A,   // stloc.0-3
            _ when ins.Op == OpCodes.Stloc_S || ins.Op == OpCodes.Stloc => ins.Operand,
            _ => null,
        };
        if (local is null || i < 2) return false;
        Instruction conv = code[i - 1], zero = code[i - 2];
        if (conv.Op != OpCodes.Conv_U && conv.Op != OpCodes.Conv_I) return false;
        if (!(zero.Op == OpCodes.Ldc_I4_0 || ((zero.Op == OpCodes.Ldc_I4_S || zero.Op == OpCodes.Ldc_I4) && zero.Operand == 0))) return false;
        if (starts.Contains(conv.Offset) || starts.Contains(ins.Offset) || body.LocalSignature.IsNil) return false;
        ImmutableArray<string> locals = reader.GetStandaloneSignature(body.LocalSignature).DecodeLocalSignature(SignatureText.Instance, null);
        return local.Value < locals.Length && locals[local.Value].StartsWith("pinned ", StringComparison.Ordinal) && locals[local.Value].EndsWith('&');
    }

    /// <summary>The values an instruction pops and pushes (ECMA-335 III); null when they cannot be known (a <c>calli</c>).</summary>
    private static (int, int)? StackEffect(Instruction ins, CallResolver calls)
    {
        if (ins.Op.StackBehaviourPop == StackBehaviour.Varpop || ins.Op.StackBehaviourPush == StackBehaviour.Varpush)
        {
            if (ins.Op == OpCodes.Ret) return (0, 0);   // a Return: the walk stops on it
            if (ins.Op != OpCodes.Call && ins.Op != OpCodes.Callvirt && ins.Op != OpCodes.Newobj) return null;
            MethodSignature<string> sig = calls.Signature(ins.Operand);
            int args = sig.ParameterTypes.Length + (sig.Header.IsInstance && ins.Op != OpCodes.Newobj ? 1 : 0);
            bool isVoid = sig.ReturnType == "Void" || sig.ReturnType.EndsWith(")Void", StringComparison.Ordinal);   // a modified void too
            return (args, ins.Op == OpCodes.Newobj || !isVoid ? 1 : 0);
        }
        return (Count(ins.Op.StackBehaviourPop.ToString(), "Pop"), Count(ins.Op.StackBehaviourPush.ToString(), "Push"));

        // "Pop0" none, "Popi_popi" two, "Push1_push1" two, "Pushref" one.
        static int Count(string behaviour, string prefix) => behaviour == prefix + "0" ? 0 : behaviour.Split('_').Length;
    }

    /// <summary>One decoded instruction: its offset, its operand (a token, an index, an integer), its size and its branch targets.</summary>
    internal readonly record struct Instruction(int Offset, OpCode Op, int Operand, int Size, ImmutableArray<int> Targets);

    /// <summary>The instructions of a method body's IL, in order.</summary>
    internal static List<Instruction> Decode(byte[] il)
    {
        var code = new List<Instruction>();
        for (int at = 0; at < il.Length;)
        {
            OpCode op = il[at] == 0xFE ? s_twoByte[il[at + 1]] : s_oneByte[il[at]];
            int p = at + op.Size, operand = 0;
            var targets = ImmutableArray<int>.Empty;
            switch (op.OperandType)
            {
                case OperandType.InlineNone: break;
                case OperandType.ShortInlineBrTarget: operand = (sbyte)il[p]; p += 1; targets = [p + operand]; break;
                case OperandType.ShortInlineI: operand = op == OpCodes.Ldc_I4_S ? (sbyte)il[p] : il[p]; p += 1; break;
                case OperandType.ShortInlineVar: operand = il[p]; p += 1; break;
                case OperandType.InlineVar: operand = BitConverter.ToUInt16(il, p); p += 2; break;
                case OperandType.InlineBrTarget: operand = BitConverter.ToInt32(il, p); p += 4; targets = [p + operand]; break;
                case OperandType.InlineI8 or OperandType.InlineR: p += 8; break;
                case OperandType.InlineSwitch:
                    int n = BitConverter.ToInt32(il, p), next = p + 4 + 4 * n;
                    targets = [.. Enumerable.Range(0, n).Select(k => next + BitConverter.ToInt32(il, p + 4 + 4 * k))];
                    p = next;
                    break;
                default: operand = BitConverter.ToInt32(il, p); p += 4; break;   // a token, an int32 or a float32
            }
            code.Add(new Instruction(at, op, operand, p - at, targets));
            at = p;
        }
        return code;
    }

    /// <summary>The offsets where a basic block begins other than by falling through: branch targets and exception regions.</summary>
    private static HashSet<int> BlockStarts(List<Instruction> code, MethodBodyBlock body)
    {
        var starts = new HashSet<int>(code.SelectMany(i => i.Targets));
        foreach (ExceptionRegion r in body.ExceptionRegions)
        {
            starts.Add(r.TryOffset);
            starts.Add(r.HandlerOffset);
            if (r.Kind == ExceptionRegionKind.Filter) starts.Add(r.FilterOffset);
        }
        return starts;
    }

    /// <summary>The file offset of a method body's first IL byte (its header is tiny, one byte, or fat, its size in the header).</summary>
    private static int BodyFileOffset(PEReader pe, int rva)
    {
        SectionHeader section = pe.PEHeaders.SectionHeaders[pe.PEHeaders.GetContainingSectionIndex(rva)];
        int header = section.PointerToRawData + rva - section.VirtualAddress;
        ImmutableArray<byte> image = pe.GetEntireImage().GetContent();
        int size = (image[header] & 0x3) == 0x2 ? 1 : (image[header + 1] >> 4) * 4;   // II.25.4.2, II.25.4.3
        return header + size;
    }

    /// <summary>Decodes a call's signature, and finds a called method's definition across the reference set.</summary>
    private sealed class CallResolver(MetadataReader self, Func<string, PEReader?> resolve)
    {
        private const string InAttribute = "modreq(System.Runtime.InteropServices.InAttribute)";
        private const string IsReadOnlyAttribute = "System.Runtime.CompilerServices.IsReadOnlyAttribute";
        private const string IsExternalInit = "modreq(System.Runtime.CompilerServices.IsExternalInit)";

        public MethodSignature<string> Signature(int token)
        {
            EntityHandle h = MetadataTokens.EntityHandle(token);
            return h.Kind switch
            {
                HandleKind.MethodDefinition => self.GetMethodDefinition((MethodDefinitionHandle)h).DecodeSignature(SignatureText.Instance, null),
                HandleKind.MemberReference => self.GetMemberReference((MemberReferenceHandle)h).DecodeMethodSignature(SignatureText.Instance, null),
                HandleKind.MethodSpecification => Signature(MetadataTokens.GetToken(self.GetMethodSpecification((MethodSpecificationHandle)h).Method)),
                _ => throw new InvalidOperationException($"a call's operand is a {h.Kind}"),
            };
        }

        /// <summary>Whether argument <paramref name="index"/> (counted with <c>this</c>) of the called method is read-only by-ref:
        /// an <c>in</c> parameter, or the <c>this</c> of a readonly member.</summary>
        public bool ArgumentIsReadOnlyByRef(int token, int index, bool isNewobj)
        {
            MethodSignature<string> sig = Signature(token);
            bool hasThis = sig.Header.IsInstance && !isNewobj;
            int parameter = hasThis ? index - 1 : index;
            if (parameter >= 0 && !sig.ParameterTypes[parameter].EndsWith('&')) return false;
            if (parameter >= 0 && sig.ParameterTypes[parameter].StartsWith(InAttribute, StringComparison.Ordinal)) return true;
            if (Definition(MetadataTokens.EntityHandle(token)) is not (MetadataReader reader, MethodDefinitionHandle handle)) return false;
            MethodDefinition method = reader.GetMethodDefinition(handle);
            if (parameter < 0)   // a constructor and an init accessor write this, whatever the type declares
                return reader.GetString(method.Name) != ".ctor" && !sig.ReturnType.Contains(IsExternalInit, StringComparison.Ordinal)
                    && (HasAttribute(reader, method.GetCustomAttributes(), IsReadOnlyAttribute)
                    || HasAttribute(reader, reader.GetTypeDefinition(method.GetDeclaringType()).GetCustomAttributes(), IsReadOnlyAttribute));
            foreach (ParameterHandle p in method.GetParameters())
            {
                Parameter row = reader.GetParameter(p);
                if (row.SequenceNumber == parameter + 1) return HasAttribute(reader, row.GetCustomAttributes(), IsReadOnlyAttribute);
            }
            return false;
        }

        private (MetadataReader, MethodDefinitionHandle)? Definition(EntityHandle h)
        {
            switch (h.Kind)
            {
                case HandleKind.MethodDefinition: return (self, (MethodDefinitionHandle)h);
                case HandleKind.MethodSpecification: return Definition(self.GetMethodSpecification((MethodSpecificationHandle)h).Method);
                case HandleKind.MemberReference:
                    MemberReference member = self.GetMemberReference((MemberReferenceHandle)h);
                    EntityHandle parent = member.Parent;
                    if (parent.Kind == HandleKind.TypeSpecification) parent = GenericTypeOf(self, (TypeSpecificationHandle)parent);
                    (MetadataReader reader, TypeDefinitionHandle type)? owner = parent.Kind switch
                    {
                        HandleKind.TypeDefinition => (self, (TypeDefinitionHandle)parent),
                        HandleKind.TypeReference => Resolve(self, (TypeReferenceHandle)parent),
                        _ => null,
                    };
                    if (owner is not (MetadataReader target, TypeDefinitionHandle td)) return null;
                    string name = self.GetString(member.Name), signature = Text(member.DecodeMethodSignature(SignatureText.Instance, null));
                    foreach (MethodDefinitionHandle m in target.GetTypeDefinition(td).GetMethods())
                    {
                        MethodDefinition candidate = target.GetMethodDefinition(m);
                        if (target.GetString(candidate.Name) == name && Text(candidate.DecodeSignature(SignatureText.Instance, null)) == signature) return (target, m);
                    }
                    return null;
                default: return null;
            }
        }

        private static string Text(MethodSignature<string> s) => $"{s.Header.IsInstance} {s.GenericParameterCount} {s.ReturnType}({string.Join(",", s.ParameterTypes)})";

        private static EntityHandle GenericTypeOf(MetadataReader reader, TypeSpecificationHandle spec)
        {
            BlobReader blob = reader.GetBlobReader(reader.GetTypeSpecification(spec).Signature);
            if (blob.ReadSignatureTypeCode() != SignatureTypeCode.GenericTypeInstance) return default;
            blob.ReadSignatureTypeCode();   // CLASS or VALUETYPE
            return blob.ReadTypeHandle();
        }

        private (MetadataReader, TypeDefinitionHandle)? Resolve(MetadataReader reader, TypeReferenceHandle handle)
        {
            TypeReference type = reader.GetTypeReference(handle);
            string ns = reader.GetString(type.Namespace), name = reader.GetString(type.Name);
            switch (type.ResolutionScope.Kind)
            {
                case HandleKind.TypeReference:
                    if (Resolve(reader, (TypeReferenceHandle)type.ResolutionScope) is not (MetadataReader outerReader, TypeDefinitionHandle outer)) return null;
                    foreach (TypeDefinitionHandle nested in outerReader.GetTypeDefinition(outer).GetNestedTypes())
                        if (outerReader.GetString(outerReader.GetTypeDefinition(nested).Name) == name) return (outerReader, nested);
                    return null;
                case HandleKind.ModuleDefinition: return Find(reader, ns, name);
                case HandleKind.AssemblyReference:
                    string assembly = reader.GetString(reader.GetAssemblyReference((AssemblyReferenceHandle)type.ResolutionScope).Name);
                    return resolve(assembly)?.GetMetadataReader() is { } target ? Find(target, ns, name) : null;
                default: return null;
            }
        }

        /// <summary>A top-level type of <paramref name="reader"/>'s assembly, following a type forwarder.</summary>
        private (MetadataReader, TypeDefinitionHandle)? Find(MetadataReader reader, string ns, string name)
        {
            foreach (TypeDefinitionHandle h in reader.TypeDefinitions)
            {
                TypeDefinition t = reader.GetTypeDefinition(h);
                if (t.GetDeclaringType().IsNil && reader.GetString(t.Name) == name && reader.GetString(t.Namespace) == ns) return (reader, h);
            }
            foreach (ExportedTypeHandle h in reader.ExportedTypes)
            {
                ExportedType t = reader.GetExportedType(h);
                if (t.Implementation.Kind == HandleKind.AssemblyReference && reader.GetString(t.Name) == name && reader.GetString(t.Namespace) == ns)
                    return resolve(reader.GetString(reader.GetAssemblyReference((AssemblyReferenceHandle)t.Implementation).Name))?.GetMetadataReader() is { } target
                        ? Find(target, ns, name) : null;
            }
            return null;
        }

        private static bool HasAttribute(MetadataReader reader, CustomAttributeHandleCollection attributes, string fullName)
        {
            foreach (CustomAttributeHandle h in attributes)
            {
                EntityHandle ctor = reader.GetCustomAttribute(h).Constructor;
                EntityHandle type = ctor.Kind == HandleKind.MemberReference ? reader.GetMemberReference((MemberReferenceHandle)ctor).Parent
                    : reader.GetMethodDefinition((MethodDefinitionHandle)ctor).GetDeclaringType();
                if (SignatureText.Instance.NameOf(reader, type) == fullName) return true;
            }
            return false;
        }
    }

    /// <summary>A signature type as text: a type's full name, <c>&amp;</c> for a by-ref, <c>pinned </c> for a pinned local, each
    /// custom modifier as <c>modreq(…)</c>/<c>modopt(…)</c> before the type it modifies. Two modules' texts of one signature agree.</summary>
    private sealed class SignatureText : ISignatureTypeProvider<string, object?>
    {
        public static readonly SignatureText Instance = new();

        public string NameOf(MetadataReader reader, EntityHandle handle) => handle.Kind switch
        {
            HandleKind.TypeDefinition => GetTypeFromDefinition(reader, (TypeDefinitionHandle)handle, 0),
            HandleKind.TypeReference => GetTypeFromReference(reader, (TypeReferenceHandle)handle, 0),
            _ => "",
        };

        public string GetPrimitiveType(PrimitiveTypeCode typeCode) => typeCode.ToString();

        public string GetTypeFromDefinition(MetadataReader reader, TypeDefinitionHandle handle, byte rawTypeKind)
        {
            TypeDefinition t = reader.GetTypeDefinition(handle);
            string name = reader.GetString(t.Name);
            return t.GetDeclaringType().IsNil ? Qualify(reader.GetString(t.Namespace), name) : $"{GetTypeFromDefinition(reader, t.GetDeclaringType(), 0)}/{name}";
        }

        public string GetTypeFromReference(MetadataReader reader, TypeReferenceHandle handle, byte rawTypeKind)
        {
            TypeReference t = reader.GetTypeReference(handle);
            string name = reader.GetString(t.Name);
            return t.ResolutionScope.Kind == HandleKind.TypeReference
                ? $"{GetTypeFromReference(reader, (TypeReferenceHandle)t.ResolutionScope, 0)}/{name}" : Qualify(reader.GetString(t.Namespace), name);
        }

        public string GetTypeFromSpecification(MetadataReader reader, object? genericContext, TypeSpecificationHandle handle, byte rawTypeKind) =>
            reader.GetTypeSpecification(handle).DecodeSignature(this, genericContext);

        public string GetSZArrayType(string elementType) => elementType + "[]";
        public string GetArrayType(string elementType, ArrayShape shape) => $"{elementType}[{shape.Rank}]";
        public string GetByReferenceType(string elementType) => elementType + "&";
        public string GetPointerType(string elementType) => elementType + "*";
        public string GetPinnedType(string elementType) => "pinned " + elementType;
        public string GetGenericInstantiation(string genericType, ImmutableArray<string> typeArguments) => $"{genericType}<{string.Join(",", typeArguments)}>";
        public string GetGenericTypeParameter(object? genericContext, int index) => "!" + index;
        public string GetGenericMethodParameter(object? genericContext, int index) => "!!" + index;
        public string GetFunctionPointerType(MethodSignature<string> signature) => $"method {signature.ReturnType}({string.Join(",", signature.ParameterTypes)})";
        public string GetModifiedType(string modifier, string unmodifiedType, bool isRequired) => $"{(isRequired ? "modreq" : "modopt")}({modifier}){unmodifiedType}";

        private static string Qualify(string ns, string name) => ns.Length == 0 ? name : $"{ns}.{name}";
    }
}
