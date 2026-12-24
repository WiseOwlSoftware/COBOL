      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_77-2
      *> rules: [2002-GR-14.5.12.1.5-T14.77, 2014-GR-14.6.12.1.5-T14.88]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 77 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> EC-RANGE-PTR (Fatal), 14.8.35.3 GR17: a displacement whose new
      *> address leaves the implementor's data-pointer range (here the
      *> documented signed 64-bit offset, DOC-A.1-216) sets the exception
      *> and leaves the pointer unchanged. Implementor-range dependent.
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
           DISPLAY "CAUGHT"
           RESUME AT NEXT STATEMENT.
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
