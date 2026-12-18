// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using WiseOwl.Cobol.Compiler.Binding.Model;
using WiseOwl.Cobol.Compiler.Binding.Bound;
using WiseOwl.Cobol.Lowering.Emit;
using WiseOwl.Cobol.Runtime;
using WiseOwl.Cobol.Lowering.Roslyn;
using WiseOwl.Cobol.Lowering.Tree;

namespace WiseOwl.Cobol.Lowering.Verbs;

using static WiseOwl.Cobol.Lowering.Emit.EmitText;

/// <summary>The TEXT TWINS of the activation's rules (a door, DESIGN-emit-tree.md section 4): the boundary image and its write-back, the argument area, the presence
/// test and the figurative fill as C# text, for the callers not yet converted (the INVOKE lane, the activated element's formals, the module registrar);
/// each says the same rule as its node form in <c>CallArgumentNodes.cs</c>. Also the GOBACK, EXIT PROGRAM and RAISING forms <see cref="TerminationNodes"/> refuses,
/// which stay text until the Termination family builds them.</summary>
internal sealed partial class CallEmitter
{
    internal static string CallBool(bool b) => b ? "true" : "false";

    /// <summary>The emitted <c>NumProfile</c> storage of <paramref name="item"/>'s description states across the boundary,
    /// or null — the rule of <see cref="BoundaryProfile(Place, SignEncoding)"/>, for storage that is no place's: the .NET
    /// host entry's detached storage of a formal's description (<c>HostEntryEmitter</c>; DESIGN-external-repository
    /// §2023:4.3).</summary>
    internal static string? BoundaryProfile(DataItem? item, SignEncoding signEncoding) =>
        BoundaryProfileNode(item, signEncoding) is { } profile ? EmitHole.Text(profile) : null;

