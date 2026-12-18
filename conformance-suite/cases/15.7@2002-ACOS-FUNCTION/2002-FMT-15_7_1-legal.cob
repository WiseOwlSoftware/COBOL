      *>--- conformance-case
      *> id: 2002-FMT-15_7_1-legal
      *> rules: [2002-FMT-15.7.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.7.1 (ACOS function). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACOSF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9V9(4) VALUE 0.5.
       01 R PIC S9V9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = FUNCTION ACOS ( X )
           COMPUTE R = FUNCTION ACOS (0)
           DISPLAY "ACOS FORMAT ACCEPTED"
           STOP RUN.
