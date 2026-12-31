// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// The call of a nonstandard function (<see cref="VendorFunctions"/>, §2023:4.2.10) as the call of the standard function that gives its value, so no
/// renderer and no runtime body knows of the function. CONCATENATE and SUBSTITUTE-CASE have the argument list of theirs and bind with it.
/// </summary>
internal sealed class VendorFunctionBinder(BinderContext ctx, IntrinsicArgumentBinder arguments, IntrinsicCallTail tail)
{
    /// <summary>The value of <paramref name="function"/>, or null for one the standard function's own binding gives.</summary>
    internal BoundExpr? Bind(VendorFunction function, IntrinsicSig sig, IReadOnlyList<Core.FunctionArgumentContext> argCtxs)
    {
        if (function is VendorFunction.Concatenate or VendorFunction.SubstituteCase) return null;
        var operands = arguments.BindIntrinsicArgs(sig, argCtxs);
        if (tail.RowArityRefused(sig, operands.Count, ctx.Edition.Edition.CiteRule("§1985:IV.4.3.8.3.3 SR1", "§2023:15.3", "§2002:15.2", "§2014:15.3")))
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} arity");
        return function switch
        {
            VendorFunction.ModuleId => tail.PhraseCall(sig, []) with { ModuleNameKeyword = ModuleNameKeyword.Current },
            VendorFunction.ModuleCallerId => tail.PhraseCall(sig, []) with { ModuleNameKeyword = ModuleNameKeyword.Activating },
            VendorFunction.ModuleDate => tail.PhraseCall(sig, []) with { StampForm = CompileStampForm.Date },
            VendorFunction.ModuleTime => tail.PhraseCall(sig, []) with { StampForm = CompileStampForm.Time },
            VendorFunction.ModuleFormattedDate => tail.PhraseCall(sig, []) with { StampForm = CompileStampForm.Readable },
            VendorFunction.ModuleSource => tail.PhraseCall(sig, []) with { SourceFile = ctx.Edition.OriginOf(ctx.Edition.Cursor.Line).File },
            // CONVERT (argument-1 ANY ANUM HEX), and CONVERT (argument-1 HEX ANUM).
            VendorFunction.HexOf => tail.TypedCall(tail.PhraseCall(sig, operands, phraseType: IntrinsicType.Alphanumeric)
                with { ConvertSource = 0, ConvertDest = 1, ConvertDestHex = true }, screened: false),
            VendorFunction.HexToChar => tail.TypedCall(tail.PhraseCall(sig, operands, phraseType: IntrinsicType.Alphanumeric)
                with { ConvertSource = 2, ConvertDest = 1 }, screened: false),
            VendorFunction.StoredCharLength => StoredCharLength(sig, operands),
            _ => throw new System.Diagnostics.UnreachableException($"FUNCTION {sig.Name} has no binding"),
        };
    }

    /// <summary><c>STORED-CHAR-LENGTH (argument-1)</c>: the positions of argument-1 up to its last character that is no space, <c>LENGTH (TRIM (argument-1
    /// TRAILING))</c>, zero when it has none.</summary>
    private BoundExpr StoredCharLength(IntrinsicSig sig, List<BoundOperand> operands)
    {
        if (tail.CheckArgumentClasses(sig, operands).Count > 0 || IntrinsicCallTail.IsRefusedOperand(operands[0]))
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name}");
        var trim = IntrinsicCatalog.Of(IntrinsicFunction.Trim);
        var type = IntrinsicResultType.Resolve(trim, operands, ctx.Options.Arithmetic);
        var trimmed = new BoundIntrinsicCall(trim, operands, IntrinsicSig.CategoryOf(type)) { ResultType = type, TrimMode = 2, Arithmetic = ctx.Options.Arithmetic };
        return new BoundIntrinsicCall(IntrinsicCatalog.Of(IntrinsicFunction.Length), [new BoundComputedOperand(trimmed) { FunctionValue = true }], PicCategory.Numeric)
            { Arithmetic = ctx.Options.Arithmetic };
    }
}
