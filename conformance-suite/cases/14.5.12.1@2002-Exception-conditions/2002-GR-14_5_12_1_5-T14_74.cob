      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_74
      *> rules: [2002-GR-14.5.12.1.5-T14.74, 2014-GR-14.6.12.1.5-T14.85]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 74 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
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
           DISPLAY "CAUGHT"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INSPECT S REPLACING ALL F(1:N) BY R(1:M)
           DISPLAY "DONE"
           STOP RUN.
