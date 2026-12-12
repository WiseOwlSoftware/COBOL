*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb408_raising_enablement_locus
*> rules: [GR-14.9.14.4-3, GR-14.9.18.4-1]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB408 - ISO 14.9.18.4 GR1 b): "If the RAISING phrase is specified, an
      *> exception condition is raised in the activating runtime element IF CHECKING FOR
      *> THAT EXCEPTION CONDITION IS ENABLED IN THE ACTIVATING RUNTIME ELEMENT". One
      *> element, named twice - and it is the ACTIVATOR, never the element that wrote the
      *> RAISING phrase. 7.3.25.4 GR6/GR8 scope a >>TURN directive to the statements "that
      *> follow in the compilation group", so the four called elements below sit in a
      *> checking state the main program does not share, inside this one file.
      *>
      *> SUB1  activator ON  / callee OFF -> raised HERE: the activator's declarative runs.
      *> SUB2  activator OFF / callee ON  -> not raised at all (14.6.13.1.1: "if checking
      *>       for an exception that occurs is not enabled, no exception condition is
      *>       raised"), so the activator's matching declarative shall NOT run.
      *> SUB3  RAISING LAST, the name LISTED in the callee's procedure division header ->
      *>       GR1b3a first sentence: that condition is set to exist in the activator.
      *> SUB4  RAISING LAST, the name NOT listed -> GR1b3a third sentence: the
      *>       EC-RAISING-NOT-SPECIFIED condition is set to exist in the activator INSTEAD
      *>       of the EC-USER condition, so the EC-USER-PBON declarative shall NOT run.
      *>       Checking for EC-RAISING is not enabled here, so GR1 b) raises nothing and
      *>       execution continues (Table 13 would otherwise make it fatal).
      *> SUB5  the EXIT PROGRAM twin of SUB1, and SUB6 the twin of SUB2: 14.9.14.4 GR3
      *>       sends a called-program EXIT PROGRAM into the GOBACK rules, so the locus is
      *>       the same and both verbs stage through one site (kb/Work PB406).
      *> SUB3 and SUB4 differ ONLY in that header phrase; before PB408 they produced
      *> byte-identical output.
       >>TURN EC-USER-PBON CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB408M.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-ON SECTION. USE AFTER EXCEPTION CONDITION EC-USER-PBON.
       H-ON-P.
           DISPLAY "ACTIVATOR-CAUGHT-PBON".
           RESUME AT NEXT STATEMENT.
       H-OFF SECTION. USE AFTER EXCEPTION CONDITION EC-USER-PBOFF.
       H-OFF-P.
           DISPLAY "ACTIVATOR-CAUGHT-PBOFF".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           CALL "PB408S1".
           DISPLAY "AFTER-1".
           CALL "PB408S2".
           DISPLAY "AFTER-2".
           CALL "PB408S3".
           DISPLAY "AFTER-3".
           CALL "PB408S4".
           DISPLAY "AFTER-4".
           CALL "PB408S5".
           DISPLAY "AFTER-5".
           CALL "PB408S6".
           DISPLAY "AFTER-6".
           STOP RUN.
       END PROGRAM PB408M.

       >>TURN EC-USER-PBON CHECKING OFF
       >>TURN EC-USER-PBOFF CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB408S1.
       PROCEDURE DIVISION RAISING EC-USER-PBON.
       S1-P.
           DISPLAY "IN-SUB1".
           GOBACK RAISING EXCEPTION EC-USER-PBON.
       END PROGRAM PB408S1.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB408S2.
       PROCEDURE DIVISION RAISING EC-USER-PBOFF.
       S2-P.
           DISPLAY "IN-SUB2".
           GOBACK RAISING EXCEPTION EC-USER-PBOFF.
       END PROGRAM PB408S2.

       >>TURN EC-USER-PBON CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB408S3.
       PROCEDURE DIVISION RAISING EC-USER-PBON.
       DECLARATIVES.
       S3-H SECTION. USE AFTER EXCEPTION CONDITION EC-USER-PBON.
       S3-H-P.
           DISPLAY "IN-SUB3-DECL".
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       S3 SECTION.
       S3-P.
           RAISE EXCEPTION EC-USER-PBON.
           DISPLAY "NEVER-3".
       END PROGRAM PB408S3.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB408S4.
       PROCEDURE DIVISION.
       DECLARATIVES.
       S4-H SECTION. USE AFTER EXCEPTION CONDITION EC-USER-PBON.
       S4-H-P.
           DISPLAY "IN-SUB4-DECL".
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       S4 SECTION.
       S4-P.
           RAISE EXCEPTION EC-USER-PBON.
           DISPLAY "NEVER-4".
       END PROGRAM PB408S4.

       >>TURN EC-USER-PBON CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB408S5.
       PROCEDURE DIVISION RAISING EC-USER-PBON.
       S5-P.
           DISPLAY "IN-SUB5".
           EXIT PROGRAM RAISING EXCEPTION EC-USER-PBON.
       END PROGRAM PB408S5.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB408S6.
       PROCEDURE DIVISION RAISING EC-USER-PBOFF.
       S6-P.
           DISPLAY "IN-SUB6".
           EXIT PROGRAM RAISING EXCEPTION EC-USER-PBOFF.
