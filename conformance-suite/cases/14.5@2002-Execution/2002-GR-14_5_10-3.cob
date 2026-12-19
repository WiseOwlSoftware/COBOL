      *>--- conformance-case
      *> id: 2002-GR-14_5_10-3
      *> rules: [2002-GR-14.5.10-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.10 GR3 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test WEAK: 14.5.10 GR3:
      *> "Any storage obtained with an ALLOCATE statement and not yet
      *> released by a FREE statement is released" at run unit
      *> termination, after the program's last DISPLAY; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BX PIC X(5) BASED.
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
           ALLOCATE BX RETURNING P
           MOVE "HELLO" TO BX
           DISPLAY BX
           ALLOCATE BX RETURNING Q
           MOVE "WORLD" TO BX
           DISPLAY BX
           SET ADDRESS OF BX TO P
           DISPLAY BX
           FREE P
           IF P = NULL
               DISPLAY "FREED ONE"
           END-IF
           DISPLAY "END"
           STOP RUN.
