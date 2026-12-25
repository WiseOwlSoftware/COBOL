      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_57-2
      *> rules: [2002-GR-14.5.12.1.5-T14.57, 2014-GR-14.6.12.1.5-T14.68,
      *>    2002-GR-14.8.39.3-8]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 57 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STROVD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SHORT PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       D1-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           STRING "ABCDEF" DELIMITED BY SIZE INTO WS-SHORT
           END-STRING
           DISPLAY "[" WS-SHORT "]"
           DISPLAY "CONTINUED"
           STOP RUN.
