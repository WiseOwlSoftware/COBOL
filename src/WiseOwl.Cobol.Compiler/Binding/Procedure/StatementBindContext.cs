// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;
using WiseOwl.Cobol.Compiler.Oo;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure;

/// <summary>
/// The statement binders of one bound unit (a program, a function, or one roster of a class): the composition root that owns one instance
/// of each, and the facts of the unit only they ask. A binder that needs another one receives this (<c>host.Expr.BindExpr</c>,
/// <c>host.Statements.BindBlocks</c>); a binder that needs none receives the <see cref="BinderContext"/> alone.
/// <para>Two contexts, two questions. <see cref="BinderContext"/> answers "what is in scope, and where is binding now?" (the data model,
/// the resolver, the diagnostic sink, the bind position); this type answers "who binds this?" and carries the unit facts the CALL,
/// INVOKE, COMMIT and MODULE-NAME binders read (<see cref="OoClasses"/>, <see cref="NestedCallable"/>, <see cref="UnitRecursive"/>).</para>
/// <para>One instance each, because a binder's counters and memos have the unit's lifetime. Built on first use, because the binders name
/// each other in cycles (a condition holds an expression, an expression a function call, a function call a condition).</para>
/// </summary>
internal sealed class StatementBindContext(DataBinder data)
{
    /// <summary>The unit's data model, resolver, diagnostic sink and bind position. Its resolver is the PROCEDURE resolver: constructed with
    /// <see cref="Site"/>, so every reference it resolves can carry a function-bearing position, a reference-modified occurs-depending
    /// operand and an object property whose object no word spells.</summary>
    internal BinderContext Ctx => field ??= new BinderContext(data, new ReferenceResolver(data, Site));

    /// <summary>What the procedure resolver asks of the statement it resolves for.</summary>
    internal StatementSite Site => field ??= new StatementSite(data, this);

    /// <summary>The unit's procedure division: its one pc space.</summary>
    internal ProcedureDivisionBinder ProcedureDivision => field ??= new ProcedureDivisionBinder(Ctx, this);

    /// <summary>The one funnel every statement passes through, nested ones included.</summary>
    internal StatementBinder Statements => field ??= new StatementBinder(Ctx, this);

    /// <summary>The procedure phase of the clause operands' run-time subscripts.</summary>
    internal ClauseOccurrenceBinder ClauseOccurrences => field ??= new ClauseOccurrenceBinder(Ctx, this);

    /// <summary>Whether a statement names a message-tag item the edition's introduction gate refused.</summary>
    internal GatedMessageTagScreen MessageTags => field ??= new GatedMessageTagScreen(Ctx, this);

    internal InspectBinder Inspect => field ??= new InspectBinder(Ctx, this);

    internal EvaluateBinder Evaluate => field ??= new EvaluateBinder(Ctx, this);

    internal StringUnstringBinder Strings => field ??= new StringUnstringBinder(Ctx, this);

    internal MoveBinder Move => field ??= new MoveBinder(Ctx, this, Corr);   // the FROM/INTO phrases bind through it

    internal ReportWriterBinder Rw => field ??= new ReportWriterBinder(Ctx, this);

    internal FileLockBinder FileLock => field ??= new FileLockBinder(Ctx, this);

    internal ValidateBinder Validate => field ??= new ValidateBinder(Ctx, this, ValidationScope, ValidationScreen);
    internal ValidationClauseScope ValidationScope => field ??= new ValidationClauseScope(Ctx, this);
    internal ValidationClauseScreen ValidationScreen => field ??= new ValidationClauseScreen(Ctx, this, ValidationScope);

    internal MessagingBinder Messaging => field ??= new MessagingBinder(Ctx, this);

    internal CommunicationBinder Communication => field ??= new CommunicationBinder(Ctx, this);

    internal PtrBinder Ptr => field ??= new PtrBinder(Ctx, this);

    /// <summary>The one binder of the §2023:8.4.3.11, §2023:8.4.3.12 and §2023:8.4.3.13 address-identifier formats, asked by
    /// every surface that takes one (SET, CALL, INVOKE, a relation, EVALUATE, a function argument).</summary>
    internal AddressIdentifierBinder AddressId => field ??= new AddressIdentifierBinder(Ctx, this);

    /// <summary>The one binding of an identifier in a sending position, whatever format it is written in.</summary>
    internal SendingIdentifierBinder SendingId => field ??= new SendingIdentifierBinder(Ctx, this);

    /// <summary>The one §2023:14.9.39.3 restriction verdict of a pointer store, asked by the SET pointer formats and by
    /// INITIALIZE … REPLACING's implicit SET.</summary>
    internal PointerStoreScreen PointerStore => field ??= new PointerStoreScreen(Ctx, this);

    internal KeyedIoBinder KeyedIo => field ??= new KeyedIoBinder(Ctx, this, FileLock);

    internal SequentialIoBinder SeqIo => field ??= new SequentialIoBinder(Ctx, this, KeyedIo, FileLock);

    internal AcceptDisplayBinder Accept => field ??= new AcceptDisplayBinder(Ctx, this);

