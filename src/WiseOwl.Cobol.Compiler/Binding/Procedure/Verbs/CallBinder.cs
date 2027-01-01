// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.NameTables;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Runtime.Control;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// The CALL statement (ISO §2023:14.9.4). All semantic resolution happens here once: the program called
/// (<see cref="CallTargetResolver"/>), the arguments (<see cref="CallArgumentBinder"/>), the RETURNING item, their conformance with the
/// callee's signature (<see cref="CallConformanceScreen"/>) and the exception phrases. Where an edition lacks a construct the
/// diagnostic names it. The bound types are in <c>WiseOwl.Cobol.Model/Binding/Bound/BoundCall.cs</c>.</summary>
internal sealed class CallBinder(BinderContext ctx, StatementBindContext host, CallTargetResolver program)
{
    private readonly CallOperandScreens _screens = new(ctx, host, program);
    private readonly CallArgumentSpellings _spellings = new(ctx, host, program);
    private readonly CallConformanceScreen _conformance = new(ctx, host);

    /// <summary>Bind <c>CALL</c> (ISO §2023:14.9.4; the uniform opaque ABI call).</summary>
    public BoundStatement BindCall(Core.CallStatementContext call)
    {
        ctx.Refs.Subscripts.ReadList(call.callUsingPhrase);   // a '(' no table owns begins the next argument
        if (call.formatWord() is { } linked)
            using (ctx.Edition.At(linked)) ctx.Edition.Extension(ExtensionIds.CallStatic, "CALL STATIC");
        var refusedUpFront = _spellings.RefusedUpFront(call);
        if (program.Resolve(call, out var refusedTarget) is not { } target) return refusedTarget!;
        using var atProgram = ctx.Edition.At((Antlr4.Runtime.ParserRuleContext?)call.callTarget() ?? call.callAsPhrase());   // a rule about the program called stands at its name
        // The program's name or pointer is the first operand evaluated (§2023:14.9.4.4 GR3a), before the arguments.
        var order = host.OperandOrder.Operands(identificationStep: true);
        if (target.DynamicName is { } dynamicName) order.Operand(() => dynamicName);
        var arguments = new CallArgumentBinder(ctx, host, _screens, _spellings, target, order);
        if (arguments.Bind(call.callUsingPhrase()?.callArgument() ?? [], refusedUpFront) is { } refusedArgument) return refusedArgument;
        if (arguments.OperandRefusal is { } operandRefusal)
        {
            if (call.callReturningPhrase()?.receivingIdentifier() is { } besideId && host.Receiving.ResolveReceiving(besideId) is { } beside
                && besideId.dataReference() is { } besideRef)
                ScreenReturningItem(beside, besideRef);
            BindExceptionPhrases();
            return operandRefusal;
        }
        void ScreenReturningItem(Place item, Core.DataReferenceContext written)
        {
            _screens.ScreenCallOperand(item, written, CobolPassMode.Reference, target.FormatTwo, isReturning: true);
        }
        void BindExceptionPhrases()
        {
            _ = PhraseBlocks.Bind(call.conditionalPhrases(), ConditionalPhraseFamily.Exception, b => host.Statements.BindBlocks([b]));
            _ = PhraseBlocks.Bind(call.conditionalPhrases(), ConditionalPhraseFamily.Overflow, b => host.Statements.BindBlocks([b]));
        }

        var args = arguments.Arguments;
        _conformance.CheckArguments(call, target, args);

        // ── RETURNING (CALL side): COBOL-2002+; maps to the activation result
        //    delivered through the opaque ABI's returning carrier (§2023:14.2.3 GR6). ──
        Place? returning = null;
        bool noResult = false, mayGiveReturnCode = false;
        if (call.callReturningPhrase() is { } withoutOperand && withoutOperand.receivingIdentifier() is null)
        {
            // RETURNING OMITTED or NOTHING: the program called gives no value, neither a RETURNING item nor a RETURN-CODE.
            using (ctx.Edition.At(withoutOperand)) ctx.Edition.Extension(ExtensionIds.CallReturningOmitted, $"CALL ... {WrittenSource.Of(withoutOperand)}");
            noResult = true;
        }
        else if (call.callReturningPhrase() is { } rp)
        {
            if (rp.GIVING() is not null)
                using (ctx.Edition.At(rp)) ctx.Edition.Extension(ExtensionIds.CallGiving, "the GIVING phrase of the CALL statement");
            // call-returning-2002: the VersionConformancePass owns the edition gate.
            // Identifier-3 is a pure receiver: the chokepoint's screens apply.
            // A RETURNING identifier that is no data reference (SELF, NULL, an address-identifier, a view) was refused
            // by its own rule at the chokepoint.
            if (rp.receivingIdentifier().dataReference() is not { } rpRef)
            {
                _ = host.Receiving.ResolveReceiving(rp.receivingIdentifier());
                return BoundRejected.Reported(ctx.Edition);
            }
            if (host.Receiving.ResolveReceiving(rpRef) is not { } rpl)
            {
                BindExceptionPhrases();
                return _screens.OperandUnresolved(rpRef, "RETURNING item");
            }
            ScreenReturningItem(rpl, rpRef);
            returning = rpl;
            var reached = target is { Callee: null, LiteralName: { } name } ? host.SignatureReached?.Invoke(new(name)) : target.Callee;
            mayGiveReturnCode = reached is null or { Returning: null, ReturningRefused: false };
            if (rp.GIVING() is not null && mayGiveReturnCode && reached is not null && !TakesReturnCode(rpl))
                using (ctx.Edition.At(rp))
                    ctx.Edition.Error(DiagnosticArms.CallGivingReceiver.ItemHoldsNoReturnCode, WrittenSource.Of(rpRef), target.LiteralName);
        }
        _conformance.CheckReturning(call, target, returning);

        // ── Exception phrases, edition-gated spellings: [NOT] ON EXCEPTION is ANSI X3.23-1985 surface (CALL
        //    Format 2; CCVS-85 IC222A tests both phrases, "'ON OVERFLOW' CAN BE USED IN PLACE OF 'ON EXCEPTION'");
        //    ON OVERFLOW is the 74-carried synonym, accepted 85-2014 and removed at 2023 (Annex E.2 item 1c). ──
        // The phrases are the one conditionalPhrases rule, so either order parses, ISO 5.2.6.4 choice
        // indicators, and each phrase keeps its own role whatever the order of writing. §2023:14.5.3.3's association
        // (ConditionalPhraseAssociation) admits the 85-2014 format's ON OVERFLOW only alone, as that format prints it:
        // never beside an EXCEPTION phrase and never as a NOT ON OVERFLOW, which no CALL format prints at any edition, nor on a
        // CALL that names a program prototype (the AS phrase or the bare program-prototype-name).
        var (onExc, notOnExc) = PhraseBlocks.Bind(call.conditionalPhrases(), ConditionalPhraseFamily.Exception, b => host.Statements.BindBlocks([b]));
        var (onOverflow, _) = PhraseBlocks.Bind(call.conditionalPhrases(), ConditionalPhraseFamily.Overflow, b => host.Statements.BindBlocks([b]));
        bool usedOverflow = onOverflow is not null;
        onExc ??= onOverflow;

        // ON OVERFLOW is the COBOL-74-carried synonym for ON EXCEPTION, removed at ISO 2023; the edition gate
        // (CallOnOverflowRemoved2023) is the version-conformance pass's (ProcedureConstructGate.CheckCallStatement), not this binder's.
        // A CALL whose activated program this group does not compile (a dynamic Format-1 CALL; a §2023:12.3.8.4 GR10 b) / c)
        // prototype; a pointer target) has §2023:14.8.2 / §2023:14.8.3 asked at run time against the program actually activated
        // (§2023:14.9.4.4 GR3d): each operand's description rides its CobolArg when the site checks
        // EC-PROGRAM-ARG-MISMATCH, whether or not a signature was also checked here, because the callee may have been
        // recompiled since.
        DescribeForActivation(host, ctx.Symbols, args, target.CalleeCompiledHere, ctx.Edition.Edition);
        // The CALL's receivers -- each BY REFERENCE argument and the RETURNING item -- are identified at its start
        // (§2023:14.9.4.4 GR3a) and stored at the return, before either EXCEPTION phrase runs: CallSiteEmitter places an
        // object-property receiver's accessors there.
        order.Settle();
        ctx.Data.Procedure.ClaimInterleavedReceiver(BoundCallProgram.Receivers(args, returning));
        var identification = new OperandIdentification(ctx.Data);
        var (identifiedArgs, identifiedReturning) = IdentifyAliasing(identification, args, returning);
        return new BoundCallProgram(target.LiteralName, order.Of(target.DynamicName), identifiedArgs, identifiedReturning, onExc, notOnExc)
        {
            Identify = identification.Step(),
            UsedOverflowSpelling = usedOverflow,
            NoResult = noResult,
            ReturnCodeAsResult = mayGiveReturnCode && identifiedReturning is not null && TakesReturnCode(identifiedReturning)
                ? new RunUnitRegisterPlace(ctx.Data.State.Implicit.Register(RunUnitRegister.ReturnCode, ctx.Data.TakeUid), RunUnitRegister.ReturnCode) : null,
            IsPointerTarget = target.IsPointerTarget,
            ScopePath = target.ScopePath,
            CalleeSignatureKnown = target.Callee is not null,
            CalleeCompiledHere = target.CalleeCompiledHere,
            ReturningDescription = !target.CalleeCompiledHere && returning is { } described ? ActivationDescriptions.OfPlace(described, host.OoClasses) : null,
        };
    }

