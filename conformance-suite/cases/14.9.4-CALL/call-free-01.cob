*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb130-call-content-literal-format1
*> rules: [FMT-14.9.4.2]
*> portable: unverified
*>---
      *> ISO 14.9.4.2 Format 1's BY CONTENT prints `{ identifier-2 } ...` and nothing else - a literal
      *> operand belongs to Format 2 (the AS phrase). The old guard rejected expression operands and let
      *> the literal arm through (kb/Work PB130).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB130NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN.
           CALL "X" USING BY CONTENT "AB"
           STOP RUN.
*>--- test
*> id: pb239-call-address-identifier-at-85
*> rules: [FMT-14.9.4.2]
*> portable: unverified
*>---
      *> kb/Work PB239 - the address-identifier (ISO 8.4.3.1.2 identifier
      *> Format 9 - ADDRESS OF identifier-1 / ADDRESS OF PROGRAM) arrived in
      *> COBOL-2002 with the pointer classes, so the CALL argument 14.9.4.3
      *> SR3 names is an introduction gate below 2002 (COBOL0900). This
      *> program uses nothing else past COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB239N85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB239N8S" USING BY CONTENT ADDRESS OF X
           STOP RUN.
*>--- test
*> id: pb239-call-as-phrase-at-85
*> rules: [FMT-14.9.4.2]
*> portable: unverified
*>---
      *> kb/Work PB239 (the FMT-14.9.4.2 re-measure) - the CALL AS phrase
      *> selects ISO 14.9.4.2 Format 2, the program-prototype CALL, which
      *> arrived in COBOL-2002 with program prototypes (8.9 reserves NESTED
      *> from 2002). An 85 compile accepted this program silently; it is now
      *> an introduction gate (COBOL0900). Nothing else here is post-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB239A85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB239A8I" AS NESTED USING X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB239A8I.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(6).
       PROCEDURE DIVISION USING L.
       MAIN.
           EXIT PROGRAM.
       END PROGRAM PB239A8I.
       END PROGRAM PB239A85.
*>--- test
*> id: pb3996-call-format1-omitted-bare
*> rules: [FMT-14.9.4.2]
*> portable: unverified
*>---
      *> ISO 14.9.4.2 Format 1 (Program) prints its USING phrase as
      *> `[ BY REFERENCE ] { identifier-2 } ...` or `BY CONTENT { identifier-2 } ...`:
      *> the word OMITTED appears only in Format 2 (program-prototype). A CALL with
      *> literal-1 and no AS phrase is Format 1, so the bare OMITTED argument is
      *> illegal source (kb/Work PB3996). The binder narrowed every other Format-2-only
      *> spelling and missed this arm.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3996NA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           CALL "OTHER" USING W OMITTED
           STOP RUN.
*>--- test
*> id: pb3996-call-format1-omitted-by-content
*> rules: [FMT-14.9.4.2]
*> portable: unverified
*>---
      *> ISO 14.9.4.2 Format 1 (Program) prints `BY CONTENT { identifier-2 } ...`, and
      *> the BY CONTENT phrase's transitivity (14.9.4.4 GR5) does not make OMITTED an
      *> identifier-2: in `USING BY CONTENT W OMITTED` the second operand is the bare
      *> OMITTED argument, which only Format 2 (program-prototype) prints. A CALL with
      *> literal-1 and no AS phrase is Format 1, so the statement is illegal source
      *> (kb/Work PB3996).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3996NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           CALL "OTHER" USING BY CONTENT W OMITTED
           STOP RUN.
*>--- test
*> id: pb3996-call-format1-omitted-by-reference
*> rules: [FMT-14.9.4.2]
*> portable: unverified
*>---
      *> ISO 14.9.4.2 Format 1 (Program) prints `[ BY REFERENCE ] { identifier-2 } ...`:
      *> OMITTED is not one of its operands. Format 2 (program-prototype) prints
      *> `[ BY REFERENCE ] { identifier-2 | OMITTED }`. A CALL with literal-1 and no AS
      *> phrase is Format 1, so `BY REFERENCE OMITTED` is illegal source (kb/Work PB3996).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3996NR.
       PROCEDURE DIVISION.
       MAIN.
           CALL "OTHER" USING BY REFERENCE OMITTED
           STOP RUN.
