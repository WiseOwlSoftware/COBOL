      *>--- conformance-case
      *> id: 1985-GR-X_5_3_4-1
      *> rules: [1985-GR-X.5.3.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.3.4 GR1 (THE CANCEL STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> "Literal-1 or the content of the data item referenced by
      *> identifier-1 identifies the program to be cancelled." WS-NAME
      *> has the VALUE "SUBQ" and holds "SUBP" when the CANCEL is
      *> executed: SUBP counts from 1 again and SUBQ goes on to 3. A
      *> compiler that takes the name from the VALUE clause cancels SUBQ
      *> alone, one that cancels every called program shows 1 for both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(4) VALUE "SUBQ".
       PROCEDURE DIVISION.
       P1.
           CALL "SUBP".
           CALL "SUBP".
           CALL "SUBQ".
           CALL "SUBQ".
           MOVE "SUBP" TO WS-NAME.
           CANCEL WS-NAME.
           CALL "SUBP".
           CALL "SUBQ".
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       S1.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "CNT=" CNT-E.
           EXIT PROGRAM.
       END PROGRAM SUBP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  QCNT PIC 9 VALUE 0.
       01  QCNT-E PIC X.
       PROCEDURE DIVISION.
       Q1.
           ADD 1 TO QCNT.
           MOVE QCNT TO QCNT-E
           DISPLAY "Q CNT=" QCNT-E.
           EXIT PROGRAM.
       END PROGRAM SUBQ.
