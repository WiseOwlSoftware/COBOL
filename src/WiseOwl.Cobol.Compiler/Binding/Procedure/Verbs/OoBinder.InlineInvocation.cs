// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Frontend.Expressions;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Parsing;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>
/// ⛔ <b>ONE INVOCATION ARGUMENT, DECOUPLED FROM THE SYNTAX THAT WROTE IT.</b> ISO §2023:14.9.23.2's USING phrase
/// and §2023:8.4.3.4.2's parenthesised list are two spellings of one operand: §2023:8.4.3.4.4 GR1 makes the inline
/// form's arguments "the operands specified within parentheses" of the equivalent
/// <c>INVOKE … USING arguments</c>, so both must reach the same §2023:14.8 conformance rule with the same
/// effective passing mode. This record is what lets <c>OoBindInvocationArg</c> be ONE body with two thin
/// front-ends instead of two copies of §2023:14.8.2.3.2/§2023:14.8.2.3.3 (feedback_one_rule_one_place).
/// </summary>
/// <param name="ByValueWritten">The BY VALUE phrase was written (INVOKE only — §2023:14.9.23.2).</param>
/// <param name="ByReferenceWritten">The BY REFERENCE phrase was written (INVOKE only).</param>
/// <param name="ByContentWritten">The BY CONTENT phrase was written (INVOKE only).</param>
/// <param name="Omitted">The OMITTED operand (§2023:8.4.3.4.2's brace; §2023:14.9.23.2's BY REFERENCE branch).</param>
/// <param name="Expression">The operand is an EXPRESSION rather than an identifier or a literal — it has no
/// storage, so §2023:14.9.23.3 SR9 cannot make it BY REFERENCE. True only for the inline form's bare arguments,
/// where no passing phrase exists to say so; an INVOKE spells the mode itself.</param>
/// <param name="Address">The operand is an ADDRESS-IDENTIFIER (§2023:8.4.3.1.2 identifier Format 9) — §2023:14.9.23.3 SR9
/// names it for identifier-3 and SR19 makes it a SENDING operand.</param>
/// <param name="Self">The operand is the predefined object reference SELF (§2023:8.4.3.8) — identifier-5
/// of the INVOKE statement, identifier-2 of the inline form — never a receiving operand.</param>
internal readonly record struct InvocationArg(
    bool ByValueWritten,
    bool ByReferenceWritten,
    bool ByContentWritten,
    bool Omitted,
    bool Expression,
    Core.BooleanExpressionContext? Bool,
    Core.ArithmeticExpressionContext? Arith,
    Core.LiteralContext? Literal,
    Core.DataReferenceContext? Ref,
    Core.AddressIdentifierContext? Address = null,
    bool Self = false)
{
    /// <summary>The operand after §2023:14.9.23.4 GR4's reduction, which every reader of the argument asks (the typed and the universal
    /// binder, the storage-claim scan).</summary>
    public ActivationArguments.ArgumentOperand Reduced => ActivationArguments.Reduce(Literal, Ref, Bool, Arith);

    /// <summary>The INVOKE statement's <c>invokeArgument</c> reading (§2023:14.9.23.2). A KEYWORD-LESS expression
    /// has no BY phrase to say it is BY CONTENT, so — like the inline form's bare argument —
    /// it is marked <c>Expression</c>: §2023:14.9.23.3 SR9 cannot make it BY REFERENCE and §2023:14.9.23.4 GR6a 2 implies
    /// BY CONTENT. Written with a phrase, the phrase says so and <c>Expression</c> stays false.
    /// <para>⛔ EACH ARGUMENT IS READ ALONE: AN INVOKE BY PHRASE IS NOT TRANSITIVE (adjudicated not a defect).
    /// The printed §2023:14.9.23.2 figure puts the ellipsis outside the BY REFERENCE / BY CONTENT / BY VALUE brace with no
    /// inner one, so each repetition is <c>[BY phrase] operand</c>, and an argument written without a phrase takes its
    /// mode from its formal (§2023:14.9.23.3 SR14, §2023:14.9.23.4 GR6): in <c>USING BY CONTENT G N</c>, N goes BY
    /// REFERENCE to a BY REFERENCE formal. CALL's carry-over, §2023:14.9.4.4 GR5, is a Format 1 rule with no INVOKE twin
    /// (CallArgumentModes.CarriedAfter), so never thread a carried mode through this reader.</para></summary>
    public static InvocationArg OfInvokeArgument(Core.InvokeArgumentContext a)
    {
        bool keywordLess = a.VALUE() is null && a.REFERENCE() is null && a.CONTENT() is null;
        // BY CONTENT and the keyword-less arms write the ONE `expressionArgument` brace; BY VALUE and BY
        // REFERENCE write their own operands on this node. The alternatives are exclusive, so each shape is read from
        // whichever holds it.
        var operand = a.expressionArgument();
        var arith = a.arithmeticExpression() ?? operand?.arithmeticExpression();
        var literal = a.literal() ?? operand?.literal();
        var address = a.addressIdentifier() ?? operand?.addressIdentifier();
        // ⛔ A KEYWORD-LESS IDENTIFIER ARRIVES INSIDE AN EXPRESSION NODE (decision R59): the grammar has no
        // bare `dataReference` arm, so that `USING N + 1` is one expression — the sole-identifier reduction (ISO
        // §2023:14.9.4.4 GR8's INVOKE twin) happens HERE, once, for every consumer of the argument (the typed path and the
        // universal path alike), and it is what `Ref` has always meant.
        // A BY REFERENCE receivingIdentifier that is no data reference never gets here: OoBindInvoke refuses it first.
        var reference = a.receivingIdentifier()?.dataReference() ?? (keywordLess ? SoleOperand.DataRef(arith) : null);
        // SELF is identifier-5 under BY CONTENT, BY VALUE or no phrase, and it arrives as the sole
        // primary of the expression arm (the identifier tier) — recovered here, once, like `Ref`.
        bool self = IsSoleSelf(arith);
        return new(
            a.VALUE() is not null, a.REFERENCE() is not null, a.CONTENT() is not null, Omitted: a.OMITTED() is not null,
            Expression: keywordLess && reference is null && literal is null && a.OMITTED() is null
                && address is null && !self,
            operand?.booleanExpression(), arith, literal, reference, address, self);
    }

    /// <summary>The argument is SELF and nothing else (§2023:8.4.3.8). SUPER is not: §2023:8.4.3.8.3 SR3 refuses it as an
    /// argument, and that refusal is the OO identifier door's (<c>OoBinder.OoBindOoIdentifier</c>).</summary>
    private static bool IsSoleSelf(Core.ArithmeticExpressionContext? arith) =>
        SoleOperand.PredefinedObject(arith)?.SELF() is not null;

    /// <summary>The inline form's <c>argument</c> reading (§2023:8.4.3.4.2). No passing phrase exists in that
    /// general format, so the mode is §2023:14.9.23.4 GR6's default — exactly what a bare INVOKE argument takes, and the
    /// argument is read exactly as <see cref="OfInvokeArgument"/> reads a keyword-less one: the sole-identifier reduction
    /// sets <c>Ref</c> HERE, so every consumer of the argument (the deferred expansion path's resolution of each identifier
    /// argument among them) sees identifier-2 in one place (kb/Work PB6379). <c>Expression</c> is set only for what has
    /// no storage: neither an identifier, a literal, an address-identifier, SELF nor OMITTED.</summary>
    public static InvocationArg OfInlineArgument(Core.ArgumentContext a)
    {
        var operand = a.expressionArgument();   // the ONE operand brace INVOKE's BY CONTENT shares
        var arith = operand?.arithmeticExpression();
        var reference = SoleOperand.DataRef(arith);
        bool self = IsSoleSelf(arith);
        return new(
            ByValueWritten: false, ByReferenceWritten: false, ByContentWritten: false,
            Omitted: a.OMITTED() is not null,
            Expression: reference is null && operand?.literal() is null && a.OMITTED() is null
                && operand?.addressIdentifier() is null && !self,
            operand?.booleanExpression(), arith, operand?.literal(), reference,
            operand?.addressIdentifier(), self);
    }
}