*>--- test
*> id: pb46-call-format1-content-expression
*> rules: [FMT-14.9.4.2]
*> portable: unverified
*>---
      *> ISO 14.9.4.2 Format 1's BY CONTENT is `{ identifier-2 } ...` and nothing
      *> else. The expression operand belongs to FORMAT 2, which the AS phrase
      *> selects - so widening the shared callByContent GRAMMAR rule alone would
      *> have traded a rejection of legal Format-2 source for an acceptance of
      *> illegal Format-1 source. PB46's note refused that trade and was right to;
      *> the rule is parsed wide and narrowed here by whether AS was written.
      *> pb46_call_format2_as_nested assertion 5 is the same operand made legal by
      *> adding `AS NESTED`.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB46F1EXPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB46F1IN" USING BY CONTENT N + 1.
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB46F1IN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC S9(4).
       PROCEDURE DIVISION USING P.
       M.
           DISPLAY "GOT " P.
       END PROGRAM PB46F1IN.
       END PROGRAM PB46F1EXPR.
*>--- test
*> id: pb3996_call_format2_omitted
*> rules: [FMT-14.9.4.2, GR-14.9.4.4-11]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO 14.9.4.2 Format 2 (program-prototype) prints `[ BY REFERENCE ]
      *> { identifier-2 | OMITTED }`, bare or under BY REFERENCE: the control for the
      *> Format 1 refusals (kb/Work PB3996). 14.9.4.4 GR11: an OMITTED phrase makes
      *> "the omitted-argument condition for that parameter evaluate to true in the
      *> called program". 14.9.4.3 SR24: the callee's formal is OPTIONAL.
      *> EXPECTED, DERIVED FROM THE RULES: calls 1 and 2 omit B (bare, then BY
      *> REFERENCE), call 3 supplies it.
      *> kb/Work PB2103 - 12.3.8.3 SR14: PB3996CE's definition follows the REPOSITORY paragraph, so it is not "specified
      *> previously"; the program prototype definition ahead of every unit (10.6.2 SR1) supplies GR10 b)'s details.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3996CE IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 B PIC X(4).
       PROCEDURE DIVISION USING A OPTIONAL B.
       END PROGRAM PB3996CE.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3996OK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB3996CE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB3996CE" AS PB3996CE USING W OMITTED
           CALL "PB3996CE" AS PB3996CE USING BY REFERENCE W BY REFERENCE OMITTED
           CALL "PB3996CE" AS PB3996CE USING W W
           STOP RUN.
       END PROGRAM PB3996OK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3996CE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 B PIC X(4).
       PROCEDURE DIVISION USING A OPTIONAL B.
       MAIN.
           DISPLAY "A=" A
           IF B IS OMITTED
               DISPLAY "B OMITTED"
           ELSE
               DISPLAY "B=" B
           END-IF
           GOBACK.
       END PROGRAM PB3996CE.
