      *>--- conformance-case
      *> id: 2002-SR-14_8_3_2-1
      *> rules: [2002-SR-14.8.3.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.3.2 SR1 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-REC BASED.
          05 B-NUM PIC 9(3).
          05 B-TXT PIC X(5).
       01  B-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           ALLOCATE B-REC INITIALIZED
           IF ADDRESS OF B-REC = NULL
              DISPLAY "NULL"
           ELSE
              DISPLAY "ALLOCATED"
           END-IF
           MOVE B-NUM TO B-NUM-E
           DISPLAY B-NUM-E
           DISPLAY "[" B-TXT "]"
           MOVE 42 TO B-NUM
           MOVE "ABC" TO B-TXT
           MOVE B-NUM TO B-NUM-E
           DISPLAY B-NUM-E "|" B-TXT "|"
           STOP RUN.
