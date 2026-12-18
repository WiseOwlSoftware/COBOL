      *>--- conformance-case
      *> id: 2002-GR-14_8_3_3-5
      *> rules: [2002-GR-14.8.3.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.3.3 GR5 (ALLOCATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X.
       01 PTR USAGE POINTER.
       PROCEDURE DIVISION.
           SET PTR TO ADDRESS OF W
           ALLOCATE 999999999999999999 CHARACTERS RETURNING PTR
           IF PTR = NULL
              DISPLAY "NULL"
           ELSE
              DISPLAY "NOT NULL"
           END-IF
           STOP RUN.