    /// <summary>Can <paramref name="receiver"/> take the RETURN-CODE of a program that has no RETURNING item (docs/conformance §3.2, <see cref="ExtensionIds.CallGiving"/>)?</summary>
    private static bool TakesReturnCode(Place receiver) => 
        receiver is not RefModPlace && receiver.DenotedItem is { IsGroup: false, Pic: { } picture } && (picture.IsClassNumeric || picture.Category == PicCategory.NumericEdited);

    /// <summary>§2023:14.9.4.4 GR3a's once-only identification: "item identification is done for identifier-3 at the beginning of the execution of
    /// the CALL statement" and §2023:14.2.3 GR8 fixes each BY REFERENCE argument's storage area at the same point, so the aliasing operands' places (each
    /// BY REFERENCE argument and the RETURNING identifier, in that order) are identified through <paramref name="identification"/>: the one identification
    /// point of the statement (<see cref="BoundCallProgram.Identify"/>), shared with INSPECT, STRING, UNSTRING and a user-defined function's activation. The value
    /// operands (BY CONTENT / BY VALUE snapshots) are read once when the arguments array is built, and the bounds of one that names a data item are tested here,
    /// where it is written among the others (§2023:14.6.4 GR7).</summary>
    internal static (List<BoundCallArg> Args, Place? Returning) IdentifyAliasing(OperandIdentification identification, IReadOnlyList<BoundCallArg> args, Place? returning) =>
        ([.. args.Select(a =>
         {
             if (a.Mode == CobolPassMode.Reference && a.Place is { } shared) return a with { Place = identification.IdentifyShared(shared) };
             if ((a.Place ?? (a.Value as BoundFieldOperand)?.Place) is { } content) identification.Test(content);
             return a;
         })],
         identification.IdentifyResult(returning));

