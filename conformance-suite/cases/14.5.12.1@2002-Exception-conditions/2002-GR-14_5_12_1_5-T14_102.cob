      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_102
      *> rules: [2002-GR-14.5.12.1.5-T14.102]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 102 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-OVERFLOW CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIZEOVF.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 1.
       PROCEDURE DIVISION.
           DISPLAY "START"
           COMPUTE X = 10 ** 600 * 10 ** 600
           DISPLAY "END"
           STOP RUN.
