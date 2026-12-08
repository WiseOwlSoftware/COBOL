// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Numerics;
using System.Reflection;
using WiseOwl.Cobol.Backend.Cil.Catalog;
using WiseOwl.Cobol.Backend.Cil.Families;
using WiseOwl.Cobol.Lowering.Tree;
using WiseOwl.Cobol.Backend.Cil.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Frontend.Common;

namespace WiseOwl.Cobol.Backend.Cil.Lowering;

/// <summary>
/// THE STATEMENTS OF A PARAGRAPH, LOWERED INTO THE DISPATCHER'S BODY (kb/Work PB6834). One visitor over the closed
/// <see cref="BoundStatement"/> hierarchy: an arm lowers the shapes of its statement that its family states a rule for
/// and refuses every other shape, naming it; a statement of a family not lowered yet is refused by its arm in
/// <c>StatementLowering.Refused.cs</c>. A refusal emits nothing, and the module is then never written.
/// <para>An arm answers whether its statement transfers control unconditionally, so the paragraph's fall-through is
/// written only where control can reach it.</para>
/// <para><b>What an arm calls is the runtime the C# back end calls</b>, with the same arguments in the same order of
/// evaluation: the receiving store of a MOVE and of an arithmetic statement is <c>CobolNum.Store</c> at the receiver's
/// profile, and DISPLAY's device form is <c>CobolNum.DisplayDecimal</c>, so the two back ends cannot disagree on a
/// value the runtime computes.</para>
/// </summary>
internal sealed partial class StatementLowering : IBoundStatementVisitor<bool>
{
    private readonly ProgramLowering _program;
    private readonly IlModule _module;
    private readonly ReferenceImporter _imports;
    private readonly BoundUnit _unit;
    private readonly BackendOptions _options;
    private readonly RefusalLog _refusals;
    private readonly IlBodyBuilder _il;
    private readonly int _directArgument;
    private readonly Dictionary<string, IlDocument> _documents = new(StringComparer.Ordinal);
    private IlLocal? _initialEvaluation;

    public StatementLowering(ProgramLowering program, IlModule module, ReferenceImporter imports, BoundUnit unit, BackendOptions options,
        RefusalLog refusals, IlBodyBuilder il, int directArgument)
    {
        _program = program;
        _module = module;
        _imports = imports;
        _unit = unit;
        _options = options;
        _refusals = refusals;
        _il = il;
        _directArgument = directArgument;
    }

    /// <summary>Lower <paramref name="statement"/> at the builder's position; true when it transfers control
    /// unconditionally.</summary>
    public bool Lower(BoundStatement statement)
    {
        // A debugger stops once per statement, at the statement's own text (DESIGN-listing section 6.9): the span the
        // binder recorded, its end column exclusive as the portable PDB records it.
        if (statement.Span is { } span)
        {
            if (!_documents.TryGetValue(span.File, out IlDocument? document))
                _documents.Add(span.File, document = _module.Document(SourceDocuments.NameOf(span.File, _options.DocumentRoot)));
            int endLine = Math.Max(span.EndLine, span.Line);
            int endColumn = endLine == span.Line ? Math.Max(span.EndColumn, span.Column + 1) : Math.Max(span.EndColumn, 2);
            _il.MarkSequencePoint(document, span.Line, span.Column, endLine, endColumn);
        }
        return statement.Accept(this);
    }

    private bool Refuse(BoundStatement statement, string? shape = null)
    {
        _refusals.Refuse(EmitFamilies.Of(statement).Family, shape, statement.Span);
        return false;
    }

    // ── DISPLAY (§2023:14.9.11) ───────────────────────────────────────────────────────────────────────────────────────

