      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_82
      *> rules: [2014-GR-14.6.12.1.5-T14.82]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 82 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-RANGE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RANGE-LEVEL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "M".
       01 A PIC X VALUE "A".
       01 Z PIC X VALUE "Z".
       01 S PIC X(4) VALUE "ABAB".
       01 R2 PIC X(2) VALUE "QQ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H0 SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE.
       H0P.
           DISPLAY "H=" FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           EVALUATE X
             WHEN Z THROUGH A DISPLAY "IN RANGE"
             WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           INSPECT S REPLACING ALL A BY R2
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM RANGE-LEVEL2.
