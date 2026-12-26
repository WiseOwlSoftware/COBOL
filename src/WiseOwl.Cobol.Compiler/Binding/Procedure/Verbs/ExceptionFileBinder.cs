// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound.Rules;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Editions.Intrinsics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;
using WiseOwl.Cobol.Frontend.Expressions;

/// <summary>EXCEPTION-FILE and EXCEPTION-FILE-N of a named file connector (§2023:15.28.2, §2023:15.29.2).</summary>
internal sealed class ExceptionFileBinder(BinderContext ctx, StatementBindContext host, IntrinsicCallTail tail)
{
    /// <summary>Bind FUNCTION EXCEPTION-FILE(file-connector-name) / EXCEPTION-FILE-N(...) (§2023:15.28.4 RV2 / §2023:15.29.4 RV2,
    /// COBOL-2023, E.3.3 items 25/26): argument-1 is an FD file-name (a file connector, §2023:15.28.3 AR1) resolved to
    /// its <see cref="FileModel"/>; the runtime reports that connector's I-O status + SELECT-spelled name (r2b), or
    /// two spaces when it was never opened/attempted/accessed (r2a). Introduction-gated at 2023 (COBOL0900).</summary>
    internal BoundExpr BindExceptionFileArg(IntrinsicSig sig, Core.FunctionArgumentContext argCtx)
    {
        using var _ = ctx.Edition.At(argCtx);
        // Below its edition the function has no argument-1, so the gate's report is the one report: no rule of the later format is
        // asked of the argument.
        ConstructRegistry.Check(ctx.Edition.Edition, ctx.Edition.Sink, sig.ArgumentsIntroducedBy!, $"FUNCTION {sig.Name}(file-connector-name)");
        if (ctx.Edition.GateRefuses(sig.ArgumentsIntroducedBy!)) return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument");
        // The argument is a FILE-NAME, so it is written alone: a qualified, subscripted or
        // reference-modified reference is refused by the ONE file-name shape rule, never looked up by its glued
        // text (`F OF G` → `FOFG`). Any other shape is no name at all and falls to the not-a-file refusal below.
        string name;
        Core.CobolWordContext? written = null;   // null: the argument is no name, so it is never looked up
        if (SoleOperand.DataRef(argCtx.arithmeticExpression()) is { } dref)
        {
            if (ctx.FileOperands.ScreenFileNameOperand(dref, $"FUNCTION {sig.Name}") is not { } word)
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument");
            (name, written) = (word.GetText(), word);
        }
        else name = WrittenSource.Of(argCtx);
        // §2023:15.28.3 AR1 / §2023:15.29.3 AR1 (word for word): "Argument-1 is optional and when specified shall be the name of
        // a file connector that is specified in an FD statement." BOTH halves: the name must be a
        // file-name, and that file must be FD-described — an SD (a sort-merge file description) or a SELECT with no
        // description entry at all fails the second half; matching on the bare name only would let
        // both compile clean and answer r2a's two spaces. The clause cited is the function's OWN.
        string clause = sig.Id == IntrinsicFunction.ExceptionFile ? IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.28.3 AR1") : IntrinsicCitations.BareRule(ctx.Edition.Edition, "§2023:15.29.3 AR1");
        // Resolve through SymbolTable.Identify — the ONE file-name resolution every other site uses (scanning ctx.Data.Files,
        // the program's OWN FD list, would make a contained program naming its
        // container's GLOBAL FD — visible per §2023:13.18.27.4 GR1–2 — draw "not the name of a file connector" on legal source).
        if (written is null || ctx.Symbols.IdentifyFile(written, report: true) is not { } file)
        {
            ctx.Edition.Error(DiagnosticCatalog.ExceptionFileArgumentNotFile, $"FUNCTION {sig.Name} argument '{name}' "
                + $"is not the name of a file connector specified in an FD statement ({EditionInfo.Designated(clause)})");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument");
        }
        if (file.IsSortMerge || !file.HasFd)
        {
            ctx.Edition.Error(DiagnosticCatalog.ExceptionFileArgumentNotFile, $"FUNCTION {sig.Name} argument '{name}' "
                + (file.IsSortMerge ? "names a sort-merge file (an SD entry)" : "names a SELECTed file that has no FD entry")
                + $" — argument-1 shall be the name of a file connector specified in an FD statement ({EditionInfo.Designated(clause)})");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument");
        }
        // §2023:13.4.5.3 SR9: a report file's name "may be referenced in the procedure division only by" USE, PERFORM's
        // WHEN phrase, CLOSE and OPEN OUTPUT / EXTEND — a function argument is none of them.
        if (!ctx.FileOperands.ScreenReportFileReference(file, $"FUNCTION {sig.Name}"))
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"FUNCTION {sig.Name} argument");
        host.Ec.EcNoteFunction();
        return tail.PhraseCall(sig, []) with { FileArg = file };
    }
}