    /// <summary>⛔ THE STORAGE AREA OF A BY REFERENCE ARGUMENT — the C# expression of the cell area it
    /// occupies, or null when its storage is not a cell. ISO §2023:14.2.3 GR8: "If the argument is passed by reference,
    /// the activated runtime element operates as if the formal parameter occupies the same storage area as the argument."
    /// An argument whose class lives in a <c>StorageCell</c> — a group a CALL claims (<c>PtrBindBasedAndAddressablesPass</c>),
    /// an EXTERNAL, BASED or ADDRESS-OF-taken record, an area formal passed on — states the cell and the offset it begins
    /// at, the same pair <c>ADDRESS OF</c> renders (<c>PtrEmitter.AddressOfText</c>), and an area formal is laid over
    /// exactly those positions. A reference-modified operand is "a subset of the data item referenced by identifier-1" (§2023:8.4.3.3.4 GR5) beginning at its leftmost-position — the inner
    /// view's offset displaced by the checked zero-based start, as ADDRESS OF displaces it. A CALL states it as the
    /// <c>CobolArg</c>'s <c>Area</c> (<see cref="AreaArgument"/>) and an INVOKE passes it as the method formal's area
    /// parameter; a whole formal of the current source element answers through <see cref="ArgumentArea"/>.</summary>
    internal static string? AreaOf(Place p, GroupAtomTable table)
    {
        string? start = null, extent = null;
        if (p is RefModPlace rm)
        {
            if (rm.Inner is not RedefViewPlace) return null;
            // ⛔ A SLICE WHOSE LENGTH IS A RUN-TIME VALUE STATES ITS EVALUATED EXTENT (docs/CONFORMANCE.md D-RM1 a)). §2023:14.8.2.2 SR1 was proved on its MAXIMUM extent, so the evaluated slice
            // can be shorter than a group formal, and a formal laid over identifier-1 would then read and write the
            // positions past the slice. The area still states the slice (GR8 — every slice at least as long as the formal
            // is shared storage, so a second argument over the same positions sees the formal's stores), and its extent
            // lets the boundary (CobolArgAdapt.Area) give a SHORTER slice a fresh copy instead: the slice padded to the
            // formal's width, written back through the slice's own receiving store, truncated to it. A slice that states
            // no area at all broke GR8 for every run-time-length argument on the CALL and the INVOKE lanes alike.
            if (rm.StaticLength(rm.StaticInnerPositions) is null) extent = PlaceRenderer.SliceLength(rm);
            start = PositionRenderer.Render(rm.Start);
            p = rm.Inner;
        }
        // A bit item's positions are bits and a national one's two bytes each, so only an identity-coded view's start is
        // a character offset a reference-modified slice can be displaced by.
        if (FullAllocation(p) is not RedefViewPlace { Cell: { } cell } view
            || start is not null && view.Coding is not null) return null;
        // ⛔ A BIT ITEM HAS AN AREA TOO: its window is stated in BIT positions of the cell
        // (BitWindow.Offset, absolute in the cell), and §2023:14.9.4.3 SR6 — "identifier-2 shall be described such that
        // it is aligned on a byte boundary" — makes a BY REFERENCE bit item's first bit a whole number of characters
        // into the cell, so its area begins at that bit offset over the bits a character holds. The activated element's
        // bit-group area formal windows its bits at BitsPerCharacter × the area's offset (PlaceRenderer), the same unit.
        string at = view.Bit is { } bit
            ? $"({PositionRenderer.Render(bit.Offset)}) / {BitLayout.BitsPerCharacter}"
            : PositionRenderer.Render(view.Offset);
        string offset = start is null ? at : $"({at}) + ({start}) - 1";
        // ⛔ A VARIABLE-LENGTH GROUP'S AREA ALSO BEGINS AT A COMPONENT: its dynamic-length items and
        // dynamic-capacity tables are slots of the cell numbered from the group's first component ordinal
        // (VarGroupWindow.DynBase), so the area states that ordinal and the group's §2023:8.5.1.12 atoms, and a formal of the
        // same storage numbers its own components from there (CobolArgAdapt.Area). A group whose atoms cannot be stated
        // (one the binder already refused; a USAGE BIT run is one fixed atom) states no area: no
        // description could be shown to share its storage, so the formal holds a copy.
        if (view.Coding is VarGroupWindow g)
            return view.DescribedItem is { } group && VariableLengthCompatibility.GroupAtoms(group) is { } atoms
                ? RuntimeApi.ArgArea(PlaceRenderer.RenderPath(cell, AccessDir.Sending), offset, PositionRenderer.Render(g.DynBase), table.Ref(atoms))
                : null;
        return RuntimeApi.ArgArea(PlaceRenderer.RenderPath(cell, AccessDir.Sending), offset, extent: extent);
    }