    /// <summary>DISPLAY: the operands' device forms, in the order written, as one transfer (§2023:14.9.11.4 GR1 and GR6),
    /// followed by the device's advance to the next line unless NO ADVANCING is written (GR9 and GR10). A literal is its
    /// characters; a numeric item is the decimal form of its value at its description (<c>CobolNum.DisplayDecimal</c>,
    /// the implementor-defined conversion of GR1, docs/conformance DOC-A.1-56).</summary>
    public bool Visit(BoundDisplay n)
    {
        foreach (BoundOperand operand in n.Operands)
            if (operand is not BoundStringLiteral { Category: PicCategory.Alphanumeric }
                && !(operand is BoundFieldOperand field && _program.ItemOf(field.Place) is not null))
                return Refuse(n, "an operand that is neither an alphanumeric literal nor an elementary numeric DISPLAY integer item");

        MemberEntry write;
        if (n.ToStdErr)
        {
            _il.Emit(IlOp.Call, _imports.Method(RuntimeMembers.Console.get_Error));
            write = n.NoAdvancing ? RuntimeMembers.TextWriter.Write : RuntimeMembers.TextWriter.WriteLine;
        }
        else
            write = n.NoAdvancing ? RuntimeMembers.Console.Write : RuntimeMembers.Console.WriteLine;

        int count = n.Operands.Count;
        IlType text = IlPrimitiveType.Of(IlPrimitive.String);
        switch (count)
        {
            case 0:
                _il.Emit(IlOp.Ldstr, "");
                break;
            case <= 4:
                foreach (BoundOperand operand in n.Operands) EmitDeviceForm(operand);
                if (count > 1)
                    _il.Emit(IlOp.Call, _imports.Method(count switch
                    {
                        2 => RuntimeMembers.String.Concat_String_String,
                        3 => RuntimeMembers.String.Concat_String_String_String,
                        _ => RuntimeMembers.String.Concat_String_String_String_String,
                    }));
                break;
            default:
                _il.Emit(IlOp.Ldc_I4, count);
                _il.Emit(IlOp.Newarr, text);
                for (int i = 0; i < count; i++)
                {
                    _il.Emit(IlOp.Dup);
                    _il.Emit(IlOp.Ldc_I4, i);
                    EmitDeviceForm(n.Operands[i]);
                    _il.Emit(IlOp.Stelem_Ref);
                }
                _il.Emit(IlOp.Call, _imports.Method(RuntimeMembers.String.Concat_StringArray));
                break;
        }
        _il.Emit(n.ToStdErr ? IlOp.Callvirt : IlOp.Call, _imports.Method(write));
        return false;
    }

    private void EmitDeviceForm(BoundOperand operand)
    {
        if (operand is BoundStringLiteral literal)
        {
            _il.Emit(IlOp.Ldstr, literal.Value);
            return;
        }
        CilItem item = _program.ItemOf(((BoundFieldOperand)operand).Place)!;
        EmitRead(item);
        _il.Emit(IlOp.Ldsflda, item.Profile);
        _il.Emit(IlOp.Ldc_I4, _unit.Data.Configuration.DecimalPointIsComma ? 1 : 0);
        _il.Emit(IlOp.Call, _imports.Method(RuntimeMembers.CobolNum.DisplayDecimal_Int128_RefNumProfile_Boolean));
    }

    // ── MOVE (§2023:14.9.25) ──────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A statement that carries an operand-evaluation step (the binder's <see cref="BoundActivationSite"/>: a
    /// sending item stored once for several receivers, a function or inline invocation, and the landing of a RESUME from
    /// one): refused under the family of the statement the user wrote. The binder wraps a sequence whose earlier steps
    /// are the hoisted evaluations, so the written statement is the sequence's last step.</summary>
    public bool Visit(BoundActivationSite n)
    {
        BoundStatement written = n.Inner;
        while (written is BoundSequence { Steps: [.., var last] }) written = last;
        _refusals.Refuse(EmitFamilies.Of(written).Family,
            "a statement with an operand evaluated before it (a sending item moved to several receivers, a function or inline invocation)",
            n.Span);
        return false;
    }

