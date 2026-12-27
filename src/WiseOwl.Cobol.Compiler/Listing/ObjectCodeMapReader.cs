// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using System.Reflection.PortableExecutable;
using WiseOwl.Cobol.Frontend.Common;
using WiseOwl.Cobol.Listing;

namespace WiseOwl.Cobol.Compiler.Listing;

/// <summary>A method of the assembly that holds a statement's sequence point.</summary>
/// <param name="Token">Its metadata token.</param>
/// <param name="Type">The full name of its declaring type.</param>
/// <param name="Name">Its name.</param>
/// <param name="CodeSize">Its IL body's size in bytes.</param>
/// <param name="Regions">Its body's exception-handling clauses, in the order the body lists them (ECMA-335 II.25.4.6).</param>
internal sealed record ObjectMethod(int Token, string Type, string Name, int CodeSize, IReadOnlyList<ListingExceptionRegion> Regions);

/// <summary>One statement's sequence point, as the PDB holds it, with the stretch of code it begins.</summary>
/// <param name="Method">The <see cref="ObjectMethod"/> holding it, by its index in <see cref="ObjectCodeFacts.Methods"/>.</param>
/// <param name="Start">Its IL offset.</param>
/// <param name="End">The IL offset of the method's next visible sequence point, or the end of its body.</param>
/// <param name="Document">The full path of the document it names (a relative name resolved against the document root).</param>
/// <param name="Line">Its 1-based start line.</param>
/// <param name="Column">Its 1-based start column (a character of the line is one column).</param>
/// <param name="EndLine">Its 1-based end line.</param>
/// <param name="EndColumn">Its 1-based end column (exclusive).</param>
/// <param name="Instructions">The stretch's IL instructions, when they were asked for.</param>
internal sealed record ObjectSequencePoint(int Method, int Start, int End, string Document, int Line, int Column, int EndLine,
    int EndColumn, IReadOnlyList<ListingInstruction>? Instructions);

/// <summary>What the assembly and its PDB say of the compiled statements: the methods holding them and every visible sequence point, in
/// metadata order and then IL order.</summary>
internal sealed record ObjectCodeFacts(IReadOnlyList<ObjectMethod> Methods, IReadOnlyList<ObjectSequencePoint> Points);

