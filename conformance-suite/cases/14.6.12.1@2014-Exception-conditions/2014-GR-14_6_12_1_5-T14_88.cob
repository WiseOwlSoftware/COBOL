      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_88
      *> rules: [2014-GR-14.6.12.1.5-T14.88, GR-14.6.13.1.6-T13.113,
      *>    2002-GR-14.5.12.1.5-T14.77]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 88 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-RANGE-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTR2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) VALUE "AAAA".
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-PTR.
       ERR-P.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET P TO ADDRESS OF A
           SET P UP BY 9223372036854775807
           SET Q TO P
           SET P UP BY 9223372036854775807
           IF P = Q
               DISPLAY "UNCHANGED"
           ELSE
               DISPLAY "CHANGED"
           END-IF
           STOP RUN.
