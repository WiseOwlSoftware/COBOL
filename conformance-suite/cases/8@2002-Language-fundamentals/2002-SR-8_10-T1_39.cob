      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_39
      *> rules: [2002-SR-8.10-T1.39]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 39 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTXPARA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PARAGRAPH PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM P1
           DISPLAY PARAGRAPH
           STOP RUN.
       P1.
           DISPLAY "IN P1"
           EXIT PARAGRAPH
           DISPLAY "NOT SHOWN".
