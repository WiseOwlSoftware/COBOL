*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1148_perform_exit_paragraph_go_to_next
*> rules: [GR-14.6.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> PB1148 - ISO 14.6.3 rule 1 / 14.9.28.4 GR5: the PERFORM's return
      *>   mechanism sits AFTER the last statement of the exit paragraph, so
      *>   an explicit GO TO in that paragraph - even to the paragraph that
      *>   physically follows it - leaves the range and control stays at the
      *>   target; only control that completes the exit paragraph returns.
      *> cite.py --check 14.6.3 "an implied transfer of control occurs from
      *>   the last statement in the procedure to the control mechanism of
      *>   the last executed controlling statement" -> OK  14.6.3 1)
      *> Derivation, in order:
      *>   A  PERFORM P1: P1 falls off its end -> returns (A-BACK).
      *>   B  PERFORM P2 THRU P3: P2's GO TO P3 stays in the range, P3
      *>      falls off its end -> returns (B-BACK).
      *>   C  PERFORM P4: EXIT PARAGRAPH completes the paragraph -> returns
      *>      (C-BACK); P4-SKIPPED is never displayed.
      *>   D  PERFORM P5: P5's GO TO P6 (the paragraph physically next) is
      *>      an explicit transfer - the PERFORM never returns, so D-BACK
      *>      is not displayed; P6 runs and goes on to FIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1148.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM P1
           DISPLAY "A-BACK"
           PERFORM P2 THRU P3
           DISPLAY "B-BACK"
           PERFORM P4
           DISPLAY "C-BACK"
           PERFORM P5
           DISPLAY "D-BACK"
           GOBACK.
       P1.
           DISPLAY "P1".
       P2.
           DISPLAY "P2"
           GO TO P3.
       P3.
           DISPLAY "P3".
       P4.
           DISPLAY "P4"
           EXIT PARAGRAPH
           DISPLAY "P4-SKIPPED".
       P5.
           DISPLAY "P5"
           GO TO P6.
       P6.
           DISPLAY "P6"
           GO TO FIN.
       FIN.
           DISPLAY "END"
           GOBACK.
END PROGRAM PB1148.
*>--- test
*> id: pb367_use_procedure_is_the_section
*> rules: [GR-14.6.3-1, GR-14.9.49.4-3, GR-14.9.49.4-7, GR-14.9.49.4-13]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB367 - A USE PROCEDURE IS THE WHOLE REMAINDER OF ITS DECLARATIVE SECTION.
      *> Both declaratives below are written in the shape that used to truncate them: named
      *> paragraphs, then a paragraph whose only statement is a bare EXIT, then MORE paragraphs,
      *> the last of which terminates the run unit. A handler end derived from that SHAPE ended the
      *> bounded dispatch at the bare-EXIT paragraph, so the selected declarative executed only in
      *> part - on every format's selection path.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>  . 14.9.49.3 SR1 - "The remainder of the section shall consist of zero, one, or more
      *>    procedural paragraphs that define the procedures to be used": the use procedure IS the
      *>    remainder of the section, all of it.
      *>  . 14.4.2 - a section "ends immediately before the next section or at the end of the
      *>    procedure division or, in the declaratives portion of the procedure division, at the
      *>    keywords END DECLARATIVES", so D1 ends at D2's header and D2 at END DECLARATIVES.
      *>  . 14.6.3 rule 1 - a procedure executed under the control of another COBOL statement "such
      *>    as PERFORM, USE, SORT, and MERGE" transfers back to the control mechanism from the last
      *>    statement of "the last procedure in the range of the controlling statement".
      *>  . 14.9.14.4 GR7 + its NOTE - EXIT SECTION passes control "to an unnamed empty paragraph
      *>    immediately following the last paragraph of the current section, preceding any return
      *>    mechanisms for that section", and the NOTE names USE as one of those return mechanisms:
      *>    the USE return point sits AFTER the section's last paragraph, nowhere earlier.
      *>  . 14.9.14.4 GR1 - a format-1 EXIT "serves only to enable the user to assign a
      *>    procedure-name to a given point in a procedure division. Such an EXIT statement has no
      *>    other effect", so D1-EX / D2-EX do NOT end anything; control falls to the next paragraph.
      *>  . 14.9.14.4 GR7 again, as an EXECUTED statement this time - D1-LAST's EXIT SECTION lands on
      *>    the unnamed empty paragraph after D1's LAST paragraph, "preceding any return mechanisms
      *>    for that section", so it reaches D1's USE return WITHOUT running D1-TAIL. The two
      *>    MUST-NOT-RUN paragraphs are the negative half of the assertion: they are the CCVS
      *>    termination-tail shape that made the deleted heuristic fire, and a conforming run neither
      *>    truncates the handler before them nor falls into them.
      *>
      *> LINE BY LINE:
      *>  . The second READ hits the end of the file with no AT END phrase, so 9.1.13 sets I-O
      *>    status 10 and 14.9.49.4 GR6 a) selects the file-name declarative D1.
      *>    D1 therefore runs D1-P1, D1-EX, D1-P2 and D1-LAST => F1-A FS=10 / F1-B / F1-C.
      *>  . 14.9.49.4 GR7 b) - the status is not a fatal EC-I-O, so control returns to an implicit
      *>    CONTINUE following the READ => AFTER-READ FS=10.
      *>  . 8.4.2.3.4 GR2 - a subscript "greater than the highest permissible occurrence number"
      *>    sets EC-BOUND-SUBSCRIPT; T has 3 occurrences and IDX is 5. With checking ON,
      *>    14.9.49.4 GR3 e) selects the format-3 declarative D2 (no file, level-3 exception-name).
      *>    D2 runs D2-P1, D2-EX, D2-P2 and D2-LAST => F3-A / F3-B / F3-C.
      *>  . 14.9.33.4 GR2 a) - RESUME AT NEXT STATEMENT returns control to the statement following
      *>    the one that raised the condition, so D2-TAIL is never reached, the MOVE did not store,
      *>    and R keeps its VALUE => AFTER-SUB R=00.
      *>  . 14.6.13.1.1 - "All user-defined exception conditions shall be nonfatal", so EC-USER-DEMO is
      *>    NF (Table 13 spells the same). 14.9.49.4 GR3 e) selects D3, SR1 runs D3-P1 / D3-EX / D3-P2 /
      *>    D3-LAST => NF-A / NF-B, and D3-LAST's EXIT SECTION reaches the return mechanism with the
      *>    declarative COMPLETING NORMALLY - no RESUME. 14.9.49.4 GR13 a) then returns control to an
      *>    implicit CONTINUE following the RAISE => AFTER-RAISE. That is the GR13 a) arm; the GR13 b) arm
      *>    (fatal + normal completion => 14.6.12 abnormal termination) is pinned by
      *>    conformance-test:ExceptionConditionConformanceTests.UseF3_UseProcedureIsTheWholeSection_
      *>    ThenGr13bTerminates, which cannot live here because its run does not end normally.
      *>  . NOTHING here is edition-specific except the spelling: the 85 witness of the same rule is
      *>    conformance-suite/cases/14.9.49-USE/pb367_use_procedure_is_the_section_85.cob, which reaches D1's return
      *>    through 14.9.14.4 GR2 (EXIT PROGRAM outside a calling runtime element is a CONTINUE)
      *>    because EXIT SECTION and the EXCEPTION CONDITION format are both 2002-and-later.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       >>TURN EC-USER-DEMO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB367USE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb367-use.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS1 PIC XX VALUE "00".
       01 G.
          05 T PIC 9(2) OCCURS 3 TIMES.
       01 IDX PIC 9(2) VALUE 5.
       01 R  PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P1.
           DISPLAY "F1-A FS=" FS1.
       D1-EX.
           EXIT.
       D1-P2.
           DISPLAY "F1-B".
       D1-LAST.
           DISPLAY "F1-C".
           EXIT SECTION.
       D1-TAIL.
           DISPLAY "F1-TAIL-MUST-NOT-RUN".
           GOBACK.
       D2 SECTION.
           USE AFTER EC EC-BOUND-SUBSCRIPT.
       D2-P1.
           DISPLAY "F3-A".
       D2-EX.
           EXIT.
       D2-P2.
           DISPLAY "F3-B".
       D2-LAST.
           DISPLAY "F3-C".
           RESUME AT NEXT STATEMENT.
       D2-TAIL.
           DISPLAY "F3-TAIL-MUST-NOT-RUN".
           GOBACK.
       D3 SECTION.
           USE AFTER EC EC-USER-DEMO.
       D3-P1.
           DISPLAY "NF-A".
       D3-EX.
           EXIT.
       D3-P2.
           DISPLAY "NF-B".
       D3-LAST.
           EXIT SECTION.
       D3-TAIL.
           DISPLAY "NF-TAIL-MUST-NOT-RUN".
           GOBACK.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1.
           WRITE F1-REC FROM "AAA".
           CLOSE F1.
           OPEN INPUT F1.
           READ F1.
           READ F1.
           DISPLAY "AFTER-READ FS=" FS1.
           CLOSE F1.
           MOVE T (IDX) TO R.
           DISPLAY "AFTER-SUB R=" R.
           RAISE EXCEPTION EC-USER-DEMO.
           DISPLAY "AFTER-RAISE".
           GOBACK.