/// <summary>
/// ⛔ <b>AN INVOCATION SITE</b> — everything the §2023:14.9.23 binder reads off a statement, abstracted so the
/// §2023:8.4.3.4 INLINE form reaches the SAME receiver resolution, the SAME roster selection and the SAME §2023:14.8
/// conformance. §2023:8.4.3.4.4 GR1 does not merely resemble INVOKE, it DEFINES the inline form as one of four
/// INVOKE statements, and §2023:8.4.3.4.3 SR3 requires that statement to be valid under §2023:14.9.23's own syntax
/// rules — so a second activation path would be a second answer to one rule.
/// </summary>
internal sealed class InvocationSite
{
    /// <summary>The argument operands in written order.</summary>
    public required IReadOnlyList<InvocationArg> Args { get; init; }

    /// <summary>Whether an argument PHRASE was written at all (INVOKE's USING, or the inline form's
    /// parenthesised list). Distinct from an empty <see cref="Args"/>: the standard class BASE's methods (ISO §2023:16.2
    /// — no USING phrase in either header) reject the phrase, not merely a non-empty one.</summary>
    public required bool ArgsWritten { get; init; }

    /// <summary>INVOKE's written RETURNING identifier; null for the inline form.</summary>
    public Core.DataReferenceContext? ReturningRef { get; init; }

