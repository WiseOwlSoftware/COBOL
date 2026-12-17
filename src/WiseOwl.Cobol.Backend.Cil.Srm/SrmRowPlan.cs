// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Reflection.Metadata;
using System.Reflection.Metadata.Ecma335;
using WiseOwl.Cobol.Backend.Cil.Model;

namespace WiseOwl.Cobol.Backend.Cil.Srm;

/// <summary>
/// THE ROW-ORDER PLANNING PASS (kb/Work PB6834). System.Reflection.Metadata's builder is append-only and a TypeDef row
/// names the first rows of its field and method lists (ECMA-335 II.22.37), so every definition's row is assigned before
/// anything is written, from the seam's order alone: row 1 is <c>&lt;Module&gt;</c>, then each top-level type in
/// <see cref="IlFinishedModule.Types"/> order followed by the types nested in it, depth first (a type, then its nested types, in
/// declaration order); fields, methods and parameters follow their types' rows in declaration order. Nothing is reordered,
/// and every definition the module names is one of its own (<see cref="IlModuleValidator"/>).
/// </summary>
internal sealed class SrmRowPlan
{
    private readonly Dictionary<IlTypeDef, int> _typeRows = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<IlMethodDef, int> _methodRows = new(ReferenceEqualityComparer.Instance);
    private readonly Dictionary<IlFieldDef, int> _fieldRows = new(ReferenceEqualityComparer.Instance);
    private readonly List<IlTypeDef> _types = [];

    /// <summary>Plans the rows of <paramref name="module"/>.</summary>
    public SrmRowPlan(IlFinishedModule module)
    {
        foreach (IlTypeDef type in module.Types) Visit(type);
        int field = 1, method = 1, parameter = 1;
        foreach (IlTypeDef type in _types)
        {
            FirstField.Add(field);
            FirstMethod.Add(method);
            foreach (IlFieldDef f in type.Fields) _fieldRows.Add(f, field++);
            foreach (IlMethodDef m in type.Methods)
            {
                FirstParameter.Add(parameter);
                _methodRows.Add(m, method++);
                parameter += m.ParameterNames.Length + (m.ReturnAttributes.Count > 0 ? 1 : 0);
            }
        }
        NextField = field;
        NextMethod = method;
        NextParameter = parameter;
    }

    private void Visit(IlTypeDef type)
    {
        _typeRows.Add(type, _types.Count + 2);
        _types.Add(type);
        foreach (IlTypeDef nested in type.NestedTypes) Visit(nested);
    }

    /// <summary>The module's types in row order (row 2 onward; row 1 is <c>&lt;Module&gt;</c>).</summary>
    public IReadOnlyList<IlTypeDef> Types => _types;

    /// <summary>Per type in <see cref="Types"/>, the row of its first field (the next type's when it has none).</summary>
    public List<int> FirstField { get; } = [];

    /// <summary>Per type in <see cref="Types"/>, the row of its first method.</summary>
    public List<int> FirstMethod { get; } = [];

    /// <summary>Per method in row order, the row of its first parameter.</summary>
    public List<int> FirstParameter { get; } = [];

    /// <summary>One past the last field row.</summary>
    public int NextField { get; }

    /// <summary>One past the last method row.</summary>
    public int NextMethod { get; }

    /// <summary>One past the last parameter row.</summary>
    public int NextParameter { get; }

    /// <summary>The TypeDef of <paramref name="type"/>.</summary>
    public TypeDefinitionHandle TypeOf(IlTypeDef type) => MetadataTokens.TypeDefinitionHandle(_typeRows[type]);

    /// <summary>The MethodDef of <paramref name="method"/>.</summary>
    public MethodDefinitionHandle MethodOf(IlMethodDef method) => MetadataTokens.MethodDefinitionHandle(_methodRows[method]);

    /// <summary>The row of <paramref name="method"/>'s first Param row: its return value's (sequence 0) when it has return attributes, else its first parameter's.</summary>
    public int FirstParameterOf(IlMethodDef method) => FirstParameter[_methodRows[method] - 1];

    /// <summary>The FieldDef of <paramref name="field"/>.</summary>
    public FieldDefinitionHandle FieldOf(IlFieldDef field) => MetadataTokens.FieldDefinitionHandle(_fieldRows[field]);
}