    /// <summary>⛔ THE RECORD OF A KNOWN FORMAL FILLED FROM A BOOLEAN VALUE — the C# string
    /// expression a BY CONTENT boolean-expression-1 or boolean literal-2 (<paramref name="value"/>) crosses as into
    /// <paramref name="formal"/>, for the CALL and function lanes (<see cref="ArgCarrierText"/>) and the INVOKE lane alike.
    /// <para>⛔ ANY LENGTH IS TESTED FIRST, AND THE ORDER IS THE WHOLE POINT. §2023:13.18.2.3 SR1 admits the picture symbol '1'
    /// as well as 'N' and 'X', so a category-BOOLEAN formal can carry ANY LENGTH — and §2023:13.18.2.4 GR1b then makes n "the
    /// length of the corresponding argument", not the one symbol its PICTURE spells (measured: `01 AL PIC 1 ANY LENGTH`
    /// received B"1000" as B"1" while the category test came first). Otherwise §2023:14.8.2.3.3 rule 2d makes the crossing a MOVE
    /// with the argument as its sending operand, so the value is that MOVE's sender (<see cref="BoundBoolOperand"/>, at
    /// §2023:8.8.2 GR10's width) and the record is the MOVE's own (<see cref="MovedRecordBuilder.RecordValue"/>): the one receiving
    /// store of every category — a BOOLEAN receiver pads and truncates in boolean ZEROS (§2023:14.6.8.6), an ALPHANUMERIC or
    /// NATIONAL one in spaces with the boolean characters moved as-is (§2023:14.9.25.4 GR6a — "If the sending item is of class
    /// boolean, its boolean value shall be moved"), an alphanumeric-edited or national-edited one EDITS them (GR6 —
    /// `B"10"` into PIC XBX is "1 0"), and a JUSTIFIED one right-justifies — and a plain GROUP formal takes the characters
    /// as §2023:14.9.25.4 GR4's group move does, an alphanumeric copy to the group's image width, space-filled.
    /// There is no second store of a boolean beside the MOVE's (a hand-written one would skip the editing).
    /// A NUMERIC formal never reaches here: §2023:14.8.2.3.3 rule 2 a) refuses a boolean sender at bind (COBOL0828).</para></summary>
    internal EmitExpr BooleanArgumentRecord(EmitBuilder b, BoundBoolExpr value, DataItem formal)
    {
        var sender = new BoundBoolOperand(value, AtItemWidth: true);
        if (formal.IsAnyLength) return new OperandCharacters(num).AsString(sender);
        if (formal.IsPlainGroup)
            return AlphanumericMove.Fit(b, new OperandCharacters(num).AsString(sender), BoundaryImageWidth(formal), justified: false);
        return IsMovedFormal(formal)
            ? records.RecordValue(sender, formal)
            : throw new InvalidOperationException(
                $"CallEmitter.BooleanArgumentRecord: a BY CONTENT boolean argument reached formal '{formal.CobolName}', which no MOVE fills (bind refuses it)");
    }

    /// <summary>⛔ THE ONE RENDERING OF THE PRESENCE FACT (§2023:8.8.4.8.4 GR1): a C# boolean that is
    /// true when the formal's argument was omitted. The program arm tests its null carrier; the method arm reads
    /// its presence parameter. The §2023:8.8.4.8 condition, the CALL forward and the INVOKE forward all render it
    /// here, so no consumer spells either arm itself.</summary>
    public static string OmittedTest(OmittedProbe probe) => probe switch
    {
        OmittedProbe.Carrier c => $"{c.CarrierField}.IsNull",
        OmittedProbe.MethodFlag m => m.FlagParam,
    };

