      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_116
      *> rules: [2014-GR-14.6.12.1.5-T14.116, GR-14.6.13.1.6-T13.141,
      *>    2002-GR-14.5.12.1.5-T14.105]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 116 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r33 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Checking is on for every DIVIDE. A divisor that is not zero
      *> sets no condition, also where the dividend and the quotient
      *> are zero: BY 2 and ZERO BY 2 are printed. Fails if the
      *> condition is raised for them, or not for the divisor B.
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T14X116.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC S9(4) VALUE 10.
       01 B PIC S9(4) VALUE 0.
       01 R PIC S9(4) VALUE 7.
       01 R-E PIC Z(3)9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-ZERO-DIVIDE.
       D1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DIVIDE A BY 2 GIVING R
           MOVE R TO R-E
           DISPLAY "BY 2" R-E
           DIVIDE B BY 2 GIVING R
           MOVE R TO R-E
           DISPLAY "ZERO BY 2" R-E
           DISPLAY "BEFORE"
           DIVIDE A BY B GIVING R
           DISPLAY "AFTER"
           STOP RUN.
