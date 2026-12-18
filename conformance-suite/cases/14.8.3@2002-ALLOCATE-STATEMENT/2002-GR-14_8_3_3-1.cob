      *>--- conformance-case
      *> id: 2002-GR-14_8_3_3-1
      *> rules: [2002-GR-14.8.3.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.3.3 GR1 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR USAGE POINTER.
       01 N PIC 9V9 VALUE 2.5.
       01 BUF PIC X(3) BASED.
       PROCEDURE DIVISION.
           ALLOCATE N * 1 CHARACTERS RETURNING PTR
           IF PTR = NULL
              DISPLAY "NULL"
           ELSE
              DISPLAY "ALLOCATED"
              SET ADDRESS OF BUF TO PTR
              MOVE "ABC" TO BUF
              DISPLAY BUF
              FREE PTR
           END-IF
           STOP RUN.
