      *>--- conformance-case
      *> id: SR-14_9_3_3-2
      *> rules: [SR-14.9.3.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.3.3 SR2 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PTR USAGE POINTER.
       01 BREC BASED.
          05 B-NUM PIC 9(3).
          05 B-TXT PIC X(5).
       01 BBUF PIC X(10) BASED.
       01  B-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           ALLOCATE BREC INITIALIZED
           IF ADDRESS OF BREC = NULL
              DISPLAY "BREC NULL"
           ELSE
              DISPLAY "BREC OK"
           END-IF
           MOVE B-NUM TO B-NUM-E
           DISPLAY "[" B-NUM-E "][" B-TXT "]"
           MOVE 42 TO B-NUM
           MOVE "ABC" TO B-TXT
           MOVE B-NUM TO B-NUM-E
           DISPLAY "[" B-NUM-E "][" B-TXT "]"
           ALLOCATE 10 CHARACTERS RETURNING WS-PTR
           IF WS-PTR = NULL
              DISPLAY "PTR NULL"
           ELSE
              DISPLAY "PTR OK"
           END-IF
           SET ADDRESS OF BBUF TO WS-PTR
           MOVE "HELLO" TO BBUF
           DISPLAY "[" BBUF "]"
           STOP RUN.