*>--- test
*> id: call_by_reference_formal_passed_on
*> rules: [GR-14.2.3-8, GR-14.9.4.4-3]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB4768 - a formal passed on BY REFERENCE through a deep recursion is the SAME storage at every level.
      *> Derived from ISO/IEC 1989:2023:
      *>   cite.py --check 14.2.3 "the activated runtime element operates as if the formal parameter occupies the
      *>     same storage area as the argument" -> OK 8): at every level L-A is the driver's X, however many levels
      *>     passed it on, so a store through it at the deepest level reaches X.
      *>   cite.py --check 14.9.4.4 "the EC-PROGRAM-RESOURCES exception condition is set to exist, the program
      *>     call is not successful, and execution continues" -> OK 3) c): the CALL at the deepest level fails, its
      *>     declarative runs, RESUME AT NEXT STATEMENT returns control, and the run CONTINUES - it neither ends
      *>     nor crashes.
      *> Each chain recurses (through the formal, never a copy of it) until a level's CALL cannot activate (the one
      *> resource checked is the stack an activation needs, docs/CONFORMANCE.md DOC-A.1-14), so the depth is the
      *> implementor's and no line below prints it. DERIVATION of every .out line, once per chain (DPX: PIC X(4),
      *> DPN: PIC 9(4), DPC: PIC 9(4) COMP):
      *>   DECL EC-PROGRAM-RESOURCES   the failing level's declarative (EXCEPTION-STATUS names the condition).
      *>   AT-FAIL L-A=<v>             control returned to the failing level after its CALL: L-A still holds the
      *>                               driver's value (ABCD / 1234), read through every level that passed it on.
      *>   BACK X=<w>                  the failing level stored the new value into L-A; every level returned, and the
      *>                               driver's own item holds it (GR8: the same storage area).
       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CBRP-DRV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XA PIC X(4) VALUE "ABCD".
       01 XN PIC 9(4) VALUE 1234.
       01 XC PIC 9(4) COMP VALUE 1234.
       PROCEDURE DIVISION.
       P.
           CALL "CBRP-DPX" USING XA
           DISPLAY "BACK X=" XA
           CALL "CBRP-DPN" USING XN
           DISPLAY "BACK X=" XN
           CALL "CBRP-DPC" USING XC
           DISPLAY "BACK X=" XC
           STOP RUN.
       END PROGRAM CBRP-DRV.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CBRP-DPX RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9(9) VALUE 0.
       01 FAIL-DEPTH PIC 9(9) VALUE 0.
       LOCAL-STORAGE SECTION.
       01 MY-DEPTH PIC 9(9).
       LINKAGE SECTION.
       01 L-A PIC X(4).
       PROCEDURE DIVISION USING L-A.
       DECLARATIVES.
       H-DP SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-RESOURCES.
       H-DP-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS
           MOVE DEPTH TO FAIL-DEPTH
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P.
           ADD 1 TO DEPTH
           MOVE DEPTH TO MY-DEPTH
           CALL "CBRP-DPX" USING L-A
           IF MY-DEPTH = FAIL-DEPTH
               DISPLAY "AT-FAIL L-A=" L-A
               MOVE "WXYZ" TO L-A
           END-IF
           SUBTRACT 1 FROM DEPTH
           GOBACK.
       END PROGRAM CBRP-DPX.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CBRP-DPN RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9(9) VALUE 0.
       01 FAIL-DEPTH PIC 9(9) VALUE 0.
       LOCAL-STORAGE SECTION.
       01 MY-DEPTH PIC 9(9).
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       PROCEDURE DIVISION USING L-A.
       DECLARATIVES.
       H-DP SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-RESOURCES.
       H-DP-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS
           MOVE DEPTH TO FAIL-DEPTH
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P.
           ADD 1 TO DEPTH
           MOVE DEPTH TO MY-DEPTH
           CALL "CBRP-DPN" USING L-A
           IF MY-DEPTH = FAIL-DEPTH
               DISPLAY "AT-FAIL L-A=" L-A
               MOVE 4321 TO L-A
           END-IF
           SUBTRACT 1 FROM DEPTH
           GOBACK.
       END PROGRAM CBRP-DPN.

       >>TURN EC-PROGRAM CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CBRP-DPC RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9(9) VALUE 0.
       01 FAIL-DEPTH PIC 9(9) VALUE 0.
       LOCAL-STORAGE SECTION.
       01 MY-DEPTH PIC 9(9).
       LINKAGE SECTION.
       01 L-A PIC 9(4) COMP.
       PROCEDURE DIVISION USING L-A.
       DECLARATIVES.
       H-DP SECTION.
           USE AFTER EXCEPTION CONDITION EC-PROGRAM-RESOURCES.
       H-DP-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS
           MOVE DEPTH TO FAIL-DEPTH
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P.
           ADD 1 TO DEPTH
           MOVE DEPTH TO MY-DEPTH
           CALL "CBRP-DPC" USING L-A
           IF MY-DEPTH = FAIL-DEPTH
               DISPLAY "AT-FAIL L-A=" L-A
               MOVE 4321 TO L-A
           END-IF
           SUBTRACT 1 FROM DEPTH
           GOBACK.
       END PROGRAM CBRP-DPC.
