      *>--- conformance-case
      *> id: SR-14_9_3_3-3
      *> rules: [SR-14.9.3.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.3.3 SR3 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR USAGE POINTER.
       01 BITEM BASED.
          05 BTEXT PIC X(5) VALUE "HELLO".
       01 OVLY BASED PIC X(5).
       PROCEDURE DIVISION.
           ALLOCATE BITEM INITIALIZED RETURNING PTR
           IF PTR = NULL
              DISPLAY "NULL"
           ELSE
              DISPLAY "NOT NULL"
              SET ADDRESS OF OVLY TO PTR
              DISPLAY OVLY
              IF ADDRESS OF BITEM = PTR
                 DISPLAY "SAME"
              ELSE
                 DISPLAY "DIFFERENT"
              END-IF
              FREE PTR
           END-IF
           STOP RUN.