*>--- test
*> id: pb5847_initial_exit_implicit_close_status
*> rules: [GR-14.9.14.4-3, GR-14.9.18.4-2, GR-14.9.5.4-9, GR-14.9.6.4-4]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
*> kb/Work PB5847. An EXIT PROGRAM in a called program proceeds as a
*> GOBACK (14.9.14.4 GR3), and for an initial program "an implicit CANCEL
*> statement referencing that program is executed upon return" (14.9.18.4
*> GR2), whose implicit CLOSE (14.9.5.4 GR9) updates the I-O status
*> (14.9.6.4 GR4). GST, a GLOBAL item of this container, holds 10 inside
*> the initial program after its read to the end (S 10) and 00 once it
*> returned (A 00 by EXIT PROGRAM, K 00 by GOBACK; 10 before the fix). The
*> next activation's OPEN OUTPUT gives 00, not 41 (O 00): the file was
*> closed. A file the initial program closed itself gets no implicit
*> CLOSE, so the 42 of its second CLOSE stands (B 42).
IDENTIFICATION DIVISION.
PROGRAM-ID. W5847J.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 GST PIC XX GLOBAL.
01 OP  PIC X GLOBAL.
PROCEDURE DIVISION.
    MOVE "E" TO OP
    CALL "W5847K"
    DISPLAY "A " GST
    MOVE "G" TO OP
    CALL "W5847K"
    DISPLAY "K " GST
    MOVE "N" TO OP
    CALL "W5847K"
    DISPLAY "B " GST
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. W5847K IS INITIAL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT KF ASSIGN TO "W5847K.DAT" FILE STATUS IS GST.
DATA DIVISION.
FILE SECTION.
FD KF.
01 KR PIC X(4).
PROCEDURE DIVISION.
    OPEN OUTPUT KF
    IF OP = "N"
        CLOSE KF
        CLOSE KF
        GOBACK
    END-IF
    DISPLAY "O " GST
    MOVE "KKKK" TO KR
    WRITE KR
    CLOSE KF
    OPEN INPUT KF
    READ KF AT END DISPLAY "UNEXPECTED EOF" END-READ
    READ KF AT END DISPLAY "S " GST END-READ
    IF OP = "E"
        EXIT PROGRAM
    END-IF
    GOBACK.
