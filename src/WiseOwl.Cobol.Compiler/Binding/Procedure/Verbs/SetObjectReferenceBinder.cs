// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Editions.Diagnostics;
using WiseOwl.Cobol.Frontend.Cst;
using WiseOwl.Cobol.Frontend.Parsing;
using WiseOwl.Cobol.Compiler.Oo;
using WiseOwl.Cobol.Editions;

namespace WiseOwl.Cobol.Compiler.Binding.Procedure.Verbs;

using Core = CobolParserCore;

/// <summary>The object-reference SET statement (ISO §2023:14.9.39 Format 5) and the one relation its sender and receiver shall have.</summary>
internal sealed class SetObjectReferenceBinder(BinderContext ctx, StatementBindContext host)
{
    /// <summary>⛔ THE ONE REPORT OF §2023:14.9.39.3 SR10/SR12's OBJECT-REFERENCE STORE — a sender object reference into a
    /// receiver one, as a written SET Format 5 (<see cref="OoBindSetObjectRef"/>) and as the implicit SET of
    /// INITIALIZE … REPLACING OBJECT-REFERENCE (<c>PointerStoreScreen.ScreenImplicitSet</c>, §2023:14.9.20.4 GR4) both
    /// ask it, so the two statements cannot answer differently. <paramref name="statement"/> is the text the message
    /// opens with. True when the pair conforms; otherwise COBOL0867 is reported and false returned.</summary>
    internal bool ScreenObjectRefAssignment(PicInfo sender, PicInfo receiver, Core.DataReferenceContext? writtenReceiver, string statement)
    {
        using var atReceiver = ctx.Edition.At(writtenReceiver);
        if (OoConformance.ObjectRefAssignmentMismatch(host.OoClasses, sender, receiver, OoConformance.SetRules(ctx.Edition.Edition)) is not { } werr) return true;
        ctx.Edition.Error(DiagnosticCatalog.ObjectReferenceAssignmentNotConforming, $"{statement}: {werr}");
        return false;
    }