    /// <summary>Emit GOBACK (ISO §2023:14.9.18): move the RETURNING source into the header RETURNING item (GR2 — the
    /// activation result), stage a RAISING exception condition for the activator (the EC model — picked up at
    /// the activating statement's pickup, and never raised when the activator emitted none), then return to
    /// THIS program's activation entry (<see cref="DispatchState.ReturnToActivator"/>: directly, or by <see cref="ProgramReturn"/>),
    /// returning control to the activator (called program) or ending the run unit (main program, GR3).</summary>
    public bool EmitGoback(BoundGoback g)
    {
        var w = ctx.Writer;
        if (TerminationNodes.TryGoback(ctx, dispatch, ec, g, out var before, out var after))
        {
            foreach (var node in before) w.Node(node);
            if (g.ReturningMove is { } returning) move.Emit(returning);
            foreach (var node in after) w.Node(node);
            return true;
        }
        // §2023:14.9.18.4 GR6 — "If a GOBACK statement is executed within the range of a declarative procedure whose
        // USE statement contains the GLOBAL phrase and that USE statement is specified in the same program as
        // the GOBACK statement, the EC-FLOW-GLOBAL-GOBACK exception condition is set to exist." This is the
        // RUN-TIME half of the rule pair whose syntax half (§2023:14.9.18.3 SR1) the binder refuses; GR6 governs
        // LEGAL source — a GOBACK in an ordinary paragraph a global declarative PERFORMs — so it cannot be
        // decided at bind time. The raise is FIRST: the condition exists when the statement is
        // executed, and with checking enabled and no applicable handler §2023:14.6.13.1.3 #7 terminates the run unit
        // before the return happens. With checking off the helper returns and the GOBACK proceeds.
        // ⛔ CHECKING-GATED at EMIT, like every other raise site: with the name not enabled at this statement the
        // condition is not raised at all (§2023:14.6.13.1.1) and a declarative-bearing program that never names it
        // keeps byte-identical generated source — which also keeps the raise out of an EC-FREE group, whose
        // generated file carries no ExceptionState using.
        if (ctx.Element.InGlobalDeclarativeRangeTest is { } inGlobalRange && ec.EnabledHere("EC-FLOW-GLOBAL-GOBACK"))
            w.Line($"if ({inGlobalRange}) {RuntimeApi.Access.ExceptionStateFlowGlobalGobackError}({CsLiteral(TerminationNodes.GlobalGobackDetail)});");
        // §2002:14.8.17.3 GR1/GR3: a GOBACK in a function, or in a program under a calling element, "operates as if
        // executing" the EXIT FUNCTION / EXIT PROGRAM statement, so it also sets EC-FLOW-GLOBAL-EXIT (§2002:14.8.13.3 GR2). A
        // GOBACK in a main program operates as STOP (GR2) and sets nothing; `__asCalled` is true in every function activation.
        EmitFlowGlobalExit(TerminationNodes.GobackAsExit, calledOnly: true);
        // The move was BOUND by CallBinder.BindGoback into the header's RETURNING item. A RETURNING
        // source with no such item has no move: the binder folded it into Status (the main-program exit status),
        // emitted below with the written status phrase.
        if (g.ReturningMove is { } rm)
            move.Emit(rm);
        if (g.Raising is { } r)
            // §2023:14.9.18.4 GR3 (the P13 review C3 fix): in a program NOT under the control of a calling runtime
            // element, GOBACK operates as STOP and "a RAISING phrase, if specified, is ignored" — so the staging
            // (including the checking-off fatal termination arm) is __asCalled-gated, exactly like EmitExitProgram.
            using (w.Block("if (__asCalled)   // §2023:14.9.18.4 GR1b/GR3 — a main-program GOBACK ignores RAISING"))
                EmitRaisingStage(r, "GOBACK");
        // GOBACK … WITH {NORMAL|ERROR} STATUS [value] (§2023:14.9.18.4 GR10): the status reaches the OS ONLY in a main
        // program (GR3 — a called-program GOBACK returns to the activator, GR2, so its status phrase is inert);
        // guard on __asCalled, the same activation flag EmitExitProgram uses.
        if (g.Status is { } st)
            w.Line($"if (!__asCalled) {RuntimeApi.SetExitStatus(num.ExitStatus(st))};   // §2023:14.9.18.4 GR3/GR10 — a main program passes the status");
        w.Line($"{dispatch.ReturnToActivator(inMethod: false)}   // return to the activator; in a main program ≡ STOP (ISO §2023:14.9.18.4 GR2/GR3)");
        return true;
    }

    /// <summary>The EC-FLOW-GLOBAL-EXIT raise (§2002:14.8.13.3 GR2, §2014:14.9.13.3 GR2): "If an EXIT statement is executed within the
    /// range of a declarative procedure whose USE statement contains the GLOBAL phrase and that USE statement is specified in the same
    /// function, method, or program as the function format, method format, or program format EXIT statement respectively, the
    /// EC-FLOW-GLOBAL-EXIT exception condition is set to exist." The ONE test of "within the range" is
    /// <see cref="ElementEmissionScope.InGlobalDeclarativeRangeTest"/>, the same as GOBACK's GR6. ⛔ CHECKING-GATED at EMIT: <see cref="EcEmitter.EnabledHere"/>
    /// is false from 2023, whose binder declares no such raise (<c>DialectBehavior.FlowGlobalExitIsNeverSet</c>), so a 2023 program
    /// keeps byte-identical generated source. <paramref name="calledOnly"/> is a GOBACK's own gate: it is an EXIT only when it returns
    /// to an activator (a function always does; a program does while <c>__asCalled</c>).</summary>
    private void EmitFlowGlobalExit(string statement, bool calledOnly)
    {
        if (ctx.Element.InGlobalDeclarativeRangeTest is not { } inGlobalRange || !ec.EnabledHere("EC-FLOW-GLOBAL-EXIT"))
            return;
        string called = calledOnly ? "__asCalled && " : "";
        ctx.Writer.Line($"if ({called}({inGlobalRange})) {RuntimeApi.Access.ExceptionStateFlowGlobalExitError}({CsLiteral(TerminationNodes.GlobalExitDetail(statement))});");
    }