END PROGRAM PB367USE.
*>--- test
*> id: pb3511_implicit_goback_before_f3_handlers
*> rules: [GR-14.6.3-3]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB3511 - the implicit GOBACK past the last paragraph of a program that
      *>   also holds an exception-checking PERFORM (format 3, COBOL 2023): the
      *>   end of the source element is its last paragraph, whatever the
      *>   PERFORM's WHEN phrases add, so control that leaves an out-of-line
      *>   PERFORM's range by GO TO and runs past that paragraph ends the run.
      *> cite.py --check 14.6.3 "There is also no next executable statement
      *>   after the last statement in a source element when the procedure in
      *>   which it appears is not being executed under the control of some
      *>   other COBOL statement in that source element" -> OK  14.6.3 3)
      *> cite.py --check 14.6.3 "an implicit GOBACK statement without any
      *>   optional phrases is executed" -> OK  14.6.3 3)
      *> Derivation: PERFORM P1 displays P1 and its GO TO P3 leaves the range;
      *>   P3 displays P3 and is the last paragraph, so the implicit GOBACK of a
      *>   main program ends the run (14.9.18.4 GR3): AFTER is never displayed
      *>   and the exception-checking PERFORM never executes, so neither
      *>   F3-BODY nor F3-WHEN is displayed. How it can fail: returning to the
      *>   PERFORM displays AFTER and F3-BODY; running on past P3 into the WHEN
      *>   phrase's code displays F3-WHEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3511F3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1
           DISPLAY "AFTER"
           PERFORM
               DISPLAY "F3-BODY"
           WHEN EC-ALL
               DISPLAY "F3-WHEN"
           END-PERFORM
           GOBACK.
       P1.
           DISPLAY "P1"
           GO TO P3.
       P2.
           DISPLAY "P2".
       P3.
           DISPLAY "P3".
