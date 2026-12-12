      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5087-bare-go-to-beside-a-statement
      *> rules: [FMT-14.9.17.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5087 - 1985 VI.6.15.3 SR3: the target-less GO TO of
      *>   P1 shares its paragraph with DISPLAY "IN P1", so P1 is no
      *>   single statement paragraph. Expected: COBOL6818 at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5087NGT.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "START".
       P1.
           DISPLAY "IN P1"
           GO TO.
       P2.
           DISPLAY "END".
           STOP RUN.
      *>--- test
      *> id: pb5087_bare_go_to_single_statement_paragraph
      *> rules: [FMT-14.9.17.2]
      *> accept: [85]
      *>---
      *> kb/Work PB5087 - 1985 VI.6.15.3 SR3: "A format 1 GO TO
      *>   statement, without procedure-name-1, can only appear in a
      *>   single statement paragraph." P1 is that paragraph, and the
      *>   ALTER (VI.6.15.4 GR2) sets it to proceed to P2 before it
      *>   runs. Expected: "START" then "END". It fails if the
      *>   single-statement paragraph is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5087GT.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "START".
           ALTER P1 TO PROCEED TO P2.
       P1.
           GO TO.
       P2.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM PB5087GT.
      *>--- test
      *> id: pb412_go_to_general_formats
      *> rules: [FMT-14.9.17.2, 1985-GR-VI.6.15.1-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB412 — EVERY SPELLING §2023:14.9.17.2's TWO GENERAL FORMATS ADMIT, end to end. The grammar rule
      *> `goToStatement` used to be the UNION of both formats with every element optional, so narrowing it to one
      *> alternative per printed format could have taken legal spellings with it; this is the over-rejection
      *> guard for that narrowing. Rendered from the canonical PDF page 660 / printed folio 630:
      *>   Format 1 (unconditional):  GO TO procedure-name-1
      *>   Format 2 (depending):      GO TO { procedure-name-1 } ... DEPENDING ON identifier-1
      *> Only GO and DEPENDING are underlined, so TO and ON are OPTIONAL words (ISO 5.2.3) and each is omitted at
      *> least once below. Exercised here: TO written and omitted; ON omitted; Format 2 with THREE
      *> procedure-names and with ONE; a SECTION target (14.9.17.4 GR1 — control enters its first paragraph and
      *> falls through into the next); a QUALIFIED procedure-name resolving past an in-section homonym (8.4.2.2);
      *> and 14.9.17.4 GR2's fall-through — "the value of identifier-1 is anything other than the positive or
      *> unsigned integers 1, 2, ... , n, then no transfer occurs and control passes to the next statement in the
      *> normal sequence for execution". The sentence after that Format-2 GO TO is legal precisely because
      *> 14.9.17.3 SR2's last-in-the-sequence rule names FORMAT 1 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB412FMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-SEL  PIC 9 VALUE 3.
       01 W-ONE  PIC 9 VALUE 1.
       01 W-OVER PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "START".
           GO P-NOTO.
       P-NOTO.
           DISPLAY "NOTO".
           GO TO P-ONE P-TWO DEPENDING ON W-OVER.
           DISPLAY "GR2-FALLTHROUGH".
           GO TO P-SEL.
       P-SEL.
           GO TO P-ONE P-TWO P-THREE DEPENDING W-SEL.
       P-ONE.
           DISPLAY "ONE-WRONG".
           EXIT PROGRAM.
       P-TWO.
           DISPLAY "TWO-WRONG".
           EXIT PROGRAM.
       P-THREE.
           DISPLAY "THREE".
           GO TO P-SOLO DEPENDING ON W-ONE.
           DISPLAY "SOLO-NOT-TAKEN-WRONG".
           EXIT PROGRAM.
       P-SOLO.
           DISPLAY "SOLO".
           GO TO S-TWO.
       S-TWO SECTION.
       S-TWO-FIRST.
           DISPLAY "S-TWO-FIRST".
       S-TWO-SECOND.
           DISPLAY "S-TWO-SECOND".
           GO TO DUP-P IN S-THREE.
       DUP-P.
           DISPLAY "S-TWO-DUP-WRONG".
           EXIT PROGRAM.
       S-THREE SECTION.
       DUP-P.
           DISPLAY "S-THREE-DUP".
           EXIT PROGRAM.
       END PROGRAM PB412FMT.
      *>--- test
      *> id: pb3491_go_to_depending_out_of_perform_range
      *> rules: [GR-14.9.17.4-1, GR-14.9.17.4-2, GR-14.9.28.4-1, GR-14.9.28.4-5, GR-14.6.3-1, 1985-GR-VI.6.21.4-12, 1985-GR-VI.6.21.4-13]
      *> accept: [85]
      *>---
      *> kb/Work PB3491 - a GO TO ... DEPENDING ON whose selected target lies OUTSIDE the range of an active
      *> PERFORM must transfer there. WiseOwl dropped the transfer when the target was the paragraph that
      *> physically follows the PERFORM's exit paragraph: the PERFORM's return test took the target for the exit
      *> paragraph completing, returned, and the selected paragraph never ran. Present unchanged at all four
      *> editions (no per-edition copy - the behaviour does not differ; the version matrix covers the gating).
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *> 14.9.17.4 GR2 - "When a GO TO statement represented by format 2 is executed, control is transferred to
      *>                  procedure-name-1, etc., depending on the value of identifier-1 being 1, 2, ... , n."
      *>                  and "the value of identifier-1 is anything other than the positive or unsigned integers
      *>                  1, 2, ... , n, then no transfer occurs and control passes to the next statement in the
      *>                  normal sequence for execution".
      *> 14.9.17.4 GR1 - the same for format 1 (the twin in V3).
      *> 14.9.28.4 GR1 - the range of a PERFORM "consists logically of all those statements that are executed as
      *>                  a result of executing the PERFORM statement through execution of the implicit transfer of
      *>                  control to the end of the PERFORM statement"; a statement executed after a GO TO left the
      *>                  performed paragraphs is not followed by any return.
      *> 14.9.28.4 GR5a - "If procedure-name-2 is not specified, the return mechanism is after the last statement
      *>                  of procedure-name-1": it is reached only by completing that last statement. A GO TO that
      *>                  names the next paragraph does not complete it, so the return mechanism never executes.
      *> 14.6.3 rule 1 - the implied transfer to the end of the range happens for "the last procedure in the range"
      *>                  when control falls out of it (V6: the out-of-range selector).
      *> Every MUST-NOT line is unreachable under the rules above; if one prints, the transfer was swallowed.
      *>
      *> The variants, each chained to the next by an explicit GO TO that leaves the PERFORM for good:
      *>   V1  the fuzz reduction: one target, selected, physically after the performed paragraph.
      *>   V2  three targets, K = 2 selects the SECOND (the first is the one physically after the paragraph).
      *>   V3  the format-1 GO TO twin of V1 (always correct).
      *>   V4  PERFORM THRU, the selected target INSIDE the range: runs, then the PERFORM returns normally.
      *>   V5  PERFORM THRU, DEPENDING in the exit paragraph's last statement, target after the range.
      *>   V6  the DEPENDING value is out of range (K = 9): no transfer, the paragraph completes, the PERFORM
      *>       returns to its caller.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3491DEP85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
           GO TO V1-START.
       V1-START.
           PERFORM V1-PARA.
           DISPLAY "V1-RETURNED-MUST-NOT".
           GO TO FINISH.
       V1-PARA.
           DISPLAY "V1".
           MOVE 1 TO K.
           GO TO V1-TARGET DEPENDING ON K.
       V1-TARGET.
           DISPLAY "V1-TARGET".
           GO TO V2-START.
       V2-START.
           PERFORM V2-PARA.
           DISPLAY "V2-RETURNED-MUST-NOT".
           GO TO FINISH.
       V2-PARA.
           DISPLAY "V2".
           MOVE 2 TO K.
           GO TO V2-FIRST V2-SECOND V2-THIRD DEPENDING ON K.
       V2-FIRST.
           DISPLAY "V2-FIRST-MUST-NOT".
           GO TO FINISH.
       V2-SECOND.
           DISPLAY "V2-SECOND".
           GO TO V3-START.
       V2-THIRD.
           DISPLAY "V2-THIRD-MUST-NOT".
           GO TO FINISH.
       V3-START.
           PERFORM V3-PARA.
           DISPLAY "V3-RETURNED-MUST-NOT".
           GO TO FINISH.
       V3-PARA.
           DISPLAY "V3".
           GO TO V3-TARGET.
       V3-TARGET.
           DISPLAY "V3-TARGET".
           GO TO V4-START.
       V4-START.
           PERFORM V4-A THRU V4-C.
           DISPLAY "V4-RETURNED".
           GO TO V5-START.
       V4-A.
           DISPLAY "V4-A".
           MOVE 2 TO K.
           GO TO V4-B V4-C DEPENDING ON K.
       V4-B.
           DISPLAY "V4-B-MUST-NOT".
       V4-C.
           DISPLAY "V4-C".
       V5-START.
           PERFORM V5-A THRU V5-B.
           DISPLAY "V5-RETURNED-MUST-NOT".
           GO TO FINISH.
       V5-A.
           DISPLAY "V5-A".
       V5-B.
           DISPLAY "V5-B".
           MOVE 1 TO K.
           GO TO V5-TARGET DEPENDING ON K.
       V5-TARGET.
           DISPLAY "V5-TARGET".
           GO TO V6-START.
       V6-START.
           PERFORM V6-PARA.
           DISPLAY "V6-RETURNED".
           GO TO FINISH.
       V6-PARA.
           DISPLAY "V6".
           MOVE 9 TO K.
           GO TO V6-X DEPENDING ON K.
       V6-X.
           DISPLAY "V6-X-MUST-NOT".
           GO TO FINISH.
       FINISH.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM PB3491DEP85.
      *>--- test
      *> id: pb212_operand_class_screens
      *> rules: [SR-14.9.17.3-1, SR-14.9.37.3-5, SR-14.9.39.3-1, SR-14.9.39.3-2, SR-14.9.39.3-3, SR-14.9.39.3-4]
      *> accept: [85, 2002]
      *>---
      *> ISO 14.9.17.3 SR1, 14.9.37.3 SR5, 14.9.39.3 SR1-SR4 and 14.9.28.3
      *> SR2: the LEGAL shape of every class-closed operand position the
      *> ONE operand-class screen guards (kb/Work PB210, PB211, PB212).
      *> Expected values from the general rules: 14.9.17.4 GR2 (selector
      *> 1..n picks the n-th name), 14.9.37.4 GR3 b) (an integer VARYING
      *> item is incremented by one with the search index; an index data
      *> item by the same amount), 14.9.39.4 GR2 (index-name receiver
      *> from an integer operand; numeric receiver from index-name-2 gets
      *> the occurrence number), 14.9.28.4 (a scaled induction variable).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB212P85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E1 OCCURS 5 INDEXED BY IX1 PIC X.
       01 T2.
          05 E2 OCCURS 5 INDEXED BY IX2 PIC 9.
       01 SEL  PIC 9 VALUE 2.
       01 SELB PIC S9(4) COMP VALUE 3.
       01 N    PIC 9(4).
       01 VI   PIC 9(2) VALUE 0.
       01 IXD  USAGE INDEX.
       01 IXD2 USAGE INDEX.
       01 PV   PIC 9V9.
       01  VI-E PIC Z9.
       01  N-E PIC ZZZ9.
       01  E2-E1 PIC X.
       01  PV-E PIC Z9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCDE" TO T1.
           MOVE "12345" TO T2.
           GO TO G1 G2 DEPENDING ON SEL.
           DISPLAY "GO-FELL".
       G1.
           DISPLAY "GO-1".
           GO TO G3.
       G2.
           DISPLAY "GO-2".
       G3.
           GO TO H1 H2 H3 DEPENDING ON SELB.
           DISPLAY "GOB-FELL".
       H1.
           DISPLAY "GOB-1".
           GO TO K0.
       H2.
           DISPLAY "GOB-2".
           GO TO K0.
       H3.
           DISPLAY "GOB-3".
       K0.
           SET IX1 TO 1.
           MOVE 0 TO VI.
           SEARCH E1 VARYING VI
               AT END DISPLAY "S1-END"
               WHEN E1 (IX1) = "C"
               MOVE VI TO VI-E
               DISPLAY "S1-HIT " VI-E
           END-SEARCH.
           SET IX1 TO 1.
           SET IXD TO IX1.
           SEARCH E1 VARYING IXD
               AT END DISPLAY "S2-END"
               WHEN E1 (IX1) = "D" CONTINUE
           END-SEARCH.
           SET IX1 TO 1.
           SET IX1 TO IXD.
           DISPLAY "S2-HIT " E1 (IX1).
           SET IX2 TO 4.
           SET N TO IX2.
           MOVE N TO N-E
           DISPLAY "SET-N " N-E.
           SET IXD2 TO IX2.
           SET IXD TO IXD2.
           SET IX2 TO 1.
           SET IX2 TO IXD.
           MOVE E2 (IX2) TO E2-E1
           DISPLAY "SET-IXD " E2-E1.
           MOVE 2 TO N.
           SET IX2 TO N.
           MOVE E2 (IX2) TO E2-E1
           DISPLAY "SET-IXN " E2-E1.
           PERFORM VARYING PV FROM 0.5 BY 0.5 UNTIL PV > 1.2
               MOVE PV TO PV-E
               DISPLAY "PV " PV-E
           END-PERFORM.
           EXIT PROGRAM.
       END PROGRAM PB212P85.
      *>--- test
      *> id: pb1421_goto_depending_function_identifier
      *> rules: [SR-14.9.17.3-1, SR-14.9.51.3-14, FMT-14.9.17.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5108: accepted from 2002 only. X3.23-1985 Amendment 1 lets a numeric or integer function stand
      *> only in an arithmetic expression (IV 4.3.8.3.3 SR4), and 2002 Annex F.2 item 60 removed that restriction.
      *> kb/Work PB1421 — GO TO Format 2's DEPENDING ON identifier-1, and its sibling WRITE ... ADVANCING
      *> identifier-2, are IDENTIFIER positions, so each admits a function-identifier (ISO/IEC 1989:2023
      *> §2023:8.4.3.1.2 Format 1) the way the PERFORM ... TIMES count does (kb/Work PB86). Both were a parse error.
      *>   §2023:8.4.3.2.4 GR1  "A function-identifier references a temporary data item whose value is determined
      *>                   when the function is referenced at runtime" — for an INTEGER function an elementary
      *>                   numeric integer item, which is exactly what each position's syntax rule requires:
      *>   §2023:14.9.17.3 SR1  "Identifier-1 shall reference a numeric elementary data item that is an integer."
      *>   §2023:14.9.51.3 SR14 "Identifier-2 shall reference an integer data item."
      *>   (§2023:8.4.3.2.3 SR11 keeps a NUMERIC function out of both: negative pb1421-goto-depending-numeric-function.)
      *> EXPECTED OUTPUT, derived from §2023:14.9.17.4 GR2 ("control is transferred to procedure-name-1, etc.,
      *> depending on the value of identifier-1 being 1, 2, ... , n"; any other value: no transfer):
      *>   A  FUNCTION INTEGER(N), N = 2.5: "The INTEGER function returns the greatest integer value that
      *>      is less than or equal to the argument" (§2023:15.44.1) = 2 -> the second target    -> A P2
      *>   B  FUNCTION LENGTH(X), X PIC X(3): 3 -> the third target                          -> B Q3
      *>   C  FUNCTION LENGTH("ABCDE") = 5 is outside 1..3 (n = 3): no transfer, and the next
      *>      statement in the normal sequence runs                                         -> C FELL THROUGH
      *>   D  WRITE ... AFTER ADVANCING FUNCTION INTEGER(M) LINES (M = 1.5, so 1 line) compiles and
      *>      runs (it was a parse error)                                                   -> D WRITTEN
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1421GD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO "pb1421gd.txt"
               ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD WF.
       01 WR PIC X(4).
       WORKING-STORAGE SECTION.
       01 X PIC X(3) VALUE "ABC".
       01 N PIC 9V9 VALUE 2.5.
       01 M PIC 9V9 VALUE 1.5.
       PROCEDURE DIVISION.
       STEP-A.
           GO TO A1 A2 A3 DEPENDING ON FUNCTION INTEGER(N).
           DISPLAY "A FELL THROUGH".
           GO TO STEP-B.
       A1.
           DISPLAY "A P1".
           GO TO STEP-B.
       A2.
           DISPLAY "A P2".
           GO TO STEP-B.
       A3.
           DISPLAY "A P3".
       STEP-B.
           GO TO Q1 Q2 Q3 DEPENDING ON FUNCTION LENGTH(X).
           DISPLAY "B FELL THROUGH".
           GO TO STEP-C.
       Q1.
           DISPLAY "B Q1".
           GO TO STEP-C.
       Q2.
           DISPLAY "B Q2".
           GO TO STEP-C.
       Q3.
           DISPLAY "B Q3".
       STEP-C.
           GO TO C1 C2 C3 DEPENDING ON FUNCTION LENGTH("ABCDE").
           DISPLAY "C FELL THROUGH".
           GO TO STEP-D.
       C1.
           DISPLAY "C C1".
           GO TO STEP-D.
       C2.
           DISPLAY "C C2".
           GO TO STEP-D.
       C3.
           DISPLAY "C C3".
       STEP-D.
           OPEN OUTPUT WF.
           MOVE "LINE" TO WR.
           WRITE WR AFTER ADVANCING FUNCTION INTEGER(M) LINES.
           CLOSE WF.
           DISPLAY "D WRITTEN".
           GOBACK.
       END PROGRAM PB1421GD.
      *>--- test
      *> id: pb413_go_to_out_of_inline_perform
      *> rules: [SR-14.9.17.3-2, GR-14.9.17.4-1, 1985-SR-VI.6.15.3-4, 1985-GR-VI.6.15.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB413 - a format-1 GO TO (and the format-2 DEPENDING form) written INSIDE an inline PERFORM.
      *> The inline PERFORM lowers to a REAL C# loop, so the transfer has to leave that loop AND re-enter the
      *> paragraph dispatcher; every shape EmitPerformLoop produces is exercised here at --std 85, the earliest
      *> supported edition, because GO TO format 1 and the inline PERFORM are present unchanged at all four
      *> (no per-edition copy - the behaviour does not differ; the version matrix covers the gating).
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *> 14.9.17.4 GR1 - "When a GO TO statement represented by format 1 is executed, control is transferred to
      *>                  procedure-name-1." Unconditional: no phrase of the rule exempts a GO TO that happens
      *>                  to be written inside the specified set of statements of an inline PERFORM.
      *> 14.9.17.4 GR2 - format 2: the value 1 ... n selects procedure-name-1 ... procedure-name-n and control
      *>                  is transferred there (K = 2 selects D-TWO).
      *> 14.9.28.4 GR4 - an inline PERFORM and an out-of-line PERFORM "function identically"; the inline form's
      *>                  specified set of statements is simply written in place.
      *> 14.9.28.4 GR6 NOTE 2 - "Statements such as the GO TO statement ... can occur in the flow of execution
      *>                  of the specified set of statements", which is the standard contemplating exactly this
      *>                  program. GR2's undefined case is OVERLAPPING PERFORMs and does not reach here: every
      *>                  PERFORM below is entered and left once, and none is executed inside another's range.
      *> 14.9.28.4 GR11/GR13 - the VARYING augmentation order: with TWO levels, identifier-4 (J) is re-set from
      *>                  its FROM value each time identifier-2 (I) is augmented, so the body runs at
      *>                  (1,1) (1,2) (1,3) (2,1) and the GO TO fires on (2,2) BEFORE that body displays.
      *>
      *> The trace, statement by statement:
      *>   MAIN-P      GO TO with no enclosing lowered container (the control that always worked).
      *>   T1-TIMES    PERFORM n TIMES        -> C# for      : leaves on N = 2, T1-TAIL is never reached.
      *>   T2-BARE     bare inline PERFORM    -> C# do/while : leaves before T2-MID, T2-TAIL never reached.
      *>               (The GO TO is the whole THEN phrase of an IF: written beside T2-MID in one sequence it would
      *>               violate 14.9.17.3 SR2, "it shall appear as the last statement in that sequence" - kb/Work PB397.)
      *>   T3-VARYING  nested PERFORM VARYINGs -> nested while: leaves EVERY level from the inner one (the
      *>               COBOL-85 form: an inline PERFORM's AFTER phrase is 2002 Annex F.2 item 91, kb/Work PB4305).
      *>   T4-UNTIL    PERFORM UNTIL + an EVALUATE inside it -> the WHEN arm's GO TO leaves both.
      *>   T5-AFTER    PERFORM WITH TEST AFTER-> C# do/while : leaves on the first body execution.
      *>   BACK-P      a BACKWARD, non-adjacent target reached from inside T5's loop.
      *>   T6-DEP      GO TO ... DEPENDING inside PERFORM n TIMES -> the selector switch's arm must transfer.
      *> Every "MUST-NOT" paragraph tail below is unreachable under GR1; if one prints, the transfer was
      *> swallowed by the lowered loop and execution fell out of the PERFORM instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB413XFER85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 0.
       01 I PIC 9(4) VALUE 0.
       01 J PIC 9(4) VALUE 0.
       01 K PIC 9(4) VALUE 0.
       01  N-E PIC ZZZ9.
       01  I-E PIC ZZZ9.
       01  J-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START".
           GO TO T1-TIMES.
       BACK-P.
           MOVE N TO N-E
           DISPLAY "BACK " N-E.
           GO TO T6-DEP.
       T1-TIMES.
           DISPLAY "T1".
           PERFORM 5 TIMES
               ADD 1 TO N
               IF N = 2
                   GO TO T2-BARE
               END-IF
               MOVE N TO N-E
               DISPLAY "T1-IT " N-E
           END-PERFORM.
           DISPLAY "T1-TAIL-MUST-NOT".
       T2-BARE.
           MOVE N TO N-E
           DISPLAY "T2 " N-E.
           PERFORM
               ADD 1 TO N
               IF N > 0
                   GO TO T3-VARYING
               END-IF
               DISPLAY "T2-MID-MUST-NOT"
           END-PERFORM.
           DISPLAY "T2-TAIL-MUST-NOT".
       T3-VARYING.
           MOVE N TO N-E
           DISPLAY "T3 " N-E.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 3
                   IF I = 2 AND J = 2
                       GO TO T4-UNTIL
                   END-IF
                   MOVE I TO I-E
                   MOVE J TO J-E
                   DISPLAY "T3-IT " I-E " " J-E
               END-PERFORM
           END-PERFORM.
           DISPLAY "T3-TAIL-MUST-NOT".
       T4-UNTIL.
           MOVE I TO I-E
           MOVE J TO J-E
           DISPLAY "T4 " I-E " " J-E.
           PERFORM UNTIL N > 99
               ADD 1 TO N
               EVALUATE N
                   WHEN 5
                       GO TO T5-AFTER
                   WHEN OTHER
                       MOVE N TO N-E
                       DISPLAY "T4-IT " N-E
               END-EVALUATE
           END-PERFORM.
           DISPLAY "T4-TAIL-MUST-NOT".
       T5-AFTER.
           MOVE N TO N-E
           DISPLAY "T5 " N-E.
           PERFORM WITH TEST AFTER UNTIL N > 99
               ADD 1 TO N
               GO TO BACK-P
           END-PERFORM.
           DISPLAY "T5-TAIL-MUST-NOT".
       T6-DEP.
           MOVE N TO N-E
           DISPLAY "T6 " N-E.
           MOVE 2 TO K.
           PERFORM 3 TIMES
               GO TO D-ONE D-TWO DEPENDING ON K
               DISPLAY "T6-MID-MUST-NOT"
           END-PERFORM.
           DISPLAY "T6-TAIL-MUST-NOT".
       D-ONE.
           DISPLAY "D-ONE-MUST-NOT".
           EXIT PROGRAM.
       D-TWO.
           DISPLAY "D-TWO".
           EXIT PROGRAM.
       END PROGRAM PB413XFER85.
      *>--- test
      *> id: pb2610_go_to_before_conditional
      *> rules: [SR-14.9.17.3-2, SR-14.9.42.3-1, 1985-SR-VI.6.15.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB2610 - a Format 1 GO TO (and a STOP RUN) written directly before a CONDITIONAL statement is the
      *> last statement of its consecutive sequence of imperative statements, so it is legal. The rules carry no
      *> edition qualifier and every shape below is in X3.23-1985, so this is the single positive golden at the
      *> earliest edition; StatementSequencePlacementTests runs the same shapes at all four editions, and the
      *> imperative-follower case stays refused (negative pb397-go-to-not-last).
      *>
      *> 14.9.17.3 SR2: "If a GO TO statement represented by format 1 appears in a consecutive sequence of
      *>   imperative statements within a sentence, it shall appear as the last statement in that sequence."
      *> 14.5.1: "Any statement with a conditional phrase that is not terminated by its explicit scope terminator
      *>   is a conditional statement." So each statement after a GO TO below (an IF with no END-IF, an EVALUATE
      *>   with no END-EVALUATE, an ADD with ON SIZE ERROR and no END-ADD, a SEARCH with AT END and WHEN and no
      *>   END-SEARCH, a STRING with ON OVERFLOW and no END-STRING, a sequential READ with AT END and a relative
      *>   READ with INVALID KEY, neither with END-READ) is conditional and ends the imperative sequence; the GO TO
      *>   is its last statement. P-PHRASE puts the same shape inside an IF's THEN phrase, whose statement-1 may
      *>   end in a conditional statement (14.9.19.3 SR1); the END-IF ends both the ADD and the IF (14.5.3.2).
      *> 14.9.42.3 SR1: "The STOP statement shall be specified only as the last statement in any discreet block of
      *>   code." Read as the same consecutive sequence of imperative statements (docs/CONFORMANCE.md D-SEQ), so
      *>   STOP RUN before the conditional IF in P-STOP is the last statement of its block.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES AND NOT FROM A RUN: each paragraph prints its name and its GO TO
      *> transfers control before the conditional statement after it is reached (14.9.17.4 GR1), so no
      *> "MUST-NOT" line prints and neither file is touched; P-STOP prints STOP and STOP RUN ends the run unit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2610GOCOND85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQF ASSIGN TO "PB2610SF.DAT".
           SELECT RELF ASSIGN TO "PB2610RF.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD SEQF.
       01 SF-REC PIC X(4).
       FD RELF.
       01 RF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       01 RK PIC 9(4) VALUE 1.
       01 S PIC X(4).
       01 TB.
          05 T-E PIC X OCCURS 3 INDEXED BY TX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "M1"
           GO TO P-EVAL
           IF N = 1 DISPLAY "IF-MUST-NOT".
       P-EVAL.
           DISPLAY "EVAL"
           GO TO P-SIZE
           EVALUATE N WHEN 1 DISPLAY "EVAL-MUST-NOT".
       P-SIZE.
           DISPLAY "SIZE"
           GO TO P-SEARCH
           ADD 1 TO N ON SIZE ERROR DISPLAY "SIZE-MUST-NOT".
       P-SEARCH.
           DISPLAY "SEARCH"
           SET TX TO 1
           GO TO P-STRING
           SEARCH T-E AT END DISPLAY "SEARCH-MUST-NOT"
               WHEN T-E (TX) = "B" DISPLAY "WHEN-MUST-NOT".
       P-STRING.
           DISPLAY "STRING"
           GO TO P-READ
           STRING "AB" DELIMITED BY SIZE INTO S
               ON OVERFLOW DISPLAY "STRING-MUST-NOT".
       P-READ.
           DISPLAY "READ"
           GO TO P-RELREAD
           READ SEQF AT END DISPLAY "READ-MUST-NOT".
       P-RELREAD.
           DISPLAY "RELREAD"
           GO TO P-PHRASE
           READ RELF INVALID KEY DISPLAY "RELREAD-MUST-NOT".
       P-PHRASE.
           IF N = 1
               DISPLAY "PHRASE"
               GO TO P-STOP
               ADD 1 TO N ON SIZE ERROR DISPLAY "PHRASE-MUST-NOT"
           END-IF.
       P-STOP.
           DISPLAY "STOP"
           EXIT PROGRAM
           IF N = 1 DISPLAY "STOP-MUST-NOT".
       END PROGRAM PB2610GOCOND85.
      *>--- test
      *> id: pb1154-goto-in-f3-when
      *> rules: [SR-14.9.17.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.17.3 SR3 — "A GO TO statement shall not be specified in a WHEN
      *> phrase of an exception-checking PERFORM statement."
      *>   cite.py: OK  §2023:14.9.17.3 SR3  (Syntax rules)
      *> The statement is the only violation; the program is otherwise legal.
      *> Expected: COBOL1608, positioned at the offending statement (kb/Work PB1154).
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023 (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 M PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
           WHEN EC-SIZE
               GO TO DONE
           END-PERFORM.
       DONE.
           STOP RUN.