    /// <summary>The inline form: "a returning item is implicitly specified in the activating element when a
    /// function or inline method invocation is referenced" (ISO §2023:14.8.3.1), so the activation delivers into
    /// §2023:8.4.3.4.4 GR1c temporary rather than into a written identifier.</summary>
    public bool ReturningImplicit { get; init; }

    /// <summary>How the site names itself in a diagnostic — <c>INVOKE</c> or
    /// <c>the inline method invocation of</c>.</summary>
    public required string Verb { get; init; }

    /// <summary>The inline form as the source writes it, through this site's segment; empty for INVOKE, whose result goes to a written
    /// identifier.</summary>
    public string Written { get; init; } = "";

    /// <summary>Set by the resolved-invocation tail when <see cref="ReturningImplicit"/> holds: the
    /// §2023:8.4.3.4.4 GR1 b)/c) temporary the activation delivers into, which the inline expression then reads.
    /// </summary>
    public Place? ImplicitReturningPlace { get; set; }

    /// <summary>The INVOKE statement's own reading of the site (§2023:14.9.23.2).</summary>
    public static InvocationSite OfInvokeStatement(Core.InvokeStatementContext inv)
    {
        var raw = inv.invokeUsing()?.invokeArgument() ?? [];
        var args = new InvocationArg[raw.Length];
        for (int i = 0; i < raw.Length; i++) args[i] = InvocationArg.OfInvokeArgument(raw[i]);
        return new InvocationSite
        {
            Args = args,
            ArgsWritten = inv.invokeUsing() is not null,
            ReturningRef = inv.invokeReturning()?.receivingIdentifier().dataReference(),
            Verb = "INVOKE",
        };
    }

    /// <summary>One <c>:: literal-1 [ ( arguments ) ]</c> segment of an inline method invocation
    /// (§2023:8.4.3.4.2); <paramref name="written"/> is the invocation through it.</summary>
    public static InvocationSite OfInlineSegment(Core.InlineInvocationSegmentContext seg, string written)
    {
        var raw = seg.argumentList()?.argument() ?? [];
        var args = new InvocationArg[raw.Length];
        for (int i = 0; i < raw.Length; i++) args[i] = InvocationArg.OfInlineArgument(raw[i]);
        return new InvocationSite
        {
            Args = args,
            // GROUPING-PAREN-ONLY: this '(' can never be the FNARG_LPAREN twin, and that is a property of the
            // lexer rather than an assumption. `OnDefaultLParen` retypes a '(' to FNARG_LPAREN only when
            // `PreviousIsFunctionName()` holds — the token two back is `FUNCTION` (ISO §2023:8.4.3.2.3 SR6). Here
            // the two tokens before the paren are always `COLONCOLON literal-1` (the §2023:8.4.3.4.2 general format
            // admits nothing else between the operator and the argument list — a constant-name spelling literal-1
            // is one word token too), so the predicate is
            // structurally false and only the plain token can appear. Handling FNARG_LPAREN as well would be a
            // second reading of SR6 at a site SR6 does not reach.
            ArgsWritten = seg.LPAREN() is not null,
            ReturningImplicit = true,
            Verb = "the inline method invocation of",
            Written = written,
        };
    }
}

