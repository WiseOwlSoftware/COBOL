      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_40
      *> rules: [2002-SR-8.10-T1.40]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 40 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PREVIOUS PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY PREVIOUS.
           STOP RUN.
