      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_14
      *> rules: [2002-GR-14.5.12.1.5-T14.14, 2014-GR-14.6.12.1.5-T14.17]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 14 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXINC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(3) VALUE "ABC".
       01 W-N REDEFINES W-X PIC 9(3).
       01 W-R PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       M-PARA.
           DISPLAY "START"
           ADD 1 TO W-N GIVING W-R
           DISPLAY "NOT CAUGHT"
           STOP RUN.
