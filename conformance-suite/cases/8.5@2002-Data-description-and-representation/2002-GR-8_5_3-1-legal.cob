      *>--- conformance-case
      *> id: 2002-GR-8_5_3-1-legal
      *> rules: [2002-GR-8.5.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.3 GR1 (Data description and representation). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURMATCH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "U".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMT PIC UUU9.
       PROCEDURE DIVISION.
           MOVE 5 TO AMT
           DISPLAY "[" AMT "]"
           MOVE 123 TO AMT
           DISPLAY "[" AMT "]"
           STOP RUN.