    /// <summary>Emit EXIT PROGRAM [RAISING …] (ISO §2023:14.9.14 Format 2): GR2 — in a program NOT under the control
    /// of a calling runtime element the statement is CONTINUE and "no exception condition is raised even if the
    /// RAISING phrase is specified", so BOTH the staging and the return are <c>__asCalled</c>-gated; GR3 — in a
    /// called program it returns per the GOBACK rules, staging the RAISING condition for the activator.</summary>
    public void EmitExitProgram(BoundExitProgram ep)
    {
        var w = ctx.Writer;
        // §2002:14.8.13.3 GR2 / §2014:14.9.13.3 GR2: FIRST, like GOBACK's GR6 — the condition exists when the statement
        // is executed, before GR6's return. __asCalled-gated: in a program not under a calling runtime element GR5 treats the statement as
        // CONTINUE and "No exception condition is raised" (§2002:14.8.13.3 GR5, §2014:14.9.13.3 GR5), the more specific rule.
        if (TerminationNodes.TryExitProgram(ctx, dispatch, ec, debug, ep, out var nodes))
        {
            foreach (var node in nodes) w.Node(node);
            return;
        }
        EmitFlowGlobalExit(TerminationNodes.ExitProgram, calledOnly: true);
        if (ep.Raising is null)
        {
            using (w.Block("if (__asCalled)   // ISO §2023:14.9.14.4 GR2: CONTINUE in a non-called program; GR3: return in a called one"))
            {
                debug.LandBeforeTransfer();   // the return is the transfer: the enclosing statements' after-statement debugging sections run first
                w.Line(dispatch.ReturnToActivator(inMethod: false));
            }
            return;
        }
        using (w.Block("if (__asCalled)   // GR2 — a non-called program raises nothing, even with RAISING"))
        {
            debug.LandBeforeTransfer();
            EmitRaisingStage(ep.Raising, "EXIT PROGRAM");
            w.Line($"{dispatch.ReturnToActivator(inMethod: false)}   // return to the activator (ISO §2023:14.9.14.4 GR3)");
        }
    }

