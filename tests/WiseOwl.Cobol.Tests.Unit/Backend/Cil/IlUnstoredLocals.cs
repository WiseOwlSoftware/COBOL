using System.Reflection.Emit;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;

namespace WiseOwl.Cobol.Tests.Unit.Backend.Cil;

/// <summary>⛔ THE LOCALS AN IMAGE READS AND NEVER STORES (kb/Work PB8590). A method that loads a local no instruction of it stores, and whose address none takes, reads the zero value
/// <c>localsinit</c> gives it (ECMA-335 II.25.4.4): the verifier accepts it, and the program computes with a zero or a null where the source gave a value. It is what a variable of one method named in
/// another's body becomes when the closure conversion left it out, and no program of either compiler means it: C#'s definite assignment refuses such a read, and the lowering declares each
/// local where it stores it. The conformance host scans every image an IL back end writes (<c>CompiledProgramCache.CompileCold</c>).</summary>
internal static class IlUnstoredLocals
{
    /// <summary>Each such local of <paramref name="image"/>, as <c>Type::Method: local n</c>.</summary>
    public static IReadOnlyList<string> Find(byte[] image)
    {
        using var pe = new PEReader(new MemoryStream(image, writable: false));
        MetadataReader reader = pe.GetMetadataReader();
        var found = new List<string>();
        foreach (MethodDefinitionHandle handle in reader.MethodDefinitions)
        {
            MethodDefinition method = reader.GetMethodDefinition(handle);
            if (method.RelativeVirtualAddress == 0) continue;
            MethodBodyBlock body = pe.GetMethodBody(method.RelativeVirtualAddress);
            if (body.LocalSignature.IsNil) continue;
            var read = new SortedSet<int>();
            var stored = new HashSet<int>();
            foreach (IlIdioms.Instruction ins in IlIdioms.Decode(body.GetILBytes()!))
                if (Local(ins) is var (local, stores)) _ = stores ? stored.Add(local) : read.Add(local);
            read.ExceptWith(stored);
            if (read.Count == 0) continue;
            TypeDefinition type = reader.GetTypeDefinition(method.GetDeclaringType());
            foreach (int local in read) found.Add($"{reader.GetString(type.Name)}::{reader.GetString(method.Name)}: local {local}");
        }
        return found;
    }

    /// <summary>The local <paramref name="ins"/> names, and whether it may store it: a <c>stloc</c>, or a <c>ldloca</c>, whose address another instruction or a callee stores through.</summary>
    private static (int Local, bool Stores)? Local(IlIdioms.Instruction ins) => ins.Op.Value switch
    {
        >= 0x06 and <= 0x09 => (ins.Op.Value - 0x06, false),   // ldloc.0-3
        >= 0x0A and <= 0x0D => (ins.Op.Value - 0x0A, true),    // stloc.0-3
        _ when ins.Op == OpCodes.Ldloc || ins.Op == OpCodes.Ldloc_S => (ins.Operand, false),
        _ when ins.Op == OpCodes.Stloc || ins.Op == OpCodes.Stloc_S || ins.Op == OpCodes.Ldloca || ins.Op == OpCodes.Ldloca_S => (ins.Operand, true),
        _ => null,
    };
}
