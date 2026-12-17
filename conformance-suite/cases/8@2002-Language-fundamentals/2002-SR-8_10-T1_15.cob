      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_15
      *> rules: [2002-SR-8.10-T1.15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 15 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSWERASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ERASE PIC X(2).
       PROCEDURE DIVISION.
           MOVE "OK" TO ERASE.
           DISPLAY ERASE.
           STOP RUN.
