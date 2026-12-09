## R2 batch 1h (pin 9e65164eb3a9): 1 finding on this note

### `procedure-binding-5--architecture--f1#4` (finding, move-and-rename, votes upheld/upheld/upheld)

**Finding:** OoBinder.InlineInvocation.cs holds the INVOKE statement's own site abstraction (InvocationSite, InvocationArg), which OoBinder.cs's INVOKE path reads at 11 members; DESIGN-architecture-review §8.3's 'partial becomes InlineInvocationBinder' move would carry them into the inline binder

**Rule:** file name equals its type and a partial splits only along its named concern (DESIGN-architecture-review §8.2 rules 3 and 4); DESIGN-architecture-review §8.3's OoBinder row (R0-0014, PB2303): 'each extracted binder exposes its partial's entry'

**Scenario:** InvocationSite.OfInvokeStatement is called from OoBinder.OoBindInvoke (OoBinder.cs:211), and InvocationSite / InvocationArg are the parameter types of OoBindByReceiver, OoBindNullInvoke, OoScreenNullReceiverArgument, OoBindClassInvoke, OoBindStandardInvoke, OoBindInstanceInvoke, OoBindDeferredInvoke, OoBindInvocationArg and the universal path (OoBinder.cs:376-1659). Both forms share them by design (ISO/IEC 1989:2023 8.4.3.4.4 GR1 defines the inline form as an INVOKE). Executed as written, PB2303's extract moves the file's contents to InlineInvocationBinder, so the INVOKE statement's binder would depend on the inline-invocation binder for its own argument model, the reverse of GR1's direction; leaving them behind leaves a file named for no type it declares. A reader looking for the INVOKE argument model opens OoBinder.cs and does not find it

**Target:** InvocationArg and InvocationSite move to their own file (Binding/Procedure/Verbs/InvocationSite.cs, the family file of the invocation-site model) before PB2303 extracts InlineInvocationBinder, which then holds only OoBindInlineInvocation, the probe members (InvokedMethodsOf, ProbedRoster, ViewRoster, ViewTarget) it owns, RefuseUniversalInlineReceiver and OoInlineInvocationOperand; PB2303's step list names the move

**Finding sites (the pin's):** src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/OoBinder.InlineInvocation.cs:32-166 (InvocationArg, InvocationSite); src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/OoBinder.cs:211 (OoBinder.OoBindInvoke); src/WiseOwl.Cobol.Compiler/Binding/Procedure/Verbs/OoBinder.cs:376-1659 (OoBindByReceiver ... OoBindInvocationArg)

The finding is about this note's own target: OoBinder.InlineInvocation.cs holds InvocationSite and InvocationArg, which the INVOKE path in OoBinder.cs reads at eleven members, so the extraction of InlineInvocationBinder as the section 8.3 row words it would carry them into the inline binder. The finding moves them to a file of their own before the extraction. It is recorded here and not filed apart. Of the 2 members the findings name, 2 appear by name in the files the sites name on the tree after the pin. The sites are the pin's.
