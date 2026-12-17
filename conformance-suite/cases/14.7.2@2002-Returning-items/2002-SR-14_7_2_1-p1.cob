      *>--- conformance-case
      *> id: 2002-SR-14_7_2_1-p1
      *> rules: [2002-SR-14.7.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.7.2.1 p1 (Returning items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RES.
           05 WS-A PIC X(3).
           05 WS-B PIC X(3).
       PROCEDURE DIVISION.
           CALL "SUBPROG" RETURNING WS-RES
           DISPLAY WS-RES
           DISPLAY WS-B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-RET.
           05 LS-X PIC X(4).
           05 LS-Y PIC X(2).
       PROCEDURE DIVISION RETURNING LS-RET.
           MOVE "ABCD" TO LS-X
           MOVE "12" TO LS-Y
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
