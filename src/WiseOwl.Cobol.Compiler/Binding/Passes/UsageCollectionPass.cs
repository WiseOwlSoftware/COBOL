// Copyright (c) 2026 Brent Rector.
// Licensed under the Apache License, Version 2.0. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;

using WiseOwl.Cobol.Compiler.Binding.Model;

namespace WiseOwl.Cobol.Compiler.Binding.Passes;

/// <summary>
/// The pass that collects the "which groups are referenced as a whole
/// character-image operand" fact (<see cref="DataBindState.WholeGroupReferenced"/>): the input to the numeric-DISPLAY-leaf
/// image promotion (§2023:14.9.25.4 MOVE GR4). It is collected here, after binding, by an explicit walk of the bound tree.
/// File record areas are added earlier, by <c>MarkFileRecordImageLeavesPass</c>.
/// <para><b>Correctness:</b> the bound tree is the correct oracle, a group has
/// a <see cref="Place"/> in the tree exactly where it is used as a whole operand (MOVE/DISPLAY/compare/ACCEPT/record
/// I-O/whole-group CORRESPONDING pair/boundary formal). Collecting every resolved
/// group would include CORRESPONDING operands and SEARCH tables that are decomposed to member/element access and are
/// never whole-image operands. So this pass deliberately produces the smaller, correct set, validated by output
/// (differential goldens and byte-exact conformance runtime tests).</para>
/// <para><b>Traversal:</b> the per-statement whole-operand extraction is the generated exhaustive
/// <see cref="IBoundStatementVisitor{T}"/>, a new statement leaf is a compile error here, never a silent
/// <c>default: break</c>, and the nested-statement recursion rides the generated
/// <see cref="BoundStatementTree.StatementChildren"/> (the one drift-proof container source), so this walk keeps no
/// hand-listed recursion of its own.</para>
/// <para>A group can only surface as a whole operand in a <see cref="Place"/> field, a <see cref="BoundFieldOperand"/>,
/// a relational/88/class <see cref="BoundCondition"/>, a whole-group <see cref="CorrespondingPair"/>, a
/// <see cref="SetPlaceTarget"/>, or an INITIALIZE store, never in a numeric <see cref="BoundExpr"/> or a
/// <see cref="BoundBoolExpr"/> (those carry only numeric/boolean leaves). FILE record areas and boundary-copied
/// formals are whole-image-filled by I-O or a CALL crossing without surfacing as a procedure Place, so they are added
/// structurally.</para>
/// </summary>
internal static class UsageCollectionPass
{
    /// <summary>The GROUP pass body (<c>BindPipeline.GroupTail</c>, Requires <c>ProcedureBound</c>,
    /// Produces <c>UsageCollected</c>): collect the whole-group set for every class forest (OBJECT + FACTORY halves,
    /// with the method USING/RETURNING formals), every interface's prototype formals, and every program unit.</summary>
    public static void Run(GroupBindContext ctx)
    {
        foreach (var cls in ctx.Classes)
        {
            Collect(ctx.Session.Binders.ObjectOf(cls).Data, [cls.Bound], OoFormalGroups(cls.Symbol.Methods));
            Collect(ctx.Session.Binders.FactoryOf(cls).Data, [cls.FactoryBound], OoFormalGroups(cls.Symbol.FactoryMethods));
            // An elementary method formal is a character channel's far end: the method twin of Collect's
            // Linkage.Formals arm. Every method formal is BY REFERENCE
            // (the METHOD-side BY VALUE phrase is refused, OoDataBinder.BindMethodData), so §2023:14.2.3 GR8's "as if the formal parameter
            // occupies the same storage area as the argument" holds for each: the characters an argument carries into
            // it, or a group MOVE leaves in it for the argument, may be ones no numeric VALUE represents.
            AddFormalChannels(ctx.Session.Binders.ObjectOf(cls).Data, cls.Symbol.Methods);
            AddFormalChannels(ctx.Session.Binders.FactoryOf(cls).Data, cls.Symbol.FactoryMethods);
        }
        // An interface's prototypes describe formals as a class's methods do, and an argument is formed for either alike.
        foreach (var (iface, data) in ctx.InterfaceData)
        {
            foreach (var group in OoFormalGroups(iface.Prototypes)) if (group.IsGroup) data.State.WholeGroupReferenced.Add(group);
            AddFormalChannels(data, iface.Prototypes);
        }
        foreach (var unit in ctx.Units) Collect(ctx.Session.Binders.Of(unit).Data, [unit.Bound]);

        static IEnumerable<DataItem> OoFormalGroups(IEnumerable<OoMethodSymbol> methods) =>
            methods.SelectMany(m => m.Binding!.Formals.Select(f => f.Item).Concat(m.Binding!.Returning is { } r ? [r] : Array.Empty<DataItem>()));

        static void AddFormalChannels(DataBinder data, IEnumerable<OoMethodSymbol> methods)
        {
            foreach (var item in MethodFormalChannels(methods)) data.State.CharacterChannelItems.Add(item);
        }
    }

