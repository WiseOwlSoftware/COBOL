      *>--- conformance-case
      *> id: 2002-RV-15_18_3-1-2
      *> rules: [2002-RV-15.18.3-1, 2014-RV-15.20.3-1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:15.18.3 RV1 (DATE-TO-YYYYMMDD function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2YSTD.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 PIC 9(8).
       01 D2 PIC 9(8).
       01 D3 PIC 9(8).
       01 D1-E PIC Z(7)9.
       01 D2-E PIC Z(7)9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE D1 = FUNCTION DATE-TO-YYYYMMDD(851003 10 2002)
           COMPUTE D2 = FUNCTION DATE-TO-YYYYMMDD(981002 -10 1994)
           COMPUTE D3 = FUNCTION YEAR-TO-YYYY(
               FUNCTION INTEGER(851003 / 10000) 10 2002) * 10000
               + FUNCTION MOD(851003 10000)
           MOVE D1 TO D1-E
           DISPLAY D1-E
           MOVE D2 TO D2-E
           DISPLAY D2-E
           IF D1 = D3
               DISPLAY "EQUIVALENT"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