END PROGRAM W5847K.
END PROGRAM W5847J.
*>--- test
*> id: exit_perform_cycle
*> rules: [GR-14.9.14.4-5]
*> accept: [2002, 2023]
*> portable: unverified
*> main: yes
*>---
      *> CA32 (CONFORMANCE-FIX-QUEUE): EXIT PERFORM CYCLE inside an inline PERFORM VARYING passes control to
      *> the implicit CONTINUE preceding END-PERFORM (ISO 14.9.14.4 GR5b), so the VARYING augment + re-test
      *> STILL run. The VARYING augment is emitted as a trailing loop-body statement, so a bare C# continue
      *> would skip it — the buggy pre-fix behavior was an infinite loop (I stuck at 2 forever).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA32.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               IF I = 2
                   EXIT PERFORM CYCLE
               END-IF
               DISPLAY I
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
*>--- test
*> id: exit_perform_multilevel
*> rules: [GR-14.9.14.4-5]
*> accept: [2002, 2023]
*> portable: unverified
*> main: yes
*>---
      *> CA31 (CONFORMANCE-FIX-QUEUE): EXIT PERFORM (no CYCLE) inside a multi-level inline PERFORM VARYING
      *> leaves the WHOLE PERFORM (every AFTER level), ISO 14.9.14.4 GR5a. A multi-level VARYING lowers to
      *> nested loops, so a bare C# break would exit only the innermost — the buggy pre-fix output added the
      *> A=3 pass (11 12 13 21 31 32 33 DONE).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9.
       01 B PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM VARYING A FROM 1 BY 1 UNTIL A > 3
                     AFTER B FROM 1 BY 1 UNTIL B > 3
               IF A = 2 AND B = 2
                   EXIT PERFORM
               END-IF
               DISPLAY A B
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
*>--- test
*> id: pb405-exit-paragraph-in-inline-perform-85
*> rules: [GR-14.9.14.4-6]
*> portable: unverified
*>---
*> kb/Work PB405 — the EDITION EDGE of the structured-exit statement this fix is about. EXIT PARAGRAPH is the
*> COBOL-2002 introduction of ISO 14.9.14.2 Format 4 (14.9.14.4 GR6); COBOL-85's EXIT statement has only the
*> bare Format-1 "assign a procedure-name to a given point in a procedure division" form, so at --std 85 the
*> construct row refuses it COBOL0900. It compiles at 2002 and above, where the positive witness
*> conformance-suite/cases/14.9.14-EXIT/pb405_exit_paragraph_section_in_inline_perform.cob measures GR6 and GR7 inside an
*> inline PERFORM — the placement that used to emit a bare C# `break` and leave the PERFORM's loop instead of
*> the paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB405EXIT85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               DISPLAY "IT " I
               IF I = 2
                   EXIT PARAGRAPH
               END-IF
           END-PERFORM
           DISPLAY "TAIL".
       NEXT-P.
           DISPLAY "NEXT".
           STOP RUN.
*>--- test
*> id: pb405_exit_paragraph_section_in_inline_perform
*> rules: [GR-14.9.14.4-6, GR-14.9.14.4-7]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB405 - EXIT PARAGRAPH and EXIT SECTION written INSIDE an inline PERFORM, at --std 2002
      *> (the edition that introduced the structured-exit statements; the 85 witness is the negative case
      *> conformance-suite/cases/14.9.14-EXIT/pb405-exit-paragraph-in-inline-perform-85.cob, COBOL0900).
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *> 14.9.14.4 GR6 - "The execution of an EXIT PARAGRAPH statement causes control to be passed to an
      *>                  implicit CONTINUE statement immediately following the last explicit statement of the
      *>                  current paragraph, preceding any return mechanisms for that paragraph."
      *> 14.9.14.4 GR7 - "The execution of an EXIT SECTION statement causes control to be passed to an unnamed
      *>                  empty paragraph immediately following the last paragraph of the current section,
      *>                  preceding any return mechanisms for that section."
      *> GR6/GR7 NOTE  - "The return mechanisms mentioned in the rules for EXIT PARAGRAPH and EXIT SECTION are
      *>                  those associated with language elements such as PERFORM, SORT, and USE." An INLINE
      *>                  PERFORM is NOT one of them - it is a loop written inside the paragraph, not a return
      *>                  mechanism - so an enclosing inline PERFORM has NO standing to intercept either
      *>                  transfer. Each EXIT below therefore leaves the paragraph (GR6) or the section (GR7)
      *>                  outright, and everything after END-PERFORM in that paragraph is skipped.
      *> 14.9.28.4 GR5 - the out-of-line PERFORMs of S3 and P4 return where GR6/GR7 place the return mechanism:
      *>                  after the paragraph's implicit CONTINUE (P4) and after the section's unnamed empty
      *>                  paragraph (S3), so both PERFORMs resume at the statement after them.
      *>
      *> S1-A: I=1 prints, I=2 prints then EXITs the PARAGRAPH => A-TAIL skipped, control falls into S1-B.
      *> S1-B: prints B, I=1/I=2 print, then EXIT SECTION => B-TAIL AND the whole of S1-C skipped, control
      *>       passes to the end of S1 and thence into S2.
      *> S3-A: same EXIT SECTION, but the section is under an out-of-line PERFORM, so the section's return
      *>       mechanism fires: S3-TAIL and S3-B are skipped and control returns to AFTER-S3.
      *> P4  : EXIT PARAGRAPH under an out-of-line PERFORM: P4-TAIL is skipped and the PERFORM returns.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB405XFER02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       S1 SECTION.
       S1-A.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               DISPLAY "A-IT " I
               IF I = 2
                   EXIT PARAGRAPH
               END-IF
           END-PERFORM
           DISPLAY "A-TAIL".
       S1-B.
           DISPLAY "B"
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               DISPLAY "B-IT " I
               IF I = 2
                   EXIT SECTION
               END-IF
           END-PERFORM
           DISPLAY "B-TAIL".
       S1-C.
           DISPLAY "C".
       S2 SECTION.
       S2-A.
           PERFORM S3
           DISPLAY "AFTER-S3"
           PERFORM P4
           DISPLAY "AFTER-P4"
           STOP RUN.
       S3 SECTION.
       S3-A.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               DISPLAY "S3-IT " I
               IF I = 2
                   EXIT SECTION
               END-IF
           END-PERFORM
           DISPLAY "S3-TAIL".
       S3-B.
           DISPLAY "S3-B".
       S4 SECTION.
       P4.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               DISPLAY "P4-IT " I
               IF I = 2
                   EXIT PARAGRAPH
               END-IF
           END-PERFORM
           DISPLAY "P4-TAIL".
