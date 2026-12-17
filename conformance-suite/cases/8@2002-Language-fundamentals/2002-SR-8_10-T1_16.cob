      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_16
      *> rules: [2002-SR-8.10-T1.16]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 16 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSWTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXPANDS PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
           DISPLAY EXPANDS.
           STOP RUN.
       END PROGRAM CSWTEST.
