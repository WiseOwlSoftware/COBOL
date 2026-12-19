      *>--- conformance-case
      *> id: AR-15_65_3-1
      *> rules: [AR-15.65.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.65.3 AR1 (MODULE-NAME function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPGM.
       PROCEDURE DIVISION.
           CALL "INNERPGM"
           DISPLAY "OUTER DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(60).
       PROCEDURE DIVISION.
           MOVE FUNCTION MODULE-NAME (NESTED) TO WS-NAME
           IF WS-NAME NOT = SPACES
              DISPLAY "NESTED NAME PRESENT"
           ELSE
              DISPLAY "NESTED NAME BLANK"
           END-IF
           EXIT PROGRAM.
       END PROGRAM INNERPGM.
       END PROGRAM OUTERPGM.
