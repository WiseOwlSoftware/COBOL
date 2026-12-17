      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_116
      *> rules: [2002-GR-14.5.12.1.5-T14.116]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 116 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALLOCT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTR USAGE POINTER.
       01 BLK PIC X(100) BASED.
       PROCEDURE DIVISION.
           ALLOCATE BLK INITIALIZED RETURNING PTR
           IF PTR = NULL
               DISPLAY "NOT AVAILABLE"
           ELSE
               DISPLAY "ALLOCATED"
               MOVE "HELLO" TO BLK
               DISPLAY BLK(1:5)
               FREE PTR
           END-IF
           STOP RUN.