/// <summary>
/// ⛔ <b>THE §2023:8.4.3.1.2 FORMAT 4 IDENTIFIER</b> — <c>{object-class-name-1 | identifier-1} ::
/// literal-1 [ ( arguments ) ]</c>, §2023:8.4.3.4.
///
/// <para><b>What it binds to, and why nothing new was invented.</b> §2023:8.4.3.4.4 GR1 writes the semantics out as
/// an INVOKE statement — "An inline method invocation references a temporary data item with the same class,
/// category, and content as the temp-identifier that would be returned from the execution of the applicable
/// form of INVOKE statement" — so this binder does exactly two things the INVOKE binder does not: it
/// SYNTHESIZES GR1 c)'s temporary from the method's own RETURNING item (GR1 b): "temp-identifier has the same
/// description, class, and category as the RETURNING parameter in the specification of the method identified
/// by literal-1"), and it registers the activation as a statement-scoped PRE-OP. Receiver resolution, roster
/// selection, arity, §2023:14.8 argument conformance and the emitted <c>BoundInvoke</c> are the INVOKE binder's,
/// reached through <c>OoBindByReceiver</c> / <c>OoBindResolvedInvoke</c>.</para>
///
/// <para><b>The hoist is the EXISTING one</b> — <c>ProcedureBindState.PendingPreOps</c>, drained by
/// <c>OperandEvaluationWindow.Hoist</c> at the <c>StatementBinder.BindStatement</c> chokepoint and attached
/// per-evaluation by <c>OperandEvaluationWindow.AttachPerEvaluation</c> inside a conditionally-evaluated condition window. That
/// list is documented as the ONE statement-scoped pre-op list precisely so a third client registers rather
/// than grows a fourth ordering rule, and its two existing clients (a user-function activation, a
/// function-bearing subscript's §2023:15.4 temp store) share this one's hoist rules exactly: §2023:8.4.3.4.3 SR1
/// ("Inline method invocation shall not be specified as a receiving operand") is the same non-receiving
/// property §2023:8.4.3.2.3 SR1 gives a function-identifier, so there is no store polarity to classify and there
/// are no post-ops. Registration order gives §2023:8.4.3.1.4 GR1's left-to-right component order for free: a
/// nested invocation registers while its consumer's arguments bind.</para>
///
/// <para><b>Where SR1 is enforced.</b> Format 4 was added to exactly the operand rules that already admit
/// <c>functionCall</c> (§2023:8.4.3.1.2 Format 1), whose exclusion §2023:8.4.3.2.3 SR1 words identically, and no purely
/// RECEIVING rule admits either — <c>InlineMethodInvocationOperandDriftTests</c> keeps that true of the .g4. But
/// four of those rules are MIXED-ROLE: the arithmetic TO / FROM / BY / INTO operand is a receiver in Format 1 and
/// a sender in Format 2, so there the rule is a BIND-time check — the ONE
/// <c>ArithmeticOperandRole</c> classification every arithmetic verb's Format-1 screen asks (pinned by <c>ArithmeticOperandRoleDriftTests</c>). This binder still never has to re-derive it.</para>
/// </summary>
internal sealed partial class OoBinder
{
    /// <summary>Bind one inline method invocation and return the expression that READS its result — a
    /// <see cref="BoundNumRef"/> over the §2023:8.4.3.4.4 GR1c temporary, the same carrier a user-defined
    /// function's result takes, so every general-operand chokepoint
    /// (<c>IntrinsicBinder.OperandOf</c> → <see cref="BoundFieldOperand"/>) already serves it.</summary>
    public BoundExpr OoBindInlineInvocation(Core.InlineMethodInvocationContext imi)
    {
        // The INTRODUCTION gate fires on RECOGNITION in the VersionConformancePass parse arm
        // (VisitInlineMethodInvocation → Check(InlineMethodInvocation2002)), never here: a below-2002 inline
        // invocation is an edition violation independent of whether its method resolves.
        var beforeInvocation = host.Window.Mark;
        var target = imi.objectReferenceAtom();
        // The plain term; null for an object-view receiver (§2023:8.4.3.1.4 GR1c applies the view first), which is bound
        // below as a computed receiver — its SR2 screens are the view's own (§2023:8.4.3.5.3), asked of its description.
        var term = target.objectReferenceTerm();

        // §2023:8.4.3.4.3 SR2, screened BEFORE resolution because both rejected shapes are RECEIVER shapes and the
        // general format admits them syntactically (the P3 superset parse: `objectReferenceAtom` is INVOKE's own
        // receiver rule — see CobolOO.g4).
        if (term?.predefinedNull() is not null)
        {
            ctx.Edition.Error(DiagnosticCatalog.InlineInvocationReceiver,
                "an inline method invocation's identifier-1 shall be of class object; the predefined object "
                + $"reference NULL shall not be specified ({InlineReceiverRule})");
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "inline method invocation through NULL");
        }
        // The universal half asks the diagnostic-free PROBE's item, never a committing resolution: identifier-1 is
        // resolved ONCE, by the receiver dispatch below, so a function-bearing subscript registers one pre-op and
        // is evaluated once (§2023:14.6.4; probe to discriminate, resolve to commit).
        if (term?.dataReference() is { } dr0 && ctx.Refs.Probe(dr0) is { } probed
            && RefuseUniversalInlineReceiver(probed.Item, WrittenSource.Of(dr0)) is { } refusedFirst)
            return refusedFirst;

