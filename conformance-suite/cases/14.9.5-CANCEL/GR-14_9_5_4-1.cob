      *>--- conformance-case
      *> id: GR-14_9_5_4-1
      *> rules: [GR-14.9.5.4-1, 2014-GR-14.9.5.3-1, GR-14.9.5.4-6,
      *>    2014-GR-14.9.5.3-6, 2002-GR-14.8.5.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.5.4 GR1 (CANCEL statement). An output test: the
      *> program must translate and run and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:14.8.5.3 GR6, §2014:14.9.5.3 GR6: "A logical relationship
      *> to a canceled program is established only by execution of a
      *> subsequent CALL statement": the first CALL after CANCEL finds
      *> the initial state (1), the next one the last-used state (2).
      *> Fails if the program stays canceled for every later CALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PNAME PIC X(4) VALUE "SUBP".
       01 RESULT PIC 9 VALUE 0.
       01  RESULT-E PIC X.
       PROCEDURE DIVISION.
           CALL "SUBP" USING RESULT
           MOVE RESULT TO RESULT-E
           DISPLAY "COUNT=" RESULT-E
           CALL "SUBP" USING RESULT
           MOVE RESULT TO RESULT-E
           DISPLAY "COUNT=" RESULT-E
           CANCEL PNAME
           CALL "SUBP" USING RESULT
           MOVE RESULT TO RESULT-E
           DISPLAY "COUNT=" RESULT-E
           CALL "SUBP" USING RESULT
           MOVE RESULT TO RESULT-E
           DISPLAY "COUNT=" RESULT-E
           CANCEL "SUBP"
           CALL "SUBP" USING RESULT
           MOVE RESULT TO RESULT-E
           DISPLAY "COUNT=" RESULT-E
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-COUNT PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 LS-RESULT PIC 9.
       PROCEDURE DIVISION USING LS-RESULT.
           ADD 1 TO WS-COUNT
           MOVE WS-COUNT TO LS-RESULT
           GOBACK.
       END PROGRAM SUBP.
