// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Srm;

/// <summary>
/// THE PORTABLE PDB'S DEBUG TABLES (kb/Work PB6834, PB7250; the Portable PDB v1.0 format specification): one Document row per
/// <see cref="IlDocument"/>, and per MethodDef row in order one MethodDebugInformation row (its sequence-points blob) and
/// its LocalScope and LocalVariable rows. The ImportScope rows are the module's chain (<see cref="IlFinishedModule.ImportScope"/>),
/// root first, each with its imports blob, added exactly when some body has a local scope; every LocalScope row, nested ones
/// included, names the chain's innermost scope, as Roslyn writes it. The Cecil writer states the same rows.
/// System.Reflection.Metadata serializes LocalScope rows in the order they are added and does not check it (D1 rerun: rows
/// added out of order serialize without error); the bodies' scopes have passed <see cref="IlModuleValidator"/>, which holds
/// them to the order the format requires, and methods are added in row order.
/// </summary>
internal sealed class SrmPdbEncoder
{
    private readonly Dictionary<IlDocument, DocumentHandle> _documents = new(ReferenceEqualityComparer.Instance);
    private readonly IlImportScope? _importScope;
    private readonly SrmReferences _references;
    private ImportScopeHandle _methodImportScope;
    private int _nextLocalVariable = 1;

    /// <summary>The debug tables, with every document of <paramref name="module"/> in its order; <paramref name="references"/>
    /// gives the PE's token of a type an import alias names.</summary>
    public SrmPdbEncoder(IlFinishedModule module, SrmReferences references)
    {
        _importScope = module.ImportScope;
        _references = references;
        Builder = new MetadataBuilder();
        GuidHandle language = Builder.GetOrAddGuid(IlDocument.CobolLanguage);
        foreach (IlDocument document in module.Documents)
            _documents.Add(document, Builder.AddDocument(Builder.GetOrAddDocumentName(document.Name), default, default, language));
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
            AddSequencePoints(body, localsSignature);
        if (body is not null) AddScopes(handle, body);
    }

    /// <summary>The sequence-points blob: the locals' signature, the initial document when the points name more than one,
    /// then per point its IL offset delta, a document record when the document changes, and its span (a hidden point is
    /// the span 0, 0); a visible point's start line and column are absolute for the first, deltas after.</summary>
    private void AddSequencePoints(IlBody body, StandaloneSignatureHandle localsSignature)
    {
        ImmutableArray<IlSequencePoint> points = body.SequencePoints;
        IlDocument first = points[0].Document;
        bool single = true;
        foreach (IlSequencePoint point in points) single &= ReferenceEquals(point.Document, first);

        var blob = new BlobBuilder();
        blob.WriteCompressedInteger(localsSignature.IsNil ? 0 : MetadataTokens.GetRowNumber(localsSignature));
        if (!single) blob.WriteCompressedInteger(MetadataTokens.GetRowNumber(_documents[first]));

        IlDocument current = first;
        int previousOffset = -1, previousLine = -1, previousColumn = -1;
        foreach (IlSequencePoint point in points)
        {
            int offset = body.OffsetOf(point.Instruction);
            if (!ReferenceEquals(point.Document, current))
            {
                blob.WriteCompressedInteger(0);
                blob.WriteCompressedInteger(MetadataTokens.GetRowNumber(_documents[point.Document]));
                current = point.Document;
            }
            blob.WriteCompressedInteger(previousOffset < 0 ? offset : offset - previousOffset);
            previousOffset = offset;

            if (point.IsHidden)
            {
                blob.WriteCompressedInteger(0);
                blob.WriteCompressedInteger(0);
                continue;
            }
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
        Builder.AddMethodDebugInformation(single ? _documents[first] : default, Builder.GetOrAddBlob(blob));
    }

    private void AddScopes(MethodDefinitionHandle handle, IlBody body)
    {
        foreach (IlLocalScope scope in body.Scopes)
        {
            if (_methodImportScope.IsNil) _methodImportScope = AddImportScopes();
            int start = body.OffsetOf(scope.Start);
            Builder.AddLocalScope(handle, _methodImportScope, MetadataTokens.LocalVariableHandle(_nextLocalVariable),
                MetadataTokens.LocalConstantHandle(1), start, body.OffsetOf(scope.End) - start);
            foreach (IlLocal local in scope.Locals)
            {
                Builder.AddLocalVariable(LocalVariableAttributes.None, local.Index, Builder.GetOrAddString(local.Name!));
                _nextLocalVariable++;
            }
        }
    }

    /// <summary>The module's import scopes, root first (a parent's row precedes its child's), and the handle of the innermost; an
    /// empty root when the module states none.</summary>
    private ImportScopeHandle AddImportScopes()
    {
        if (_importScope is null) return Builder.AddImportScope(default, default);
        ImportScopeHandle parent = default;
        foreach (IlImportScope scope in _importScope.FromRoot())
            parent = Builder.AddImportScope(parent, scope.Imports.IsEmpty ? default : Builder.GetOrAddBlob(Imports(scope.Imports)));
        return parent;
    }

    /// <summary>An imports blob (Portable PDB v1.0, ImportScope table): per import its kind, then a namespace import's name, or an
    /// alias import's alias and the TypeDefOrRefOrSpec coded index of its type, each name a blob of its UTF-8 text.</summary>
    private BlobBuilder Imports(ImmutableArray<IlImport> imports)
    {
        var blob = new BlobBuilder();
        foreach (IlImport import in imports)
            switch (import)
            {
                case IlNamespaceImport n:
                    blob.WriteCompressedInteger((int)ImportDefinitionKind.ImportNamespace);
                    blob.WriteCompressedInteger(MetadataTokens.GetHeapOffset(Builder.GetOrAddBlobUTF8(n.Namespace)));
                    break;
                case IlTypeAliasImport a:
                    blob.WriteCompressedInteger((int)ImportDefinitionKind.AliasType);
                    blob.WriteCompressedInteger(MetadataTokens.GetHeapOffset(Builder.GetOrAddBlobUTF8(a.Alias)));
                    blob.WriteCompressedInteger(CodedIndex.TypeDefOrRefOrSpec(_references.Type(a.Type)));
                    break;
                default:
                    throw new IlModelException($"an import of no known kind: {import}");
            }
        return blob;
    }
}