        // §2023:8.4.3.1.3 SR1 recursion: each segment invokes on the temporary the previous one produced. A
        // function-identifier identifier-1 (`FUNCTION FOBJ (1) :: "M"`) is bound once, here, and its
        // temporary is the first segment's receiver exactly as a chained segment's is — so SR2's universal half below
        // asks it too, and it never reaches the receiver dispatch a second time.
        Place? chained = null;
        if (OoBindComputedAtom(target) is { } computed
            && (chained = OoObjectReferenceTemporary(computed, target, DiagnosticCatalog.InlineInvocationReceiver.Code,
                $"an inline method invocation's identifier-1 shall be of class object ({InlineReceiverRule})")) is null)
            return BoundFailure.Refused<BoundExprError>(ctx.Edition, "inline method invocation through a non-object identifier-1");
        // The receiver AS WRITTEN (spaces kept), which every diagnostic about a chained receiver names — never the
        // compiler's temporary.
        string written = WrittenSource.Of(target);
        foreach (var seg in imi.inlineInvocationSegment())
        {
            // §2023:8.4.3.4.3 SR2 binds EVERY segment's identifier-1, not only the written first one: identifier is
            // defined recursively (§2023:8.4.3.1.3 SR1), so `A1 :: "UNIV"` IS identifier-1 of `… :: "GETNAME"`, and a
            // universal temp there is the same excluded receiver: the universal
            // dynamic path never sets an implicit returning place and would end in COBOL2362.
            if (chained is { } recv && RefuseUniversalInlineReceiver(recv.Item, written) is { } refusedChained)
                return refusedChained;
            string receiverText = written;
            written += " " + WrittenSource.Of(seg);
            // literal-1 as written, or spelled by a constant-name (§2023:13.10.3 SR2) — a word that names no
            // literal-alias is no literal at all, and takes the same refusal.
            string? segmentMethod = seg.cobolWord() is { } methodWord
                ? host.Expr.LiteralAliasOf(methodWord) is { } alias ? OoMethodNameOf(alias) : null
                : OoMethodNameOf(seg.literal());
            if (segmentMethod is not { Length: > 0 } methodName)
            {
                ctx.Edition.Error(DiagnosticCatalog.InlineInvocationReceiver,
                    $"the inline method invocation '{WrittenSource.Of(seg)}': literal-1 (the method name) shall be a "
                    + "non-zero-length literal of class alphanumeric or national, or a constant-name that stands for "
                    + $"one ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:8.4.2.4.1", "§2023:8.4.3.4.2", y2014: "§2014:8.4.2.4.1")}; "
                    + $"{ctx.Edition.Edition.CiteFrom2002("§2002:8.4.2.4.2 SR3", "§2023:8.4.3.4.3 SR3", y2014: "§2014:8.4.2.4.2 SR3")} → "
                    + $"{ctx.Edition.Edition.CiteFrom2002("§2002:14.8.22.2 SR2", "§2023:14.9.23.3 SR2", y2014: "§2014:14.9.22.2 SR2")}; "
                    + $"{ctx.Edition.Edition.CiteFrom2002("§2002:13.9.2 SR2", "§2023:13.10.3 SR2", y2014: "§2014:13.10.2 SR2")})");
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, "inline method invocation method name");
            }
            ctx.Refs.Subscripts.ReadList(seg.argumentList);   // a '(' no table owns begins the next argument
            var site = InvocationSite.OfInlineSegment(seg, written);
            var activation = chained is { } prev
                ? OoBindInstanceInvoke(site, prev, methodName, receiverText)
                : OoBindByReceiver(site, term!, methodName);
            // Through a parameter-name: the method, and so the description of the temporary it returns,
            // is each expansion's; the statement is the expansion's too (the funnel keeps BoundDeferredToExpansion).
            if (activation is BoundDeferredToExpansion deferred)
                return BoundFailure.Carry<BoundExprError>(deferred.Construct, unbuilt: false);
            if (site.ImplicitReturningPlace is not { } result)
                // Every failure path already reported (the receiver, roster, arity and conformance
                // diagnostics are the INVOKE binder's own, re-worded by InvocationSite.Verb).
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, $"inline method invocation of \"{methodName}\"");
            // A property that is this invocation's identifier-1 or an argument has its value before the method runs (§2023:8.4.3.1.4 GR1d
            // before GR1e); wherever the statement places the invocation, the GET stands ahead of it.
            host.Window.PlacePropertyGetsAtArgument(beforeInvocation);
            host.Window.MarkArgumentSteps(beforeInvocation.PreOps);   // §2023:14.9.23.4 GR7a; a chained segment is evaluated on what the one before it returned
            ctx.Data.Procedure.PendingPreOps.Add(activation);
            chained = result;
        }
        if (chained is not { } place) return BoundFailure.Refused<BoundExprError>(ctx.Edition, "inline method invocation");

        // §2023:8.4.3.1.4 GR1g: a reference modifier applies to the identifier on the left — and the identifier
        // on the left of the tail IS the invocation, whose value is the temporary. The ONE ref-mod reading
        // (ReferenceResolver) is asked for it, so §2023:8.4.3.3.3's rules screen the temp exactly as they screen
        // any other data item.
        if (imi.refModPart() is { Length: > 0 } refMods)
        {
            if (ctx.Refs.RefMods.RefModOf(place, refMods, imi, imi.GetText()) is not { } modified)
                return BoundFailure.Refused<BoundExprError>(ctx.Edition, "reference-modified inline method invocation");
            place = modified;
        }
        ctx.Data.State.ResolvedOperands.RecordResult(imi, place.Item);
        return new BoundNumRef(place);
    }

    // ── THE DIAGNOSTIC-FREE PROBE OF THE METHODS AN INVOCATION ACTIVATES ─────────────────────

    /// <summary>⛔ THE METHODS AN INLINE METHOD INVOCATION ACTIVATES, SELECTED WITHOUT BINDING OR REPORTING ANYTHING, so a
    /// statement-level question may ask it (<c>StatementBinder.NamesGatedMessageTag</c>) as
    /// <see cref="IntrinsicBinder.SignatureOf(Core.FunctionCallContext)"/> answers it for a function. One method per segment,
    /// in order: each segment's identifier-1 is the previous segment's temporary (§2023:8.4.3.1.3 SR1), whose description is
    /// the RETURNING item of the method that segment invoked (§2023:8.4.3.4.4 GR1b), and the first segment's is the written
    /// receiver's (<see cref="ProbedRoster(Core.ObjectReferenceAtomContext)"/>). The list stops at the first segment whose
    /// roster or method the probe cannot select — a universal receiver (dynamic, and SR2's refusal inline), a description
    /// through a parameter-name (each expansion's), a method name that is no literal, a method the roster lacks — and the
    /// binder's own refusals speak when the invocation is bound.</summary>
    internal IReadOnlyList<OoMethodSymbol> InvokedMethodsOf(Core.InlineMethodInvocationContext imi)
    {
        var methods = new List<OoMethodSymbol>();
        var roster = ProbedRoster(imi.objectReferenceAtom());
        foreach (var seg in imi.inlineInvocationSegment())
        {
            if (roster is not { } r
                || ProbedMethodName(seg.cobolWord() is { } word ? host.Expr.LiteralAliasOf(word) : null, seg.literal()) is not { } name
                || r.Find(new ExternalizedMethodName(name)) is not { } method)
                break;
            methods.Add(method);
            roster = method.Binding?.Returning is { } returned ? ProbedRoster(returned) : null;
        }
        return methods;
    }

    /// <summary>The method an INVOKE statement activates, selected as <see cref="InvokedMethodsOf"/> selects an inline
    /// segment's — the same receiver, the same roster, the same externalized name (§2023:8.4.3.4.4 GR1 defines the inline form
    /// as this statement) — or null where the probe cannot select it, identifier-2 included (SR7: a universal receiver's
    /// method is chosen at run time).</summary>
    internal OoMethodSymbol? InvokedMethodOf(Core.InvokeStatementContext inv)
    {
        var target = inv.invokeTarget().objectReference();
        var roster = target.inlineMethodInvocation() is { } chain ? ProbedResultRoster(chain) : ProbedRoster(target.objectReferenceAtom()!);
        var written = inv.invokeMethodName();
        return roster is { } r
               && ProbedMethodName(written.sendingIdentifier()?.dataReference() is { } word ? host.Expr.LiteralAliasOf(word) : null, written.literal()) is { } name
            ? r.Find(new ExternalizedMethodName(name))
            : null;
    }

    /// <summary>The roster an inline invocation's RESULT selects when it is itself a receiver (<c>INVOKE A :: "M" "N"</c>):
    /// its last method's RETURNING item's (§2023:8.4.3.4.4 GR1b), only when every segment was selected.</summary>
    private MethodRoster? ProbedResultRoster(Core.InlineMethodInvocationContext imi) =>
        InvocationResultOf(imi) is { } returned ? ProbedRoster(returned) : null;

    /// <summary>The RETURNING item of the method an inline invocation's last segment activates, which describes its value
    /// (§2023:8.4.3.4.4 GR1b), or null when the probe cannot select every segment's method (<see cref="InvokedMethodsOf"/>).</summary>
    internal DataItem? InvocationResultOf(Core.InlineMethodInvocationContext imi) =>
        InvokedMethodsOf(imi) is var methods && methods.Count == imi.inlineInvocationSegment().Length
            ? methods[^1].Binding?.Returning
            : null;

    /// <summary>The roster a written receiver selects, read without binding it, in <see cref="OoBindByReceiver"/>'s order:
    /// an object-view's last AS phrase (<see cref="ViewRoster"/>); SELF, SUPER and <c>object-class-name-1 OF SUPER</c> through
    /// the ONE search root (<see cref="OoPredefinedSearchRoot"/>, not reporting) over the containing method's factory or
    /// instance interface (§2023:14.9.23.3 SR4 f)–i)); a function-identifier's RETURNING item (§2023:8.4.3.2.4 GR1); a data
    /// item's description; and a class-name, whose factory interface it invokes (§2023:14.9.23.4 GR2). Null for NULL and for
    /// a receiver no roster answers.</summary>
    private MethodRoster? ProbedRoster(Core.ObjectReferenceAtomContext atom)
    {
        if (atom.objectView() is { } view) return ViewRoster(view);
        var term = atom.objectReferenceTerm();
        if (term?.selfAndSuper() is { } predefined)
            return ProbedPredefinedRoster(predefined.SUPER() is not null, predefined.Start, qualifier: null);
        if (term?.functionCall() is { } call)
            return host.Intrinsic.SignatureOf(call)?.Returning is { } returned ? ProbedRoster(returned) : null;
        if (term?.dataReference() is not { } dref) return null;
        if (ctx.Refs.ObjectProperties.QualifiedSuperClass(dref) is { } qualifier)
            return ProbedPredefinedRoster(isSuper: true, dref.dataReferenceSuffix()[0].propertyObject().SUPER().Symbol, qualifier);
        if (ctx.Refs.Probe(dref) is { } probed) return ProbedRoster(probed.Item);
        return host.OoClasses?.Names.Lookup(dref, dref, Compiler.Oo.OoNameWant.Class).Class
            is { } cls ? MethodRoster.Of(cls, factory: true) : null;
    }

    /// <summary>The roster SELF or [object-class-name-1 OF] SUPER selects, or null wherever <see cref="OoPredefinedSearchRoot"/>
    /// would refuse or defer.</summary>
    private MethodRoster? ProbedPredefinedRoster(bool isSuper, Antlr4.Runtime.IToken word, Core.CobolWordContext? qualifier) =>
        OoPredefinedSearchRoot(isSuper, word, qualifier, "", report: false) is { SearchRoot: { } root }
            ? MethodRoster.Of(root, host.OoInFactory)
            : null;

    /// <summary>The roster an object reference described as <paramref name="item"/> selects (§2023:14.9.23.3 SR4 a)–e)):
    /// an interface's prototype closure, or a class's (or ACTIVE-CLASS's) factory or instance interface by its FACTORY phrase.
    /// Null for a universal reference, one described through a parameter-name, and any item that is no object reference.</summary>
    private MethodRoster? ProbedRoster(DataItem item)
    {
        if (item.Pic is not { Category: PicCategory.ObjectReference, ObjectRef: { IsUniversal: false, Formal: false, Name: { } name } described })
            return null;
        // Re-looks-up a name the data description entry already scope-checked (COBOL0813), as OoBindInstanceInvoke does.
        return described.Kind is ObjectRefKind.Interface
            ? host.OoClasses?.Names.InterfaceOf(described) is { } iface ? MethodRoster.Of(host.OoClasses.Names.AllPrototypes(iface)) : null
            : host.OoClasses?.Names.ClassOf(described) is { } cls ? MethodRoster.Of(cls, described.Factory) : null;
    }

    /// <summary>The roster an object-view selects: its LAST AS phrase's description, because each phrase views the identifier
    /// on its left (§2023:8.4.3.1.4 GR1c) and the reference "is treated at compile-time as though it had the description
    /// specified by the AS phrase" (§2023:8.4.3.5.4 GR1). Null for AS UNIVERSAL and for a name no roster answers. Diagnostic-free:
    /// the invocation probe and the property-object probe (<see cref="OoBindPropertyObject"/>) both read it.</summary>
    internal MethodRoster? ViewRoster(Core.ObjectViewContext view) =>
        ViewTarget(view) is not { } target ? null
        : target.Interface is { } iface ? MethodRoster.Of(host.OoClasses!.Names.AllPrototypes(iface))
        : MethodRoster.Of(target.Class!, target.Factory);

    /// <summary>The class (with its FACTORY phrase) or interface an object-view's LAST AS phrase names, read without a diagnostic
    /// (<see cref="ViewRoster"/>'s receiver, which the property-object probe reads too); null for AS UNIVERSAL and for a name
    /// nothing answers.</summary>
    internal (OoClassSymbol? Class, OoInterfaceSymbol? Interface, bool Factory)? ViewTarget(Core.ObjectViewContext view)
    {
        var last = view.objectViewPhrase()[^1];
        if (last.UNIVERSAL() is not null) return null;
        var found = host.OoClasses?.Names.Lookup(last, last.className(), Compiler.Oo.OoNameWant.Either) ?? default;
        return !found.Ok ? null
            : found.Interface is { } iface ? (null, iface, false)
            : (found.Class, null, last.FACTORY() is not null);
    }

    /// <summary>literal-1 of an invocation as the probe reads it — the written literal, or the constant-name spelling it
    /// (§2023:13.10.3 SR2) — FORMED as the binder forms it (DOC-A.1-68), or null for a word that spells no literal and for a
    /// zero-length name. A concatenation is folded by <see cref="ConcatFolder.Peek"/>, which reports nothing.</summary>
    private string? ProbedMethodName(ExpressionBinder.LiteralAlias? alias, Core.LiteralContext? literal) =>
        (alias is { } spelled ? OoMethodNameOf(spelled) : OoMethodNameOf(literal, probe: true)) is { Length: > 0 } name
            ? WiseOwl.Cobol.Runtime.ExternalizedNames.Form(name)
            : null;

    /// <summary>An inline method invocation's identifier-1 rule at the edition in force.</summary>
    private string InlineReceiverRule => ctx.Edition.Edition.CiteRuleFrom2002(
        "§2002:8.4.2.4.2 SR2", "§2023:8.4.3.4.3 SR2", y2014: "§2014:8.4.2.4.2 SR2");

    /// <summary>The universal half of §2023:8.4.3.4.3 SR2 — "Identifier-1 shall be of class object; neither the predefined
    /// object reference NULL nor a universal object reference shall be specified" — asked of ONE receiver, the
    /// written first one or a chained segment's temporary alike, so the two can never disagree.
    /// Null when the receiver is not a universal object reference; otherwise the reported refusal.</summary>
    private BoundExpr? RefuseUniversalInlineReceiver(DataItem receiver, string written)
    {
        if (receiver.Pic is not { Category: PicCategory.ObjectReference } pic
            || !(pic.ObjectRef ?? ObjectRefDescriptor.Universal).IsUniversal)
            return null;
        ctx.Edition.Error(DiagnosticCatalog.InlineInvocationReceiver,
            $"the inline method invocation through '{written}': a UNIVERSAL object reference shall "
            + $"not be specified as identifier-1 ({InlineReceiverRule}) — use an INVOKE statement, whose "
            + $"{InvokeGeneralRule("GR7c")} dynamic path carries the runtime conformance check");
        return BoundFailure.Refused<BoundExprError>(ctx.Edition, "inline method invocation through a universal object reference");
    }
}
