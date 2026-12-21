      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_55-2
      *> rules: [2002-SR-8.10-T1.55]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 55 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D55.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NA FOR NATIONAL IS UTF-8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 UTF-8 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY UTF-8
           STOP RUN.
