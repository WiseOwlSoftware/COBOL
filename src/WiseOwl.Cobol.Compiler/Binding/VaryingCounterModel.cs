// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding;

/// <summary>One counter a VARYING clause declares (ISO §2023:13.18.64; §2002:13.16.62): "an independent temporary integer data item that shall be
/// large enough to contain the maximum expected value" (§2023:13.18.64.4 GR1), established for each repetition of the entry it is declared in, the
/// first taking arithmetic-expression-1 (1 when the FROM phrase is absent) and each later one adding arithmetic-expression-2 (1 when the BY phrase
/// is absent, GR3). The clause serves two facilities: a report group description entry's (<see cref="ReportVaryingModel"/>) and a data description
/// entry's, read by the VALIDATE statement (<see cref="ValidateVaryingModel"/>). A counter is no data item: a written reference to it is
/// identified through the name class of the counters in scope (<c>NameClasses.VaryingCounter</c>, scoped by
/// <c>ReferenceResolver.VaryingScope</c>; §2023:13.18.64.3 SR2: "This definition of data-name-1 may be referenced only within the current entry or
/// a subordinate entry") and reads the counter's local (<see cref="Bound.BoundVaryingCounterRef"/>).</summary>
public abstract class VaryingCounterModel
{
    /// <summary>Data-name-1, as written.</summary>
    public required string Name { get; init; }

    /// <summary>The word that declares the counter, data-name-1 of the clause: the declaration's entry in the element's symbol entries.</summary>
    public required CobolParserCore.CobolWordContext Word { get; init; }

    /// <summary>Arithmetic-expression-1, or null when the FROM phrase is absent (GR3 a: 1).</summary>
    public CobolParserCore.ArithmeticExpressionContext? FromCtx { get; init; }

    /// <summary>Arithmetic-expression-2, or null when the BY phrase is absent (GR3 b: 1).</summary>
    public CobolParserCore.ArithmeticExpressionContext? ByCtx { get; init; }

    /// <summary>The compilation-unique identity of the counter, the ordinal of its <see cref="Local"/>.</summary>
    public required int Uid { get; init; }

    /// <summary>The local holding the counter, by its identity (<see cref="MethodLocal"/>): the local a reference to this counter reads
    /// (<see cref="Bound.BoundVaryingCounterRef.Counter"/>), named by the backend that declares it.</summary>
    public abstract MethodLocal Local { get; }
}

/// <summary>A counter of a VARYING clause written in a data description entry (§2023:13.18.64.1: "to enable a VALIDATE statement to store different
/// occurrences of a data item in different occurrences of a destination data item, or to compare different occurrences of a data item during content
/// or relation validation"). The entry is <see cref="Item"/>, which contains an OCCURS clause (SR1); <see cref="Enclosing"/> are the counters of the
/// entries <see cref="Item"/> is subordinate to, outermost first, and <see cref="Group"/> the counters of its own clause, in the order written: a FROM
/// may name the first (SR3: "in arithmetic-expression-1 or arithmetic-expression-2 of a VARYING clause in a subordinate entry"), a BY both.
/// "If the VARYING clause is not specified in a report description entry, it is ignored during the execution of any statement other than a VALIDATE
/// statement" (GR2), so only a VALIDATE statement declares its local, once per table loop of each stage that walks the entry.</summary>
public sealed class ValidateVaryingModel : VaryingCounterModel
{
    /// <summary>The data description entry whose VARYING clause declares the counter.</summary>
    public required DataItem Item { get; init; }

    /// <summary>The counters of the entries <see cref="Item"/> is subordinate to, outermost first.</summary>
    public required IReadOnlyList<ValidateVaryingModel> Enclosing { get; init; }

    /// <summary>Every counter of <see cref="Item"/>'s clause, in the order written (this one included).</summary>
    public IReadOnlyList<ValidateVaryingModel> Group { get; set; } = [];

    /// <summary>Arithmetic-expression-1 as the declaring element bound it, in the scope of <see cref="Item"/>'s entry: null when the FROM phrase is
    /// absent or its binding was refused (reported).</summary>
    public BoundExpr? From { get; set; }

    /// <summary>Arithmetic-expression-2 as the declaring element bound it, as <see cref="From"/>.</summary>
    public BoundExpr? By { get; set; }

    /// <inheritdoc/>
    public override MethodLocal Local => new StatementLocal(StatementLocalRole.ValidateVaryingCounter, Uid);
}
