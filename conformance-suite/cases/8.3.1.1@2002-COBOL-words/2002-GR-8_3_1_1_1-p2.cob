      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1-p2
      *> rules: [2002-GR-8.3.1.1.1-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 p2 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UDWORDS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET MY-ALPHA IS NATIVE
           CLASS MY-DIGITS IS "0" THRU "9".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MY-CONST CONSTANT AS "OK".
       01 WS-TAB.
          05 WS-ELEM PIC X OCCURS 3 TIMES INDEXED BY WS-IDX.
       01 WS-NUM PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-NUM IS MY-DIGITS
               DISPLAY MY-CONST
           END-IF
           STOP RUN.
