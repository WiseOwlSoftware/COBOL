      *>--- conformance-case
      *> id: GR-14_8_3_3-L3_5
      *> rules: [GR-14.8.3.3-L3.5, GR-13.18.2.4-1, SR-13.18.2.3-3,
      *>    2014-SR-13.18.2.2-3, 2014-GR-13.18.2.3-1, GR-14.8.3.3-L3.4,
      *>    2002-SR-13.16.2.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3 GRL3.5 (Returning items). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RCV PIC X(5).
       PROCEDURE DIVISION.
           CALL "SUBPROG" RETURNING RCV
           DISPLAY "[" RCV "]"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LEN PIC 9.
       01  LEN-E PIC X.
       LINKAGE SECTION.
       01 RES PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING RES.
           MOVE FUNCTION LENGTH(RES) TO LEN
           MOVE LEN TO LEN-E
           DISPLAY LEN-E
           MOVE "HELLO WORLD" TO RES
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
