      *>--- conformance-case
      *> id: FMT-14_9_3_2
      *> rules: [FMT-14.9.3.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.3.2 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR USAGE POINTER.
       01  REC-N-E PIC ZZ9.
       LINKAGE SECTION.
       01 REC BASED.
          05 REC-N PIC 9(3).
          05 REC-X PIC X(3).
       PROCEDURE DIVISION.
           ALLOCATE REC INITIALIZED RETURNING PTR
           IF PTR = NULL
              DISPLAY "NULL"
           ELSE
              DISPLAY "NOT NULL"
           END-IF
           IF ADDRESS OF REC = PTR
              DISPLAY "SAME"
           ELSE
              DISPLAY "DIFFERENT"
           END-IF
           MOVE REC-N TO REC-N-E
           DISPLAY "[" REC-N-E "][" REC-X "]"
           STOP RUN.
