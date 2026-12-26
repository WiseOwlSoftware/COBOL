// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using Antlr4.Runtime.Tree;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

using Core = CobolParserCore;

/// <summary>Whether the introduction gate of the message-tag usage has already refused what a statement names, asked once per statement by
/// <see cref="StatementBinder.BindStatement"/>.</summary>
internal sealed class GatedMessageTagScreen(BinderContext ctx, StatementBindContext host)
{
    /// <summary>⛔ WHETHER THE INTRODUCTION GATE HAS ALREADY REFUSED THIS STATEMENT'S COMPILE: below 2023 (<c>usage-message-tag-2023</c>, §2023:8.9) a
    /// message-tag entry draws COBOL0900, and DESIGN-message-control.md §7.1 says each refusal also runs at 2014, "where COBOL0900 is the expected
    /// diagnosis and no second one may appear". So a statement whose OWN operands (a nested statement is
    /// asked on its own) name a message-tag item whose entry this compilation walks (<see cref="IsGatedMessageTag"/>) binds to a no-op, and the
    /// class refusals of its verb speak only where the usage exists. An operand names such a tag when it is a data reference to one, or when it
    /// ACTIVATES a function or method whose signature has one — its RETURNING item, which the operand's temporary takes the description of
    /// (§2023:8.4.3.2.4 GR1, §2023:8.4.3.4.4 GR1b), or a formal parameter its argument conforms to (§2023:14.8.2): a function-identifier
    /// (<see cref="IntrinsicBinder.SignatureOf(Core.FunctionCallContext)"/>; the keyword-omitted form is a data reference no data item answers
    /// to), a Format-2 CALL (<see cref="CallTargetResolver.CalleeSignatureOf"/>), an inline method invocation through any receiver (<see cref="InvokedMethodProbe.InvokedMethodsOf"/>: a typed data item, a class-name, SELF,
    /// SUPER, an object view, a function-identifier, a previous segment) and an INVOKE statement, RETURNING phrase or not
    /// (<see cref="InvokedMethodProbe.InvokedMethodOf"/>). Each is the diagnostic-free answer the binding reads again when it binds.
    /// ⛔ THE NO-OP IS EARNED BY A GATED OPERAND, NOT BY THE EDITION: an operand that is
    /// imported has no entry here and no gate fires on it, so the statement is bound and checked at every edition and SR35 refuses it as at 2023,
    /// rather than the statement vanishing unrefused. Pure: the probes report nothing.</summary>
    internal bool NamesGatedMessageTag(Core.StatementContext s)
    {
        if (!ctx.Edition.GateRefuses(Constructs.UsageMessageTag2023)) return false;
        // The statement's OWN nodes, in document order, on a stack of this method's own (a walk of its own): the tree under a nested statement,
        // which is asked on its own, is never touched.
        var pending = new Stack<IParseTree>();
        for (int i = s.ChildCount - 1; i >= 0; i--) pending.Push(s.GetChild(i));
        while (pending.Count > 0)
        {
            var node = pending.Pop();
            if (node is Core.StatementContext) continue;
            switch (node)
            {
                case Core.DataReferenceContext dref:
                    // A data name is looked up without identifying the reference, so this screen records nothing: what the statement's
                    // own binder records is what ExplicitReferenceRules reads at every edition.
                    if ((ctx.Refs.ProbeDeclaration(dref) ?? ctx.Refs.NamedItem(dref)) is { } named
                        ? IsGatedMessageTag(named)
                        : dref.cobolWord() is { } word && host.Intrinsic.SignatureOf(word.Start) is { } keywordOmitted && NamesGatedMessageTag(keywordOmitted))
                        return true;
                    break;
                case Core.FunctionCallContext call:
                    if (host.Intrinsic.SignatureOf(call) is { } function && NamesGatedMessageTag(function)) return true;
                    break;
                case Core.InlineMethodInvocationContext invocation:
                    if (host.InvokedMethods.InvokedMethodsOf(invocation).Any(NamesGatedMessageTag)) return true;
                    break;
                case Core.InvokeStatementContext invoke:
                    if (host.InvokedMethods.InvokedMethodOf(invoke) is { } method && NamesGatedMessageTag(method)) return true;
                    break;
                case Core.CallStatementContext call:
                    if (host.CallTargets.CalleeSignatureOf(call) is { } callee && NamesGatedMessageTag(callee)) return true;
                    break;
            }
            for (int i = node.ChildCount - 1; i >= 0; i--) pending.Push(node.GetChild(i));
        }
        return false;
    }

    /// <summary>Whether <paramref name="item"/> is a message-tag data item whose DATA DIVISION entry THIS compilation walks, so that entry's
    /// <c>usage-message-tag-2023</c> gate (COBOL0900) refuses the compile below 2023: any item of the compilation's own sources, a same-file
    /// function's RETURNING item and a same-file class's property or method result included. An IMPORTED item (<see cref="DataItem.IsImported"/>:
    /// a repository function's, method's or class property's description, read from an assembly) has no entry here and so no gate.</summary>
    private static bool IsGatedMessageTag(DataItem item) => !item.IsImported && ItemCategory.IsMessageTag(item);

    /// <summary>Whether the signature of the user function an operand activates has a gated message-tag item: its RETURNING item or a formal.</summary>
    private static bool NamesGatedMessageTag(UserFunctionSignature function) => function.SignatureItems.Any(IsGatedMessageTag);

    /// <summary>Whether the signature a Format-2 CALL activates (<see cref="CallTargetResolver.CalleeSignatureOf"/>) has a gated message-tag item: its RETURNING item or a formal.</summary>
    private static bool NamesGatedMessageTag(CalleeSignature callee) => callee.SignatureItems.Any(IsGatedMessageTag);

    /// <summary>Whether the signature of the method an invocation activates has a gated message-tag item: its RETURNING item or a formal.</summary>
    private static bool NamesGatedMessageTag(OoMethodSymbol method) => method.Binding?.SignatureItems.Any(IsGatedMessageTag) == true;
}