*>--- test
*> id: pb133_instance_restore
*> rules: [GR-14.9.4.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB133 - the registry's instance slot must be RESTORED when a nested activation ends:
      *> contained programs reach their container's frame through it, so after IR(d2) returns, a containee
      *> activated by the still-running IR(d1) must alias d1's automatic data (14.6.2.3.2 - LOCAL-STORAGE
      *> is per-activation), not the dead d2 frame's. LS-X is GLOBAL level-1 LOCAL-STORAGE (13.18.27.3
      *> SR1b - kb/Work PB163 made the LS section's GLOBAL entries register at all), read by the contained
      *> PB133IC. Derived trace: d1 tags its frame LS-X=1, recurses; d2 tags LS-X=2, activates IC ->
      *> C-SEES=0002; d2 returns (slot restored to the d1 frame); d1 activates IC -> C-SEES=0001. The old
      *> runtime left the d2 frame in the slot and printed 0002 twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB133M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-D PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB133IR" USING WS-D
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB133IR RECURSIVE.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 LS-X GLOBAL PIC 9(4) VALUE 0.
       01 D2 PIC 9.
       LINKAGE SECTION.
       01 D PIC 9.
       PROCEDURE DIVISION USING D.
       P.
           MOVE D TO LS-X
           IF D < 2
               COMPUTE D2 = D + 1
               CALL "PB133IR" USING D2
           END-IF
           CALL "PB133IC"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB133IC.
       PROCEDURE DIVISION.
       Q.
           DISPLAY "C-SEES=" LS-X
           GOBACK.
       END PROGRAM PB133IC.
       END PROGRAM PB133IR.
       END PROGRAM PB133M.
