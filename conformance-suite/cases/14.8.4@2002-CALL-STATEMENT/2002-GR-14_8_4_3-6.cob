      *>--- conformance-case
      *> id: 2002-GR-14_8_4_3-6
      *> rules: [2002-GR-14.8.4.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.3 GR6 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 99 VALUE 2.
       PROCEDURE DIVISION.
           CALL "SUBPROG" NESTED USING WS-NUM
           DISPLAY "NUM=" WS-NUM
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NUM PIC 99.
       PROCEDURE DIVISION USING LK-NUM.
           DISPLAY "IN SUBPROG"
           ADD 3 TO LK-NUM
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
