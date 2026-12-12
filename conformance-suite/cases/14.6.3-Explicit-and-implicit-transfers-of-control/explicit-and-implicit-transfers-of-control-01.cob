      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3511_sort_merge_procedure_ends_at_last_paragraph
      *> rules: [GR-14.6.3-1, GR-14.9.40.4-10, GR-14.9.40.4-11, GR-14.9.40.4-13, GR-14.9.40.4-14, GR-14.9.24.4-8, GR-14.9.24.4-9, GR-14.9.28.4-5]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> PB3511 - a SORT or MERGE input or output procedure, or a
      *>   PERFORM, whose range ENDS at the last paragraph of the source
      *>   element COMPLETES there: control passes the return mechanism
      *>   after that paragraph and resumes after the controlling
      *>   statement. It is not the implicit GOBACK of running off the
      *>   element (the companion cases
      *>   pb3511_implicit_goback_sort_output_procedure and
      *>   pb3511_implicit_goback_sort_merge_called_program).
      *> cite.py --check 14.6.3 "If a procedure is being executed under
      *>   control of another COBOL statement such as PERFORM, USE,
      *>   SORT, and MERGE, and the procedure is the last procedure in
      *>   the range of the controlling statement" -> OK  14.6.3 1)
      *> cite.py --check 14.9.40.4 "The compiler inserts a return
      *>   mechanism after the last statement in the input procedure"
      *>   -> OK  14.9.40.4 11)
      *> cite.py --check 14.9.40.4 "The compiler inserts a return
      *>   mechanism after the last statement in the output procedure"
      *>   -> OK  14.9.40.4 14)
      *> cite.py --check 14.9.24.4 "The compiler inserts a return
      *>   mechanism after the last statement in the output procedure"
      *>   -> OK  14.9.24.4 9)
      *> cite.py --check 14.9.40.4 "The range includes all statements
      *>   that are executed as the result of a transfer of control in
      *>   the range of the output procedure" -> OK  14.9.40.4 13)
      *> Derivation: every procedure ends at LAST-EXIT, the last
      *>   paragraph, and reaches it by GO TO from inside its own range
      *>   (the common-exit idiom), so the return mechanism after
      *>   LAST-EXIT is reached each time.
      *>   SORT-OUT  output procedure RET-SA THRU LAST-EXIT returns AAA
      *>             then BBB (ASCENDING), N=2, then the SORT resumes.
      *>   SORT-IN   input procedure REL-SA THRU LAST-EXIT releases XXX,
      *>             ZZZ, YYY; the sort runs (DESCENDING) and the output
      *>             procedure returns ZZZ YYY XXX, N=3.
      *>   MERGE-OUT output procedure RET-MA THRU LAST-EXIT returns AAA
      *>             BBB CCC from M1 (AAA, CCC) and M2 (BBB), N=3.
      *>   PERFORM-LAST  PERFORM LAST-EXIT (14.9.28.4 GR5) returns.
      *> How it can fail: a dispatcher that reads the completion of a
      *>   range ending at the element's last paragraph as running off
      *>   the element executes the implicit GOBACK there, and the run
      *>   ends after the first SORT with nothing displayed.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3511SL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SA ASSIGN TO "pb3511sla.tmp".
           SELECT MA ASSIGN TO "pb3511slb.tmp".
           SELECT M1 ASSIGN TO "pb3511sl1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT M2 ASSIGN TO "pb3511sl2.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       SD  SA.
       01  SA-REC.
           05 SA-K PIC X(3).
       SD  MA.
       01  MA-REC.
           05 MA-K PIC X(3).
       FD  M1.
       01  M1-REC PIC X(3).
       FD  M2.
       01  M2-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  KEYS PIC X(9) VALUE SPACES.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SA ON ASCENDING KEY SA-K
               INPUT PROCEDURE IS GEN-SA
               OUTPUT PROCEDURE IS RET-SA THRU LAST-EXIT
           MOVE N TO N-E
           DISPLAY "SORT-OUT " N-E " " KEYS
           MOVE 0 TO N
           MOVE SPACES TO KEYS
           SORT SA ON DESCENDING KEY SA-K
               INPUT PROCEDURE IS REL-SA THRU LAST-EXIT
               OUTPUT PROCEDURE IS RET-SA THRU LAST-EXIT
           MOVE N TO N-E
           DISPLAY "SORT-IN " N-E " " KEYS
           OPEN OUTPUT M1 M2
           MOVE "AAA" TO M1-REC
           WRITE M1-REC
           MOVE "CCC" TO M1-REC
           WRITE M1-REC
           MOVE "BBB" TO M2-REC
           WRITE M2-REC
           CLOSE M1 M2
           MOVE 0 TO N
           MOVE SPACES TO KEYS
           MERGE MA ON ASCENDING KEY MA-K
               USING M1 M2
               OUTPUT PROCEDURE IS RET-MA THRU LAST-EXIT
           MOVE N TO N-E
           DISPLAY "MERGE-OUT " N-E " " KEYS
           MOVE 0 TO N
           PERFORM LAST-EXIT
           MOVE N TO N-E
           DISPLAY "PERFORM-LAST " N-E
           EXIT PROGRAM.
       GEN-SA.
           MOVE "BBB" TO SA-K
           RELEASE SA-REC
           MOVE "AAA" TO SA-K
           RELEASE SA-REC.
       RET-SA.
           RETURN SA AT END GO TO LAST-EXIT END-RETURN
           ADD 1 TO N
           MOVE SA-K TO KEYS(N * 3 - 2:3)
           GO TO RET-SA.
       RET-MA.
           RETURN MA AT END GO TO LAST-EXIT END-RETURN
           ADD 1 TO N
           MOVE MA-K TO KEYS(N * 3 - 2:3)
           GO TO RET-MA.
       REL-SA.
           MOVE "XXX" TO SA-K
           RELEASE SA-REC
           MOVE "ZZZ" TO SA-K
           RELEASE SA-REC
           MOVE "YYY" TO SA-K
           RELEASE SA-REC
           GO TO LAST-EXIT.
       LAST-EXIT.
           ADD 0 TO N.
       END PROGRAM PB3511SL.
      *>--- test
      *> id: l1c09_sort_merge_procedure_transfer
      *> rules: [GR-14.6.3-2, 1985-GR-II.6.5.1-3, 1985-GR-IV.4.4.2-2]
      *> accept: [85]
      *>---
      *> ISO §2023:14.6.3 GR2 — SORT and MERGE transfer control implicitly to
      *> their input and output procedures.
      *> Rule: "When a SORT or MERGE statement is executed, an implicit
      *> transfer of control occurs to any associated input or output
      *> procedures."
      *> cite.py: OK  §2023:14.6.3 GR2  (Explicit and implicit transfers of
      *>            control)
      *> cite.py: OK  §2023:14.9.40.4 GR11  (General rules) SORT "control is
      *>          passed to the input procedure before the file ... is
      *>          sequenced"
      *> cite.py: OK  §2023:14.9.40.4 GR14  (General rules) SORT "control
      *>          passes to it after the file ... has been sequenced"
      *> cite.py: OK  §2023:14.9.24.4 GR9  (General rules) MERGE "control
      *>          passes to it during execution of the MERGE statement"
      *> Neither procedure is named by a PERFORM or GO TO: the only way
      *> they can run is the implicit transfer the rule requires.
      *>   BEFORE-SORT                 statement before the SORT
      *>   IN-PROC                     GR11: input procedure runs; it
      *>                               RELEASEs CCC, AAA, BBB
      *>   OUT AAA / OUT BBB / OUT CCC GR14: output procedure runs after
      *>                               sequencing (ASCENDING key)
      *>   OUT-END                     last paragraph of the procedure
      *>   AFTER-SORT                  return mechanism -> next
      *>            statement
      *>   BEFORE-MERGE
      *>   MOUT AAA .. MOUT DDD        MERGE GR9: output procedure runs
      *>                               over F1 (AAA CCC) + F2 (BBB DDD)
      *>   MOUT-END
      *>   AFTER-MERGE
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C09S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "L1C09S1.DAT".
           SELECT F2 ASSIGN TO "L1C09S2.DAT".
           SELECT SF ASSIGN TO "L1C09S3.TMP".
           SELECT MF ASSIGN TO "L1C09S4.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(3).
       FD F2.
       01 R2 PIC X(3).
       SD SF.
       01 SR.
          05 SK PIC X(3).
       SD MF.
       01 MR.
          05 MK PIC X(3).
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       M1.
           OPEN OUTPUT F1.
           MOVE "AAA" TO R1.
           WRITE R1.
           MOVE "CCC" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "BBB" TO R2.
           WRITE R2.
           MOVE "DDD" TO R2.
           WRITE R2.
           CLOSE F2.
           DISPLAY "BEFORE-SORT".
           SORT SF ON ASCENDING KEY SK
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC.
           DISPLAY "AFTER-SORT".
           DISPLAY "BEFORE-MERGE".
           MERGE MF ON ASCENDING KEY MK
               USING F1 F2
               OUTPUT PROCEDURE IS MOUT-PROC.
           DISPLAY "AFTER-MERGE".
           EXIT PROGRAM.
       IN-PROC SECTION.
       I1.
           DISPLAY "IN-PROC".
           MOVE "CCC" TO SK.
           RELEASE SR.
           MOVE "AAA" TO SK.
           RELEASE SR.
           MOVE "BBB" TO SK.
           RELEASE SR.
       OUT-PROC SECTION.
       O1.
           RETURN SF AT END GO TO O9.
           DISPLAY "OUT " SK.
           GO TO O1.
       O9.
           DISPLAY "OUT-END".
       MOUT-PROC SECTION.
       N1.
           RETURN MF AT END GO TO N9.
           DISPLAY "MOUT " MK.
           GO TO N1.
       N9.
           DISPLAY "MOUT-END".
       END PROGRAM L1C09S.
      *>--- test
      *> id: l1_transfer_of_control_implicit
      *> rules: [GR-14.6.3-3]
      *> accept: [85, 2002, 2014, 2023]
      *> main: yes
      *>---
      *> ISO §2023:14.6.3 GR3 — explicit/implicit transfer of control: empty procedures, EXIT PROGRAM, implicit GOBACK
      *> RULE (§2023:14.6.3, cite.py OK, the paragraphs of item 3) pinned here):
      *>  (A) "The procedure branching statement EXIT PROGRAM causes an
      *>      explicit transfer of control only when the statement is
      *>      executed in a called program." (with §2023:14.9.14.4 GR2 "treated
      *>      as if it were a CONTINUE statement", cite.py OK)
      *>  (B) "If control is transferred either implicitly or explicitly to
      *>      a procedure containing no statements, execution proceeds as
      *>      if the procedure contained only a single sentence consisting
      *>      of a CONTINUE statement."
      *>  (C) "There is also no next executable statement after the last
      *>      statement in a source element when the procedure in which it
      *>      appears is not being executed under the control of some other
      *>      COBOL statement ..., and when there are no procedure division
      *>      statements in a program ... In these cases, an implicit
      *>      GOBACK statement without any optional phrases is executed."
      *>  The fatal-declarative sentence ends the run unit abnormally (a
      *>  nonzero exit, which a corpus golden cannot carry); it is pinned by
      *>  the companion test TransferOfControlFatalDeclarativeTests.
      *> DERIVATION (every line is a checkpoint):
      *>  M1                  first statement
      *>  M2                  PERFORM P5, P5 is EMPTY: (B) -> CONTINUE, the
      *>                      PERFORM completes and control returns
      *>  M3                  PERFORM S3, S3 is an EMPTY section: (B)
      *>  SUBX / M4           CALL L1TOCSX; it falls off its last
      *>                      statement: (C) implicit GOBACK -> returns
      *>  M5                  CALL L1TOCSE, a program with NO procedure
      *>                      division statements: (C) implicit GOBACK
      *>  SUBP-1 / M6         CALL L1TOCSP; its EXIT PROGRAM executes in a
      *>                      CALLED program: (A) transfers control back,
      *>                      so SUBP-NOT never prints
      *>  BEFORE-EXIT
      *>  AFTER-EXIT          EXIT PROGRAM in the MAIN program (not
      *>                      called): (A) no transfer, CONTINUE, so
      *>                      control falls into P3
      *>  S2A                 GO TO P5 (empty, (B)) -> falls through into
      *>                      section S2
      *>  S4A                 S3 is empty ((B)), falls into S4
      *>  (end)               the last statement of the main program is not
      *>                      under the control of another statement: (C)
      *>                      implicit GOBACK ends the run unit normally
      *>                      (exit code 0 required by the corpus).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TOCMN.
       PROCEDURE DIVISION.
       S1 SECTION.
       P1.
           DISPLAY "M1".
           PERFORM P5.
           DISPLAY "M2".
           PERFORM S3.
           DISPLAY "M3".
           CALL "L1TOCSX".
           DISPLAY "M4".
           CALL "L1TOCSE".
           DISPLAY "M5".
           CALL "L1TOCSP".
           DISPLAY "M6".
       P2.
           DISPLAY "BEFORE-EXIT".
           EXIT PROGRAM.
       P3.
           DISPLAY "AFTER-EXIT".
           GO TO P5.
       P5.
       S2 SECTION.
       S2A.
           DISPLAY "S2A".
       S3 SECTION.
       S4 SECTION.
       S4A.
           DISPLAY "S4A".
       END PROGRAM L1TOCMN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TOCSX.
       PROCEDURE DIVISION.
       SX1.
           DISPLAY "SUBX".
       END PROGRAM L1TOCSX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TOCSE.
       PROCEDURE DIVISION.
       END PROGRAM L1TOCSE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TOCSP.
       PROCEDURE DIVISION.
       SP1.
           DISPLAY "SUBP-1".
           EXIT PROGRAM.
       SP2.
           DISPLAY "SUBP-NOT".
       END PROGRAM L1TOCSP.
      *>--- test
      *> id: pb3511_implicit_goback_go_to_out_of_perform
      *> rules: [GR-14.6.3-3, GR-14.9.28.4-1]
      *> accept: [85, 2002]
      *>---
      *> PB3511 - ISO 14.6.3: running past the last statement of the source
      *>   element when that procedure is not under the control of another
      *>   statement executes an implicit GOBACK; it never returns to a
      *>   PERFORM whose range control has left.
      *> cite.py --check 14.6.3 "There is also no next executable statement
      *>   after the last statement in a source element when the procedure in
      *>   which it appears is not being executed under the control of some
      *>   other COBOL statement in that source element" -> OK  14.6.3 3)
      *> cite.py --check 14.6.3 "an implicit GOBACK statement without any
      *>   optional phrases is executed" -> OK  14.6.3 3)
      *> cite.py --check 14.9.28.4 "The range of a PERFORM statement consists
      *>   logically of all those statements that are executed as a result of
      *>   executing the PERFORM statement through execution of the implicit
      *>   transfer of control to the end of the PERFORM statement"
      *>   -> OK  14.9.28.4 1)
      *> Derivation: PERFORM P1 displays P1, whose GO TO P3 leaves the range
      *>   (P1's end is never reached, so the PERFORM never returns). P3 is not
      *>   under the PERFORM's control; after its last statement the implicit
      *>   GOBACK of a main program operates as STOP (14.9.18.4 GR3), so
      *>   AFTER-PERFORM is never displayed. How it can fail: a dispatcher that
      *>   reads the fall-off at the end of the procedure division as the
      *>   PERFORM's completion displays AFTER-PERFORM (and P2 is never shown).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3511GO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1
           DISPLAY "AFTER-PERFORM"
           EXIT PROGRAM.
       P1.
           DISPLAY "P1"
           GO TO P3.
       P2.
           DISPLAY "P2".
       P3.
           DISPLAY "P3".
       END PROGRAM PB3511GO.
      *>--- test
      *> id: pb3511_implicit_goback_two_performs_deep
      *> rules: [GR-14.6.3-3, GR-14.9.28.4-1]
      *> accept: [85, 2002]
      *>---
      *> PB3511 - ISO 14.6.3: the implicit GOBACK past the last paragraph ends
      *>   the program whatever depth of PERFORM statements is active; neither
      *>   active PERFORM returns.
      *> cite.py --check 14.6.3 "an implicit GOBACK statement without any
      *>   optional phrases is executed" -> OK  14.6.3 3)
      *> cite.py --check 14.9.28.4 "The range of a PERFORM statement consists
      *>   logically of all those statements that are executed as a result of
      *>   executing the PERFORM statement through execution of the implicit
      *>   transfer of control to the end of the PERFORM statement"
      *>   -> OK  14.9.28.4 1)
      *> Derivation: PERFORM A1 runs A1 (A1), which PERFORMs B1 (B1); B1's GO
      *>   TO LAST-P leaves both ranges, so neither A1's nor B1's end is ever
      *>   reached. LAST-P displays LAST and is the last paragraph: the implicit
      *>   GOBACK ends the run (14.9.18.4 GR3). How it can fail: returning to
      *>   the innermost PERFORM displays AFTER-B1, then A1 completes and
      *>   AFTER-A1 is displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3511DP.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM A1
           DISPLAY "AFTER-A1"
           EXIT PROGRAM.
       A1.
           DISPLAY "A1"
           PERFORM B1
           DISPLAY "AFTER-B1".
       B1.
           DISPLAY "B1"
           GO TO LAST-P.
       MID-P.
           DISPLAY "MID".
       LAST-P.
           DISPLAY "LAST".
       END PROGRAM PB3511DP.
      *>--- test
      *> id: pb3511_implicit_goback_perform_thru_inverted
      *> rules: [GR-14.6.3-3, GR-14.9.28.4-5, GR-14.9.28.4-6]
      *> accept: [85, 2002]
      *>---
      *> PB3511 - a PERFORM THRU whose procedure-name-2 is written BEFORE
      *>   procedure-name-1, with procedure-name-1 the last paragraph: control
      *>   runs off the end of the procedure division and never reaches the
      *>   return mechanism, so the PERFORM never returns.
      *> cite.py --check 14.9.28.4 "If procedure-name-2 is specified, the
      *>   return mechanism is after the last statement of procedure-name-2"
      *>   -> OK  14.9.28.4 5) b)
      *> cite.py --check 14.9.28.4 "There is no necessary relationship between
      *>   procedure-name-1 and procedure-name-2 except that a consecutive
      *>   sequence of operations is to be executed beginning at the procedure
      *>   named procedure-name-1 and ending with the execution of the
      *>   procedure named procedure-name-2" -> OK  14.9.28.4 6)
      *> cite.py --check 14.6.3 "an implicit GOBACK statement without any
      *>   optional phrases is executed" -> OK  14.6.3 3)
      *> Derivation: PERFORM P2 THRU P1 starts at P2 (P2), which is the last
      *>   paragraph; the return mechanism after P1's last statement is never
      *>   reached, so AFTER-PERFORM is not displayed under any reading. What
      *>   ends the run is the docs/CONFORMANCE.md D-PTHRU determination (the
      *>   implicit GOBACK, GnuCOBOL 3.2's behaviour), and P1 never runs. How it
      *>   can fail: a dispatcher that reads running off the end of the
      *>   procedure division as the range completing displays AFTER-PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3511TH.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P2 THRU P1
           DISPLAY "AFTER-PERFORM"
           EXIT PROGRAM.
       P1.
           DISPLAY "P1".
       P2.
           DISPLAY "P2".
       END PROGRAM PB3511TH.
      *>--- test
      *> id: pb3511_implicit_goback_sort_merge_called_program
      *> rules: [GR-14.6.3-3, GR-14.9.40.4-10, GR-14.9.40.4-11, GR-14.9.40.4-13, GR-14.9.40.4-14, GR-14.9.24.4-7, GR-14.9.24.4-8, GR-14.9.24.4-9, GR-14.9.18.4-2, GR-9.1.13.7-1, GR-14.6.2.3.2-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> PB3511 - in a CALLED program, a SORT or MERGE input or output
      *>   procedure whose GO TO leaves its procedure-name range for the
      *>   LAST paragraph runs off the source element: the return
      *>   mechanism after the procedure's last statement is never
      *>   reached, the SORT or MERGE never resumes, and the implicit
      *>   GOBACK returns to the CALL (determination D-PTHRU,
      *>   docs/CONFORMANCE.md). The abandoned statement leaves the
      *>   called program usable: the next SORT runs, and a MERGE's
      *>   USING files keep the open mode it gave them. The main-program
      *>   SORT forms are pb3511_implicit_goback_sort_input_procedure
      *>   and pb3511_implicit_goback_sort_output_procedure; a range
      *>   that ENDS at the last paragraph is
      *>   pb3511_sort_merge_procedure_ends_at_last_paragraph.
      *> cite.py --check 14.9.40.4 "The compiler inserts a return
      *>   mechanism after the last statement in the output procedure"
      *>   -> OK  14.9.40.4 14)  (11) for the input procedure, 14.9.24.4
      *>   9) for the MERGE output procedure: the same words)
      *> cite.py --check 14.9.24.4 "The range includes all statements
      *>   that are executed as the result of a transfer of control in
      *>   the range of the output procedure" -> OK  14.9.24.4 8)
      *>   (so the GO TO target is in the range: the case D-PTHRU
      *>   decides, the standard naming no next executable statement)
      *> cite.py --check 14.6.3 "an implicit GOBACK statement without
      *>   any optional phrases is executed" -> OK  14.6.3 3)
      *> cite.py --check 14.9.24.4 "If an output procedure is specified,
      *>   this termination is not performed until after control passes
      *>   the last statement in the output procedure"
      *>   -> OK  14.9.24.4 7) c)
      *> cite.py --check 9.1.13.7 "An OPEN statement or a DELETE FILE
      *>   statement that is attempted for a file connector in an open
      *>   mode" -> OK  9.1.13.7 1)  (I-O status 41)
      *> cite.py --check 14.6.2.3.2 "internal file connectors are
      *>   initialized by setting them to not be in any open mode"
      *>   -> OK  14.6.2.3.2 3)  (only in the initial state: a program
      *>   re-activated without CANCEL keeps its last-used state)
      *> Derivation, PB3511SS called once per MODE (14.9.18.4 GR2: the
      *>   implicit GOBACK of a called program returns to the CALL):
      *>   MODE 1  the output procedure RET-SA returns AAA, BBB (N=2),
      *>           then AT END GO TO SUB-LAST: SUB-LAST 1 N=2, and
      *>           "SORT 1 RESUMED" is never displayed.
      *>   MODE 2  the input procedure REL-OUT releases one record and
      *>           GO TO SUB-LAST: the records are never sorted, the
      *>           output procedure never runs (N=0), no RESUMED line.
      *>   MODE 3  OPEN OUTPUT M1 M2 (00, first activation); the MERGE
      *>           output procedure returns AAA, BBB (N=2), then leaves
      *>           for SUB-LAST. GR7 c) closes M1 and M2 only after
      *>           control passes the output procedure's last statement,
      *>           which it never does: they stay open (INPUT).
      *>   MODE 1  again: a new execution of the SORT statement, N=2.
      *>   MODE 3  again: M1 and M2 are still open in the last-used
      *>           state, so OPEN OUTPUT is 41; the WRITEs fail (the
      *>           files are in the input mode), CLOSE closes them, and
      *>           the MERGE re-reads AAA, BBB (N=2).
      *> GnuCOBOL 3.2 matches every line but the second MODE 3 OPEN (it
      *>   prints 00): it reads and closes the USING files before the
      *>   output procedure, which GR7 c) does not allow.
      *> How it can fail: a dispatcher that reads running off the
      *>   element as the procedure's completion resumes the SORT or
      *>   MERGE (the RESUMED lines appear; until kb/Work PB3511 they
      *>   did); a runtime that leaves the abandoned SORT active refuses
      *>   or corrupts the next one; one that closes the USING files on
      *>   the abandonment prints OPEN 00 the second time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3511SG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MODE-X PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO MODE-X
           CALL "PB3511SS" USING MODE-X
           DISPLAY "BACK " MODE-X
           MOVE 2 TO MODE-X
           CALL "PB3511SS" USING MODE-X
           DISPLAY "BACK " MODE-X
           MOVE 3 TO MODE-X
           CALL "PB3511SS" USING MODE-X
           DISPLAY "BACK " MODE-X
           MOVE 1 TO MODE-X
           CALL "PB3511SS" USING MODE-X
           DISPLAY "BACK " MODE-X
           MOVE 3 TO MODE-X
           CALL "PB3511SS" USING MODE-X
           DISPLAY "BACK " MODE-X
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3511SS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SA ASSIGN TO "pb3511sga.tmp".
           SELECT MA ASSIGN TO "pb3511sgb.tmp".
           SELECT M1 ASSIGN TO "pb3511sg1.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT M2 ASSIGN TO "pb3511sg2.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       SD  SA.
       01  SA-REC.
           05 SA-K PIC X(3).
       SD  MA.
       01  MA-REC.
           05 MA-K PIC X(3).
       FD  M1.
       01  M1-REC PIC X(3).
       FD  M2.
       01  M2-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  FS PIC XX.
       LINKAGE SECTION.
       01  MODE-L PIC 9.
       PROCEDURE DIVISION USING MODE-L.
       SUB-MAIN.
           MOVE 0 TO N
           IF MODE-L = 1
               SORT SA ON ASCENDING KEY SA-K
                   INPUT PROCEDURE IS GEN-SA
                   OUTPUT PROCEDURE IS RET-SA
               DISPLAY "SORT 1 RESUMED"
           END-IF
           IF MODE-L = 2
               SORT SA ON ASCENDING KEY SA-K
                   INPUT PROCEDURE IS REL-OUT
                   OUTPUT PROCEDURE IS RET-SA
               DISPLAY "SORT 2 RESUMED"
           END-IF
           IF MODE-L = 3
               OPEN OUTPUT M1 M2
               DISPLAY "OPEN " FS
               MOVE "AAA" TO M1-REC
               WRITE M1-REC
               MOVE "BBB" TO M2-REC
               WRITE M2-REC
               CLOSE M1 M2
               MERGE MA ON ASCENDING KEY MA-K
                   USING M1 M2
                   OUTPUT PROCEDURE IS RET-MA
               DISPLAY "MERGE RESUMED"
           END-IF
           GOBACK.
       GEN-SA.
           MOVE "BBB" TO SA-K
           RELEASE SA-REC
           MOVE "AAA" TO SA-K
           RELEASE SA-REC.
       REL-OUT.
           MOVE "CCC" TO SA-K
           RELEASE SA-REC
           GO TO SUB-LAST.
       RET-SA.
           RETURN SA AT END GO TO SUB-LAST END-RETURN
           ADD 1 TO N
           GO TO RET-SA.
       RET-MA.
           RETURN MA AT END GO TO SUB-LAST END-RETURN
           ADD 1 TO N
           GO TO RET-MA.
       SUB-LAST.
           DISPLAY "SUB-LAST " MODE-L " N=" N.
       END PROGRAM PB3511SS.
       END PROGRAM PB3511SG.
      *>--- test
      *> id: pb3511_implicit_goback_sort_input_procedure
      *> rules: [GR-14.6.3-3, GR-14.9.40.4-11]
      *> accept: [85, 2002]
      *>---
      *> PB3511 - a SORT input procedure whose GO TO leaves the named procedure
      *>   for the source element's last paragraph never reaches the return
      *>   mechanism, and running past that paragraph is the implicit GOBACK:
      *>   the sort never runs its output phase.
      *> cite.py --check 14.6.3 "an implicit GOBACK statement without any
      *>   optional phrases is executed" -> OK  14.6.3 3)
      *> Derivation: the input procedure is REL-SN alone; its return mechanism
      *>   follows REL-SN's last statement (14.9.40.4 GR11). REL-SN releases
      *>   one record and GO TO REL-SN-EXIT leaves it, so the return mechanism
      *>   is never reached: the records are never sequenced, the output
      *>   procedure never runs and the SORT never passes control to the
      *>   statement after it. REL-SN-EXIT is the source element's last
      *>   paragraph; docs/CONFORMANCE.md D-PTHRU takes GnuCOBOL 3.2's answer
      *>   (measured 2026-10-22, cobc -std=cobol2002: RELEASED, exit 0): the
      *>   implicit GOBACK, which in a main program operates as STOP (14.9.18.4
      *>   GR3). How it can fail: a dispatcher that reads the fall-off at the
      *>   end of the procedure division as the input procedure's completion
      *>   goes on to sequence the records, runs the output procedure and
      *>   displays SORTED=.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3511SI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SN ASSIGN TO "pb3511si.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SN.
       01  SNR.
           05 NK PIC X(3).
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           SORT SN ON ASCENDING KEY NK
               INPUT PROCEDURE IS REL-SN
               OUTPUT PROCEDURE IS RET-SN THRU RET-SN-EXIT
           MOVE N TO N-E
           DISPLAY "SORTED=" N-E
           EXIT PROGRAM.
       RET-SN.
           RETURN SN AT END GO TO RET-SN-EXIT END-RETURN
           ADD 1 TO N
           DISPLAY "GOT " NK
           GO TO RET-SN.
       RET-SN-EXIT.
           EXIT.
       REL-SN.
           MOVE "AAA" TO NK
           RELEASE SNR
           DISPLAY "RELEASED"
           GO TO REL-SN-EXIT.
       REL-SN-UNREACHED.
           DISPLAY "UNREACHED".
       REL-SN-EXIT.
           EXIT.
       END PROGRAM PB3511SI.
      *>--- test
      *> id: pb3511_implicit_goback_sort_output_procedure
      *> rules: [GR-14.6.3-3, GR-14.9.40.4-13, GR-14.9.40.4-14]
      *> accept: [85, 2002]
      *>---
      *> PB3511 - a SORT output procedure whose AT END GO TO leaves the named
      *>   procedure for the source element's last paragraph never reaches the
      *>   return mechanism, and running past that paragraph is the implicit
      *>   GOBACK, the same arm as a PERFORM whose range a GO TO has left.
      *> cite.py --check 14.9.40.4 "The compiler inserts a return mechanism
      *>   after the last statement in the output procedure. When control
      *>   passes to that return mechanism, the mechanism provides for the
      *>   termination of the sort and then passes control to the next
      *>   executable statement after the SORT statement" -> OK  14.9.40.4 14)
      *> cite.py --check 14.9.40.4 "The range includes all statements that are
      *>   executed as the result of a transfer of control in the range of the
      *>   output procedure" -> OK  14.9.40.4 13)
      *> cite.py --check 14.6.3 "an implicit GOBACK statement without any
      *>   optional phrases is executed" -> OK  14.6.3 3)
      *> Derivation: the output procedure is RET-SN alone; its return
      *>   mechanism follows RET-SN's last statement (GR14). RET-SN returns
      *>   both records (GOT AAA, GOT BBB) and its AT END GO TO RET-SN-EXIT
      *>   leaves RET-SN, so the return mechanism is never reached and the SORT
      *>   never passes control to the statement after it. RET-SN-EXIT is in
      *>   the procedure's range (GR13) yet is the source element's last
      *>   paragraph; whether 14.6.3's sentence covers a procedure still in a
      *>   range the standard does not decide, and docs/CONFORMANCE.md D-PTHRU
      *>   takes GnuCOBOL 3.2's answer (measured 2026-10-22, cobc -std=cobol2002:
      *>   GOT AAA, GOT BBB, exit 0): the implicit GOBACK, which in a main
      *>   program operates as STOP (14.9.18.4 GR3). SORTED= is never
      *>   displayed. How it can fail: a dispatcher that reads the fall-off at
      *>   the end of the procedure division as the output procedure's
      *>   completion displays SORTED=2.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3511SO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SN ASSIGN TO "pb3511so.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SN.
       01  SNR.
           05 NK PIC X(3).
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           SORT SN ON ASCENDING KEY NK
               INPUT PROCEDURE IS REL-SN
               OUTPUT PROCEDURE IS RET-SN
           MOVE N TO N-E
           DISPLAY "SORTED=" N-E
           EXIT PROGRAM.
       REL-SN.
           MOVE "BBB" TO NK
           RELEASE SNR
           MOVE "AAA" TO NK
           RELEASE SNR.
       RET-SN.
           RETURN SN AT END GO TO RET-SN-EXIT END-RETURN
           ADD 1 TO N
           DISPLAY "GOT " NK
           GO TO RET-SN.
       RET-SN-EXIT.
           EXIT.
       END PROGRAM PB3511SO.