*>--- test
*> id: pb397-exit-not-alone
*> rules: [SR-14.9.14.3-1]
*> portable: unverified
*>---
*> kb/Work PB397 - ISO/IEC 1989:2023 14.9.14.3 SR1: "The EXIT statement shall appear in a sentence by itself that
*> shall be the only sentence in the paragraph or in a section without paragraphs." The rule has no edition
*> qualifier, so all four editions refuse. Here the EXIT is a sentence by itself but MAIN-PARA holds four
*> sentences; the program compiled clean and ran to completion before the rule was asked of anything.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB397NEG1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A".
           EXIT.
           DISPLAY "B".
           STOP RUN.
*>--- test
*> id: pb4722-exit-program-raising-null-position
*> rules: [SR-14.9.14.3-5]
*> portable: unverified
*>---
      *> ISO 14.9.14.3 SR5 - identifier-1 shall be an object reference; NULL references no object, so the
      *> refusal (COBOL4211) is reported at the word NULL (kb/Work PB4722), not at the EXIT keyword.
      *> The word sits at (line 17, column 33) of the statement below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4722B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           EXIT PROGRAM RAISING NULL.
*>--- test
*> id: pb814-raising-interface-not-conforming
*> rules: [SR-14.9.14.3-5, SR-14.9.18.3-4]
*> portable: unverified
*>---
      *> kb/Work PB814 -- ISO 14.9.18.3 SR4 b): "the interface referenced by that interface-name shall conform
      *> to an interface specified in the RAISING phrase".  9.3.8.2.3: interface-1 conforms to interface-2 iff
      *> "for every method in interface-2 there is a method in interface-1 with the same name" satisfying the
      *> numbered conditions.  IN814B (identifier-1's interface) has no method PING, which IN814A (the listed
      *> interface) requires, so IN814B does not conform -> COBOL4211 (SR4b).  The header itself is legal
      *> (14.2.2 SR9) -- before PB814 it was the header that was refused (COBOL0858).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PN814A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IN814A
           INTERFACE IN814B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE IN814B.
       PROCEDURE DIVISION RAISING IN814A.
       MAIN-P.
           GOBACK RAISING F.
       END PROGRAM PN814A.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. IN814A.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE IN814A.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. IN814B.
       END INTERFACE IN814B.