END PROGRAM PB3511F3.
*>--- test
*> id: pb3511_implicit_goback_called_program
*> rules: [GR-14.6.3-3, GR-14.9.18.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> PB3511 - the implicit GOBACK past the last paragraph of a CALLED
      *>   program returns to the CALL statement (14.9.18.4 GR2), even while
      *>   a PERFORM in the called program is active; it never returns to that
      *>   PERFORM. The second CALL shows the next activation starts clean.
      *> cite.py --check 14.6.3 "an implicit GOBACK statement without any
      *>   optional phrases is executed" -> OK  14.6.3 3)
      *> cite.py --check 14.9.18.4 "The execution of an GOBACK statement causes
      *>   the executing program to terminate, and control to return to the
      *>   calling statement" -> OK  14.9.18.4 2)
      *> Derivation: each CALL runs SA, whose PERFORM P1 displays SUB-P1; its
      *>   GO TO P3 leaves the range and P3 (SUB-P3) is the last paragraph, so
      *>   the implicit GOBACK returns to the CALL: SUB-AFTER is never shown,
      *>   and MAIN-BACK / MAIN-BACK2 follow. Q4 does the same through an EXIT
      *>   PARAGRAPH in the last paragraph (14.9.14.4 GR6 ends the paragraph,
      *>   which is the end of the source element): Q4-SKIPPED and Q4-AFTER are
      *>   never shown. How it can fail: returning to the PERFORM displays
      *>   SUB-AFTER (or Q4-AFTER) before the CALL returns.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3511CM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB3511CS"
           DISPLAY "MAIN-BACK"
           CALL "PB3511CS"
           DISPLAY "MAIN-BACK2"
           CALL "PB3511CX"
           DISPLAY "MAIN-BACK3"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3511CS.
       PROCEDURE DIVISION.
       SA.
           PERFORM P1
           DISPLAY "SUB-AFTER"
           GOBACK.
       P1.
           DISPLAY "SUB-P1"
           GO TO P3.
       P2.
           DISPLAY "SUB-P2".
       P3.
           DISPLAY "SUB-P3".
       END PROGRAM PB3511CS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3511CX.
       PROCEDURE DIVISION.
       XA.
           PERFORM Q1
           DISPLAY "Q4-AFTER"
           GOBACK.
       Q1.
           DISPLAY "Q1"
           GO TO Q4.
       Q2.
           DISPLAY "Q2".
       Q4.
           DISPLAY "Q4"
           EXIT PARAGRAPH
           DISPLAY "Q4-SKIPPED".
       END PROGRAM PB3511CX.
       END PROGRAM PB3511CM.
*>--- test
*> id: pb3511_implicit_goback_function_method
*> rules: [GR-14.6.3-3, GR-14.9.18.4-4, GR-14.9.18.4-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> PB3511 - the implicit GOBACK past the last paragraph of a FUNCTION or
      *>   a METHOD, reached while a PERFORM in it is active, ends that
      *>   activation and returns to the activating statement (14.9.18.4 GR5,
      *>   GR4); it never returns to the PERFORM.
      *> cite.py --check 14.6.3 "an implicit GOBACK statement without any
      *>   optional phrases is executed" -> OK  14.6.3 3)
      *> cite.py --check 14.9.18.4 "The execution of a GOBACK statement within
      *>   a function causes the executing function to terminate, and control
      *>   to return to the activating statement" -> OK  14.9.18.4 5)
      *> cite.py --check 14.9.18.4 "The execution of a GOBACK statement within
      *>   a method causes the executing method to terminate, and control to
      *>   return to the invoking statement" -> OK  14.9.18.4 4)
      *> Derivation: PB3511FN sets R to 1, PERFORMs FP1 (R = 2), whose GO TO
      *>   FP3 leaves the range; FP3 adds 10 (R = 12) and is the last
      *>   paragraph, so the implicit GOBACK returns R = 0012 and MOVE 9 TO R
      *>   never runs. Method M1 displays M1-P1, leaves its PERFORM by GO TO
      *>   MP3 (M1-P3), and returns to the INVOKE: M1-AFTER-PERFORM is never
      *>   shown, and the method that follows M1 in the class (M2) runs only
      *>   when it is INVOKEd. How it can fail: returning to the PERFORM yields
      *>   0009 and displays M1-AFTER-PERFORM.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB3511FN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
       FA.
           MOVE 1 TO R
           PERFORM FP1
           MOVE 9 TO R.
       FP1.
           MOVE 2 TO R
           GO TO FP3.
       FP2.
           MOVE 5 TO R.
       FP3.
           ADD 10 TO R.
       END FUNCTION PB3511FN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3511FM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB3511FN
           CLASS PB3511CL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G USAGE OBJECT REFERENCE PB3511CL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FUNCTION PB3511FN
           INVOKE PB3511CL "NEW" RETURNING G
           INVOKE G "M1"
           DISPLAY "BACK"
           INVOKE G "M2"
           GOBACK.
       END PROGRAM PB3511FM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3511CL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       MA.
           PERFORM MP1
           DISPLAY "M1-AFTER-PERFORM".
       MP1.
           DISPLAY "M1-P1"
           GO TO MP3.
       MP2.
           DISPLAY "M1-P2".
       MP3.
           DISPLAY "M1-P3".
       END METHOD M1.
       METHOD-ID. M2.
       PROCEDURE DIVISION.
       MB.
           DISPLAY "M2".
       END METHOD M2.
       END OBJECT.
       END CLASS PB3511CL.