    /// <summary>MOVE of an integer numeric literal to numeric items, or of a numeric item to one numeric item (several
    /// receivers of an item sender arrive as a <see cref="BoundActivationSite"/>): each receiver in the order written
    /// takes the sending value (§2023:14.9.25.4 GR1) by the rule of a fixed-point numeric receiver (§2023:14.6.8.2: the data
    /// is aligned by decimal point and transferred with zero fill or truncation on either end, the sign as the receiver
    /// describes it), which is the runtime's receiving store at the receiver's profile.</summary>
    public bool Visit(BoundMove n)
    {
        if (n.ImplicitOf is not null || n.ElementMoves.Count > 0)
            return Refuse(n, "a MOVE another statement implies, or one that owes table element moves");
        for (int i = 0; i < n.Targets.Count; i++)
        {
            MoveStore store = n.Stores[i];
            if (_program.ItemOf(n.Targets[i]) is null)
                return Refuse(n, "a receiving operand that is not an elementary numeric DISPLAY integer item");
            if (store.Kind is not MoveKind.Convert || store.Overlap.Kind is not OverlapStoreKind.None
                || MoveClassifier.ZeroLengthItemRoute(store.Sender, n.Targets[i]) is not null)
                return Refuse(n, "a move that is not an elementary conversion (a group move, a figurative fill, an overlapping move)");
            if (!(store.Sender is BoundNumericLiteral literal && ProgramLowering.IntegerLiteral(literal.Text, out _))
                && !(store.Sender is BoundFieldOperand field && _program.ItemOf(field.Place) is not null))
                return Refuse(n, "a sending operand that is neither an integer numeric literal nor an elementary numeric DISPLAY integer item");
        }
        for (int i = 0; i < n.Targets.Count; i++)
        {
            BoundOperand sender = n.Stores[i].Sender;
            EmitStore(_program.ItemOf(n.Targets[i])!, CobolRounding.Truncation, () =>
            {
                if (sender is BoundNumericLiteral literal)
                {
                    ProgramLowering.IntegerLiteral(literal.Text, out BigInteger value);
                    _program.EmitConstant(_il, value, wide: true);
                }
                else EmitRead(_program.ItemOf(((BoundFieldOperand)sender).Place)!);
            });
        }
        return false;
    }

    // ── ADD (§2023:14.9.2) ────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>ADD … TO: the operands before TO are added together in one initial evaluation, and that sum is added to
    /// each receiver in turn and stored in it (§2023:14.9.2.4 GR1; §2023:14.7.7 GR4: the initial evaluation is done once,
    /// before any receiver is stored, so a receiver that is also an operand does not change what the receivers after it
    /// take). The store is the runtime's, at the receiver's profile and rounding mode (§2023:14.7.4.1).
    /// <para>Lowered for operands and receivers of at most 18 digits, whose exact sum an <see cref="Int128"/> holds, in
    /// a statement with no ON SIZE ERROR phrase under an edition where an unphrased size error is fatal; the COBOL-85
    /// statement, which continues after one (§1985:VI.6.4.2), is refused until its try shape is lowered.</summary>
    public bool Visit(BoundAddTo n)
    {
        if (n.SizeError is not null) return Refuse(n, "an ON SIZE ERROR or NOT ON SIZE ERROR phrase");
        if (!DialectBehaviors.IsActive(DialectBehavior.UnphrasedSizeErrorIsFatal, _unit.Data.DialectLevel))
            return Refuse(n, "an arithmetic statement under an edition whose unphrased size error is not fatal");
        foreach (BoundExpr addend in n.Addends)
            if (!(addend is BoundNumLiteral { Carrier: null } literal && ProgramLowering.IntegerLiteral(literal.Text, out BigInteger value) && Narrow(value))
                && !(addend is BoundNumRef reference && _program.ItemOf(reference.Place) is { Wide: false }))
                return Refuse(n, "an operand that is neither an integer literal nor an elementary numeric DISPLAY integer item of at most 18 digits");
        // Receiver.Rounded (whether the ROUNDED phrase is written) decides only ARITHMETIC IS STANDARD's 31-digit transfer rounding
        // (kb/Work PB5575); an OPTIONS paragraph is refused at admission (CilLowering.Admit), so the mode is native here and the
        // receiver's Rounding is the whole of its store.
        foreach (Receiver receiver in n.Targets)
            if (_program.ItemOf(receiver.Place) is not { Wide: false })
                return Refuse(n, "a receiving operand that is not an elementary numeric DISPLAY integer item of at most 18 digits");

        IlMethod add = _imports.Method(RuntimeMembers.Int128.op_Addition);
        _initialEvaluation ??= _il.DeclareLocal(_imports.Type(RuntimeMembers.Types.Int128), "__ie");
        for (int i = 0; i < n.Addends.Count; i++)
        {
            if (n.Addends[i] is BoundNumLiteral literal)
            {
                ProgramLowering.IntegerLiteral(literal.Text, out BigInteger value);
                _program.EmitConstant(_il, value, wide: true);
            }
            else EmitRead(_program.ItemOf(((BoundNumRef)n.Addends[i]).Place)!);
            if (i > 0) _il.Emit(IlOp.Call, add);
        }
        _il.Emit(IlOp.Stloc, _initialEvaluation);
        foreach (Receiver receiver in n.Targets)
        {
            CilItem item = _program.ItemOf(receiver.Place)!;
            EmitStore(item, receiver.Rounding, () =>
            {
                EmitRead(item);
                _il.Emit(IlOp.Ldloc, _initialEvaluation);
                _il.Emit(IlOp.Call, add);
            });
        }
        return false;

        static bool Narrow(BigInteger value) => BigInteger.Abs(value) < BigInteger.Pow(10, 18);
    }

