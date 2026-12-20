      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_11
      *> rules: [2002-SR-8.10-T1.11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 11 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CYCPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CYCLE PIC 9 VALUE 0.
       01 I PIC 9.
       01  I-E PIC X.
       01  CYCLE-E PIC X.
       PROCEDURE DIVISION.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
               IF I = 2
                   EXIT PERFORM CYCLE
               END-IF
               ADD 1 TO CYCLE
               MOVE I TO I-E
               DISPLAY I-E
           END-PERFORM
           MOVE CYCLE TO CYCLE-E
           DISPLAY CYCLE-E
           STOP RUN.