    internal SortBinder Sort => field ??= new SortBinder(Ctx, this);

    internal MergeBinder Merge => field ??= new MergeBinder(Ctx, this);

    internal CallBinder Call => field ??= new CallBinder(Ctx, this, CallTargets);

    internal CallTargetResolver CallTargets => field ??= new CallTargetResolver(Ctx, this);

    internal CancelBinder Cancel => field ??= new CancelBinder(Ctx, this, CallTargets);

    internal GobackBinder Goback => field ??= new GobackBinder(Ctx, this);

    internal UdfBinder Udf => field ??= new UdfBinder(Ctx, this);

    /// <summary>The operand-evaluation window every binder marks and drains.</summary>
    internal OperandEvaluationWindow Window => field ??= new OperandEvaluationWindow(Ctx, this);

    /// <summary>The one argument half of ISO §2023:14.8.2: shared by the Format-2 CALL and the function-identifier,
    /// and the activation operand screens CALL and INVOKE state in the same words (the storage
    /// section rule and the bit-alignment proof).</summary>
    internal ParameterConformance Params => field ??= new ParameterConformance(Ctx, this);

    internal IntrinsicBinder Intrinsic => field ??= new IntrinsicBinder(Ctx, this);

    internal ControlFlowBinder ControlFlow => field ??= new ControlFlowBinder(Ctx, this);

    /// <summary>The PERFORM statement (its three formats, the control phrase, the VARYING phrase).</summary>
    internal PerformBinder Perform => field ??= new PerformBinder(Ctx, this);

    /// <summary>The termination status of STOP RUN and GOBACK, asked by both statements' binders.</summary>
    internal TerminationStatusBinder TerminationStatus => field ??= new TerminationStatusBinder(Ctx, this);

    internal SetBinder Set => field ??= new SetBinder(Ctx, this);

    /// <summary>The binder of ACCEPT format 3, DISPLAY format 2 and SET format 6.</summary>
    internal PositionedStatementBinder Positioned => field ??= new PositionedStatementBinder(Ctx, this);
    internal ScreenStatementBinder Screen => field ??= new ScreenStatementBinder(Ctx, this);

    internal SearchBinder Search => field ??= new SearchBinder(Ctx, this);

    internal SetAlterBinder Alter => field ??= new SetAlterBinder(Ctx);

    /// <summary>The one §2023:14.9.25.4 GR1 / §2023:14.9.13.4 GR3 sending-value materializer: shared by
    /// every verb that uses one sender in more than one place.</summary>
    internal SendingValueTemp SendingValue => field ??= new SendingValueTemp(Ctx, Window);

    /// <summary>The one §2023:8.4.3.2.4 GR2 left-to-right argument order: shared by the intrinsic
    /// call and the user-defined activation.</summary>
    internal OperandOrder OperandOrder => field ??= new OperandOrder(Ctx, SendingValue, Window);

    internal ConditionBinder Cond => field ??= new ConditionBinder(Ctx, this);

    internal ArithmeticBinder Arith => field ??= new ArithmeticBinder(Ctx, this);

    internal ArithmeticExpressionBinder Expr => field ??= new ArithmeticExpressionBinder(Ctx, this);

    internal ArithmeticOperandScreen ArithmeticOperand => field ??= new ArithmeticOperandScreen(Ctx, this);

    internal LiteralOperandBinder Literal => field ??= new LiteralOperandBinder(Ctx);

    internal OperandBinder Operand => field ??= new OperandBinder(Ctx, this);

    internal ReceivingOperandBinder Receiving => field ??= new ReceivingOperandBinder(Ctx, this);

    internal ArithmeticReceiverBinder Resultant => field ??= new ArithmeticReceiverBinder(Ctx, this);

    internal EcBinder Ec => field ??= new EcBinder(Ctx);

    /// <summary>The exception-names a statement can raise and the checked wrapper every statement exits through.</summary>
    internal EcNameSetBinder EcNames => field ??= new EcNameSetBinder(Ctx);

    /// <summary>RAISE, the GOBACK / EXIT RAISING phrase and the procedure division header's RAISING phrase.</summary>
    internal RaisingBinder Raising => field ??= new RaisingBinder(Ctx, this);

    /// <summary>The exception-checking (Format 3) PERFORM.</summary>
    internal ExceptionPerformBinder ExceptionPerform => field ??= new ExceptionPerformBinder(Ctx, this);

    internal InvokeBinder Invoke => field ??= new InvokeBinder(Ctx, this);

    internal InvokeOperandRules InvokeOperand => field ??= new InvokeOperandRules(Ctx, this);

    internal MethodSearchBinder MethodSearch => field ??= new MethodSearchBinder(Ctx, this);

    internal MethodActivationBinder MethodActivation => field ??= new MethodActivationBinder(Ctx, this);

    internal InvocationArgumentVerdicts ArgumentVerdicts => field ??= new InvocationArgumentVerdicts(Ctx, this);

    internal UniversalInvokeBinder UniversalInvoke => field ??= new UniversalInvokeBinder(Ctx, this);

    internal PropertyAccessBinder PropertyAccess => field ??= new PropertyAccessBinder(Ctx, this);