*>--- test
*> id: pb36_module_name_invoke_activation
*> rules: [GR-14.9.4.4-1, GR-14.9.23.4-1, RV-15.65.4-4, RV-15.65.4-7, RV-15.65.4-9]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO 15.65.4 r5 - "If the ACTIVATING keyword is specified and the function
      *> is in a COBOL main program, then the returned value shall be a single
      *> space... If the function is not specified in a main program, then the
      *> returned value is the name of the runtime element that activated the
      *> currently running runtime element. This may be by a CALL statement, AN
      *> INVOKE STATEMENT, a function reference, or an inline invocation."
      *>
      *> FOUR activation mechanisms are named. INVOKE was not among the implemented
      *> ones (fix-queue PB36), and a method is not a registry node, so inside a
      *> method NO frame existed at all. The consequences were three wrong answers:
      *>   CURRENT     returned the CALLER's name, not the running element (r7)
      *>   ACTIVATING  returned the SINGLE SPACE r5 reserves for a MAIN PROGRAM -
      *>               the method claimed to be one
      *>   STACK       omitted the method entirely (r9)
      *>
      *> THE FORMER JUSTIFICATION CITED REAL RULES THAT DO NOT GOVERN: r3 is about
      *> elements that are NOT COBOL runtime elements, and r4 is about the FORM of
      *> the name - it even lists "method-id" among the forms an implementor may
      *> return, which presumes the element is on the stack. Latitude over which
      *> name string, never over whether the frame exists.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB36MNFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(4).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       F.
           DISPLAY "F-CUR=[" FUNCTION MODULE-NAME(CURRENT) "]".
           DISPLAY "F-ACT=[" FUNCTION MODULE-NAME(ACTIVATING) "]".
           MOVE 1 TO L-R.
           GOBACK.
       END FUNCTION PB36MNFN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB36MODNAME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CPB36MN
           FUNCTION PB36MNFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CPB36MN.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
      *> The MAIN program: r5's single space, r7 CURRENT, r10 TOP-LEVEL.
           DISPLAY "P-CUR=[" FUNCTION MODULE-NAME(CURRENT) "]".
           DISPLAY "P-ACT=[" FUNCTION MODULE-NAME(ACTIVATING) "]".
           DISPLAY "P-STACK=[" FUNCTION MODULE-NAME(STACK) "]".
      *> INVOKE - the mechanism that was missing.
           INVOKE CPB36MN "NEW" RETURNING O.
           INVOKE O "SHOW".
      *> A FUNCTION REFERENCE - r5's third mechanism, already correct; kept as the
      *> regression that proves the fix did not disturb it.
           COMPUTE R = FUNCTION PB36MNFN(1).
      *> THE FRAME MUST POP. A leaked frame makes every later MODULE-NAME read one
      *> element too deep, which is why the emitted push sits in a try/finally.
           DISPLAY "AFTER-CUR=[" FUNCTION MODULE-NAME(CURRENT) "]".
           DISPLAY "AFTER-STACK=[" FUNCTION MODULE-NAME(STACK) "]".
           CALL "PB36MNSUB".
           CALL "PB36MNREC".
           STOP RUN.
       END PROGRAM PB36MODNAME.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB36MNSUB.
       PROCEDURE DIVISION.
       S.
      *> A CALL - r5's first mechanism, already correct.
           DISPLAY "C-CUR=[" FUNCTION MODULE-NAME(CURRENT) "]".
           DISPLAY "C-ACT=[" FUNCTION MODULE-NAME(ACTIVATING) "]".
           DISPLAY "C-STACK=[" FUNCTION MODULE-NAME(STACK) "]".
           GOBACK.
       END PROGRAM PB36MNSUB.

      *> ⛔ THE RECURSION WITNESS, AND THE REASON THE COLLAPSE HAD TO GO. Three
      *> nested activations of ONE RECURSIVE program are three runtime elements.
      *> The old builder collapsed consecutive frames sharing a compilation unit
      *> and reported `PB36MNREC;PB36MODNAME; ` - one entry for three activations -
      *> while ACTIVATING in the same frame correctly answered PB36MNREC. STACK and
      *> ACTIVATING contradicted each other on plain COBOL with no OO in sight, and
      *> a stack list that silently drops recursion depth is worse than a visible
      *> repeat: the repeat can be read, the missing frames cannot.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB36MNREC RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       R.
           ADD 1 TO D.
           IF D < 3
               CALL "PB36MNREC"
           ELSE
               DISPLAY "R-ACT=[" FUNCTION MODULE-NAME(ACTIVATING) "]"
               DISPLAY "R-STACK=[" FUNCTION MODULE-NAME(STACK) "]"
           END-IF.
           GOBACK.
       END PROGRAM PB36MNREC.

       IDENTIFICATION DIVISION.
       CLASS-ID. CPB36MN INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       M.
      *> r7 CURRENT = the outermost element of the compilation unit running, i.e.
      *> the CLASS. r5 ACTIVATING = the invoking program. r10 TOP-LEVEL is
      *> unaffected by the method frame. r9 STACK now carries the method's unit.
           DISPLAY "I-CUR=[" FUNCTION MODULE-NAME(CURRENT) "]".
           DISPLAY "I-ACT=[" FUNCTION MODULE-NAME(ACTIVATING) "]".
           DISPLAY "I-TOP=[" FUNCTION MODULE-NAME(TOP-LEVEL) "]".
           DISPLAY "I-STACK=[" FUNCTION MODULE-NAME(STACK) "]".
           INVOKE SELF "DEEPER".
       END METHOD SHOW.
       METHOD-ID. DEEPER.
       PROCEDURE DIVISION.
       M.
      *> A METHOD ACTIVATED BY A METHOD. ACTIVATING names the invoking METHOD;
      *> r4 permits the method-id form, and it is the more informative choice.
           DISPLAY "D-ACT=[" FUNCTION MODULE-NAME(ACTIVATING) "]".
      *> r9 builds STACK from the OTHER keywords: entry 1 is CURRENT, every entry
      *> after it is "the names of the runtime elements that would have been
      *> returned if the ACTIVATING keyword were specified within the previous
      *> module in the list", the penultimate is TOP-LEVEL and the last is a single
      *> space. So the second entry must be SHOW - the same answer D-ACT gives one
      *> line above. It used to be the CLASS, because the builder collapsed
      *> consecutive frames sharing a compilation unit; owner decision 2026-08-05
      *> removed that collapse (see PB36MNREC above for why).
           DISPLAY "D-STACK=[" FUNCTION MODULE-NAME(STACK) "]".
           GOBACK.
       END METHOD DEEPER.
       END OBJECT.
       END CLASS CPB36MN.
*>--- test
*> id: pb133_omitted_transitive
*> rules: [GR-14.9.4.4-11, GR-14.9.4.4-12]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB133 wave C - ISO 8.8.4.8 GR1c: the omitted-argument condition is true when "the
      *> argument corresponding to data-name-1 is itself a formal parameter for which the omitted-argument
      *> condition is true". S1 forwards its omitted OPTIONAL formal to S2 - the carrier-resident formal
      *> forwards its CARRIER, so presence rides with it (and 14.9.4.4 GR12's as-an-argument exception
      *> holds: the forwarding reference raises nothing). The present formal forwards its aliased value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OM7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING W-A OMITTED
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       PROCEDURE DIVISION USING L-A OPTIONAL L-B.
       P.
           CALL "S2" AS NESTED USING L-A L-B
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M-A PIC 9(4).
       01 M-B PIC 9(4).
       PROCEDURE DIVISION USING M-A OPTIONAL M-B.
       Q.
           DISPLAY "A2=" M-A
           IF M-B IS OMITTED DISPLAY "B2-TRANSITIVE-OMITTED" END-IF
           GOBACK.
       END PROGRAM S2.
       END PROGRAM S1.
       END PROGRAM OM7.