*>--- test
*> id: pb407_goback_general_format
*> rules: [SR-14.9.14.3-6, FMT-14.9.18.2]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB407 - ISO 14.9.18.2's GENERAL FORMAT, read from the printed figure (PDF page 661 /
      *> printed folio 631, rendered at 300 dpi). The tail bracket carries CHOICE INDICATORS, so per
      *> ISO 5.2.6.4 "zero or more of the alternatives contained within the choice indicators shall be
      *> specified, but any single alternative may be specified only once" and "The alternatives may be
      *> specified in any order" - both phrases, either order, each once. STATUS is not underlined, so
      *> ISO 5.2.3 makes it an optional word; the EXCEPTION after LAST is not underlined either.
      *>
      *> EXPECTED VALUES ARE DERIVED FROM THE RULES, NOT MEASURED. Each subprogram DISPLAYs before its
      *> GOBACK and the main program DISPLAYs after each CALL, so the order is fixed by ISO 14.9.18.4 GR2
      *> ("control to return to the calling statement"). The status phrase reaches the operating system
      *> ONLY in a main program (GR7-GR10 each open "If the GOBACK ... is executing in a main program"),
      *> so in these CALLED programs it is screened and then inert - the run unit's own STOP RUN decides
      *> the termination indication. The RAISING phrase raises in the ACTIVATOR only "if checking for that
      *> exception condition is enabled in the activating runtime element" (GR1 b)); no >>TURN appears
      *> here, so nothing is raised and every CALL returns normally.
      *>
      *> The status phrase is a COBOL-2023 introduction (Annex E.3.3 item 32), which is why this golden
      *> lives at 2023. The RAISING LAST spelling in PB407D is 2002-available and is carried here because
      *> it shares the one raisingPhrase grammar rule with the spellings above it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB407M.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB407A".
           DISPLAY "AFTER-A".
           CALL "PB407B".
           DISPLAY "AFTER-B".
           CALL "PB407C".
           DISPLAY "AFTER-C".
           CALL "PB407D".
           DISPLAY "AFTER-D".
           STOP RUN.
       END PROGRAM PB407M.

      *> Both alternatives of the choice-indicator bracket, raising-phrase first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB407A.
       PROCEDURE DIVISION RAISING EC-USER-PBFMT.
       P.
           DISPLAY "IN-A".
           GOBACK RAISING EXCEPTION EC-USER-PBFMT WITH NORMAL STATUS 0.
       END PROGRAM PB407A.

      *> The same two alternatives in the OTHER order - 5.2.6.4's "in any order".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB407B.
       PROCEDURE DIVISION RAISING EC-USER-PBFMT.
       P.
           DISPLAY "IN-B".
           GOBACK WITH NORMAL STATUS 0 RAISING EXCEPTION EC-USER-PBFMT.
       END PROGRAM PB407B.

      *> STATUS omitted before the operand - an optional word per 5.2.3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB407C.
       PROCEDURE DIVISION.
       P.
           DISPLAY "IN-C".
           GOBACK WITH NORMAL 0.
       END PROGRAM PB407C.

      *> LAST without the trailing EXCEPTION, written in a declarative procedure - the position
      *> ISO 14.9.18.3 SR5 admits. The declarative is never selected here; the statement is present for
      *> its SYNTAX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB407D.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION. USE AFTER EXCEPTION CONDITION EC-SIZE.
       D-P.
           DISPLAY "IN-D-DECL".
           GOBACK RAISING LAST.
       END DECLARATIVES.
       M-SEC SECTION.
       M-P.
           DISPLAY "IN-D".
           GOBACK.
       END PROGRAM PB407D.
*>--- test
*> id: pb403-exit-program-in-function
*> rules: [SR-14.9.14.3-7]
*> portable: unverified
*>---
*> ISO §2023:14.9.14.3 SR7: "An EXIT PROGRAM statement may be specified only in a program procedure division."
*> §2023:14.2.2 SR10 names the five source elements that may carry a Format-1/2 procedure division -- "a function
*> definition, a function prototype definition, a method definition, a program definition, or a program
*> prototype definition" -- so a FUNCTION definition's procedure division is not a program's, and this program
*> ends UXSR07's with EXIT PROGRAM.
*>
*> WHAT IT COST (kb/Work PB403). The binder's SR7 arm tested the single predicate `host.InMethod`, so exactly
*> ONE of the four non-program source elements was refused. This one was accepted -- and not merely tolerated:
*> the generated function class received the PROGRAM-activation machinery, a private `__asCalled` field and a
*> `throw new ProgramReturn()`, so program-shaped emission leaked into a function definition. That is the
*> two-arm shape with one arm fixed; the predicate the missing arm needed already existed in the same binder.
*>
*> 2002 is the floor because user-defined functions are a COBOL-2002 introduction: below it the FUNCTION-ID
*> paragraph itself is refused, so the non-program arm of SR7 is not reachable.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UXSR07.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R-VAL   PIC 9(4).
       PROCEDURE DIVISION RETURNING R-VAL.
       F-MAIN.
           MOVE 14 TO R-VAL.
           EXIT PROGRAM.
       END FUNCTION UXSR07.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB403NEG3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UXSR07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X    PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION UXSR07 TO WS-X.
           DISPLAY "X=" WS-X.
           STOP RUN.
       END PROGRAM PB403NEG3.
