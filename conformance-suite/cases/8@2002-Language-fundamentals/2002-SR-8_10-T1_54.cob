      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_54
      *> rules: [2002-SR-8.10-T1.54, 2014-SR-8.10-T1.76]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-4, 2014-A.3-10]
      *> source-format: fixed
      *>---
      *> §2002:8.10 Table 1 row 54 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSWTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 UNSIGNED PIC X(3) VALUE "ABC".
       01 B USAGE BINARY-CHAR UNSIGNED VALUE 200.
       01 D PIC 999.
       01  D-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE B TO D
           DISPLAY UNSIGNED
           MOVE D TO D-E
           DISPLAY D-E
           STOP RUN.