    // ── STOP RUN and GOBACK (§2023:14.9.42, §2023:14.9.18) ────────────────────────────────────────────────────────────

    /// <summary>STOP RUN: execution of the run unit ends (§2023:14.9.42.4 GR6). The signal unwinds to <c>Main</c>
    /// through every activation, whose runtime frames close what they hold on the way.</summary>
    public bool Visit(BoundStop n)
    {
        if (n.Status is not null) return Refuse(n, "a WITH STATUS phrase");
        _il.Emit(IlOp.Newobj, _imports.Method(RuntimeMembers.StopRun.New));
        _il.Emit(IlOp.Throw);
        return true;
    }

    /// <summary>GOBACK: control returns to the activator, and in a main program the run unit ends as by STOP RUN
    /// (§2023:14.9.18.4 GR2 and GR3); the activation boundary tells the two apart.</summary>
    public bool Visit(BoundGoback n)
    {
        if (n.ReturningSource is not null || n.ReturningMove is not null || n.Raising is not null || n.Status is not null)
            return Refuse(n, "a RETURNING, RAISING or WITH STATUS phrase");
        _program.EmitReturnToActivator(_il, _directArgument);
        return true;
    }

    // ── Shared pieces ─────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>Push the value of <paramref name="item"/> as an <see cref="Int128"/>.</summary>
    private void EmitRead(CilItem item)
    {
        _il.EmitArgument(IlOp.Ldarg, 0);
        _il.Emit(IlOp.Ldfld, item.Field);
        if (!item.Wide) _il.Emit(IlOp.Call, _imports.Method(RuntimeMembers.Int128.op_Implicit_Int64));
    }

    /// <summary>Store into <paramref name="receiver"/> the integer <paramref name="pushValue"/> pushes (an
    /// <see cref="Int128"/> at scale 0), through the runtime's receiving store at the receiver's profile.</summary>
    private void EmitStore(CilItem receiver, CobolRounding rounding, Action pushValue)
    {
        _il.EmitArgument(IlOp.Ldarg, 0);
        pushValue();
        _il.Emit(IlOp.Ldc_I4, 0);
        _il.Emit(IlOp.Ldsflda, receiver.Profile);
        _il.Emit(IlOp.Ldc_I4, (int)rounding);
        _il.Emit(IlOp.Call, _imports.Method(RuntimeMembers.CobolNum.Store_Int128_Int32_RefNumProfile_CobolRounding));
        if (!receiver.Wide) _il.Emit(IlOp.Call, _imports.Method(RuntimeMembers.Int128.op_Explicit_Int128_Returns_Int64));
        _il.Emit(IlOp.Stfld, receiver.Field);
    }
}