    /// <summary>The elementary items of <paramref name="methods"/>' boundaries that are a character channel's far end (see
    /// <see cref="Run"/>): every formal, and each sign holder (<see cref="SendersSignStore.IsSignHolder"/>) that is a returning item or
    /// the subject of a PROPERTY clause. A sign holder can be handed a negative zero (§2023:14.9.25.4 GR6d.2.a) by the other side of
    /// the boundary, a caller of the implicit "MOVE LS-data-name TO data-name" (§2023:13.18.42.4 GR2) or an implementation of an
    /// interface's method, which another compilation may hold, so its form is a function of its description alone. Any other returning
    /// item or property subject (a direct field body, MethodEmitter.EmitMethod's PropertySubject arm) keeps its own form. The importing side
    /// asks the same of the decoded description (<c>StorageFormPass.ClassifyImportedMethod</c>).</summary>
    internal static IEnumerable<DataItem> MethodFormalChannels(IEnumerable<OoMethodSymbol> methods) =>
        methods.Where(m => m.Binding is not null).SelectMany(m => m.Binding!.Formals.Select(f => f.Item).Where(i => m.PropertySubject is null || SendersSignStore.IsSignHolder(i))
            .Concat(m.Binding!.Returning is { } returning && SendersSignStore.IsSignHolder(returning) ? [returning] : []))
            .Where(i => !i.IsGroup);

    /// <summary>Fill <paramref name="data"/>'s <see cref="DataBindState.WholeGroupReferenced"/> from the whole-group
    /// operands of the bound <paramref name="programs"/> + the boundary-copied program/OO formals
    /// (<paramref name="extraFormalGroups"/> is the OO method USING/RETURNING group items). FILE record areas are
    /// added earlier, at bind time, by <c>MarkFileRecordImageLeavesPass</c>. Runs once per binder, after
    /// procedure binding, before <c>StorageFormPass</c> reads the set.</summary>
    public static void Collect(DataBinder data, IEnumerable<BoundProgram?> programs,
        IEnumerable<DataItem>? extraFormalGroups = null)
    {
        IAppends<DataItem> set = data.State.WholeGroupReferenced;
        IAppends<DataItem> channels = data.State.CharacterChannelItems;
        IAppends<NumericStore> numericStores = data.State.NumericStores;

        // Boundary-copied program formals: a group formal crosses as its character image (§2023:14.2.3 GR8).
        foreach (var lf in data.Linkage.Formals)
            if (!lf.CarrierResident && lf.Item.IsGroup) set.Add(lf.Item);

        // An elementary by reference formal is a character channel's far end: ISO §2023:14.2.3 GR8
        // ("the activated runtime element operates as if the formal parameter occupies the same storage area as
        // the argument") and a Format-1 activator's argument need only be "of the same length" (§2023:14.8.2.3.2
        // rule 1), so the characters the formal holds may be ones no numeric VALUE represents.
        foreach (var lf in data.Linkage.Formals)
            if (!lf.ByValue && !lf.Item.IsGroup) channels.Add(lf.Item);

        // The program/function PROCEDURE DIVISION RETURNING group item crosses the activation boundary as its image.
        if (data.Linkage.Returning is { IsGroup: true } ret) set.Add(ret);

        // OO method USING/RETURNING group items (supplied by the caller, not on data.Linkage.Formals).
        if (extraFormalGroups is not null)
            foreach (var g in extraFormalGroups)
                if (g.IsGroup) set.Add(g);

        var v = new Visitor(set, channels, numericStores);
        foreach (var prog in programs)
            if (prog is not null)
                foreach (var para in prog.Paragraphs)
                    foreach (var s in para.Statements)
                        v.Walk(s);

        // A screen record holds its transfers (the MOVEs of ISO §2023:14.9.1.4 GR13 and GR22) and the identifier operands of its
        // LINE, COLUMN and color clauses once, for every ACCEPT and DISPLAY screen statement that names it: they are read here,
        // per record, since a statement holds the record by reference and the generated walks do not enter it.
        foreach (var record in data.State.Screens.Declared)
        {
            foreach (var read in record.Operands)
            {
                foreach (var step in read.Steps) v.Walk(step);
                v.Operand(read.Operand);
            }
            foreach (var item in record.Items)
                foreach (var step in (item.Load?.Steps ?? []).Concat(item.Store?.Steps ?? []).Concat(item.Store?.Checked?.Steps ?? [])) v.Walk(step);
        }

        // A report description holds its conditions, its operands and their evaluation steps once, for every GENERATE and TERMINATE that presents the report.
        foreach (var report in data.State.Reports.Declared)
            foreach (var part in ReportValueWalk.Parts(report))
            {
                if (part is BoundStatement step) v.Walk(step);
                else v.Value(part);
            }
    }