*>--- test
*> id: pb403_exit_placement_context_2002
*> rules: [SR-14.9.14.3-7, SR-14.9.14.3-8]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> THE EARLIEST EDITION AT WHICH THIS PROGRAM CAN BE WRITTEN (kb/Work PB403). EXIT PERFORM (§2023:14.9.14.2
      *> Format 3) is a COBOL-2002 introduction, so COBOL-2002 is the oldest edition at which §2023:14.9.14.3 SR8 --
      *> "The EXIT PERFORM statement may be specified only in an inline or exception-checking PERFORM statement.
      *> The CYCLE phrase shall not be specified within an exception-checking PERFORM statement." -- has an
      *> admitted position to pin at all. §2023:14.9.14.3 SR7 ("An EXIT PROGRAM statement may be specified only in a
      *> program procedure division") is edition-stable, but its NON-program arms are reachable only from 2002
      *> too, when user-defined functions arrive; the negative fixtures carry those.
      *>
      *> WHAT IT PROVES. Before PB403, SR8's FIRST sentence was enforced nowhere, and the accepted statement did
      *> not quietly do nothing: the emitter wrote a bare C# `break;` into the pc dispatcher's switch without
      *> advancing the pc, so the paragraph ran forever. The fix screens the statement at bind time against the
      *> enclosing-construct stack -- which means the ADMITTED positions have to keep working, and that is what
      *> this program measures: EXIT PERFORM and EXIT PERFORM CYCLE in every inline-PERFORM shape, plus SR7's
      *> admitted position (a CALLed program's EXIT PROGRAM).
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT, from §2023:14.9.14.4 only.
      *>  1) GR5 a): EXIT PERFORM without CYCLE passes control "to an implicit CONTINUE statement immediately
      *>     FOLLOWING the END-PERFORM phrase". Loop A varies I from 1 by 1 until I > 5 and exits when I = 3, so
      *>     the DISPLAY runs for I = 1 and I = 2 only:      A=01, A=02.
      *>  2) GR5 b): EXIT PERFORM CYCLE passes control "to an implicit CONTINUE statement immediately PRECEDING
      *>     the END-PERFORM phrase", so the VARYING augment and the UNTIL re-test still run. Loop B varies I
      *>     from 1 by 1 until I > 4 and cycles when I = 2, so only I = 2's DISPLAY is skipped:
      *>                                                     B=01, B=03, B=04.
      *>  3) GR5 a) again, over a PERFORM VARYING ... AFTER: the statement it leaves is the whole inline PERFORM
      *>     ("the most closely preceding, and as yet unterminated, inline PERFORM statement"), not one level of
      *>     it. Loop C varies I 1..3 with J 1..3 inside and exits at I = 2, J = 2, so:
      *>                                       C=0101, C=0102, C=0103, C=0201.
      *>  4) §2023:14.9.14.4 GR3: an EXIT PROGRAM executed in a program under the control of a calling runtime element
      *>     proceeds as GOBACK's GR3/GR4 -- control returns to the caller, so the statement after it in the
      *>     called program never executes:                  SUB-IN, SUB-BACK (never SUB-NEVER).
      *>  5) The final DISPLAY:                              DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB403XP02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-I    PIC 9(2) VALUE 0.
       01  W-J    PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 5
               IF W-I = 3
                   EXIT PERFORM
               END-IF
               DISPLAY "A=" W-I
           END-PERFORM.
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 4
               IF W-I = 2
                   EXIT PERFORM CYCLE
               END-IF
               DISPLAY "B=" W-I
           END-PERFORM.
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 3
                   AFTER W-J FROM 1 BY 1 UNTIL W-J > 3
               IF W-I = 2 AND W-J = 2
                   EXIT PERFORM
               END-IF
               DISPLAY "C=" W-I W-J
           END-PERFORM.
           CALL "PB403XS02".
           DISPLAY "SUB-BACK".
           DISPLAY "DONE".
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB403XS02.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB-IN".
           EXIT PROGRAM.
           DISPLAY "SUB-NEVER".
       END PROGRAM PB403XS02.
       END PROGRAM PB403XP02.