    /// <summary>SET Format 5 core (§2023:14.9.39; D-U7) — shared by SetBinder's two arms of the one setToStatement
    /// rule: the NULL sender (BindSetToNull) and every other sender (BindSetTo, which classifies it; SELF and SUPER
    /// arrive there through the expression tier). Rules, all
    /// COBOL0867: every target an object-reference item (SR8 :31298); SUPER sender rejected (SR9
    /// :31300); SELF only inside a method, and a TYPED target requires the current class to conform
    /// (SR12c :31353); a dataReference sender must be an object-reference item, and a TYPED target
    /// requires a TYPED, conforming sender (SR12a2 :31341 — universal-into-typed is OUTSIDE SR12's closed
    /// list: the narrowing tool is an object view, the EC-OO wave); a UNIVERSAL target is unconstrained
    /// (SET universal TO typed is unconditionally legal). An unresolvable sender that names a CLASS of the
    /// group is the SR13 factory-object form — the factory singleton reference (D11 makes it directly
    /// emittable).</summary>
    public BoundStatement OoBindSetObjectRef(
        IReadOnlyList<Core.DataReferenceContext> targetRefs,
        SetSender? sender, bool senderNull, bool senderSelf, bool senderSuper,
        string? senderText = null)
    {
        // SET … TO object-reference (§2023:14.9.39 Format 5) is a COBOL-2002 introduction; the edition gate moved to the
        // post-bind VersionConformancePass (PHASE-03 Step 14b) — it fires on the self-identifying BoundSetObjectRef
        // node this convergence point (NULL/SELF/SUPER route + the data-sender re-route) produces.
        if (senderSuper)
        {
            using var atWord = ctx.Edition.At(sender?.Written);   // SR9 is about the SUPER word
            // ⛔ NAME THE RECEIVERS: `targetRefs` is in hand, and a message
            // opening `SET … TO SUPER` would be transliterated by the diagnostic renderer to `SET . TO SUPER`.
            return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ObjectReferenceAssignmentNotConforming,
                $"SET {SetFormatSelection.Written(targetRefs)} TO {senderText}: SUPER shall not be the sending operand "
                + $"of an object-reference SET ({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR9)");
        }
        var targets = new List<Place>(targetRefs.Count);
        var written = new List<Core.DataReferenceContext>(targetRefs.Count);   // the reference of each target
        bool unresolved = false;
        foreach (var t in targetRefs)
        {
            using var atReceiver = ctx.Edition.At(t);
            // ⛔ NO EXCEPTION-OBJECT ARM HERE. §2023:8.4.3.6.3 SR1 is one row of the receiving
            // chokepoint's form table (ReceivingOperandForms); this loop does not write it a second time, with its own
            // text. EXCEPTION-OBJECT is class object (§2023:8.4.3.6.3 SR2), so it passes §2023:14.9.39.3 SR8's screen below and is
            // refused by the chokepoint's ResolveReceiving like every other receiving operand.
            // ⛔ THREE ARMS, AND THE ORDER IS THE POINT — SR8 and "the name identifies nothing" are DIFFERENT
            // rules and each is reported once, by itself. The former single `Resolve(t) is not { } tp || …`
            // arm reported BOTH for one operand: Resolve names the unidentified reference (COBOL1639) and
            // SR8 was then stacked on top of it, so an undefined name drew a rule about a category nobody could
            // read. Worse for an INDEX-NAME: §2023:13.18.38.3 SR7 lists "the SET statement" among the five contexts
            // where index-name-1 may be written, and an index-name is not a data reference, so the resolver
            // cannot resolve one — `SET IX TO U` would produce a FALSE "'IX' is not defined" about a name the
            // program's INDEXED BY phrase declares.
            // A counter register is a numeric data item with no place to probe (§2023:8.4.3.15.4 GR1): SR8 is the rule it breaks too.
            bool noPlace = t.Register() != SpecialRegister.None || host.Operand.IndexFieldOf(t) is not null;
            var probe = noPlace ? null : ctx.Refs.Probe(t);            // R30: the probe never diagnoses
            if (!noPlace && probe is null)
            {
                host.Receiving.ResolveReceiving(t);                                      // ISO §2023:8.4.2.1 — the resolver's own rule
                unresolved = true;   // the other receivers and the sender report their own faults
                continue;
            }
            if (noPlace || probe!.Value.Item.Pic is not { Category: PicCategory.ObjectReference })
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ObjectReferenceAssignmentNotConforming,
                    $"SET '{WrittenSource.Of(t)}': the receiving operand of an object-reference SET shall be a "
                    + $"USAGE OBJECT REFERENCE data item ({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR8)");
            }
            if (host.Receiving.ResolveReceiving(t) is not { } tp) return new BoundUnsupported("SET object-reference receiving operand");   // reported by the resolver
            targets.Add(tp);
            written.Add(t);
        }

        Place? src = null;
        string? srcFactoryClassCs = null;
        if (senderSelf)
        {
            if (host.OoCurrentClass is not { } cur)
            {
                using var atWord = ctx.Edition.At(sender?.Written);   // SR1 is about the SELF word
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ObjectReferenceAssignmentNotConforming,
                    // ⛔ INHERITED CITATION, RE-DERIVED. This cited §2023:14.9.39.3 SR12 c), which
                    // answers a DIFFERENT question: SR12 governs a receiver described with an OBJECT-CLASS-NAME,
                    // and its c)3./c)4. are about factory-vs-instance PLACEMENT of a method that exists. The
                    // rule that SELF needs a method at all is the identifier's own — §2023:8.4.3.8.3 SR1, "This
                    // identifier format may be specified only in a method definition" — and it is the rule this
                    // arm enforces, for EVERY receiver description including the universal one SR12 never reaches.
                    $"SET {SetFormatSelection.Written(targetRefs)} TO SELF: SELF is defined only within a method "
                    + "definition (ISO §2023:8.4.3.8.3 SR1)");
            }
            // ⛔ THE RECEIVER'S §2023:13.18.60.2 DESCRIPTION DECIDES WHICH RULE GOVERNS A SELF SENDER — one arm per
            // general-format alternative, and all four are present (the descriptor
            // spells all of them, with the ONLY / FACTORY axes):
            //   universal      — SR8: unconstrained.
            //   interface-name — SR10 d)1./d)2.: the factory (in a factory method) or instance (in an instance
            //                    method) definition of the containing class shall IMPLEMENT int-1.
            //   object-class   — SR12 c)1.–c)4.
            //   ACTIVE-CLASS   — SR14 b)1./b)2.
            // SR12 c)3./c)4. and SR14 b)1./b)2. are the SAME sentence about the SAME axis: SELF is the factory
            // object inside a factory method and an instance object inside an instance one, so the receiver's
            // FACTORY presence shall equal host.OoInFactory.
            foreach (var (tp, at) in targets.Zip(written))
                foreach (string why in host.PredefinedObject.SelfSenderRefusals(tp.Item.Pic!.ObjectRef ?? ObjectRefDescriptor.Universal, cur))
                {
                    using var atReceiver = ctx.Edition.At(at);
                    ctx.Edition.Error(DiagnosticCatalog.ObjectReferenceAssignmentNotConforming, $"SET '{tp.Item.DisplayName}' TO SELF: {why}");
                }
        }
        else if (!senderNull)
        {
            // ⛔ SR9 IS THE ANSWER FOR A SENDER THAT IS NOT A REFERENCE. Format 5 is selected
            // from the RECEIVING list (§2023:14.9.39.2; SetFormatSelection), so `SET U TO 5` and `SET U TO N + 1`
            // reach this bind with no sender identifier instead of silently declining a re-route and landing an
            // object reference in the Format-1 arithmetic store — which is what made both COMPILE CLEAN and
            // abort at run time. Identifier-4 "shall be an object reference"; a literal is not one.
            using var atSender = ctx.Edition.At(sender?.Written);
            if (sender is not { IsIdentifierOperand: true })
            {
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ObjectReferenceAssignmentNotConforming,
                    $"SET {SetFormatSelection.Written(targetRefs)} TO {senderText}: "
                    + "identifier-4 shall be an object reference — the sending operand of an object-reference "
                    + "SET is an object-reference data item, a function-identifier or inline method invocation of "
                    + $"class object, {host.InvokeOperand.ClassOperand}, NULL or SELF, never a literal "
                    + "or an arithmetic expression (" + ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.35.1 Format 5", "§2023:14.9.39.2 Format 5",
                        y2014: "§2014:14.9.35.1 Format 5") + $", {OoConformance.SetRules(ctx.Edition.Edition)} SR9)");
            }
            // ⛔ A FUNCTION-IDENTIFIER OR INLINE INVOCATION IS identifier-4 TOO: §2023:8.4.3.2.1 and
            // §2023:8.4.3.4.4 GR1 make each a reference to a data item whose class and category are the result's, so a
            // user function RETURNING USAGE OBJECT REFERENCE sends exactly as an object-reference data item does —
            // through ITS returned temporary, bound once by the sender classifier. Only a Ref is subject to the
            // register / class-name readings below, which are properties of a WRITTEN name.
            var senderRef = sender.Ref;
            // The predefined register has no data description entry to resolve, so it is asked before the general lookup (as SetFormatSelection.KindOf
            // does on the receiving side). It is a data item "implicitly described … as a universal object reference" (§2023:8.4.3.6.3 SR2), so the
            // receiver's rule screens it as it screens every universal sender: SR10, SR12 and SR14 name the senders of a receiver described with an
            // interface-name, a class-name or ACTIVE-CLASS, and a universal object reference is none of them. "Conformance checking is done at compile
            // time only", object views and invocations through a universal object reference excepted (§2023:9.3.8.1, NOTE), so no run-time check of the
            // SET replaces the rule; `EXCEPTION-OBJECT AS class-name` is the conforming spelling.
            if (senderRef is not null && ctx.Refs.IsExceptionObjectRegister(senderRef))
            {
                var universal = PicInfo.ObjectReferenceItem(ObjectRefDescriptor.Universal);
                bool conforms = true;
                for (int i = 0; i < targets.Count; i++)
                    conforms &= ScreenObjectRefAssignment(universal, targets[i].Item.Pic!, written[i], $"SET '{WrittenSource.Of(written[i])}' TO '{senderText}'");
                return conforms && !unresolved ? new BoundSetObjectRef(targets, null, false, false) { FromExceptionObject = true } : BoundRejected.Reported(ctx.Edition);
            }
            // Probe, then RESOLVE to commit, because a probe's Place is unscreened and must never enter the
            // bound tree. A function-identifier / invocation sender has no probe to take: its
            // temporary was committed when the classifier bound it, and that Place is what enters the tree.
            Place? identifierPlace = senderRef is null ? sender.TemporaryItem : null;
            var sniff = senderRef is not null ? ctx.Refs.Probe(senderRef) : null;
            DataItem? senderItem = sniff?.Item ?? identifierPlace?.Item;
            // A data item whose description was refused is identifier-4 all the same, and its entry's report is the one (never SR9's, which
            // would say what the item is not).
            if (senderRef is not null && sniff is null && ctx.Refs.NamedItem(senderRef) is not null)
                return host.Operand.ResolveSending(senderRef).Refusal(ctx.Edition);
            if (senderItem is { Pic: { Category: PicCategory.ObjectReference } spic })
            {
                Place? sp;
                if (senderRef is null) sp = identifierPlace;
                else if (host.Operand.ResolveSending(senderRef).PlaceOrReported(ctx.Edition) is { } resolved) sp = resolved;
                else return BoundRejected.Reported(ctx.Edition);   // the committed answer
                // The receiver's description selects SR10 / SR12 / SR14 and the sender's answers it — ONE
                // table, OoConformance.ObjectRefAssignmentMismatch. The former `ObjectClassName is not null`
                // pre-guard is gone: the table returns null for a universal receiver itself (SR8), so the
                // guard was a second, weaker copy of that rule.
                string senderName = senderRef is null ? sender.Text : senderItem.CobolName ?? sender.Text;
                // The receiver is named as WRITTEN: an object property receiver (§2002:8.4.2.9.2 SR6,
                // §2023:8.4.3.9.3 SR6) is screened through its compiler temporary, whose name no source spells.
                for (int i = 0; i < targets.Count; i++)
                    ScreenObjectRefAssignment(spic, targets[i].Item.Pic!, written[i], $"SET '{WrittenSource.Of(written[i])}' TO '{senderName}'");
                src = sp;
            }
            // SR13's class-name-1 sender is a source reference and takes the §2023:8.4.6.4 scope. It is a name alone: a
            // qualified or subscripted one is a reference to something else, which the arm below reads.
            else if (senderRef is { } nameRef && nameRef.dataReferenceSuffix().Length == 0
                     && nameRef.cobolWord() is { } sword && sword.GetText() is { } sname
                     && (host.OoClasses?.Names.Lookup(senderRef, sword, OoNameWant.Class) ?? default) is var named
                     && (named.Class is not null || named.IsFormal))
            {
                // SR11 + SR13: the sender names a CLASS → the FACTORY OBJECT of that class (D11's singleton
                // makes it a direct reference). ⛔ BOTH RULES FALL OUT OF THE ONE TABLE once the sender is
                // written as the description that factory object actually has — the factory object OF EXACTLY
                // object-class-name-1, i.e. FACTORY OF <sname> ONLY:
                //   • SR13's "the data item shall be described with the FACTORY phrase" is the table's SR12 a)3.
                //     FACTORY-presence equality against a sender whose Factory is true;
                //   • SR13 a) (ONLY receiver ⇒ the same object-class-name) is SR12 a)1., which the ONLY sender
                //     satisfies exactly when the names match;
                //   • SR13 b) (otherwise, the same class or a subclass) is SR12 a)2.;
                //   • SR11 (an interface-name receiver ⇒ the FACTORY object of object-class-name-1 IMPLEMENTS
                //     int-1) is the table's SR10 b)1., which asks the factory closure for exactly that.
                // ⛔ The SENDER's identity is §2023:14.9.39.4 GR10 — "If object-class-name-1 is specified, a
                // reference to the factory object of the class identified by object-class-name-1 is placed
                // into each data item referenced by identifier-3 in the order specified" — NOT SR13, whose
                // own precondition ("the data item referenced by identifier-3 is described with an
                // object-class-name") is FALSE for an interface-name or ACTIVE-CLASS receiver.  Which syntax
                // rule governs is therefore READ OFF THE RECEIVER, never hard-coded.
                // A parameter-name declared CLASS as object-class-name-1 (§2023:11.3.4 GR6): the factory object
                // of each expansion's actual, described the same way — the FACTORY and ONLY axes are asked here, which
                // class it is in the expansion.
                var scls = named.Class;
                var senderDesc = scls is not null ? scls.Described(factory: true, only: true)
                    : ObjectRefDescriptor.FormalParameter(sname, isInterface: false, factory: true, only: true);
                foreach (var (tp, at) in targets.Zip(written))
                {
                    using var atReceiver = ctx.Edition.At(at);
                    var rdesc = tp.Item.Pic!.ObjectRef ?? ObjectRefDescriptor.Universal;
                    if (OoConformance.ClassNameSenderMismatch(host.OoClasses!, senderDesc, scls?.DisplayName ?? sname, rdesc, ctx.Edition.Edition) is { } reason)
                    {
                        return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ObjectReferenceAssignmentNotConforming,
                            $"SET '{tp.Item.DisplayName}' TO {sname}: {host.InvokeOperand.ClassOperand} sends the FACTORY "
                            + $"OBJECT of class '{scls?.DisplayName ?? sname}' ({ctx.Edition.Edition.CiteRuleFrom2002("§2002:14.8.35.3 GR9", "§2023:14.9.39.4 GR10", y2014: "§2014:14.9.35.3 GR10")}), and "
                            + reason);
                    }
                }
                if (scls is null)
                {
                    // The receivers as written: the construct text reaches a message, and `SET … TO` named a
                    // statement nobody wrote.
                    string construct = $"SET {SetFormatSelection.Written(targetRefs)} TO {sname}";
                    ctx.Edition.NoteExpansionDeferred(construct);
                    return new BoundDeferredToExpansion(construct);
                }
                srcFactoryClassCs = scls.FactoryClrName;
            }
            else
            {
                // A property, a view or a qualified name that references nothing breaks the rule of its own identifier format,
                // which its resolver reports.
                if (senderRef is not null && sniff is null && senderRef.dataReferenceSuffix().Length > 0
                    && host.Operand.ResolveSending(senderRef).PlaceOrReported(ctx.Edition) is null)
                    return BoundRejected.Reported(ctx.Edition);
                return BoundRejected.Report(ctx.Edition, DiagnosticCatalog.ObjectReferenceAssignmentNotConforming,
                    // NAME THE RECEIVERS: the renderer transliterates U+2026, so this read
                    // `SET . TO 'WX'` — a statement nobody wrote — and the receivers are in hand.
                    $"SET {SetFormatSelection.Written(targetRefs)} TO "
                    + $"'{sender.Text}': the sending operand shall be an object-reference "
                    + "data item, a function-identifier or inline method invocation of class object, NULL, SELF, "
                    + $"or a class-name ({EditionInfo.Designated(OoConformance.SetRules(ctx.Edition.Edition))} SR9/SR12/SR13)");
            }
        }
        if (unresolved) return BoundRejected.Reported(ctx.Edition);
        return new BoundSetObjectRef(targets, src, senderNull, senderSelf) { SourceFactoryCs = srcFactoryClassCs };
    }
}