    /// <summary>The bound-tree walk. <see cref="Walk"/> collects a statement's own whole-group operand positions
    /// through the exhaustive statement visitor, then recurses every nested statement via
    /// <see cref="BoundStatementTree.StatementChildren"/> and every condition and evaluation step its values hold via <see cref="Value"/>. The per-leaf
    /// <c>Visit</c> collects only the node's direct operands/init-actions: conditions and nested statements are the recursion's job, so containers whose
    /// only group-bearing content is those have an empty <c>Visit</c>.</summary>
    private sealed class Visitor(IAppends<DataItem> set, IAppends<DataItem> channels, IAppends<NumericStore> numericStores)
        : IBoundStatementVisitor<bool>, IInitializeActionVisitor<bool>
    {
        public void Walk(BoundStatement s)
        {
            s.Accept(this);
            foreach (var child in s.StatementChildren())
                Walk(child);
            foreach (var part in s.OwnValueParts())
                Value(part);
        }

        /// <summary>The operands each condition in the value tree <paramref name="part"/> tests, wherever the condition stands, and the steps a node of the tree runs when it is
        /// evaluated (<see cref="BoundStatementTree.EvaluationSteps"/>). The steps are statements: §2023:8.8.4.13 GR2 has a function of a later operand activated "if and
        /// when the conditions containing them are evaluated", and the operand before it is then held by a MOVE among them.</summary>
        public void Value(object part)
        {
            foreach (object node in BoundValueWalk.SelfAndDescendants(part))
            {
                if (node is BoundCondition)
                {
                    if (node is BoundCondition88 named) P(named.Parent);
                    foreach (var operand in BoundStatementTree.ValueChildren(node).OfType<BoundOperand>()) Op(operand);
                }
                foreach (var step in BoundStatementTree.EvaluationSteps(node)) Walk(step);
            }
        }

        // ── whole-group operand positions ──
        public bool Visit(BoundMove n)
        {
            Op(n.Source);
            foreach (var t in n.Targets) P(t);
            // ISO §2023:14.9.25.4 GR4: a group sender's move into an elementary receiver "is treated exactly as if it
            // were an alphanumeric to alphanumeric elementary move, except that there is no conversion", the
            // receiver takes the sending CHARACTERS. The node's own kind decides, per receiver.
            for (int i = 0; i < n.Targets.Count; i++)
                if (n.Stores[i].Kind is MoveKind.GroupToElementary) Channel(n.Targets[i]);
            SignStores(n);
            return false;
        }
        public bool Visit(BoundExceptionPerform n) => false;   // no direct data operands; imp-1..5 walked via StatementChildren
        public bool Visit(BoundDisplay n) { if (n.Variable is { } name) Op(name); foreach (var o in n.Operands) Op(o); return false; }
        public bool Visit(BoundAccept n) { P(n.Target); return false; }
        // The screen statements' own operands are the AT phrase's and, for ACCEPT, the two SPECIAL-NAMES items; a screen record's
        // transfers are the record's, bound once (ScreenItemModel).
        public bool Visit(BoundAcceptScreen n) { Op(n.Line); Op(n.Column); P(n.SpecialNames.CrtStatus); P(n.SpecialNames.Cursor); return false; }
        public bool Visit(BoundDisplayScreen n) { Op(n.Line); Op(n.Column); return false; }
        public bool Visit(BoundPositionedDisplay n)
        {
            foreach (var shown in n.Operands) { Op(shown.Operand); Placing(shown.Placing); }
            return false;
        }
        public bool Visit(BoundPositionedAccept n)
        {
            P(n.Target); Placing(n.Placing); P(n.SpecialNames.CrtStatus); P(n.SpecialNames.Cursor);
            foreach (var step in (n.Load?.Steps ?? []).Concat(n.Store.Steps)) Walk(step);
            return false;
        }
        private void Placing(ScreenPlacing placing) { Op(placing.Cell); Op(placing.Line); Op(placing.Column); Op(placing.Foreground); Op(placing.Background); }
        public bool Visit(BoundSetScreenAttribute n) => false;
        public bool Visit(BoundCommunicationStatement n)   // the record-area image round trip
        {
            P(n.Area);
            if (n.Into is { } into) P(into);
            // The MCS's characters are stored into an elementary receiver as they are: RECEIVE transfers the
            // message "to the receiving character positions" (§1985:XIV.3.5.4 GR3), and the message is no numeric value, so `RECEIVE … INTO K-NUM` (or its reference-modified slice) over `PIC 9(4)
            // VALUE 1234` with the message AB holds AB34, which no native numeric carrier does (it would keep the digits: 0034).
            // The item stores its character image, a character channel exactly as STRING's identifier-3 is. The CD's area is a
            // group (or a view of one), whose status items take the image the MCS returns as members of the group.
            Channel(n.Into);
            Op(n.Key);
            Op(n.Text);
            Op(n.IndicatorItem);
            return false;
        }
        public bool Visit(BoundInspect n)
        {
            // identifier-1 is an operand (it may be a function-identifier in Format 1). Op() delegates
            // a field operand to P() unchanged and ignores a computed one, which is right: this pass collects
            // whole-GROUP references for the image mechanism, and a function's returned value is a temporary,
            // never a declared group.
            Op(n.Target);
            // REPLACING / CONVERTING write characters into identifier-1 (§2023:14.9.22.4 GR7/GR20, the replaced image is
            // what the item then holds), and GR4 d) retains the original sign of a signed numeric one "upon completion
            // of the INSPECT statement", over a zero magnitude too, which is a negative zero (`00}`), a sign no native
            // value carrier holds. INSPECT is therefore a character channel of the elementary identifier-1:
            // a numeric DISPLAY / NATIONAL one stores its character image, the one representation that
            // holds the sign and any non-digit the replacement deposits. TALLYING only reads it and promotes nothing.
            if ((n.Replacing.Count > 0 || n.Converting is not null) && n.Target is BoundFieldOperand target)
                Channel(target.Place);
            foreach (var t in n.Tallying) { P(t.Counter); Op(t.Pattern); Op(t.Before); Op(t.After); }
            foreach (var r in n.Replacing) { Op(r.Pattern); Op(r.Replacement); Op(r.Before); Op(r.After); }
            if (n.Converting is { } c) { Op(c.From); Op(c.To); Op(c.Before); Op(c.After); }
            return false;
        }
        public bool Visit(BoundStringStmt n)
        {
            P(n.Into); P(n.Pointer);
            // STRING is a character channel of elementary identifier-3, the twin of INSPECT's above.
            // §2023:14.9.43.3 SR1 admits a numeric item of usage display or national, and §2023:14.9.43.4 GR6 moves the characters
            // "one at a time" into its character positions while GR7 leaves every position not written as it was:
            // `STRING "AB" … INTO N` over `PIC 9(6) VALUE 123456` leaves the characters AB3456, which no native numeric
            // carrier holds. The item stores its character image, the one representation that holds every content.
            Channel(n.Into);
            foreach (var snd in n.Sendings) { Op(snd.Value); Op(snd.Delimiter); }
            return false;
        }
        public bool Visit(BoundUnstringStmt n)
        {
            Op(n.Source); P(n.Pointer); P(n.Tallying);   // Source is an operand
            foreach (var r in n.Receivers) { P(r.Target); P(r.DelimiterIn); P(r.CountIn); }
            return false;
        }
        public bool Visit(BoundWrite n) { P(n.Record); return false; }   // FROM rides the child BoundMove
        public bool Visit(BoundRewrite n) { P(n.Record); return false; }
        public bool Visit(BoundRead n) => false;   // INTO rides the child BoundMove, walked via StatementChildren
        public bool Visit(BoundKeyedRead n) => false;
        public bool Visit(BoundKeyedWrite n) { P(n.Record); return false; }
        public bool Visit(BoundKeyedRewrite n) { P(n.Record); return false; }
        public bool Visit(BoundKeyedDelete n) => false;
        public bool Visit(BoundKeyedStart n) { P(n.Operand); return false; }
        public bool Visit(BoundKeyedDeleteFile n) => false;
        public bool Visit(BoundReturn n) { P(n.RecordArea); return false; }
        public bool Visit(BoundRelease n) { P(n.Record); return false; }   // RELEASE record FROM x ≡ MOVE x TO record (§2023:14.9.32.4 GR4): the MOVE is a child node, so Visit(BoundMove) collects both sides
        public bool Visit(BoundInitialize n) { foreach (var a in n.Actions) a.Accept(this); return false; }
        public bool Visit(BoundValidate n)
        {
            foreach (var e in n.Elements())
            {
                foreach (var m in e.FromActual ?? []) Visit(m);
                foreach (var m in e.FromDefault ?? []) Visit(m);
            }
            // The default values into their temporaries: ahead of stage one, or by stage one as it walks, for one that depends on the occurrence
            // or reads one that does (a counter's FROM and BY are numeric BoundExprs, which carry no group); each after the steps that identify its identifier
            // or select an earlier element's value.
            foreach (var d in n.Steps.SelectMany(s => s.OccurrenceDefaults()).Concat(n.Defaults))
            {
                foreach (var s in d.Reads) Walk(s);
                if (d.FromClause is { } fromClause) Visit(fromClause);
                if (d.Initialize is { } init) Visit(init);
            }
            // Stage five: each VALIDATE-STATUS clause's move into its subject, after the steps that identify its sender, and the subject's INITIALIZE.
            foreach (var entry in n.Statuses)
            {
                foreach (var clause in entry.Clauses)
                {
                    foreach (var s in clause.Reads) Walk(s);
                    Visit(clause.Move);
                }
                Visit(entry.Initialize);
            }
            return false;
        }
        public bool Visit(BoundCorresponding n)
        {
            // Only the whole-moved group-side pairs are whole-group operands; the two statement operands are
            // decomposed, never whole-image (correctly omitted, BoundCorresponding retains no Place to them).
            foreach (var pr in n.Pairs) { P(pr.Source); P(pr.Target); }
            return false;
        }
        public bool Visit(BoundSetConditions n)
        {
            foreach (var (p, condition, toTrue) in n.Sets)
            {
                P(p);
                // The literal is placed "according to the rules for the VALUE clause" (§2023:14.9.39.4 GR6, GR7): a -0 with its sign.
                if (SendersSignStore.IsSignHolder(p.Item) && (toTrue ? condition.Values[0].Low : condition.FalseValue) is { } literal
                    && SendersSignStore.IsNegativeZero(literal))
                    numericStores.Add(new NumericStore(new BoundNumericLiteral(literal), p.Item));
            }
            return false;
        }
        public bool Visit(BoundCallProgram n)
        {
            Op(n.DynamicName);
            foreach (var a in n.Args)
            {
                P(a.Place); Op(a.Value);
                // §2023:14.2.3 GR8's shared storage: the formal's characters are the argument's.
                if (a.Mode is WiseOwl.Cobol.Runtime.Control.CobolPassMode.Reference && !a.Omitted) Channel(a.Place);
            }
            P(n.Returning);
            // §2023:14.6.5: the result "is the content of the data item" the callee's RETURNING phrase references, and
            // §2023:14.9.4.4 GR4 places it into identifier-3, a CONTENT transfer, whatever that content is. A
            // user-defined function's result temporary has its form from StorageFormPass, which is the same answer reached
            // structurally: the form of the function's own item when this group compiles the function, else FormalCarrier.Result.
            if (!n.IsFunction) Channel(n.Returning);
            return false;
        }
        public bool Visit(BoundCancel n) { foreach (var (_, dn, _) in n.Targets) Op(dn); return false; }
        // The INVOKE twins of BoundCallProgram's channels: a
        // method is an activated runtime element like a program, so §2023:14.2.3 GR8's shared storage makes a BY REFERENCE
        // argument's characters the formal's, and §2023:14.9.23.4 GR8 places the RETURNING content into identifier-4.
        public bool Visit(BoundInvoke n)
        {
            P(n.Receiver); P(n.Returning);
            if (n.Args is { } args)
                foreach (var a in args)
                {
                    P(a.Source);
                    if (a.WriteBack) Channel(a.Source);   // BY REFERENCE identifier (BY CONTENT copies, no channel)
                }
            Channel(n.Returning);
            return false;
        }
        public bool Visit(BoundInvokeUniversal n)
        {
            P(n.Receiver); P(n.MethodSource); P(n.Returning);
            // §2023:14.9.23.3 SR6: every argument through a universal receiver is BY REFERENCE.
            foreach (var a in n.Args) { P(a.Source); Channel(a.Source); }
            Channel(n.Returning);
            return false;
        }
        public bool Visit(BoundInvokeNull n) => false;   // §2023:14.9.23.4 GR5: nothing crosses, nothing is delivered
        public bool Visit(BoundGoToDepending n) { Op(n.Selector); return false; }
        public bool Visit(BoundGoback n) { Op(n.ReturningSource); return false; }   // GOBACK RETURNING group ≡ a whole-group MOVE source
        public bool Visit(BoundSetTo n) { foreach (var t in n.Targets) SetT(t); return false; }
        public bool Visit(BoundSetUpDown n) { foreach (var t in n.Targets) SetT(t); return false; }

        // ── loop control (conditions are read by Value, nested statements by StatementChildren) ──
        public bool Visit(BoundIf n) => false;
        public bool Visit(BoundEvaluate n) => false;
        public bool Visit(BoundInlinePerform n) { Perf(n.Control); return false; }
        public bool Visit(BoundOutOfLinePerform n) { Perf(n.Control); return false; }
        public bool Visit(BoundSearch n)
        {
            // The searched table is scanned by INDEX (element access), never a whole image: correctly NOT collected.
            if (n.AlsoVaried is { } av) SetT(av);
            return false;
        }

        // ── leaves with no whole-group operand and no non-statement group-bearing part (nested statements, if any,
        //    are recursed by StatementChildren). Explicit so a new leaf is a compile error, never a silent miss. ──
        public bool Visit(BoundSequence n) => false;
        public bool Visit(BoundImplicitSeries n) => false;   // members walked via StatementChildren
        public bool Visit(BoundEcChecked n) => false;
        public bool Visit(BoundDebugTriggered n) => false;
        public bool Visit(BoundActivationSite n) => false;
        public bool Visit(BoundReceiverBrackets n) => false;   // Inner and the bracket steps are walked via StatementChildren
        public bool Visit(BoundAddTo n) => false;
        public bool Visit(BoundAddGiving n) => false;
        public bool Visit(BoundSubtractFrom n) => false;
        public bool Visit(BoundSubtractGiving n) => false;
        public bool Visit(BoundMultiplyBy n) => false;
        public bool Visit(BoundMultiplyGiving n) => false;
        public bool Visit(BoundDivideInto n) => false;
        public bool Visit(BoundDivideGiving n) => false;
        public bool Visit(BoundDivideRemainder n) => false;
        public bool Visit(BoundCompute n) => false;
        public bool Visit(BoundComputeBoolean n) => false;
        public bool Visit(BoundPositionValue n) => false;
        public bool Visit(BoundIdentify n) => false;
        public bool Visit(BoundHoldValue n) => false;
        public bool Visit(BoundHoldContent n) => false;   // an elementary item into its own clone, whose storage form follows it (StorageFormPass)
        public bool Visit(BoundUnsupported n) => false;
        public bool Visit(BoundDeferredToExpansion n) => false;
        public bool Visit(BoundRejected n) => false;
        public bool Visit(BoundStop n) => false;
        public bool Visit(BoundStopLiteral n) => false;
        public bool Visit(BoundAcceptOmitted n) => false;
        public bool Visit(BoundGoTo n) => false;
        public bool Visit(BoundGoToAlterable n) => false;
        public bool Visit(BoundExitParagraph n) => false;
        public bool Visit(BoundExitSection n) => false;
        public bool Visit(BoundExitPerform n) => false;
        public bool Visit(BoundExitProgram n) { Op(n.ReturningSource); return false; }   // as GOBACK RETURNING
        public bool Visit(BoundNop n) => false;
        public bool Visit(BoundCommitRollback n) => false;   // CONTINUE-equivalent
        public bool Visit(BoundContinueAfter n) => false;
        public bool Visit(BoundSendToServer n) { Op(n.From); return false; }   // the message image round trip
        public bool Visit(BoundSendResponse n) { Op(n.From); return false; }
        public bool Visit(BoundReceiveMessage n)
        {
            P(n.Into);
            // The message is stored into an elementary identifier-1 as its characters: "The content of
            // identifier-1 is the content of the message" (§2023:14.9.31.4 GR1b), the sender's storage positions verbatim, none of it a numeric value, so
            // `RECEIVE … GIVING K-NUM` over `PIC 9(4) VALUE 1234` with the message AB34 holds AB34, which no native numeric carrier does (it would keep the
            // digits: 0034). The item stores its character image, a character channel exactly as STRING's identifier-3 is.
            Channel(n.Into);
            return false;
        }
        public bool Visit(BoundNextSentence n) => false;
        public bool Visit(BoundOpen n) => false;
        public bool Visit(BoundClose n) => false;
        public bool Visit(BoundUnlock n) => false;
        public bool Visit(BoundInitiate n) => false;
        public bool Visit(BoundGenerate n) => false;
        public bool Visit(BoundSuppress n) => false;
        public bool Visit(BoundTerminate n) => false;
        public bool Visit(BoundAlter n) => false;
        public bool Visit(BoundSetSwitches n) => false;
        public bool Visit(BoundSort n) => false;
        public bool Visit(BoundMerge n) => false;
        public bool Visit(BoundTableSort n) => false;
        public bool Visit(BoundMethodReturn n) => false;
        public bool Visit(BoundRaise n) => false;
        public bool Visit(BoundRaiseObject n) => false;
        public bool Visit(BoundResume n) => false;
        public bool Visit(BoundSetLastException n) => false;
        public bool Visit(BoundSetLocale n) => false;
        public bool Visit(BoundSaveLocale n) => false;
        public bool Visit(BoundSetObjectRef n) => false;
        public bool Visit(BoundObjectView n) => false;
        public bool Visit(BoundSelfReference n) => false;
        public bool Visit(BoundSetPointer n) => false;
        public bool Visit(BoundSetProgramPointer n) => false;   // program-pointer carriers never join a character image
        public bool Visit(BoundSetFunctionPointer n) => false;   // function-pointer carriers likewise
        public bool Visit(BoundSetFunctionAddress n) => false;
        public bool Visit(BoundSetMessageTag n) => false;   // message-tag carriers never join a character image
        public bool Visit(BoundSetEntry n) => false;
        public bool Visit(BoundSetPointerUpDown n) => false;
        public bool Visit(BoundSetCapacity n) => false;
        public bool Visit(BoundHoldTableAll n) => false;   // its element Copy is a child statement, walked via StatementChildren
        public bool Visit(BoundSetSize n) => false;
        public bool Visit(BoundSetContent n) => false;
        public bool Visit(BoundAllocate n) => false;
        public bool Visit(BoundFree n) => false;

        // ── the INITIALIZE expansion's steps, through the generated exhaustive action visitor ──
        public bool Visit(InitializeStore x) { P(x.Target); Op(x.Source); SignStores(x.Move); return false; }
        public bool Visit(InitializeStoreValue x) { P(x.Target); return false; }
        public bool Visit(InitializeSetNull x) { P(x.Target); return false; }
        // §2023:14.9.20.4 GR4/GR6b's implicit SET: the receiver, and identifier-2's item.
        public bool Visit(InitializeSetFrom x) { P(x.Target); P(x.Source); return false; }
        // The loop's AllCount bound is deliberately NOT visited: this pass records whole-group image
        // references, and an occurrence count is always an elementary read (an OCCURS DEPENDING integer,
        // a dynamic table's capacity register), which P() ignores by construction.
        public bool Visit(InitializeLoop x) { foreach (var b in x.Body) b.Accept(this); return false; }
        // Every arm of a Format-2 (table) VALUE select is a store into the same receiver at a different
        // occurrence (ISO §2023:14.9.20.4 GR5c.1.c), so all of them are visited: the occurrence tests read only
        // the enclosing loop variables, which are not data references at all.
        public bool Visit(InitializeOccurrenceSelect x)
        {
            foreach (var arm in x.Arms) arm.Do.Accept(this);
            x.Otherwise?.Accept(this);
            return false;
        }
        public bool Visit(InitializeErrorAction x) => false;   // no operand: the step fails loud at run time

        /// <summary>Record each elementary numeric store of <paramref name="move"/> whose receiver is a sign holder and whose
        /// sender may be negative (<see cref="SendersSignStore"/>): the stores through the rules of the MOVE
        /// statement that can place a negative sign over a zero result (§2023:14.9.25.4 GR6d.2.a, §1985:VI.6.19.4 GR4b.1), the input
        /// of <c>StorageFormPass</c>'s computed promotion. Every statement whose text stores by those rules is bound to a
        /// <see cref="BoundMove"/> (the explicit MOVE, MOVE CORRESPONDING's pairs, READ and RETURN INTO, WRITE, REWRITE and
        /// RELEASE FROM, INITIALIZE's REPLACING moves) or names the one it makes (PERFORM VARYING, <see cref="VaryingLevel.InitialMove"/>), so this one method sees them all.</summary>
        private void SignStores(BoundMove move)
        {
            for (int i = 0; i < move.Targets.Count; i++)
                if (move.Stores[i] is { Kind: MoveKind.Convert, Sender: var sender } && move.Targets[i].DenotedItem is not null
                    && SendersSignStore.IsSignHolder(move.Targets[i].Item) && SendersSignStore.SenderMayBeNegative(sender))
                    numericStores.Add(new NumericStore(sender, move.Targets[i].Item));
        }

        private void Perf(BoundPerformControl ctl)
        {
            switch (ctl)
            {
                case PerformTimes x: Op(x.Count); break;
                case PerformVarying x:
                    foreach (var lvl in x.Levels)
                    {
                        SetT(lvl.Var);
                        if (lvl.Var is SetPlaceTarget { Place: var variable }) SignStores(lvl.InitialMove(variable));
                    }
                    break;
                default: break;
            }
        }

        /// <summary>An operand a declaration holds, outside every statement.</summary>
        public void Operand(BoundOperand operand) => Op(operand);

        private void Op(BoundOperand? o)
        {
            if (o is BoundFieldOperand f) P(f.Place);
        }

        private void SetT(BoundSetTarget t)
        {
            if (t is SetPlaceTarget p) P(p.Place);
        }

        /// <summary>Record the item a character channel writes through <paramref name="place"/>.
        /// A Tier-B REDEFINES window already is a character image; every other place, a reference-modified view
        /// included, whose store splices into the item's own character positions (§2023:8.4.3.3.4 GR6), and an OCCURS
        /// DYNAMIC element (<see cref="DynTablePlace"/>), whose occurrence is promoted by the same rule
        /// (<c>StorageFormPass.Classify</c>), names the item whose storage it reaches.</summary>
        private void Channel(Place? place)
        {
            if (place is RenamesPlace alias) { AliasImage(alias); return; }
            if (place is null or RedefViewPlace || place.Item.IsGroup) return;
            channels.Add(place.Item);
        }

        /// <summary>Record a group used as a whole operand. An OCCURS DYNAMIC group element (a
        /// <see cref="DynTablePlace"/> naming the table's group item) is one too: its record
        /// struct's <c>FromImage</c> distributes the group image into its members exactly as a fixed occurrence's
        /// does, so its numeric leaves must hold whatever characters arrive (a
        /// <c>MOVE SPACES TO DT (1)</c> must not read back <c>000</c> where the element holds spaces).</summary>
        private void P(Place? place)
        {
            if (place is RenamesPlace alias) { AliasImage(alias); return; }
            if (place?.Item is { IsGroup: true } g) set.Add(g);
        }

        /// <summary>A LEVEL-66 RENAMES ... Through alias is a GROUP operand too. ISO §2023:13.18.45.4 GR2
        /// ("data-name-1 defines an alphanumeric group item that includes all elementary items starting with
        /// data-name-2 …") so every operand position of the alias is a whole-group position
        /// (<see cref="MoveClassifier"/> already answers so for a MOVE), and §2023:14.9.25.4 GR4 makes a group move "an
        /// alphanumeric to alphanumeric elementary move, except that there is no conversion of data from one form of
        /// internal representation to another". The alias is not structurally a group (<see cref="DataItem.IsGroup"/>
        /// is false for a 66, which has no children), so without this step <see cref="P"/> would skip it and the numeric
        /// leaves it spans would keep a native value carrier, which converts the characters stored through the alias
        /// (<c>MOVE "XXXXXXX" TO R-AC</c> over <c>X(2) 9(3) X(2)</c> would leave <c>XX000XX</c>). The alias composes its
        /// span from <see cref="RenamesPlace.Leaves"/>, each the place of one spanned elementary item, so the leaves are
        /// exactly what a group's recursion reaches: they join the elementary character-channel set that
        /// <c>StorageFormPass</c> promotes through the one eligibility test, and the bind-time
        /// <c>NumericImagePlace</c> wraps around them render as the identity over an image carrier.</summary>
        private void AliasImage(RenamesPlace alias)
        {
            foreach (var leaf in alias.Leaves) channels.Add(leaf.Item);
        }
    }
}