    internal PredefinedObjectRules PredefinedObject => field ??= new PredefinedObjectRules(Ctx, this);

    internal SetObjectReferenceBinder SetObjectReference => field ??= new SetObjectReferenceBinder(Ctx, this);

    internal MethodReturnBinder MethodReturn => field ??= new MethodReturnBinder(Ctx, this);

    internal InlineInvocationBinder InlineInvocation => field ??= new InlineInvocationBinder(Ctx, this);

    internal InvokedMethodProbe InvokedMethods => field ??= new InvokedMethodProbe(Ctx, this);

    internal ObjectViewBinder ObjectView => field ??= new ObjectViewBinder(Ctx, this);

    internal OoIdentifierBinder OoIdentifier => field ??= new OoIdentifierBinder(Ctx, this);

    internal PropertyObjectBinder PropertyObject => field ??= new PropertyObjectBinder(Ctx, this);

    internal CorrespondingBinder Corr => field ??= new CorrespondingBinder(Ctx, this);

    internal InitializeBinder Init => field ??= new InitializeBinder(Ctx, this);

    /// <summary>The bound PD-header signature of the program an AS NESTED call in this unit names (§2023:14.9.4.3 SR15: directly contained in
    /// the caller, or a visible COMMON program), or null when none may be named so (<c>ProgramNameVisibility.NestedCallable</c>), asked after every
    /// unit's DATA has bound (as the symbol table's prototypes are), so GR9's the-formal-decides mode derivation is a bind-time lookup. The name is the callee's externalized
    /// program-name (<see cref="ExternalizedProgramName"/>), which a CALL's literal-1 names.</summary>
    internal Func<ExternalizedProgramName, CalleeSignature?>? NestedCallable { get; init; }

    /// <summary>The program of the compilation group a CALL or CANCEL literal-1 of this source element reaches by an externalized name, or
    /// null when the name is of a program compiled elsewhere: the run-time resolver's four scope arms asked at bind time
    /// (<c>ProgramNameVisibility.ReachedFrom</c>). A CALL that writes a literal beside a program-prototype-name asks it whether the
    /// literal reaches the prototype's program, and the cross-reference's CALL graph reads it.
    /// Set by every maker of a statement binder that binds a procedure division, a class body's included.</summary>
    internal Func<ExternalizedProgramName, BoundUnit?>? ProgramReached { get; init; }

    /// <summary>The bound procedure division header of the program <see cref="ProgramReached"/> answers, or null when it answers none.</summary>
    internal Func<ExternalizedProgramName, CalleeSignature?>? SignatureReached { get; init; }

    /// <summary>The unit's RECURSIVE attribute: explicit, or inherited per §2023:11.10.4 GR4 (§2023:14.9.7.3 SR1 bans COMMIT/ROLLBACK in a recursive source element). Set by CompilationGroupBinder.</summary>
    internal bool UnitRecursive { get; init; }

    /// <summary>True when the unit being bound is a nested (contained) program: set from <c>BoundUnit.Parent</c>
    /// at binder construction. Gates FUNCTION MODULE-NAME NESTED (§2023:15.65.3 argument rule 1, NESTED shall be
    /// specified only within a contained program).</summary>
    internal bool InNestedProgram { get; init; }

    /// <summary>The group's pass-1 class symbol table: set by the run-unit emitter before
    /// binding so INVOKE resolves classes/methods defined anywhere in the group. Null ⇔ empty group.</summary>
    internal OoClassTable? OoClasses { get; init; }

    /// <summary>The class whose method bodies this binder is binding (per-binder-instance configuration, set
    /// once at construction by <c>Oo/OoDriver</c>; null in a program unit), the
    /// SELF/SUPER resolution root (§2023:8.4.3.8: SELF resolves on the current
    /// class's chain, SUPER starts at its BASE).</summary>
    internal OoClassSymbol? OoCurrentClass { get; init; }

    /// <summary>True when this binder binds the FACTORY roster (§2023:11.4; per-binder-instance
    /// configuration): SELF/SUPER resolve over the FACTORY interface
    /// (§2023:14.9.23.3 SR4f/h) and SELF|SUPER "NEW" binds the ACTIVE-CLASS creation form (§2023:16.2.1).</summary>
    internal bool OoInFactory { get; init; }

    /// <summary>True while binding a statement inside a METHOD body: the context switch (GOBACK → method
    /// return; RAISE SELF / INVOKE SELF|SUPER placement, §2023:8.4.3.8; the CALL … AS NESTED context, §2023:14.9.4.3 SR13).
    /// <para>A named reading of the one bind-position probe, not a second derivation: it is
    /// exactly <c>ctx.Enclosing.SourceElement is MethodDefinition</c>. A rule that asks which source element this is
    /// (the §2023:14.9.14.3 SR7 arm asks "is this a program procedure division?") must read
    /// <see cref="BinderContext.SourceElement"/>: a method/not-method bit would admit the other three §2023:14.2.2 SR10
    /// elements.</para></summary>
    internal bool InMethod => Ctx.SourceElement is SourceElementKind.MethodDefinition;
}
