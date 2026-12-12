      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-X_5_4_2
      *> rules: [1985-FMT-X.5.4.2]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:X.5.4.2 (THE EXIT PROGRAM STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. EXITPG.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 PROCEDURE DIVISION.
000600 P1.
000700     DISPLAY "BEFORE EXIT".
000800     EXIT PROGRAM.
000900     DISPLAY "AFTER EXIT".
001000     STOP RUN.
      *>--- test
      *> id: g85_f26_02
      *> rules: [1985-GR-X.5.4.4-1]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:X.5.4.4 GR1 - "If the EXIT PROGRAM statement is executed
      *>   in a program which is not under the control of a calling
      *>   program, the EXIT PROGRAM statement causes execution of the
      *>   program to continue with the next executable statement."
      *>   cite.py: OK  §1985:X.5.4.4 GR1
      *> G85F2602 is the run unit's first program: no CALL reached it.
      *> Each EXIT PROGRAM is the last statement of its sequence
      *> (§1985:X.5.4.3 SR1, cite.py: OK), so the program is legal.
      *> Derivation, by line:
      *>  1 BEFORE   - before the first EXIT PROGRAM.
      *>  2 AFTER 1  - EXIT PROGRAM in its own sentence continues with
      *>               the next sentence (a compiler that returns or
      *>               stops prints nothing more).
      *>  3 IN IF    - the IF's DISPLAY precedes EXIT PROGRAM.
      *>  4 AFTER 2  - EXIT PROGRAM ending an IF continues after it.
      *>  5 IN P-2   - EXIT PROGRAM inside a PERFORMed paragraph
      *>               continues in that paragraph.
      *>  6 AFTER 3  - the PERFORM still returns at the end of P-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2602.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "BEFORE".
           EXIT PROGRAM.
           DISPLAY "AFTER 1".
           MOVE 1 TO WS-N.
           IF WS-N = 1
               DISPLAY "IN IF"
               EXIT PROGRAM.
           DISPLAY "AFTER 2".
           PERFORM P-2.
           DISPLAY "AFTER 3".
           STOP RUN.
       P-2.
           EXIT PROGRAM.
           DISPLAY "IN P-2".
      *>--- test
      *> id: 1985-GR-X_5_4_4-2
      *> rules: [1985-GR-X.5.4.4-2]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:X.5.4.4 GR2 (THE EXIT PROGRAM STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X PIC 9 VALUE 0.
       01  WS-X-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBP" USING WS-X.
           MOVE WS-X TO WS-X-E
           DISPLAY "BACK " WS-X-E.
           CALL "SUBP" USING WS-X.
           MOVE WS-X TO WS-X-E
           DISPLAY "BACK " WS-X-E.
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-CNT PIC 9 VALUE 0.
       01  W-CNT-E PIC X.
       LINKAGE SECTION.
       01  L-X PIC 9.
       PROCEDURE DIVISION USING L-X.
       S-MAIN.
           ADD 1 TO W-CNT.
           MOVE W-CNT TO L-X.
           IF W-CNT = 1
               PERFORM S-P1
               DISPLAY "NOT REACHED".
       S-P1.
           MOVE W-CNT TO W-CNT-E
           DISPLAY "IN SUB " W-CNT-E.
           IF W-CNT = 1
               EXIT PROGRAM.
       S-P2.
           DISPLAY "PAST S-P1".
       S-P3.
           EXIT PROGRAM.
       END PROGRAM SUBP.
      *>--- test
      *> id: g85_f02_09
      *> rules: [1985-GR-X.5.4.4-3]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:X.5.4.4 GR3 - EXIT PROGRAM in INITIAL G85F02IX acts as
      *> CANCEL "G85F02IX": the file it leaves open is implicitly closed
      *> (the caller opens it, MAIN OPEN 00, and reads IIII), the next
      *> OPEN OUTPUT finds it closed (O 00, not 41), and its contained
      *> G85F02IY is cancelled too (Y1 on each call). A lost record, 41
      *> or Y2 fails a leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0209.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFL ASSIGN TO "G85F0209.DAT"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  INFL.
       01  RR PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS  PIC XX.
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "G85F02IX".
           OPEN INPUT INFL.
           DISPLAY "MAIN OPEN " FS.
           READ INFL AT END MOVE "EOF " TO RR.
           DISPLAY "MAIN " RR.
           READ INFL AT END MOVE "EOF " TO RR.
           DISPLAY "MAIN " RR.
           CLOSE INFL.
           CALL "G85F02IX".
           STOP RUN.
       END PROGRAM G85F0209.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02IX IS INITIAL PROGRAM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO "G85F0209.DAT"
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  WF.
       01  WR PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       P-IX.
           OPEN OUTPUT WF.
           DISPLAY "O " WS-FS.
           MOVE "IIII" TO WR.
           WRITE WR.
           CALL "G85F02IY".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02IY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-IY.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "Y" N-E.
           EXIT PROGRAM.
       END PROGRAM G85F02IY.
       END PROGRAM G85F02IX.
      *>--- test
      *> id: pb5847_initial_exit_implicit_close_status_85
      *> rules: [1985-GR-X.5.4.4-3, 1985-GR-X.5.3.4-10, 1985-GR-VII.4.2.4-4]
      *> accept: [85]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB5847. The EXIT PROGRAM of a called program with the
      *> initial attribute "is equivalent also to executing a CANCEL
      *> statement referencing that program" (1985 X.5.4.4 GR3), whose
      *> implicit CLOSE (X.5.3.4 GR10) updates the I-O status (VII 4.2.4
      *> GR4). GST, a GLOBAL item of this container, holds 10 inside the
      *> initial program after its read to the end (S 10) and 00 once it
      *> has returned (A 00; it read 10 before the fix). Its next
      *> activation's OPEN OUTPUT gives 00, not 41 (O 00 twice): the file
      *> was closed. A file the initial program closed itself gets no
      *> implicit CLOSE, so the 42 of its second CLOSE stands (B 42).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5847X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GST PIC XX GLOBAL.
       01  OP  PIC X GLOBAL.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE "R" TO OP.
           CALL "W5847Y".
           DISPLAY "A " GST.
           CALL "W5847Y".
           DISPLAY "A " GST.
           MOVE "N" TO OP.
           CALL "W5847Y".
           DISPLAY "B " GST.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5847Y IS INITIAL PROGRAM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT YF ASSIGN TO "W5847Y.DAT"
               FILE STATUS IS GST.
       DATA DIVISION.
       FILE SECTION.
       FD  YF.
       01  YR PIC X(4).
       PROCEDURE DIVISION.
       P-INIT.
           OPEN OUTPUT YF.
           IF OP = "N"
               CLOSE YF
               CLOSE YF
               GO TO P-EXIT.
           DISPLAY "O " GST.
           MOVE "YYYY" TO YR. WRITE YR. CLOSE YF.
           OPEN INPUT YF.
           READ YF AT END DISPLAY "UNEXPECTED EOF".
           READ YF AT END DISPLAY "S " GST.
       P-EXIT.
           EXIT PROGRAM.
       END PROGRAM W5847Y.
       END PROGRAM W5847X.
      *>--- test
      *> id: 1985-GR-X_5_4_4-4
      *> rules: [1985-GR-X.5.4.4-4]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:X.5.4.4 GR4 (THE EXIT PROGRAM STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XPGLOB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "xpglob.dat"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON F1.
       D1-P.
           DISPLAY "DECLARATIVE ENTERED, STATUS " FS.
           CALL "XPSUB".
           DISPLAY "BACK IN DECLARATIVE".
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT F1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1.
           DISPLAY "AFTER READ".
           CLOSE F1.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XPSUB.
       PROCEDURE DIVISION.
       S-P.
           DISPLAY "IN XPSUB".
           EXIT PROGRAM.
       S-Q.
           DISPLAY "FELL THROUGH EXIT PROGRAM".
       END PROGRAM XPSUB.
       END PROGRAM XPGLOB.
      *>--- test
      *> id: 1985-SR-X_5_4_3-1
      *> rules: [1985-SR-X.5.4.3-1]
      *> portable: unverified
      *>---
      *> §1985:X.5.4.3 SR1 (THE EXIT PROGRAM STATEMENT). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0900 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXITP.
       PROCEDURE DIVISION.
       P1.
           EXIT PROGRAM DISPLAY "AFTER".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-X_5_4_3-2
      *> rules: [1985-SR-X.5.4.3-2]
      *> portable: unverified
      *>---
      *> §1985:X.5.4.3 SR2 (THE EXIT PROGRAM STATEMENT). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL2102 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. GLOBEX.
000300 PROCEDURE DIVISION.
000400 DECLARATIVES.
000500 ERR-SECT SECTION.
000600     USE GLOBAL AFTER STANDARD ERROR PROCEDURE ON INPUT.
000700 ERR-PARA.
000800     EXIT PROGRAM.
000900 END DECLARATIVES.
001000 MAIN-SECT SECTION.
001100 MAIN-PARA.
001200     DISPLAY "OK".
001300     STOP RUN.