/// <summary>
/// The source of truth of the object-code map: the produced assembly and its portable PDB, read with
/// <c>System.Reflection.Metadata</c>, never a backend's internals or its generated source. Every backend writes a sequence point at each
/// COBOL statement's position (the Roslyn backend through line directives, a CIL backend natively), so this reader is the same for each.
/// </summary>
internal static class ObjectCodeMapReader
{
    /// <summary>Read <paramref name="assembly"/> and its PDB <paramref name="pdb"/>: each method with a visible sequence point, with its
    /// body's exception-handling clauses (read from the body beside its IL), and each such point with the stretch of IL from it to the method's next visible point (a hidden point, the code a backend writes between two
    /// statements, does not end a stretch), decoded when <paramref name="instructions"/>. A document the PDB names relative to the
    /// document root (<c>BackendOptions.DocumentRoot</c>: the main source's directory) is resolved against
    /// <paramref name="documentRoot"/> by the one decider (<see cref="SourceDocuments.PathOf"/>).</summary>
    public static ObjectCodeFacts Read(string assembly, string pdb, bool instructions, string? documentRoot)
    {
        using var peStream = File.OpenRead(assembly);   // not a compilation input: the compilation's own output
        using var pe = new PEReader(peStream);
        var metadata = pe.GetMetadataReader();
        using var pdbStream = File.OpenRead(pdb);   // not a compilation input: the compilation's own output
        using var pdbProvider = MetadataReaderProvider.FromPortablePdbStream(pdbStream);
        var debug = pdbProvider.GetMetadataReader();

        var methods = new List<ObjectMethod>();
        var names = new Dictionary<int, string>();   // each token's text, once for the assembly
        var documents = new Dictionary<DocumentHandle, string>();   // each document's path, once for the assembly
        var points = new List<ObjectSequencePoint>();
        foreach (var handle in metadata.MethodDefinitions)
        {
            var definition = metadata.GetMethodDefinition(handle);
            if (definition.RelativeVirtualAddress == 0) continue;
            var visible = debug.GetMethodDebugInformation(handle.ToDebugInformationHandle()).GetSequencePoints()
                .Where(p => !p.IsHidden).OrderBy(p => p.Offset).ToList();
            if (visible.Count == 0) continue;
            var body = pe.GetMethodBody(definition.RelativeVirtualAddress);
            var il = body.GetILContent();
            int method = methods.Count;
            methods.Add(new ObjectMethod(MetadataTokens.GetToken(handle), MetadataNames.TypeName(metadata, definition.GetDeclaringType()),
                metadata.GetString(definition.Name), il.Length, [.. body.ExceptionRegions.Select(r => Region(metadata, r, names))]));
            // The body is decoded once and each stretch takes its own instructions: decoding each stretch from the body's start (to find
            // the instruction boundaries) is quadratic in a method that holds a whole program's paragraphs.
            var decoded = instructions ? IlDisassembler.Decode(metadata, il, 0, il.Length, names) : null;
            int next = 0;
            for (int i = 0; i < visible.Count; i++)
            {
                var point = visible[i];
                int end = i + 1 < visible.Count ? visible[i + 1].Offset : il.Length;
                if (!documents.TryGetValue(point.Document, out string? document))
                    documents[point.Document] = document = SourceDocuments.PathOf(debug.GetString(debug.GetDocument(point.Document).Name), documentRoot);
                points.Add(new ObjectSequencePoint(method, point.Offset, end, document, point.StartLine, point.StartColumn,
                    point.EndLine, point.EndColumn, decoded is null ? null : (IReadOnlyList<ListingInstruction>)Stretch(decoded, ref next, point.Offset, end)));
            }
        }
        return new ObjectCodeFacts(methods, points);
    }

    /// <summary>One exception-handling clause of a body as the model holds it (ECMA-335 II.25.4.6): its kind, its protected block's and
    /// handler's offsets, a filter clause's filter block and a catch clause's type, named as an instruction's type operand is
    /// (<see cref="IlDisassembler.TokenName"/>). A kind the metadata reader does not know is no clause this listing can show, and fails
    /// loudly.</summary>
    private static ListingExceptionRegion Region(MetadataReader metadata, ExceptionRegion region, Dictionary<int, string> names) => new(
        region.Kind switch
        {
            ExceptionRegionKind.Catch => ListingRegionKind.Catch,
            ExceptionRegionKind.Filter => ListingRegionKind.Filter,
            ExceptionRegionKind.Finally => ListingRegionKind.Finally,
            ExceptionRegionKind.Fault => ListingRegionKind.Fault,
            _ => throw new BadImageFormatException($"an exception-handling clause of kind {region.Kind}"),
        },
        region.TryOffset, region.TryOffset + region.TryLength, region.HandlerOffset, region.HandlerOffset + region.HandlerLength,
        region.Kind == ExceptionRegionKind.Filter ? region.FilterOffset : null,
        region.Kind == ExceptionRegionKind.Catch ? IlDisassembler.TokenName(metadata, MetadataTokens.GetToken(region.CatchType), names) : null);

    /// <summary>The instructions of <paramref name="decoded"/> (a body's, in offset order) from <paramref name="start"/> up to
    /// <paramref name="end"/>; <paramref name="next"/>, where the previous stretch's search stopped, moves past them. The stretches of a
    /// method come in offset order, so the body is walked once, and each stretch is a slice of the body's one array: the instructions are
    /// made once and never copied.</summary>
    private static ArraySegment<ListingInstruction> Stretch(ListingInstruction[] decoded, ref int next, int start, int end)
    {
        while (next < decoded.Length && decoded[next].Offset < start) next++;
        int last = next;
        while (last < decoded.Length && decoded[last].Offset < end) last++;
        return new ArraySegment<ListingInstruction>(decoded, next, last - next);
    }
}
