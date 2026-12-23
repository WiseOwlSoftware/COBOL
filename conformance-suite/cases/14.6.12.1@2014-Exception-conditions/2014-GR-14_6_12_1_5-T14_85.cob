      *>--- conformance-case
      *> id: 2014-GR-14_6_12_1_5-T14_85
      *> rules: [2014-GR-14.6.12.1.5-T14.85]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.12.1.5 Table 14 row 85 (Exception conditions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-RANGE-INSPECT-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPSZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(10) VALUE "AAAAAAAAAA".
       01 F PIC X(4) VALUE "AAAA".
       01 R PIC X(4) VALUE "BBBB".
       01 N PIC 9 VALUE 2.
       01 M PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INSPECT-SIZE.
       ERR-P.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INSPECT S REPLACING ALL F(1:N) BY R(1:M)
           DISPLAY "DONE"
           STOP RUN.