    /// <summary>Stage a <c>RAISING</c> phrase's exception condition for the ACTIVATOR (ISO §2023:14.9.18.4 GR1b) /
    /// §2023:14.9.14.4 GR3 — consumed by the activating statement's pickup; the staging names the activating
    /// ACTIVATION, so when that activator emitted no pickup nothing else can take it.
    /// Staging is UNCONDITIONAL and raises nothing here.
    /// <para>⛔ IT DOES NOT BRANCH ON A BIND-TIME <c>Enabled</c> FLAG: THAT FLAG IS THIS ELEMENT'S OWN
    /// <c>&gt;&gt;TURN</c> STATE. GR1 b) names one element and it is the other one: "an exception
    /// condition is raised in the activating runtime element if checking for that exception condition is enabled
    /// in the activating runtime element". A branch on it would make a declarative in an activator that enables the condition never
    /// run when the callee has it off, and one in an activator that DISABLES it run when the callee has it
    /// on — both directions occur inside a single compilation group, which §2023:7.3.25.4 GR6/GR8 allow
    /// because a TURN directive scopes to the statements that FOLLOW IT IN THE COMPILATION GROUP. The disabled +
    /// fatal arm would additionally terminate the run unit from inside the CALLEE citing §2023:14.6.13.1.3 #8; that rule's
    /// latitude governs a fatal condition that already EXISTS, and GR1 b) stops one coming into existence in an
    /// unchecked activator at all — the same misapplication <c>ProgramTable.ApplyPropagationDefault</c>
    /// avoids on the runtime side.</para></summary>
    public void EmitRaisingStage(BoundRaising r, string verb)
    {
        var w = ctx.Writer;
        if (r.ObjectSource is { } os)
        {
            // The exception-OBJECT leg (§2023:14.9.18.4 GR1b.2; the EC-OO wave): objects are not TURN-gated
            // (§2023:7.3.25 takes names only); the activator's §2023:14.6.13.1.5 rules decide.
            w.Line($"{RuntimeApi.Access.ExceptionStateSetPropagatingObject}({RuntimeApi.AsExceptionObject(PlaceRenderer.Read(os))});   // {verb} RAISING identifier-1 — staged for the activator");
            return;
        }
        if (r.IsLast)
        {
            // §2023:14.9.18.4 GR1b.3: the name is the run-unit last exception status (GR1b3b — a clear status stages
            // nothing), and GR1b3a substitutes EC-RAISING-NOT-SPECIFIED for a level-3 EC-USER condition the
            // containing element's PD-header RAISING phrase does not name. That list crosses to the RUNTIME
            // because only the runtime knows which name is being propagated; the membership test is written
            // ONCE, there, over the names themselves.
            string names = r.PdRaising is { Count: > 0 } pdr
                ? $"new[] {{ {string.Join(", ", pdr.Select(CsLiteral))} }}"
                : "null";
            string loc = r.WithLocation
                ? $", {CsLiteral(r.StatementName!)}, {CsLiteral(r.Location!)}"
                : "";
            // An OBJECT status is admitted only when the header's RAISING phrase names its class or an interface it
            // implements (§2023:14.6.13.1.5 item 1 — the one census, ElementEmissionScope.PdRaisingObjectCsTypes); otherwise the GOBACK
            // is "as if EXCEPTION EC-OO-EXCEPTION were specified".
            w.Line($"{RuntimeApi.Access.ExceptionStateSetPropagatingLast}({ec.ObjectApplicableTest($"{RuntimeApi.Access.ExceptionStateExceptionObject}")}, {names}{loc});"
                + "   // RAISING LAST EXCEPTION (§2023:14.9.18.4 GR1b.3.a — the PD-header RAISING list is GR1b3a's operand; §2023:14.6.13.1.5 item 1 for an object)");
            return;
        }
        // kb/Work R07: the §2023:15.32.3 RV2 / §2023:15.30.3 RV2 operands travel WITH the staged condition and are applied by
        // the activator-side raise, when THIS name's TURN said WITH LOCATION. §2023:7.3.25.4 GR7 keys them on the
        // directive governing the SOURCE STATEMENT ("all information necessary to identify a source statement …
        // is made available to the run unit"), and that statement is this GOBACK/EXIT — so the RAISING element's
        // own fold is the right one here even though the RAISE happens in the activator. Without LOCATION the
        // two-arg call stages null-null and the activator's Set falls back to ITS ambient statement context,
        // which is the §2023:14.6.13.1.3 #6 reading: the condition is raised as if by a RAISE at the end of the
        // activating statement.
        w.Line(r.WithLocation
            ? $"{RuntimeApi.Access.ExceptionStateSetPropagating}({CsLiteral(r.EcName!)}, {(r.Fatal ? "true" : "false")}, "
              + $"{CsLiteral(r.StatementName!)}, {CsLiteral(r.Location!)});   // staged for the activator (§2023:14.9.18.4 GR1b)"
            : $"{RuntimeApi.Access.ExceptionStateSetPropagating}({CsLiteral(r.EcName!)}, {(r.Fatal ? "true" : "false")});   // staged for the activator (§2023:14.9.18.4 GR1b)");
    }
}
