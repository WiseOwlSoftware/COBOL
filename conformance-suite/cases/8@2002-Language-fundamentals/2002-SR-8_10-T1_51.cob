      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_51
      *> rules: [2002-SR-8.10-T1.51]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 51 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTXSYM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "$".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SYMBOL PIC X(3) VALUE "ABC".
       01 AMT PIC $999.
       PROCEDURE DIVISION.
           MOVE 5 TO AMT
           DISPLAY SYMBOL
           DISPLAY AMT
           STOP RUN.
