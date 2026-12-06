// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Srm;

/// <summary>
/// THE PORTABLE PDB'S DEBUG TABLES (kb/Work PB6834; the Portable PDB v1.0 format specification): one Document row per
/// <see cref="IlDocument"/>, one root ImportScope, and per MethodDef row in order one MethodDebugInformation row (its
/// sequence-points blob) and its LocalScope and LocalVariable rows. System.Reflection.Metadata serializes LocalScope rows
/// in the order they are added and does not check it (kb/Work PB6834, D1 rerun: rows added out of order serialize without
/// error), so this class checks the order the format requires (method, then start offset ascending, then length
/// descending) and throws <see cref="IlModelException"/> rather than write an invalid PDB.
/// </summary>
internal sealed class SrmPdbEncoder
{
    private readonly Dictionary<IlDocument, DocumentHandle> _documents = new(ReferenceEqualityComparer.Instance);
    private readonly ImportScopeHandle _rootImportScope;
    private int _nextLocalVariable = 1;

    /// <summary>The debug tables, with every document of <paramref name="module"/> in its order.</summary>
    public SrmPdbEncoder(IlModule module)
    {
        Builder = new MetadataBuilder();
        GuidHandle language = Builder.GetOrAddGuid(IlDocument.CobolLanguage);
        foreach (IlDocument document in module.Documents)
            _documents.Add(document, Builder.AddDocument(Builder.GetOrAddDocumentName(document.Name), default, default, language));
        _rootImportScope = Builder.AddImportScope(default, default);
    }

    /// <summary>The PDB's metadata.</summary>
    public MetadataBuilder Builder { get; }

    /// <summary>The debug rows of the method at <paramref name="handle"/>, added in MethodDef order (the
    /// MethodDebugInformation table parallels MethodDef).</summary>
    public void AddMethod(MethodDefinitionHandle handle, IlMethodDef method, StandaloneSignatureHandle localsSignature)
    {
        IlBody? body = method.Body;
        if (body is null || body.SequencePoints.IsEmpty)
            Builder.AddMethodDebugInformation(default, default);
        else
            AddSequencePoints(method, body, localsSignature);
        if (body is not null) AddScopes(handle, method, body);
    }

    private void AddSequencePoints(IlMethodDef method, IlBody body, StandaloneSignatureHandle localsSignature)
    {
        ImmutableArray<IlSequencePoint> points = body.SequencePoints;
        IlDocument first = points[0].Document;
        bool single = true;
        foreach (IlSequencePoint point in points) single &= ReferenceEquals(point.Document, first);

        var blob = new BlobBuilder();
        blob.WriteCompressedInteger(localsSignature.IsNil ? 0 : MetadataTokens.GetRowNumber(localsSignature));
        if (!single) blob.WriteCompressedInteger(MetadataTokens.GetRowNumber(Document(first, method)));

        IlDocument current = first;
        int previousOffset = -1, previousLine = -1, previousColumn = -1;
        foreach (IlSequencePoint point in points)
        {
            if ((uint)point.Instruction >= (uint)body.Instructions.Length)
                throw new IlModelException($"{method}: a sequence point at instruction {point.Instruction} of {body.Instructions.Length}");
            int offset = body.OffsetOf(point.Instruction);
            if (!ReferenceEquals(point.Document, current))
            {
                blob.WriteCompressedInteger(0);
                blob.WriteCompressedInteger(MetadataTokens.GetRowNumber(Document(point.Document, method)));
                current = point.Document;
            }
            if (previousOffset < 0) blob.WriteCompressedInteger(offset);
            else if (offset > previousOffset) blob.WriteCompressedInteger(offset - previousOffset);
            else throw new IlModelException($"{method}: sequence points at IL offsets {previousOffset} and {offset} are not ascending");
            previousOffset = offset;

            if (point.IsHidden)
            {
                blob.WriteCompressedInteger(0);
                blob.WriteCompressedInteger(0);
                continue;
            }
            if (point.StartLine is < 1 or >= 0x20000000 || point.EndLine < point.StartLine || point.EndLine >= 0x20000000
                || point.StartLine == IlSequencePoint.HiddenLine || point.EndLine == IlSequencePoint.HiddenLine
                || point.StartColumn is < 0 or >= 0x10000 || point.EndColumn is < 0 or >= 0x10000
                || (point.EndLine == point.StartLine && point.EndColumn <= point.StartColumn))
                throw new IlModelException($"{method}: the sequence point ({point.StartLine},{point.StartColumn})-({point.EndLine},{point.EndColumn}) is not one a portable PDB can hold");
            int deltaLines = point.EndLine - point.StartLine;
            int deltaColumns = point.EndColumn - point.StartColumn;
            blob.WriteCompressedInteger(deltaLines);
            if (deltaLines == 0) blob.WriteCompressedInteger(deltaColumns);
            else blob.WriteCompressedSignedInteger(deltaColumns);
            if (previousLine < 0)
            {
                blob.WriteCompressedInteger(point.StartLine);
                blob.WriteCompressedInteger(point.StartColumn);
            }
            else
            {
                blob.WriteCompressedSignedInteger(point.StartLine - previousLine);
                blob.WriteCompressedSignedInteger(point.StartColumn - previousColumn);
            }
            previousLine = point.StartLine;
            previousColumn = point.StartColumn;
        }
        Builder.AddMethodDebugInformation(single ? Document(first, method) : default, Builder.GetOrAddBlob(blob));
    }

    private void AddScopes(MethodDefinitionHandle handle, IlMethodDef method, IlBody body)
    {
        ImmutableArray<IlLocalScope> scopes = body.Scopes;
        for (int i = 0; i < scopes.Length; i++)
        {
            IlLocalScope scope = scopes[i];
            if (scope.Start < 0 || scope.End > body.Instructions.Length || scope.Start >= scope.End)
                throw new IlModelException($"{method}: the local scope [{scope.Start},{scope.End}) is not a range of its {body.Instructions.Length} instructions");
            if (i > 0)
            {
                IlLocalScope previous = scopes[i - 1];
                if (scope.Start < previous.Start || (scope.Start == previous.Start && scope.End > previous.End))
                    throw new IlModelException($"{method}: the local scope [{scope.Start},{scope.End}) follows [{previous.Start},{previous.End}); the portable PDB holds scopes by start ascending, then length descending");
            }
            int start = body.OffsetOf(scope.Start);
            Builder.AddLocalScope(handle, _rootImportScope, MetadataTokens.LocalVariableHandle(_nextLocalVariable),
                MetadataTokens.LocalConstantHandle(1), start, body.OffsetOf(scope.End) - start);
            foreach (IlLocal local in scope.Locals)
            {
                if ((uint)local.Index >= (uint)body.Locals.Length || !ReferenceEquals(body.Locals[local.Index], local))
                    throw new IlModelException($"{method}: the local scope names local {local.Index}, which is not a local of the body");
                Builder.AddLocalVariable(LocalVariableAttributes.None, local.Index,
                    Builder.GetOrAddString(local.Name ?? throw new IlModelException($"{method}: the local scope lists the unnamed local {local.Index}")));
                _nextLocalVariable++;
            }
        }
    }

    private DocumentHandle Document(IlDocument document, IlMethodDef method) => _documents.TryGetValue(document, out DocumentHandle handle)
        ? handle
        : throw new IlModelException($"{method}: a sequence point names the document {document.Name}, which is not a document of this module");
}