    /// <summary>The arguments that §2023:14.9.4.4 GR3d's run-time check compares, each described for it: <paramref name="args"/>
    /// with their §2023:14.8.2 descriptions (<see cref="ActivationDescriptions.OfCallArgument"/>, the builder a universal INVOKE's
    /// operands take; an address-identifier described by its prototype's restriction, through the
    /// element's prototype table, <paramref name="symbols"/>). The CALL statement and the user-defined function reference
    /// (<c>UdfBinder</c>) both describe their arguments through it: every one when the element they activate is not a definition
    /// this compilation group compiles (<paramref name="calleeCompiledHere"/> false), and otherwise the arguments whose conformance the
    /// compiler cannot decide: the address of a function located at run time, and one passed by reference whose length is a run-time value,
    /// which conformed by the most it can have (<see cref="WiseOwl.Cobol.Runtime.Control.ActivationDescription.PositionsAreMaximum"/>;
    /// §2023:14.8.2.2 rule 1).</summary>
    internal static void DescribeForActivation(StatementBindContext host, SymbolTable symbols, IList<BoundCallArg> args, bool calleeCompiledHere, EditionInfo edition)
    {
        for (int i = 0; i < args.Count; i++)
        {
            var described = ActivationDescriptions.OfCallArgument(args[i], symbols.Prototypes.RestrictionOf(args[i].Address), host.OoClasses, edition);
            if (!calleeCompiledHere || args[i].Address is { LocatesFunctionAtRunTime: true }
                || args[i].Mode is WiseOwl.Cobol.Runtime.Control.CobolPassMode.Reference && described is { PositionsAreMaximum: true })
                args[i] = args[i] with { Description = described };
        }
    }
}
