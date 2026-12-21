      *>--- conformance-case
      *> id: GR-14_9_5_4-1
      *> rules: [GR-14.9.5.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.5.4 GR1 (CANCEL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PNAME PIC X(4) VALUE "SUBP".
       01 RESULT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           CALL "SUBP" USING RESULT
           DISPLAY "COUNT=" RESULT
           CALL "SUBP" USING RESULT
           DISPLAY "COUNT=" RESULT
           CANCEL PNAME
           CALL "SUBP" USING RESULT
           DISPLAY "COUNT=" RESULT
           CALL "SUBP" USING RESULT
           DISPLAY "COUNT=" RESULT
           CANCEL "SUBP"
           CALL "SUBP" USING RESULT
           DISPLAY "COUNT=" RESULT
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
